import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/admin_service.dart';
import 'services/db_service.dart';
import 'theme/app_theme.dart';
import 'viewmodels/admin_viewmodel.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/library_viewmodel.dart';
import 'viewmodels/profile_viewmodel.dart';
import 'viewmodels/settings_viewmodel.dart';
import 'views/screens/admin/admin_shell.dart';
import 'views/screens/auth/privacy_consent_screen.dart';
import 'views/screens/main_shell.dart';
import 'views/screens/welcome/choose_buddy_screen.dart';
import 'views/screens/welcome/splash_screen.dart';

class BookNestApp extends StatelessWidget {
  final SettingsViewModel settings;
  const BookNestApp({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
      ],
      child: const _AuthGate(),
    );
  }
}

/// Logged out: welcome screens. Logged in: the main app with the
/// user's ViewModels. The whole app restarts on log in / log out,
/// so old screens never stay open.
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthViewModel>();
    return StreamBuilder<User?>(
      stream: auth.authChanges,
      initialData: auth.user,
      builder: (context, snap) {
        final user = snap.data;
        if (user == null) {
          return const _App(key: ValueKey('logged-out'), home: SplashScreen());
        }
        return _RoleGate(key: ValueKey(user.uid), uid: user.uid);
      },
    );
  }
}

/// Admin accounts (a document in admins/{uid}) get the admin screens.
/// Everyone else gets the reader app.
class _RoleGate extends StatefulWidget {
  final String uid;
  const _RoleGate({super.key, required this.uid});

  @override
  State<_RoleGate> createState() => _RoleGateState();
}

class _RoleGateState extends State<_RoleGate> {
  late final Future<bool> _isAdmin = AdminService.instance.isAdmin(widget.uid);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _isAdmin,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const _App(
              home: Scaffold(body: Center(child: CircularProgressIndicator())));
        }
        if (snap.data!) {
          return ChangeNotifierProvider(
            create: (_) => AdminViewModel(),
            child: const _App(home: AdminShell()),
          );
        }
        return _ConsentGate(uid: widget.uid);
      },
    );
  }
}

/// New readers must agree to the privacy consent before using the app,
/// whichever way they signed up (email, or Google from Sign up or Log in).
class _ConsentGate extends StatefulWidget {
  final String uid;
  const _ConsentGate({required this.uid});

  @override
  State<_ConsentGate> createState() => _ConsentGateState();
}

class _ConsentGateState extends State<_ConsentGate> {
  late final Stream<AccountStep> _step =
      DbService.instance.accountStep(widget.uid);

  // Right after signing up, the profile is still being saved.
  // Wait a moment before deciding to show the consent screen.
  bool _waiting = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _waiting = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AccountStep>(
      stream: _step,
      builder: (context, snap) {
        final step = snap.data;
        if (step == null || (step == AccountStep.consent && _waiting)) {
          return const _App(
              home: Scaffold(body: Center(child: CircularProgressIndicator())));
        }
        if (step == AccountStep.consent) {
          final auth = context.read<AuthViewModel>();
          final buddy = context.read<SettingsViewModel>().pendingBuddy;
          return _App(
            home: PrivacyConsentScreen(
              onCancel: auth.logOut,
              onAgree: () async {
                try {
                  await DbService.instance
                      .createProfileAfterConsent(buddy: buddy);
                  return true;
                } catch (_) {
                  return false;
                }
              },
            ),
          );
        }
        if (step == AccountStep.chooseBuddy) {
          return _App(
            home: ChooseBuddyScreen(
              onContinue: DbService.instance.chooseFirstBuddy,
            ),
          );
        }
        return MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => LibraryViewModel()),
            ChangeNotifierProvider(create: (_) => ProfileViewModel()),
          ],
          child: const _App(home: MainShell()),
        );
      },
    );
  }
}

class _App extends StatelessWidget {
  final Widget home;
  const _App({super.key, required this.home});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsViewModel>();
    return MaterialApp(
      title: 'BookNest',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: settings.themeMode,
      home: home,
    );
  }
}
