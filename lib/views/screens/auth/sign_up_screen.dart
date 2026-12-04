import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/auth_viewmodel.dart';
import 'package:my_personal_app/viewmodels/settings_viewmodel.dart';
import 'package:my_personal_app/views/screens/auth/auth_widgets.dart';
import 'package:my_personal_app/views/screens/auth/log_in_screen.dart';
import 'package:my_personal_app/views/screens/auth/privacy_consent_screen.dart';
import 'package:my_personal_app/views/widgets/buddy.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pw = TextEditingController();
  bool _showPw = false;

  @override
  void initState() {
    super.initState();
    for (final c in [_name, _email, _pw]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pw.dispose();
    super.dispose();
  }

  void _toConsent({required bool google}) {
    final auth = context.read<AuthViewModel>();
    final buddy = context.read<SettingsViewModel>().pendingBuddy;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PrivacyConsentScreen(
          onAgree: () => google
              ? auth.continueWithGoogle(buddy: buddy, consented: true)
              : auth.signUp(
                  name: _name.text,
                  email: _email.text,
                  password: _pw.text,
                  buddy: buddy,
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final buddy = context.watch<SettingsViewModel>().pendingBuddy;
    final email = _email.text;
    final emailOk = AuthViewModel.isValidEmail(email);
    final emailBad = email.length > 3 && !emailOk;
    final pw = AuthViewModel.checkPassword(_pw.text);
    final ready = _name.text.trim().length >= 2 && emailOk && pw.ok;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          children: [
            BuddySays(buddy: buddy, text: 'Let\'s set up your nest!'),
            const SizedBox(height: 18),
            const Text('Create your account',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('It takes less than a minute.',
                style: TextStyle(fontSize: 15, color: c.sub)),
            const SizedBox(height: 20),
            FieldLabel('Full name'),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              decoration: const InputDecoration(hintText: 'Bea Santos'),
            ),
            const SizedBox(height: 16),
            FieldLabel('Email'),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: InputDecoration(
                hintText: 'bea.santos@gmail.com',
                errorText: emailBad
                    ? 'Enter a valid email, like bea.santos@gmail.com'
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            FieldLabel('Password'),
            TextField(
              controller: _pw,
              obscureText: !_showPw,
              autofillHints: const [AutofillHints.newPassword],
              decoration: InputDecoration(
                hintText: 'At least 8 characters',
                suffixIcon: IconButton(
                  tooltip: _showPw ? 'Hide password' : 'Show password',
                  icon: Icon(_showPw
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined),
                  onPressed: () => setState(() => _showPw = !_showPw),
                ),
              ),
            ),
            const SizedBox(height: 10),
            PasswordStrength(check: pw),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: ready ? () => _toConsent(google: false) : null,
              child: const Text('Create account'),
            ),
            const OrDivider(),
            GoogleButton(onPressed: () => _toConsent(google: true)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Already have an account?',
                    style: TextStyle(fontSize: 14, color: c.sub)),
                TextButton(
                  onPressed: () => Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (_) => const LogInScreen())),
                  child: const Text('Log in'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PasswordStrength extends StatelessWidget {
  final PasswordCheck check;
  const PasswordStrength({super.key, required this.check});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    const levels = [
      ('Password strength', Color(0xFF6B5D6A), Color(0xFFE8DCCF)),
      ('Weak password', BN.danger, BN.danger),
      ('Almost there', Color(0xFF8A5A12), BN.amber),
      ('Strong password', BN.success, Color(0xFF2F7D4F)),
    ];
    final lv = levels[check.score];

    Widget rule(bool ok, String text) => Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              Icon(ok ? Icons.check_circle : Icons.circle_outlined,
                  size: 16, color: ok ? const Color(0xFF2F7D4F) : c.sub),
              const SizedBox(width: 8),
              Text(text,
                  style: TextStyle(
                      fontSize: 13, color: ok ? const Color(0xFF2F7D4F) : c.sub)),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var n = 0; n < 3; n++)
              Expanded(
                child: Container(
                  height: 6,
                  margin: EdgeInsets.only(right: n < 2 ? 6 : 0),
                  decoration: BoxDecoration(
                    color: n < check.score ? lv.$3 : c.border,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(lv.$1,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: check.score == 0 ? c.sub : lv.$2)),
        rule(check.longEnough, 'At least 8 characters'),
        rule(check.hasLetter, 'Has a letter'),
        rule(check.hasNumber, 'Has a number'),
      ],
    );
  }
}
