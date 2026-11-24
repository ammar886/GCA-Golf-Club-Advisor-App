import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golf_club_advisor/app_state.dart';
import 'package:golf_club_advisor/backend/supabase/supabase.dart';
import 'package:golf_club_advisor/pages/my_reviews/my_reviews_widget.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    FFAppState.reset();
    await FFAppState().initializePersistedState();
  });

  ClubReviewsRow makeReview(String id, String status) => ClubReviewsRow({
        'id': id,
        'club_id': 1,
        'user_id': 'u1',
        'overall_rating': 4,
        'status': status,
        'comment': 'Nice course',
        'created_at': '2026-11-24T12:00:00.000Z',
      });

  testWidgets('MyReviewsWidget displays status counts in brackets',
      (tester) async {
    final reviews = [
      makeReview('1', 'pending'),
      makeReview('2', 'approved'),
      makeReview('3', 'approved'),
      makeReview('4', 'rejected'),
    ];

    await tester.pumpWidget(
      ChangeNotifierProvider<FFAppState>.value(
        value: FFAppState(),
        child: MaterialApp(
          home: MyReviewsWidget(
            loadReviews: () async => reviews,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('All (4)'), findsOneWidget);
    expect(find.text('Pending (1)'), findsOneWidget);
    expect(find.text('Approved (2)'), findsOneWidget);
    expect(find.text('Rejected (1)'), findsOneWidget);
  });
}
