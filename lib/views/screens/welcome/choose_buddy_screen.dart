import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/settings_viewmodel.dart';
import 'package:my_personal_app/views/widgets/buddy.dart';

/// Shown to every new account right after the privacy consent.
/// [onContinue] saves the chosen Buddy to the user's profile.
class ChooseBuddyScreen extends StatefulWidget {
  final Future<void> Function(String buddyId) onContinue;
  const ChooseBuddyScreen({super.key, required this.onContinue});

  @override
  State<ChooseBuddyScreen> createState() => _ChooseBuddyScreenState();
}

class _ChooseBuddyScreenState extends State<ChooseBuddyScreen> {
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsViewModel>();
    final current = buddyInfo(settings.pendingBuddy);
    final c = context.c;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
          children: [
            Text('MEET YOUR READING BUDDY',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: c.sub)),
            const SizedBox(height: 8),
            const Text('Choose your Buddy',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
              'Your Buddy keeps you company, reminds you to read, and helps when something goes wrong.',
              style: TextStyle(fontSize: 15, height: 1.5, color: c.sub),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: c.border),
              ),
              child: Column(
                children: [
                  BuddyAvatar(id: current.id, size: 150),
                  const SizedBox(height: 10),
                  Text(current.name,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(current.desc,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: c.sub)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            BuddyPicker(
              selected: current.id,
              onPick: settings.setPendingBuddy,
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _saving
                  ? null
                  : () async {
                      setState(() => _saving = true);
                      try {
                        await widget.onContinue(current.id);
                      } catch (_) {
                        if (mounted) {
                          setState(() => _saving = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Could not save your Buddy. Try again.')));
                        }
                      }
                    },
              child: _saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white))
                  : Text('Continue with ${current.name}'),
            ),
            const SizedBox(height: 12),
            Text('You can change your Buddy anytime in Profile.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.sub)),
          ],
        ),
      ),
    );
  }
}
