import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/library_viewmodel.dart';
import 'viewmodels/profile_viewmodel.dart';
import 'viewmodels/settings_viewmodel.dart';
import 'views/screens/main_shell.dart';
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
        return MultiProvider(
          key: ValueKey(user.uid),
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
