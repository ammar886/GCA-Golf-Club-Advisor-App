import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'auth/supabase_auth/supabase_user_provider.dart';
import 'auth/supabase_auth/auth_util.dart';

import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'firebase_options.dart';
import 'flutter_flow/flutter_flow_util.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'services/level_badge_service.dart';
import 'services/push_notification_service.dart';
import 'index.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoRouter.optionURLReflectsImperativeAPIs = true;
  usePathUrlStrategy();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final environmentValues = FFDevEnvironmentValues();
  await environmentValues.initialize();

  await SupaFlow.initialize();
  LevelBadgeService.instance.init();
  await PushNotificationService.instance.init();

  final appState = FFAppState(); // Initialize FFAppState
  await appState.initializePersistedState();

  runApp(ChangeNotifierProvider(
    create: (context) => appState,
    child: MyApp(),
  ));
}

class MyApp extends StatefulWidget {
  // This widget is the root of your application.
  @override
  State<MyApp> createState() => _MyAppState();

  static _MyAppState of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>()!;
}

class MyAppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
      };
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.system;
  double _textScaleFactor = 1.0;

  late AppStateNotifier _appStateNotifier;
  late GoRouter _router;
  String getRoute([RouteMatch? routeMatch]) {
    final RouteMatch lastMatch =
        routeMatch ?? _router.routerDelegate.currentConfiguration.last;
    final RouteMatchList matchList = lastMatch is ImperativeRouteMatch
        ? lastMatch.matches
        : _router.routerDelegate.currentConfiguration;
    return matchList.uri.path;
  }

  List<String> getRouteStack() =>
      _router.routerDelegate.currentConfiguration.matches
          .map((e) => getRoute(e))
          .toList();
  late Stream<BaseAuthUser> userStream;

  @override
  void initState() {
    super.initState();

    _appStateNotifier = AppStateNotifier.instance;
    _router = createRouter(_appStateNotifier);
    PushNotificationService.instance.attachRouter(_router);
    userStream = golfClubAdvisorSupabaseUserStream()
      ..listen((user) {
        _appStateNotifier.update(user);
        if (user.loggedIn) {
          PushNotificationService.instance.syncTokenForCurrentUser();
        }
      });
    jwtTokenStream.listen((_) {});
    Future.delayed(
      Duration(milliseconds: 1000),
      () => _appStateNotifier.stopShowingSplashImage(),
    );
  }

  void setThemeMode(ThemeMode mode) => safeSetState(() {
        _themeMode = mode;
      });

  void setTextScaleFactor(double updatedFactor) {
    if (updatedFactor < FlutterFlowTheme.minTextScaleFactor ||
        updatedFactor > FlutterFlowTheme.maxTextScaleFactor) {
      return;
    }
    safeSetState(() {
      _textScaleFactor = updatedFactor;
    });
  }

  void incrementTextScaleFactor(double incrementValue) {
    final updatedFactor = _textScaleFactor + incrementValue;
    if (updatedFactor < FlutterFlowTheme.minTextScaleFactor ||
        updatedFactor > FlutterFlowTheme.maxTextScaleFactor) {
      return;
    }
    safeSetState(() {
      _textScaleFactor = updatedFactor;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Golf Club Advisor',
      scrollBehavior: MyAppScrollBehavior(),
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en', '')],
      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: false,
      ),
      themeMode: _themeMode,
      routerConfig: _router,
      builder: (_, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler:
              _textScaleFactor == FlutterFlowTheme.defaultTextScaleFactor
                  ? MediaQuery.of(context).textScaler.clamp(
                        minScaleFactor: FlutterFlowTheme.minTextScaleFactor,
                        maxScaleFactor: FlutterFlowTheme.maxTextScaleFactor,
                      )
                  : TextScaler.linear(_textScaleFactor).clamp(
                      minScaleFactor: FlutterFlowTheme.minTextScaleFactor,
                      maxScaleFactor: FlutterFlowTheme.maxTextScaleFactor,
                    ),
        ),
        child: child!,
      ),
    );
  }
}

class NavBarPage extends StatefulWidget {
  NavBarPage({
    Key? key,
    this.initialPage,
    this.page,
    this.disableResizeToAvoidBottomInset = false,
  }) : super(key: key);

  final String? initialPage;
  final Widget? page;
  final bool disableResizeToAvoidBottomInset;

  @override
  _NavBarPageState createState() => _NavBarPageState();
}

/// This is the private State class that goes with NavBarPage.
class _NavBarPageState extends State<NavBarPage> {
  String _currentPageName = 'Home';
  late Widget? _currentPage;

  @override
  void initState() {
    super.initState();
    _currentPageName = widget.initialPage ?? _currentPageName;
    _currentPage = widget.page;
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();

    final isGuest = FFAppState().isGuest;
    final currentRole = FFAppState().currentRole.toLowerCase();
    final isAdmin = !isGuest && currentRole == 'admin';
    final isSubAdmin = !isGuest && currentRole == 'subadmin';
    final isRegularUser = !isAdmin && !isSubAdmin;
    final tabs = <String, Widget>{
      'Home': HomeWidget(),
      'Map': MapWidget(),
      'topTen': TopTenWidget(),
      'newsScreen': NewsScreenWidget(),
      if (isRegularUser) 'MyReviews': MyReviewsWidget(),
      'UserProfile': UserProfileWidget(),
      if (isAdmin) 'userManagement': UserManagementWidget(),
    };
    final tabKeys = tabs.keys.toList();
    final currentIndex = tabKeys.contains(_currentPageName)
        ? tabKeys.indexOf(_currentPageName)
        : 0;
    final effectivePageName = tabKeys[currentIndex];

    return Scaffold(
      resizeToAvoidBottomInset: !widget.disableResizeToAvoidBottomInset,
      body: _currentPage ?? tabs[effectivePageName],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (i) {
          final tabKey = tabKeys[i];
          if (isGuest && tabKey == 'MyReviews') {
            showGuestAuthBottomSheet(
              context,
              title: 'Sign In to View Reviews',
              message:
                  'Guest users can browse clubs and public reviews. Sign in or create an account to view and manage your submitted reviews.',
              icon: Icons.rate_review_outlined,
            );
            return;
          }
          if (isGuest && tabKey == 'UserProfile') {
            showGuestAuthBottomSheet(
              context,
              title: 'Sign In to View Profile',
              message:
                  'You are browsing as a guest. Sign in or create an account to view and manage your golfer profile and handicap.',
              icon: Icons.account_circle_outlined,
            );
            return;
          }
          safeSetState(() {
            _currentPage = null;
            _currentPageName = tabKey;
          });
        },
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        selectedItemColor: FlutterFlowTheme.of(context).primary,
        unselectedItemColor: FlutterFlowTheme.of(context).secondaryText,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(
              Icons.home,
            ),
            label: 'Home',
            tooltip: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.assistant_navigation,
            ),
            label: 'Map',
            tooltip: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.airline_stops,
            ),
            label: 'Top 50',
            tooltip: '',
          ),
          BottomNavigationBarItem(
            icon: FaIcon(
              FaIconData(const IconData(/* newspaper */ 0xf1ea,
                  fontFamily: 'FontAwesomeRegular',
                  fontPackage: 'font_awesome_flutter')),
              size: 24.0,
            ),
            label: 'News',
            tooltip: '',
          ),
          if (isRegularUser)
            BottomNavigationBarItem(
              icon: Icon(
                Icons.rate_review_rounded,
              ),
              label: 'My Reviews',
              tooltip: '',
            ),
          BottomNavigationBarItem(
            icon: Icon(
              isGuest ? Icons.account_circle_outlined : Icons.person,
            ),
            label: 'Profile',
            tooltip: '',
          ),
          if (isAdmin)
            BottomNavigationBarItem(
              icon: Icon(
                Icons.manage_accounts,
              ),
              label: 'Users',
              tooltip: '',
            ),
        ],
      ),
    );
  }
}
