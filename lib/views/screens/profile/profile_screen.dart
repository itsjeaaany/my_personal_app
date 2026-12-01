import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/library_viewmodel.dart';
import 'package:my_personal_app/viewmodels/profile_viewmodel.dart';
import 'package:my_personal_app/views/screens/profile/edit_profile_screen.dart';
import 'package:my_personal_app/views/screens/profile/my_reports_screen.dart';
import 'package:my_personal_app/views/screens/profile/report_screen.dart';
import 'package:my_personal_app/views/screens/profile/settings_screen.dart';
import 'package:my_personal_app/views/screens/shelves/shelves_screen.dart';
import 'package:my_personal_app/views/widgets/buddy.dart';
import 'package:my_personal_app/views/widgets/common.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _go(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  void _changeBuddy(BuildContext context) {
    final me = context.read<ProfileViewModel>();
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        final vm = ctx.watch<ProfileViewModel>();
        final b = buddyInfo(vm.buddy);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BuddyAvatar(id: b.id, size: 110),
                const SizedBox(height: 8),
                Text(b.name,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w800)),
                Text(b.desc,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: ctx.c.sub)),
                const SizedBox(height: 16),
                BuddyPicker(selected: b.id, onPick: me.setBuddy),
                const SizedBox(height: 16),
                FilledButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Done')),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final me = context.watch<ProfileViewModel>();
    final lib = context.watch<LibraryViewModel>();
    final p = me.profile;
    final subtitle = [
      if ((p?.handle ?? '').isNotEmpty) p!.handle,
      if ((p?.city ?? '').isNotEmpty) p!.city,
    ].join(' · ');

    final stats = [
      (lib.finishedInYear(DateTime.now().year), 'Books in ${DateTime.now().year}'),
      (lib.stories.length, 'In my nest'),
      (me.streak, 'Day streak'),
    ];

    Widget menu(IconData icon, String label, Widget screen) => ListTile(
          leading: CircleAvatar(
            backgroundColor: c.tint,
            child: Icon(icon, color: c.accent, size: 20),
          ),
          title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          trailing: Icon(Icons.chevron_right_rounded, color: c.sub),
          onTap: () => _go(context, screen),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        children: [
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: BN.plum,
              child: Text(me.initials,
                  style: const TextStyle(
                      fontSize: 28,
                      color: Colors.white,
                      fontWeight: FontWeight.w800)),
            ),
          ),
          const SizedBox(height: 12),
          Text(me.name,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          if (subtitle.isNotEmpty)
            Text(subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: c.sub)),
          if ((p?.bio ?? '').isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(p!.bio,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, height: 1.5, color: c.text)),
          ],
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: () => _go(context, const EditProfileScreen()),
            child: const Text('Edit profile'),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (var i = 0; i < stats.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: CardBox(
                    radius: 18,
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Text('${stats[i].$1}',
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w800)),
                        Text(stats[i].$2,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: c.sub)),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          CardBox(
            onTap: () => _changeBuddy(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SmallLabel('My reading buddy'),
                const SizedBox(height: 10),
                BuddySays(
                    buddy: me.buddy,
                    text: 'Hi, I\'m ${buddyInfo(me.buddy).name}! Tap to change me.'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          CardBox(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                menu(Icons.shelves, 'My shelves', const ShelvesScreen()),
                menu(Icons.receipt_long_outlined, 'My reports',
                    const MyReportsScreen()),
                menu(Icons.report_problem_outlined, 'Report a problem',
                    const ReportScreen(type: 'problem')),
                menu(Icons.chat_bubble_outline_rounded, 'Send feedback',
                    const ReportScreen(type: 'feedback')),
                menu(Icons.settings_outlined, 'Settings',
                    const SettingsScreen()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
