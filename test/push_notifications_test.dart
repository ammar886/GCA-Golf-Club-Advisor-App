import 'package:flutter_test/flutter_test.dart';
import 'package:golf_club_advisor/backend/supabase/database/tables/user_fcm_tokens.dart';
import 'package:golf_club_advisor/firebase_options.dart';
import 'package:golf_club_advisor/pages/admin/reviews_management/reviews_management_widget.dart';
import 'package:golf_club_advisor/pages/my_reviews/my_reviews_widget.dart';
import 'package:golf_club_advisor/services/push_notification_service.dart';

void main() {
  test('DefaultFirebaseOptions targets golf-club-advisors across platforms', () {
    expect(DefaultFirebaseOptions.android.projectId, 'golf-club-advisors');
    expect(DefaultFirebaseOptions.ios.projectId, 'golf-club-advisors');
    expect(DefaultFirebaseOptions.web.projectId, 'golf-club-advisors');
    expect(DefaultFirebaseOptions.ios.iosBundleId, 'com.golfclubadvisor.app');
  });

  test('UserFcmTokensRow maps Supabase columns accurately', () {
    final row = UserFcmTokensRow({
      'id': 'tok-1',
      'user_id': 'user-123',
      'token': 'fcm-abc',
      'platform': 'android',
    });

    expect(row.id, 'tok-1');
    expect(row.userId, 'user-123');
    expect(row.token, 'fcm-abc');
    expect(row.platform, 'android');
  });

  test('resolveRouteNameForNotification routes admin and subAdmin on new_review',
      () {
    expect(
      PushNotificationService.resolveRouteNameForNotification(
        {'type': 'new_review', 'review_id': 'r1'},
        'admin',
      ),
      ReviewsManagementWidget.routeName,
    );
    expect(
      PushNotificationService.resolveRouteNameForNotification(
        {'type': 'new_review', 'review_id': 'r1'},
        'subAdmin',
      ),
      ReviewsManagementWidget.routeName,
    );
    expect(
      PushNotificationService.resolveRouteNameForNotification(
        {'type': 'new_review', 'review_id': 'r1'},
        'user',
      ),
      isNull,
    );
  });

  test('resolveRouteNameForNotification routes review author on status updates',
      () {
    expect(
      PushNotificationService.resolveRouteNameForNotification(
        {'type': 'review_approved', 'review_id': 'r1'},
        'user',
      ),
      MyReviewsWidget.routeName,
    );
    expect(
      PushNotificationService.resolveRouteNameForNotification(
        {'type': 'review_rejected', 'review_id': 'r1'},
        'user',
      ),
      MyReviewsWidget.routeName,
    );
  });
}
