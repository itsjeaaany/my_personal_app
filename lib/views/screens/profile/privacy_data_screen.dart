import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/profile_viewmodel.dart';
import 'package:my_personal_app/views/screens/profile/delete_account_screen.dart';
import 'package:my_personal_app/views/widgets/common.dart';

class PrivacyDataScreen extends StatelessWidget {
  const PrivacyDataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;

    Future<void> download() async {
      final me = context.read<ProfileViewModel>();
      try {
        final json = await me.exportMyData();
        if (!context.mounted) return;
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Your data',
                style: TextStyle(fontWeight: FontWeight.w800)),
            content: SizedBox(
              width: double.maxFinite,
              height: 360,
              child: SingleChildScrollView(
                child: SelectableText(json,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close')),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: json));
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (context.mounted) {
                    showSnack(context, 'Copied! Paste it in Notes or an email to save it.');
                  }
                },
                child: const Text('Copy all'),
              ),
            ],
          ),
        );
      } catch (_) {
        if (context.mounted) showSnack(context, 'Could not load your data. Try again.');
      }
    }

    Widget info(IconData icon, String title, String body) => ListTile(
          leading: Icon(icon, color: c.accent),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(body),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy & your data')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        children: [
          const SmallLabel('What BookNest keeps'),
          const SizedBox(height: 8),
          CardBox(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                info(Icons.person_outline, 'Account',
                    'Name, email, username, city and bio'),
                info(Icons.menu_book_outlined, 'Library',
                    'Stories, links, progress, ratings, notes and shelves'),
                info(Icons.flag_outlined, 'Goals', 'Yearly goal and reading streak'),
                info(Icons.receipt_long_outlined, 'Reports',
                    'Problems and feedback you send'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Under the Data Privacy Act of 2012 (RA 10173), you can see, download or delete your data anytime.',
            style: TextStyle(fontSize: 13, height: 1.5, color: c.sub),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: download,
            icon: const Icon(Icons.download_rounded),
            label: const Text('Download my data'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
                foregroundColor: BN.danger,
                side: const BorderSide(color: Color(0xFFF3C5C1), width: 1.5)),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const DeleteAccountScreen())),
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('Delete my account'),
          ),
        ],
      ),
    );
  }
}
