import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/auth_viewmodel.dart';
import 'package:my_personal_app/viewmodels/profile_viewmodel.dart';
import 'package:my_personal_app/views/screens/auth/auth_widgets.dart';
import 'package:my_personal_app/views/widgets/buddy.dart';
import 'package:my_personal_app/views/widgets/common.dart';

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _confirm = TextEditingController();
  final _pw = TextEditingController();

  @override
  void initState() {
    super.initState();
    _confirm.addListener(() => setState(() {}));
    _pw.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _confirm.dispose();
    _pw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final auth = context.watch<AuthViewModel>();
    final buddy = context.read<ProfileViewModel>().buddy;
    final typed = _confirm.text.trim().toUpperCase() == 'DELETE';
    final ready = typed && (!auth.usesPassword || _pw.text.isNotEmpty);

    Widget bullet(String text) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.close_rounded, size: 18, color: BN.danger),
              const SizedBox(width: 8),
              Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Delete account')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            BuddySays(buddy: buddy, text: 'Are you sure? I\'ll miss you!'),
            const SizedBox(height: 20),
            const Text('This will permanently delete:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            bullet('Your account and profile'),
            bullet('All stories, progress, ratings and notes'),
            bullet('Your shelves, goals and streak'),
            bullet('Reports and feedback you sent'),
            const SizedBox(height: 6),
            Text('This can\'t be undone. Your stories on Wattpad are not affected.',
                style: TextStyle(fontSize: 13, color: c.sub)),
            const SizedBox(height: 20),
            const FieldLabel('Type DELETE to confirm'),
            TextField(
              controller: _confirm,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(hintText: 'DELETE'),
            ),
            if (auth.usesPassword) ...[
              const SizedBox(height: 16),
              const FieldLabel('Your password'),
              TextField(
                controller: _pw,
                obscureText: true,
                decoration: const InputDecoration(
                    hintText: 'To make sure it\'s really you'),
              ),
            ] else ...[
              const SizedBox(height: 10),
              Text('You\'ll be asked to sign in with Google once more.',
                  style: TextStyle(fontSize: 13, color: c.sub)),
            ],
            const SizedBox(height: 24),
            BusyButton(
              label: 'Delete my account forever',
              color: BN.danger,
              onPressed: !ready
                  ? null
                  : () async {
                      final ok = await auth.deleteAccount(password: _pw.text);
                      // On success the app goes back to the welcome screen.
                      if (!ok && context.mounted) {
                        showError(context, auth.error ?? 'Could not delete the account.');
                      }
                    },
            ),
            const SizedBox(height: 10),
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Keep my account')),
          ],
        ),
      ),
    );
  }
}
