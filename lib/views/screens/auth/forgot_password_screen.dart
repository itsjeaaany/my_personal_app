import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/auth_viewmodel.dart';
import 'package:my_personal_app/views/screens/auth/auth_widgets.dart';
import 'package:my_personal_app/views/widgets/common.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final String initialEmail;
  const ForgotPasswordScreen({super.key, this.initialEmail = ''});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _sent = false;

  @override
  void initState() {
    super.initState();
    _email.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final auth = context.read<AuthViewModel>();
    final ok = await auth.sendPasswordReset(_email.text);
    if (!mounted) return;
    if (ok) {
      setState(() => _sent = true);
    } else {
      showSnack(context, auth.error ?? 'Could not send the link.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final busy = context.watch<AuthViewModel>().busy;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: _sent
              ? [
                  Icon(Icons.mark_email_read_outlined, size: 72, color: c.accent),
                  const SizedBox(height: 16),
                  const Text('Check your email',
                      style:
                          TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text(
                    'If an account exists for ${_email.text.trim()}, you will get a reset link soon.',
                    style: TextStyle(fontSize: 15, height: 1.5, color: c.sub),
                  ),
                  const SizedBox(height: 8),
                  Text('Can\'t find it? Check your Spam or Promotions folder.',
                      style: TextStyle(fontSize: 14, color: c.sub)),
                  const SizedBox(height: 28),
                  FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Back to log in')),
                  const SizedBox(height: 10),
                  OutlinedButton(
                      onPressed: () => setState(() => _sent = false),
                      child: const Text('Use another email')),
                ]
              : [
                  const Text('Forgot your password?',
                      style:
                          TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text(
                    'Enter the email you used to sign up. We will send you a link to make a new password.',
                    style: TextStyle(fontSize: 15, height: 1.5, color: c.sub),
                  ),
                  const SizedBox(height: 24),
                  const FieldLabel('Email'),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration:
                        const InputDecoration(hintText: 'bea.santos@gmail.com'),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: AuthViewModel.isValidEmail(_email.text) && !busy
                        ? _send
                        : null,
                    child: const Text('Send reset link'),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('I remember it now')),
                ],
        ),
      ),
    );
  }
}
