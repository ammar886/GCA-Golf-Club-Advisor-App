const { onRequest } = require("firebase-functions/v2/https");
const logger = require("firebase-functions/logger");
const { initializeApp, getApps } = require("firebase-admin/app");
const { getMessaging } = require("firebase-admin/messaging");

if (!getApps().length) {
  initializeApp();
}

const INVALID_TOKEN_CODES = new Set([
  "messaging/registration-token-not-registered",
  "messaging/invalid-registration-token",
]);

function chunkArray(items, size) {
  const chunks = [];
  for (let i = 0; i < items.length; i += size) {
    chunks.push(items.slice(i, i + size));
  }
  return chunks;
}

exports.onReviewNotification = onRequest(
  {
    region: "us-central1",
    cors: false,
  },
  async (req, res) => {
    if (req.method !== "POST") {
      res.status(405).json({ error: "Method Not Allowed" });
      return;
    }

    const expectedSecret = process.env.WEBHOOK_SECRET;
    const providedSecret = req.get("x-webhook-secret");
    if (!expectedSecret || providedSecret !== expectedSecret) {
      logger.warn("Unauthorized request to onReviewNotification");
      res.status(401).json({ error: "Unauthorized" });
      return;
    }

    const payload = req.body || {};
    const type = String(payload.type || "").trim();
    const title = String(payload.title || "Golf Club Advisor").trim();
    const body = String(payload.body || "").trim();
    const rawTokens = Array.isArray(payload.tokens) ? payload.tokens : [];
    const tokens = [
      ...new Set(
        rawTokens
          .map((t) => (typeof t === "string" ? t.trim() : ""))
          .filter(Boolean)
      ),
    ];

    if (!tokens.length) {
      logger.info("No target FCM tokens provided", { type });
      res.status(200).json({ successCount: 0, failureCount: 0, invalidTokens: [] });
      return;
    }

    const data = {
      type,
      review_id: String(payload.review_id || ""),
      club_id: String(payload.club_id || ""),
      club_name: String(payload.club_name || ""),
    };

    const messaging = getMessaging();
    let successCount = 0;
    let failureCount = 0;
    const invalidTokens = [];

    for (const batch of chunkArray(tokens, 500)) {
      const response = await messaging.sendEachForMulticast({
        tokens: batch,
        notification: {
          title,
          body,
        },
        data,
        android: {
          priority: "high",
          notification: {
            channelId: "gca_reviews_channel",
            sound: "default",
          },
        },
        apns: {
          headers: {
            "apns-priority": "10",
          },
          payload: {
            aps: {
              sound: "default",
              badge: 1,
            },
          },
        },
      });

      successCount += response.successCount;
      failureCount += response.failureCount;

      response.responses.forEach((resp, idx) => {
        if (!resp.success && resp.error) {
          logger.warn("FCM send failure", {
            code: resp.error.code,
            message: resp.error.message,
          });
          if (INVALID_TOKEN_CODES.has(resp.error.code)) {
            invalidTokens.push(batch[idx]);
          }
        }
      });
    }

    logger.info("Processed review push notification", {
      type,
      targetCount: tokens.length,
      successCount,
      failureCount,
      invalidTokenCount: invalidTokens.length,
    });

    res.status(200).json({
      successCount,
      failureCount,
      invalidTokens,
    });
  }
);
