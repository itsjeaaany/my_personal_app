import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/auth_viewmodel.dart';
import 'package:my_personal_app/viewmodels/settings_viewmodel.dart';
import 'package:my_personal_app/views/screens/profile/privacy_data_screen.dart';
import 'package:my_personal_app/views/widgets/common.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final settings = context.watch<SettingsViewModel>();
    final auth = context.watch<AuthViewModel>();

    Future<void> resetPassword() async {
      final ok = await auth.sendPasswordReset(auth.email);
      if (!context.mounted) return;
      showSnack(context,
          ok ? 'We sent a link to ${auth.email} to change your password.' : (auth.error ?? 'Could not send the link.'));
    }

    Future<void> verify() async {
      final ok = await auth.resendVerification();
      if (!context.mounted) return;
      showSnack(context,
          ok ? 'Verification email sent. Check your inbox.' : (auth.error ?? 'Could not send it.'));
    }

    Future<void> logOut() async {
      final yes = await confirmDialog(
        context,
        title: 'Log out of BookNest?',
        body: 'Your nest is saved. Log in anytime to see it again.',
        confirmLabel: 'Log out',
        cancelLabel: 'Stay',
      );
      if (yes) await auth.logOut();
    }

    Widget section(String title, List<Widget> children) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: SmallLabel(title),
              ),
              CardBox(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(children: children),
              ),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        children: [
          section('Account', [
            ListTile(
              title: const Text('Email',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(auth.email),
              trailing: auth.usesPassword && !auth.emailVerified
                  ? TextButton(onPressed: verify, child: const Text('Verify'))
                  : const Chip(
                      label: Text('Verified'),
                      backgroundColor: BN.successBg,
                      side: BorderSide.none,
                      labelStyle: TextStyle(
                          color: BN.success, fontWeight: FontWeight.w700),
                    ),
            ),
            if (auth.usesPassword)
              ListTile(
                title: const Text('Change password',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('We\'ll email you a secure link'),
                trailing: Icon(Icons.chevron_right_rounded, color: c.sub),
                onTap: resetPassword,
              ),
          ]),
          section('Preferences', [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Appearance',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                        ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                        ButtonSegment(
                            value: ThemeMode.system, label: Text('Like phone')),
                      ],
                      selected: {settings.themeMode},
                      onSelectionChanged: (v) => settings.setThemeMode(v.first),
                    ),
                  ),
                ],
              ),
            ),
            SwitchListTile(
              value: settings.confirmLinks,
              onChanged: settings.setConfirmLinks,
              title: const Text('Ask before opening links',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text(
                  'Show the site name first before leaving BookNest.'),
            ),
          ]),
          section('Privacy', [
            ListTile(
              title: const Text('Privacy & your data',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Download or delete your data'),
              trailing: Icon(Icons.chevron_right_rounded, color: c.sub),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const PrivacyDataScreen())),
            ),
          ]),
          section('About', [
            const ListTile(
              title: Text('BookNest 1.0.0',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(
                  'Student project. Not made by or connected to Wattpad.'),
            ),
          ]),
          OutlinedButton(
            style: OutlinedButton.styleFrom(foregroundColor: BN.danger),
            onPressed: auth.busy ? null : logOut,
            child: const Text('Log out'),
          ),
        ],
      ),
    );
  }
}
