import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golf_club_advisor/app_state.dart';
import 'package:golf_club_advisor/backend/supabase/supabase.dart';
import 'package:golf_club_advisor/pages/user_profile/edit_profile/edit_profile_widget.dart';
import 'package:golf_club_advisor/pages/user_profile/golfer_card/golfer_card_widget.dart';
import 'package:golf_club_advisor/services/club_brands.dart';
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

  test('ClubBrandCatalog includes ELEVEN with expected asset path', () {
    expect(ClubBrandCatalog.dropdownOptions, contains('ELEVEN'));
    final asset = ClubBrandCatalog.assetForBrand('ELEVEN');
    expect(asset, isNotNull);
    expect(asset!.assetPath, 'assets/images/ELEVEN.jpg');
  });

  testWidgets('GolferCardWidget renders safely when golferDetails is null',
      (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<FFAppState>.value(
        value: FFAppState(),
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: GolferCardWidget(golferDetails: null),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GolferCardWidget), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('GolferCardWidget renders ELEVEN safely when homeClub is empty',
      (tester) async {
    final user = UsersRow({
      'id': 'u1',
      'first_name': 'Alex',
      'last_name': 'Green',
      'golf_handicap': 10.0,
      'home_club': '',
      'club_brand': 'ELEVEN',
      'points': 5,
    });

    await tester.pumpWidget(
      ChangeNotifierProvider<FFAppState>.value(
        value: FFAppState(),
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: GolferCardWidget(golferDetails: user),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Club Brand'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('EditProfileWidget displays Club Brand field with user brand',
      (tester) async {
    final user = UsersRow({
      'id': 'u1',
      'first_name': 'Alex',
      'last_name': 'Green',
      'golf_handicap': 10.0,
      'home_club': 'St Andrews',
      'club_brand': 'ELEVEN',
    });

    await tester.pumpWidget(
      ChangeNotifierProvider<FFAppState>.value(
        value: FFAppState(),
        child: MaterialApp(
          home: EditProfileWidget(userDetails: user),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Club Brand'), findsOneWidget);
    expect(find.text('ELEVEN'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
