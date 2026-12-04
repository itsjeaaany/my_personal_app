import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/settings_viewmodel.dart';
import 'package:my_personal_app/views/screens/auth/log_in_screen.dart';
import 'package:my_personal_app/views/screens/welcome/choose_buddy_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  void _start(BuildContext context) {
    final seen = context.read<SettingsViewModel>().seenIntro;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => seen ? const LogInScreen() : const ChooseBuddyScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BN.plumDark,
      body: Semantics(
        button: true,
        label: 'Start BookNest',
        child: InkWell(
          onTap: () => _start(context),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 40),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Spacer(),
                  const AppLogo(size: 152),
                  const SizedBox(height: 24),
                  const Text(
                    'BookNest',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                      color: BN.cream,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Every story you love, in one cozy nest.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFF3D9A4)),
                  ),
                  const Spacer(),
                  const Text(
                    'Tap anywhere to begin',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFEADCE7)),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Made for readers in the Philippines',
                    style: TextStyle(fontSize: 12, color: Color(0xFFCDB8C9)),
                  ),
                ],
              ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cream rounded square with an open book: the BookNest logo.
class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: BN.cream,
        borderRadius: BorderRadius.circular(size * 0.29),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 40,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: size * 0.12,
            child: Container(
              width: size * 0.7,
              height: size * 0.22,
              decoration: BoxDecoration(
                color: BN.amber,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(size * 0.2),
                  top: Radius.circular(size * 0.04),
                ),
              ),
            ),
          ),
          Positioned(
            top: size * 0.16,
            child: Icon(Icons.auto_stories_rounded,
                color: BN.plum, size: size * 0.58),
          ),
        ],
      ),
    );
  }
}
