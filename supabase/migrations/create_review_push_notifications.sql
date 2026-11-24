-- Migration: Create FCM device token storage, RPC helpers, and review push notification triggers
-- Targets Firebase Cloud Function `onReviewNotification` in project `golf-club-advisors`.

-- 1. Enable pg_net for asynchronous HTTP calls from PostgreSQL triggers
CREATE EXTENSION IF NOT EXISTS pg_net WITH SCHEMA extensions;

-- 2. Store device FCM tokens per user (supports multiple devices per user)
CREATE TABLE IF NOT EXISTS public.user_fcm_tokens (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    token TEXT NOT NULL UNIQUE,
    platform TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_user_fcm_tokens_user_id
    ON public.user_fcm_tokens(user_id);

-- 3. Enable Row Level Security (RLS)
ALTER TABLE public.user_fcm_tokens ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can manage own fcm tokens" ON public.user_fcm_tokens;
CREATE POLICY "Users can manage own fcm tokens"
    ON public.user_fcm_tokens
    FOR ALL
    TO authenticated
    USING (auth.uid()::text = user_id::text)
    WITH CHECK (auth.uid()::text = user_id::text);

-- 4. RPC helpers for safely claiming/reclaiming a device token for the signed-in user
CREATE OR REPLACE FUNCTION public.register_fcm_token(
    p_token TEXT,
    p_platform TEXT DEFAULT NULL
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_clean_token TEXT := TRIM(COALESCE(p_token, ''));
BEGIN
    IF v_uid IS NULL OR v_clean_token = '' THEN
        RETURN;
    END IF;

    -- Ensure the profile row in public.users exists before inserting the FK row
    IF NOT EXISTS (SELECT 1 FROM public.users WHERE id = v_uid) THEN
        RETURN;
    END IF;

    INSERT INTO public.user_fcm_tokens (user_id, token, platform, updated_at)
    VALUES (v_uid, v_clean_token, p_platform, now())
    ON CONFLICT (token) DO UPDATE
        SET user_id = EXCLUDED.user_id,
            platform = EXCLUDED.platform,
            updated_at = now();
END;
$$;

CREATE OR REPLACE FUNCTION public.unregister_fcm_token(
    p_token TEXT
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_uid UUID := auth.uid();
    v_clean_token TEXT := TRIM(COALESCE(p_token, ''));
BEGIN
    IF v_uid IS NULL OR v_clean_token = '' THEN
        RETURN;
    END IF;

    DELETE FROM public.user_fcm_tokens
    WHERE token = v_clean_token
      AND user_id = v_uid;
END;
$$;

REVOKE ALL ON FUNCTION public.register_fcm_token(TEXT, TEXT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.register_fcm_token(TEXT, TEXT) TO authenticated;

REVOKE ALL ON FUNCTION public.unregister_fcm_token(TEXT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.unregister_fcm_token(TEXT) TO authenticated;

-- 5. Trigger function to dispatch push notifications via Firebase Cloud Function
CREATE OR REPLACE FUNCTION public.trg_notify_review_events()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
    v_function_url TEXT := 'https://us-central1-golf-club-advisors.cloudfunctions.net/onReviewNotification';
    v_webhook_secret TEXT := '7bc0e4f6f9e0e282e538ec6322657e0213af4b032bd324df7f8895d84b8da76a';
    v_club_name TEXT;
    v_reviewer_name TEXT;
    v_tokens TEXT[];
    v_type TEXT;
    v_title TEXT;
    v_body TEXT;
    v_status TEXT;
BEGIN
    -- Case 1: New review posted -> notify all admins and subAdmins
    IF (TG_OP = 'INSERT') THEN
        SELECT name INTO v_club_name
        FROM public.golf_clubs
        WHERE id = NEW.club_id;

        SELECT COALESCE(
            NULLIF(TRIM(COALESCE(first_name, '') || ' ' || COALESCE(last_name, '')), ''),
            'A golfer'
        )
        INTO v_reviewer_name
        FROM public.users
        WHERE id = NEW.user_id;

        SELECT ARRAY_AGG(DISTINCT t.token)
        INTO v_tokens
        FROM public.user_fcm_tokens t
        JOIN public.users u ON u.id = t.user_id
        WHERE LOWER(COALESCE(u.role, '')) IN ('admin', 'subadmin')
          AND COALESCE(u.is_blocked, false) = false;

        IF COALESCE(array_length(v_tokens, 1), 0) > 0 THEN
            v_type := 'new_review';
            v_title := 'New Review Submitted';
            v_body := COALESCE(v_reviewer_name, 'A golfer')
                || ' submitted a review for '
                || COALESCE(v_club_name, 'a golf club')
                || '.';

            BEGIN
                PERFORM net.http_post(
                    url := v_function_url,
                    headers := jsonb_build_object(
                        'Content-Type', 'application/json',
                        'x-webhook-secret', v_webhook_secret
                    ),
                    body := jsonb_build_object(
                        'type', v_type,
                        'title', v_title,
                        'body', v_body,
                        'review_id', COALESCE(NEW.id::text, ''),
                        'club_id', COALESCE(NEW.club_id::text, ''),
                        'club_name', COALESCE(v_club_name, ''),
                        'tokens', to_jsonb(v_tokens)
                    )
                );
            EXCEPTION WHEN OTHERS THEN
                RAISE WARNING 'Failed to enqueue new_review notification: %', SQLERRM;
            END;
        END IF;

        RETURN NEW;
    END IF;

    -- Case 2: Admin approves or rejects a review -> notify the review author
    IF (TG_OP = 'UPDATE') THEN
        v_status := LOWER(COALESCE(NEW.status, ''));

        IF (OLD.status IS DISTINCT FROM NEW.status) AND v_status IN ('approved', 'rejected') THEN
            SELECT name INTO v_club_name
            FROM public.golf_clubs
            WHERE id = NEW.club_id;

            SELECT ARRAY_AGG(DISTINCT t.token)
            INTO v_tokens
            FROM public.user_fcm_tokens t
            WHERE t.user_id = NEW.user_id;

            IF COALESCE(array_length(v_tokens, 1), 0) > 0 THEN
                IF v_status = 'approved' THEN
                    v_type := 'review_approved';
                    v_title := 'Review Approved';
                    v_body := 'Your review for '
                        || COALESCE(v_club_name, 'a golf club')
                        || ' has been approved!';
                ELSE
                    v_type := 'review_rejected';
                    v_title := 'Review Rejected';
                    v_body := 'Your review for '
                        || COALESCE(v_club_name, 'a golf club')
                        || ' was rejected.';
                END IF;

                BEGIN
                    PERFORM net.http_post(
                        url := v_function_url,
                        headers := jsonb_build_object(
                            'Content-Type', 'application/json',
                            'x-webhook-secret', v_webhook_secret
                        ),
                        body := jsonb_build_object(
                            'type', v_type,
                            'title', v_title,
                            'body', v_body,
                            'review_id', COALESCE(NEW.id::text, ''),
                            'club_id', COALESCE(NEW.club_id::text, ''),
                            'club_name', COALESCE(v_club_name, ''),
                            'tokens', to_jsonb(v_tokens)
                        )
                    );
                EXCEPTION WHEN OTHERS THEN
                    RAISE WARNING 'Failed to enqueue review status notification: %', SQLERRM;
                END;
            END IF;
        END IF;

        RETURN NEW;
    END IF;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_club_reviews_push_notify ON public.club_reviews;
CREATE TRIGGER trg_club_reviews_push_notify
AFTER INSERT OR UPDATE OF status ON public.club_reviews
FOR EACH ROW
EXECUTE FUNCTION public.trg_notify_review_events();
