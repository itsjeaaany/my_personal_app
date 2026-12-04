import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/auth_viewmodel.dart';
import 'package:my_personal_app/views/widgets/common.dart';

/// Shown before the account is created (Data Privacy Act of 2012).
class PrivacyConsentScreen extends StatefulWidget {
  /// Creates the account. Returns true on success.
  final Future<bool> Function() onAgree;

  /// When set, a close button is shown (used after Google sign-in from
  /// the Log in screen: closing logs the user out).
  final VoidCallback? onCancel;
  const PrivacyConsentScreen({super.key, required this.onAgree, this.onCancel});

  @override
  State<PrivacyConsentScreen> createState() => _PrivacyConsentScreenState();
}

class _PrivacyConsentScreenState extends State<PrivacyConsentScreen> {
  bool _agree = false;
  bool _showFull = false;

  Future<void> _continue() async {
    final ok = await widget.onAgree();
    // On success the app switches to Home by itself.
    if (!ok && mounted) {
      final err = context.read<AuthViewModel>().error;
      showError(context, err ?? 'Could not create your account.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final busy = context.watch<AuthViewModel>().busy;

    Widget item(IconData icon, String title, String body,
            {Color? bg, Color? fg}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: CardBox(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      color: bg ?? c.tint,
                      borderRadius: BorderRadius.circular(12)),
                  child: Icon(icon, size: 20, color: fg ?? c.accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(body,
                          style: TextStyle(
                              fontSize: 13, height: 1.45, color: c.sub)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );

    return Scaffold(
      appBar: AppBar(
        leading: widget.onCancel == null
            ? null
            : IconButton(
                tooltip: 'Cancel and log out',
                icon: const Icon(Icons.close_rounded),
                onPressed: widget.onCancel,
              ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          children: [
            const Text('Your privacy matters',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('Here is what BookNest needs and why. No surprises.',
                style: TextStyle(fontSize: 15, color: c.sub)),
            const SizedBox(height: 20),
            item(Icons.person_outline, 'Account info',
                'Your name and email, so you can log in and get your password back.'),
            item(Icons.menu_book_outlined, 'Your library',
                'Books, story links, progress, notes, ratings and goals, so your nest is saved on all your devices.'),
            item(Icons.block, 'We never',
                'Sell your data, show ads based on your reading, or track your location.',
                bg: BN.dangerBg, fg: BN.danger),
            item(Icons.gavel_outlined, 'Your rights',
                'Under the Data Privacy Act of 2012 (RA 10173), you can see, download or delete your data anytime in Settings › Privacy & your data.'),
            Text('If you are under 18, please read this with a parent or guardian.',
                style: TextStyle(fontSize: 13, color: c.sub)),
            TextButton(
              onPressed: () => setState(() => _showFull = !_showFull),
              style: TextButton.styleFrom(alignment: Alignment.centerLeft),
              child: Text(_showFull
                  ? 'Hide the full Privacy Notice'
                  : 'Read the full Privacy Notice'),
            ),
            if (_showFull)
              CardBox(
                child: Text(
                  'Who we are. BookNest is a personal reading tracker made as a student project. '
                  'Contact: [YOUR EMAIL].\n\n'
                  'Where data is kept. On Google Firebase servers, protected by login and security rules. '
                  'Only you can see your library.\n\n'
                  'How long. Until you delete your account. Deleting your account removes your data.\n\n'
                  'Story links. When you tap Continue, the link opens in Wattpad or your browser. '
                  'Their own privacy policy applies there.\n\n'
                  'Complaints. You may contact the National Privacy Commission (privacy.gov.ph).',
                  style: TextStyle(fontSize: 13, height: 1.5, color: c.text),
                ),
              ),
            const SizedBox(height: 12),
            CheckboxListTile(
              value: _agree,
              onChanged: (v) => setState(() => _agree = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'I have read the Privacy Notice and agree that BookNest can process my data as described above.',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _agree && !busy ? _continue : null,
              child: busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white))
                  : const Text('Agree and continue'),
            ),
          ],
        ),
      ),
    );
  }
}
