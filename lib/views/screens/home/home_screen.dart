import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/models/story.dart';
import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/library_viewmodel.dart';
import 'package:my_personal_app/viewmodels/profile_viewmodel.dart';
import 'package:my_personal_app/views/screens/library/story_details_screen.dart';
import 'package:my_personal_app/views/screens/library/story_form_screen.dart';
import 'package:my_personal_app/views/screens/profile/profile_screen.dart';
import 'package:my_personal_app/views/widgets/buddy.dart';
import 'package:my_personal_app/views/widgets/common.dart';
import 'package:my_personal_app/views/widgets/goal_ring.dart';
import 'package:my_personal_app/views/widgets/link_opener.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onOpenTab;
  const HomeScreen({super.key, required this.onOpenTab});

  void _add(BuildContext context) => Navigator.push(context,
      MaterialPageRoute(builder: (_) => const StoryFormScreen()));

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final lib = context.watch<LibraryViewModel>();
    final me = context.watch<ProfileViewModel>();
    final year = DateTime.now().year;
    final done = lib.finishedInYear(year);
    final goal = me.goal;

    return Scaffold(
      floatingActionButton: lib.stories.isEmpty
          ? null
          : FloatingActionButton(
              tooltip: 'Add a story',
              backgroundColor: BN.plum,
              foregroundColor: Colors.white,
              onPressed: () => _add(context),
              child: const Icon(Icons.add_rounded, size: 28),
            ),
      body: SafeArea(
        child: lib.loading
            ? const LoadingView()
            : ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 96),
                children: [
                  // Header
                  Row(
                    children: [
                      Semantics(
                        button: true,
                        label: 'My profile',
                        child: InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const ProfileScreen())),
                          child: CircleAvatar(
                            radius: 24,
                            backgroundColor: BN.plum,
                            child: Text(me.initials,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${me.greeting()},',
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: c.sub)),
                            Text(me.firstName,
                                style: const TextStyle(
                                    fontSize: 22, fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                        color: c.tint, borderRadius: BorderRadius.circular(22)),
                    child: BuddySays(buddy: me.buddy, text: me.buddyTip()),
                  ),
                  const SizedBox(height: 20),

                  if (lib.error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(lib.error!,
                          style: const TextStyle(color: BN.danger)),
                    ),

                  if (lib.stories.isEmpty)
                    EmptyState(
                      buddy: me.buddy,
                      title: 'Your nest is empty',
                      body:
                          'Add the first book or Wattpad story you are reading. It only takes a few seconds.',
                      actionLabel: 'Add my first story',
                      onAction: () => _add(context),
                    )
                  else ...[
                    _ContinueReading(lib: lib, onSeeAll: () => onOpenTab(1)),
                    const SizedBox(height: 20),
                    _GoalCard(
                        done: done,
                        goal: goal,
                        streak: me.streak,
                        onTap: () => onOpenTab(3)),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        _Stat(n: lib.stories.length, label: 'In my nest',
                            onTap: () => onOpenTab(1)),
                        const SizedBox(width: 10),
                        _Stat(n: lib.reading.length, label: 'Reading now',
                            onTap: () {
                          lib.setTab(StoryStatus.reading);
                          onOpenTab(1);
                        }),
                        const SizedBox(width: 10),
                        _Stat(
                            n: lib.withStatus(StoryStatus.toread).length,
                            label: 'To read',
                            onTap: () {
                              lib.setTab(StoryStatus.toread);
                              onOpenTab(1);
                            }),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const SectionTitle('Recently added'),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 200,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: lib.recentlyAdded.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (_, i) {
                          final s = lib.recentlyAdded[i];
                          return InkWell(
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        StoryDetailsScreen(storyId: s.id))),
                            child: SizedBox(
                              width: 96,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  BookCover(
                                      title: s.title,
                                      color: s.coverColor,
                                      width: 96,
                                      height: 134),
                                  const SizedBox(height: 6),
                                  Text(s.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700)),
                                  Text(s.status.label,
                                      style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: c.sub)),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

class _ContinueReading extends StatelessWidget {
  final LibraryViewModel lib;
  final VoidCallback onSeeAll;
  const _ContinueReading({required this.lib, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final main = lib.continueReading;
    final others = lib.reading.skip(1).take(2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle('Continue reading',
            trailing: TextButton(onPressed: onSeeAll, child: const Text('See all'))),
        const SizedBox(height: 8),
        if (main == null)
          CardBox(
            child: Text(
              'Nothing in progress. Open a story in your library and set it to Reading.',
              style: TextStyle(fontSize: 14, color: c.sub),
            ),
          )
        else
          CardBox(
            radius: 22,
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => StoryDetailsScreen(storyId: main.id))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BookCover(
                        title: main.title,
                        color: main.coverColor,
                        width: 72,
                        height: 100),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(main.title,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text(main.byline,
                              style: TextStyle(fontSize: 13, color: c.sub)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Text(main.chapterText,
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: c.sub)),
                              ),
                              if (main.progress != null)
                                Text('${main.percent}%',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: c.sub)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          ProgressLine(value: main.progress ?? 0),
                          const SizedBox(height: 4),
                          Text('Last read ${timeAgo(main.lastReadAt ?? main.updatedAt)}',
                              style: TextStyle(fontSize: 12, color: c.sub)),
                        ],
                      ),
                    ),
                  ],
                ),
                if (main.hasLink) ...[
                  const SizedBox(height: 14),
                  ContinueButton(story: main),
                ],
              ],
            ),
          ),
        for (final s in others) ...[
          const SizedBox(height: 10),
          CardBox(
            radius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => StoryDetailsScreen(storyId: s.id))),
            child: Row(
              children: [
                BookCover(title: '', color: s.coverColor, width: 40, height: 56),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.title,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('${s.chapterText} · ${s.author}',
                          style: TextStyle(fontSize: 12, color: c.sub)),
                      const SizedBox(height: 6),
                      ProgressLine(value: s.progress ?? 0, height: 5),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.sub),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _GoalCard extends StatelessWidget {
  final int done;
  final int goal;
  final int streak;
  final VoidCallback onTap;
  const _GoalCard(
      {required this.done,
      required this.goal,
      required this.streak,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final left = (goal - done).clamp(0, goal);
    return CardBox(
      color: context.c.goalBg,
      radius: 22,
      onTap: onTap,
      child: Row(
        children: [
          GoalRing(value: goal == 0 ? 0 : done / goal),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${DateTime.now().year} READING GOAL',
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                        color: Color(0xFFF3D9A4))),
                const SizedBox(height: 4),
                Text('$done of $goal books',
                    style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: BN.cream)),
                const SizedBox(height: 4),
                Text(
                  left == 0
                      ? 'Goal reached! · $streak-day streak'
                      : '$left more to go · $streak-day streak',
                  style:
                      const TextStyle(fontSize: 13, color: Color(0xFFEADCE7)),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFFEADCE7)),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final int n;
  final String label;
  final VoidCallback onTap;
  const _Stat({required this.n, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: CardBox(
        radius: 18,
        padding: const EdgeInsets.all(12),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$n',
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: context.c.sub)),
          ],
        ),
      ),
    );
  }
}
