import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/auth_viewmodel.dart';
import 'package:my_personal_app/viewmodels/settings_viewmodel.dart';
import 'package:my_personal_app/views/screens/auth/auth_widgets.dart';
import 'package:my_personal_app/views/screens/auth/forgot_password_screen.dart';
import 'package:my_personal_app/views/screens/auth/sign_up_screen.dart';
import 'package:my_personal_app/views/widgets/buddy.dart';
import 'package:my_personal_app/views/widgets/common.dart';

class LogInScreen extends StatefulWidget {
  const LogInScreen({super.key});

  @override
  State<LogInScreen> createState() => _LogInScreenState();
}

class _LogInScreenState extends State<LogInScreen> {
  final _email = TextEditingController();
  final _pw = TextEditingController();
  bool _showPw = false;

  @override
  void initState() {
    super.initState();
    _email.addListener(() => setState(() {}));
    _pw.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _email.dispose();
    _pw.dispose();
    super.dispose();
  }

  Future<void> _logIn() async {
    final auth = context.read<AuthViewModel>();
    final ok = await auth.logIn(_email.text, _pw.text);
    if (!ok && mounted) showError(context, auth.error ?? 'Could not log in.');
  }

  Future<void> _google() async {
    final auth = context.read<AuthViewModel>();
    final buddy = context.read<SettingsViewModel>().pendingBuddy;
    final ok = await auth.continueWithGoogle(buddy: buddy);
    if (!ok && mounted) showError(context, auth.error ?? 'Could not sign in.');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final busy = context.watch<AuthViewModel>().busy;
    final buddy = context.watch<SettingsViewModel>().pendingBuddy;
    final ready =
        AuthViewModel.isValidEmail(_email.text) && _pw.text.length >= 6;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          children: [
            Center(child: BuddyAvatar(id: buddy, size: 110)),
            const SizedBox(height: 12),
            const Text('Log in to BookNest',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('Your nest is right where you left it.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: c.sub)),
            const SizedBox(height: 24),
            const FieldLabel('Email'),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration:
                  const InputDecoration(hintText: 'bea.santos@gmail.com'),
            ),
            const SizedBox(height: 16),
            const FieldLabel('Password'),
            TextField(
              controller: _pw,
              obscureText: !_showPw,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => ready && !busy ? _logIn() : null,
              decoration: InputDecoration(
                hintText: 'Your password',
                suffixIcon: IconButton(
                  tooltip: _showPw ? 'Hide password' : 'Show password',
                  icon: Icon(_showPw
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined),
                  onPressed: () => setState(() => _showPw = !_showPw),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          ForgotPasswordScreen(initialEmail: _email.text)),
                ),
                child: const Text('Forgot password?'),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: ready && !busy ? _logIn : null,
              child: busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white))
                  : const Text('Log in'),
            ),
            const OrDivider(),
            GoogleButton(onPressed: busy ? null : _google),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('New to BookNest?',
                    style: TextStyle(fontSize: 14, color: c.sub)),
                TextButton(
                  onPressed: () => Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (_) => const SignUpScreen())),
                  child: const Text('Create an account'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
