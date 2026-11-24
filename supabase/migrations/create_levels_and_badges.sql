-- Migration: Create levels and badges system, award points for reviews, and configure RLS
-- Allows dynamic levels management in Supabase and automatic user point accrual.

-- 1. Create levels table
CREATE TABLE IF NOT EXISTS public.levels (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    min_points INT NOT NULL,
    max_points INT, -- NULL signifies unlimited / top tier
    tooltip_description TEXT NOT NULL,
    badge_icon TEXT,
    color_hex TEXT NOT NULL DEFAULT '#1D6F42',
    sort_order INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 2. Seed initial levels data (Idempotent upsert)
INSERT INTO public.levels (name, min_points, max_points, tooltip_description, badge_icon, color_hex, sort_order)
VALUES
    ('Rookie', 0, 10, 'New to the game', 'sports_golf', '#78909C', 1),
    ('High Handicapper', 11, 15, 'Learning the Fundamentals', 'military_tech', '#4CAF50', 2),
    ('Club Golfer', 16, 50, 'Developing Consistency', 'workspace_premium', '#2196F3', 3),
    ('Low Handicapper', 51, 100, 'Demonstrating Strong Ability', 'stars', '#9C27B0', 4),
    ('Scratch Golfer', 101, 150, 'Highly skilled and experienced', 'shield', '#FF9800', 5),
    ('Tour Pro', 151, NULL, 'Elite-level expertise', 'emoji_events', '#E91E63', 6)
ON CONFLICT (name) DO UPDATE SET
    min_points = EXCLUDED.min_points,
    max_points = EXCLUDED.max_points,
    tooltip_description = EXCLUDED.tooltip_description,
    badge_icon = EXCLUDED.badge_icon,
    color_hex = EXCLUDED.color_hex,
    sort_order = EXCLUDED.sort_order,
    updated_at = now();

-- 3. Add points column to users table if missing
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' AND table_name = 'users' AND column_name = 'points'
    ) THEN
        ALTER TABLE public.users ADD COLUMN points INT NOT NULL DEFAULT 0;
    END IF;
END $$;

-- 4. Function & Trigger to automatically award points when reviews are submitted or removed
CREATE OR REPLACE FUNCTION public.trg_award_review_points()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'INSERT') THEN
        UPDATE public.users
        SET points = COALESCE(points, 0) + 1
        WHERE id = NEW.user_id;
        RETURN NEW;
    ELSIF (TG_OP = 'DELETE') THEN
        UPDATE public.users
        SET points = GREATEST(COALESCE(points, 0) - 1, 0)
        WHERE id = OLD.user_id;
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trg_review_points_sync ON public.club_reviews;
CREATE TRIGGER trg_review_points_sync
AFTER INSERT OR DELETE ON public.club_reviews
FOR EACH ROW
EXECUTE FUNCTION public.trg_award_review_points();

-- 5. Backfill points for existing users based on submitted reviews
UPDATE public.users u
SET points = COALESCE((
    SELECT COUNT(*)::INT 
    FROM public.club_reviews cr 
    WHERE cr.user_id = u.id
), 0);

-- 6. Configure Row Level Security (RLS)
-- 6a. Levels RLS
ALTER TABLE public.levels ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow public read access to levels" ON public.levels;
CREATE POLICY "Allow public read access to levels"
    ON public.levels FOR SELECT
    USING (true);

DROP POLICY IF EXISTS "Admins can manage levels" ON public.levels;
CREATE POLICY "Admins can manage levels"
    ON public.levels FOR ALL
    USING (
        EXISTS (
            SELECT 1 FROM public.users
            WHERE users.id::text = auth.uid()::text AND users.role = 'admin'
        )
    );

-- 6b. Users RLS: Ensure any user can view other users' profiles (needed for review author details)
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow public read access to user profiles" ON public.users;
CREATE POLICY "Allow public read access to user profiles"
    ON public.users FOR SELECT
    USING (true);

DROP POLICY IF EXISTS "Users can update own profile" ON public.users;
CREATE POLICY "Users can update own profile"
    ON public.users FOR UPDATE
    USING (
        auth.uid()::text = id::text
        OR EXISTS (
            SELECT 1 FROM public.users
            WHERE users.id::text = auth.uid()::text AND users.role = 'admin'
        )
    );
