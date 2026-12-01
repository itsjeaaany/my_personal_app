import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/settings_viewmodel.dart';
import 'package:my_personal_app/views/screens/auth/log_in_screen.dart';
import 'package:my_personal_app/views/screens/auth/sign_up_screen.dart';
import 'package:my_personal_app/views/widgets/buddy.dart';

class _Slide {
  final String title;
  final String body;
  final String say;
  final IconData icon;
  const _Slide(this.title, this.body, this.say, this.icon);
}

const _slides = [
  _Slide(
    'Your whole library, in one nest',
    'Keep every book and Wattpad story you have read, are reading, or want to read.',
    'Hi! Let\'s build your nest!',
    Icons.collections_bookmark_rounded,
  ),
  _Slide(
    'Jump back into any story',
    'Save the link once. Tap Continue to open it in Wattpad or any reading app, right where you stopped.',
    'Tap Continue to keep reading!',
    Icons.open_in_new_rounded,
  ),
  _Slide(
    'Read a little every day',
    'Set a yearly goal, keep your streak, and watch your nest grow.',
    'I\'ll cheer you on. Promise!',
    Icons.local_fire_department_rounded,
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  int _i = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(Widget screen) {
    context.read<SettingsViewModel>().markIntroSeen();
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final buddy = context.watch<SettingsViewModel>().pendingBuddy;
    final last = _i == _slides.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text('${_i + 1} of ${_slides.length}',
            style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.w700, color: c.sub)),
        centerTitle: true,
        actions: [
          TextButton(
              onPressed: () => _go(const SignUpScreen()),
              child: const Text('Skip')),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _i = i),
                itemBuilder: (_, i) {
                  final s = _slides[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        BuddySays(buddy: buddy, text: s.say, size: 96),
                        const SizedBox(height: 28),
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                              color: c.tint,
                              borderRadius: BorderRadius.circular(32)),
                          child: Icon(s.icon, size: 56, color: c.accent),
                        ),
                        const SizedBox(height: 28),
                        Text(s.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                height: 1.2)),
                        const SizedBox(height: 10),
                        Text(s.body,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 15, height: 1.55, color: c.sub)),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var n = 0; n < _slides.length; n++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: n == _i ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: n == _i ? BN.plum : const Color(0xFFD9CDD6),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: last
                  ? Column(
                      children: [
                        FilledButton(
                            onPressed: () => _go(const SignUpScreen()),
                            child: const Text('Create my account')),
                        const SizedBox(height: 10),
                        OutlinedButton(
                            onPressed: () => _go(const LogInScreen()),
                            child: const Text('I already have an account')),
                      ],
                    )
                  : FilledButton(
                      onPressed: () => _pages.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut),
                      child: const Text('Next'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
