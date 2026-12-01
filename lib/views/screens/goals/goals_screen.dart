import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/models/story.dart';
import 'package:my_personal_app/models/user_profile.dart';
import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/library_viewmodel.dart';
import 'package:my_personal_app/viewmodels/profile_viewmodel.dart';
import 'package:my_personal_app/views/screens/goals/set_goal_screen.dart';
import 'package:my_personal_app/views/widgets/common.dart';
import 'package:my_personal_app/views/widgets/goal_ring.dart';

const _monthShort = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
const _monthLong = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July',
  'August', 'September', 'October', 'November', 'December'
];
const _dayShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final lib = context.watch<LibraryViewModel>();
    final me = context.watch<ProfileViewModel>();
    final now = DateTime.now();
    final year = now.year;
    final done = lib.finishedInYear(year);
    final goal = me.goal;
    final left = (goal - done).clamp(0, 9999);
    final monthsLeft = 12 - now.month + 1;
    final perMonth = left / monthsLeft;
    final perMonthText =
        perMonth % 1 == 0 ? perMonth.toInt().toString() : perMonth.toStringAsFixed(1);
    final counts = lib.finishedPerMonth(year);
    final maxCount = counts.fold<int>(1, (a, b) => b > a ? b : a);
    var best = 0;
    for (var i = 1; i < 12; i++) {
      if (counts[i] > counts[best]) best = i;
    }

    // Last 7 days, oldest first
    final week = [
      for (var i = 6; i >= 0; i--) now.subtract(Duration(days: i)),
    ];

    final badges = [
      ('First story', 'Add a story to your nest', Icons.bookmark_add_rounded,
          lib.stories.isNotEmpty),
      ('First finish', 'Finish your first book', Icons.emoji_events_rounded,
          lib.withStatus(StoryStatus.finished).isNotEmpty),
      ('Week streak', 'Read 7 days in a row', Icons.local_fire_department_rounded,
          me.bestStreak >= 7),
      ('Goal reached', 'Hit your yearly goal', Icons.flag_rounded,
          done >= goal && goal > 0),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Goals')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        children: [
          CardBox(
            color: c.goalBg,
            radius: 22,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text('$year READING GOAL',
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                        color: Color(0xFFF3D9A4))),
                const SizedBox(height: 14),
                GoalRing(value: goal == 0 ? 0 : done / goal, size: 140),
                const SizedBox(height: 14),
                Text('$done of $goal books',
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: BN.cream)),
                const SizedBox(height: 4),
                Text(
                  left == 0
                      ? 'You reached your goal. Amazing!'
                      : '$left books to go. About $perMonthText a month until Dec 31.',
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(fontSize: 14, color: Color(0xFFEADCE7)),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: BN.amber,
                    foregroundColor: BN.plumDark,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              SetGoalScreen(current: goal, finished: done))),
                  child: const Text('Change my goal'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Streak
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.local_fire_department_rounded,
                        color: BN.amberDark, size: 28),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('${me.streak}-day streak',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                    ),
                    Text('Best: ${me.bestStreak} days',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: c.sub)),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final d in week)
                      Builder(builder: (_) {
                        final read = me.readDays.contains(dayKey(d));
                        final today = dayKey(d) == dayKey(now);
                        return Column(
                          children: [
                            Text(_dayShort[d.weekday - 1],
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: c.sub)),
                            const SizedBox(height: 6),
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: read ? BN.amber : c.track,
                                shape: BoxShape.circle,
                                border: today
                                    ? Border.all(color: BN.plum, width: 2)
                                    : null,
                              ),
                              alignment: Alignment.center,
                              child: read
                                  ? const Icon(Icons.check_rounded,
                                      size: 18, color: BN.plumDark)
                                  : Text('${d.day}',
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: c.sub)),
                            ),
                          ],
                        );
                      }),
                  ],
                ),
                const SizedBox(height: 10),
                Text('A day counts when you move a chapter forward or finish a story.',
                    style: TextStyle(fontSize: 12, color: c.sub)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Monthly chart
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Books finished per month · $year',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                SizedBox(
                  height: 120,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < 12; i++)
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (counts[i] > 0)
                                Text('${counts[i]}',
                                    style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: c.sub)),
                              Container(
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                height: counts[i] == 0
                                    ? 3
                                    : 80 * counts[i] / maxCount,
                                decoration: BoxDecoration(
                                  color: i == now.month - 1 ? BN.amber : c.bar,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(_monthShort[i],
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: c.sub)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                if (counts[best] > 0) ...[
                  const SizedBox(height: 12),
                  Text(
                      'Your best month was ${_monthLong[best]} with ${counts[best]} book${counts[best] == 1 ? '' : 's'}.',
                      style: TextStyle(fontSize: 13, color: c.sub)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Badges
          const SectionTitle('Badges'),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.45,
            children: [
              for (final b in badges)
                Opacity(
                  opacity: b.$4 ? 1.0 : 0.5,
                  child: CardBox(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor:
                              b.$4 ? const Color(0xFFFCEFD9) : c.track,
                          child: Icon(b.$3,
                              size: 20,
                              color: b.$4 ? BN.amberDark : c.sub),
                        ),
                        const Spacer(),
                        Text(b.$1,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w800)),
                        Text(b.$4 ? 'Earned!' : b.$2,
                            style: TextStyle(fontSize: 11, color: c.sub)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
