import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/l10n/app_localizations.dart';
import 'package:flutter_application_1/core/state/app_state.dart';
import 'package:flutter_application_1/core/theme/app_theme.dart';
import 'package:flutter_application_1/features/auth/login_screen.dart';
import 'package:flutter_application_1/features/auth/register_screen.dart';
import 'package:flutter_application_1/features/formation/formation_screen.dart';
import 'package:flutter_application_1/features/home/home_screen.dart';
import 'package:flutter_application_1/features/matches/matches_screen.dart';
import 'package:flutter_application_1/features/players/players_screen.dart';
import 'package:flutter_application_1/features/profile/profile_screen.dart';
import 'package:flutter_application_1/features/training/training_screen.dart';
import 'package:flutter_application_1/navigation/bottom_navbar.dart';
import 'package:flutter_application_1/widgets/language_switch_button.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = await TactixAppState.load();
  runApp(TactixApp(appState: appState));
}

enum AuthStage { login, register }

class TactixApp extends StatefulWidget {
  const TactixApp({super.key, this.appState});

  final TactixAppState? appState;

  @override
  State<TactixApp> createState() => _TactixAppState();
}

class _TactixAppState extends State<TactixApp> {
  late final TactixAppState _appState = widget.appState ?? TactixAppState();
  AuthStage _authStage = AuthStage.login;

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: _appState,
      child: _LocalizedMaterialApp(
        authStage: _authStage,
        onChangeAuthStage: (stage) => setState(() => _authStage = stage),
      ),
    );
  }
}

class _LocalizedMaterialApp extends StatelessWidget {
  const _LocalizedMaterialApp({
    required this.authStage,
    required this.onChangeAuthStage,
  });

  final AuthStage authStage;
  final ValueChanged<AuthStage> onChangeAuthStage;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return AppLocaleScope(
      language: appState.language,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: AppConstants.appName,
        locale: Locale(appState.language.code),
        supportedLocales: const <Locale>[Locale('fr'), Locale('en')],
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.buildTheme(),
        home: _AppContent(
          authStage: authStage,
          onChangeAuthStage: onChangeAuthStage,
        ),
      ),
    );
  }
}

class _AppContent extends StatelessWidget {
  const _AppContent({
    required this.authStage,
    required this.onChangeAuthStage,
  });

  final AuthStage authStage;
  final ValueChanged<AuthStage> onChangeAuthStage;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    if (appState.isAuthenticated) {
      return MainShell(
        onLogout: () {
          appState.logout();
          onChangeAuthStage(AuthStage.login);
        },
      );
    }

    return authStage == AuthStage.login
        ? LoginScreen(
            onLogin: appState.login,
            onOpenRegister: () => onChangeAuthStage(AuthStage.register),
          )
        : RegisterScreen(
            onRegister: (name, email, password, role, teamId) {
              appState.register(
                name: name,
                email: email,
                password: password,
                role: role,
                teamId: teamId,
              );
              onChangeAuthStage(AuthStage.login);
            },
            onBackToLogin: () => onChangeAuthStage(AuthStage.login),
          );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  bool _isOpeningFormationBoard = false;
  bool _isOpeningMatches = false;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = <Widget>[
      HomeScreen(
        onNavigateToSection: _navigateToSection,
        onOpenFormationBoard: _openFormationBoard,
        onOpenMatches: _openMatches,
      ),
      const FormationScreen(),
      const PlayersScreen(),
      const TrainingScreen(),
      ProfileScreen(onLogout: widget.onLogout),
    ];
  }

  Future<void> _openFormationBoard() async {
    if (_isOpeningFormationBoard || !mounted) return;

    _isOpeningFormationBoard = true;

    try {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (context) => const FormationBoard()),
      );
    } finally {
      _isOpeningFormationBoard = false;
    }
  }

  Future<void> _openMatches() async {
    if (_isOpeningMatches || !mounted) return;

    _isOpeningMatches = true;
    try {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (context) => const MatchesScreen()),
      );
    } finally {
      _isOpeningMatches = false;
    }
  }

  void _navigateToSection(int index) {
    if (index == _currentIndex || index < 0 || index >= _screens.length) {
      return;
    }

    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppConstants.mainSections[_currentIndex].tr(context)),
        actions: const <Widget>[LanguageSwitchButton()],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: IndexedStack(index: _currentIndex, children: _screens),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onDestinationSelected: _navigateToSection,
      ),
    );
  }
}
