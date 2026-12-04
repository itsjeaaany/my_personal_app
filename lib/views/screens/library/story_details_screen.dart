import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/models/story.dart';
import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/library_viewmodel.dart';
import 'package:my_personal_app/viewmodels/profile_viewmodel.dart';
import 'package:my_personal_app/views/screens/library/story_form_screen.dart';
import 'package:my_personal_app/views/screens/shelves/shelf_form_screen.dart';
import 'package:my_personal_app/views/widgets/common.dart';
import 'package:my_personal_app/views/widgets/link_opener.dart';

class StoryDetailsScreen extends StatelessWidget {
  final String storyId;
  const StoryDetailsScreen({super.key, required this.storyId});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final lib = context.watch<LibraryViewModel>();
    final s = lib.storyById(storyId);

    if (s == null) {
      return Scaffold(
        appBar: AppBar(),
        body: lib.loading
            ? const LoadingView()
            : const Center(child: Text('This story was deleted.')),
      );
    }

    final shelves = lib.shelvesOf(s);

    Future<void> run(Future<String?> job, [String? okText]) async {
      final err = await job;
      if (!context.mounted) return;
      if (err != null) {
        showError(context, err);
      } else if (okText != null) {
        showSuccess(context, okText);
      }
    }

    Future<void> delete() async {
      final yes = await confirmDialog(
        context,
        title: 'Delete this story?',
        body:
            '“${s.title}”, your progress, rating and notes will be removed from your nest. The story on Wattpad is not affected.',
        confirmLabel: 'Delete story',
        cancelLabel: 'Keep it',
        danger: true,
      );
      if (!yes || !context.mounted) return;
      final nav = Navigator.of(context);
      final messenger = ScaffoldMessenger.of(context);
      final err = await lib.deleteStory(s.id);
      if (err != null) {
        if (context.mounted) showError(context, err);
        return;
      }
      nav.pop();
      showNotice(messenger, '“${s.title}” was successfully deleted.',
          kind: Notice.success);
    }

    Future<void> setStatus(StoryStatus st) async {
      if (st == s.status) return;
      final err = await lib.setStatus(s, st);
      if (!context.mounted) return;
      if (err != null) {
        showError(context, err);
      } else if (st == StoryStatus.finished) {
        final year = DateTime.now().year;
        final goal = context.read<ProfileViewModel>().goal;
        final n = lib.finishedInYear(year) + 1;
        showSuccess(context, 'Yay! That is book $n of $goal this year!');
      } else {
        showSuccess(context, 'Status changed to ${st.label}.');
      }
    }

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit story',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => StoryFormScreen(existing: s))),
          ),
          PopupMenuButton<String>(
            tooltip: 'More',
            onSelected: (v) {
              if (v == 'shelf') _shelfSheet(context, s.id);
              if (v == 'delete') delete();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'shelf', child: Text('Add to a shelf')),
              PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete story',
                      style: TextStyle(color: BN.danger))),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
        children: [
          Center(
            child: BookCover(
                title: s.title,
                color: s.coverColor,
                imageUrl: s.coverUrl,
                width: 120,
                height: 168),
          ),
          const SizedBox(height: 16),
          Text(s.title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(s.byline,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: c.sub)),
          if (s.genres.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final g in s.genres)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                        color: c.tint, borderRadius: BorderRadius.circular(99)),
                    child: Text(g,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: c.accent)),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 20),

          // Status
          SegmentedButton<StoryStatus>(
            showSelectedIcon: false,
            segments: [
              for (final st in StoryStatus.values)
                ButtonSegment(value: st, label: Text(st.label)),
            ],
            selected: {s.status},
            onSelectionChanged: (v) => setStatus(v.first),
            style: SegmentedButton.styleFrom(
              selectedBackgroundColor: BN.plum,
              selectedForegroundColor: Colors.white,
              textStyle:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 16),

          // Progress
          if (s.status != StoryStatus.toread)
            CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SmallLabel('Progress'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton.filledTonal(
                        tooltip: 'One chapter back',
                        onPressed: s.read > 0
                            ? () => run(lib.setProgress(s, s.read - 1))
                            : null,
                        icon: const Icon(Icons.remove_rounded),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(s.chapterText,
                                style: const TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.w800)),
                            if (s.progress != null)
                              Text('${s.percent}% done',
                                  style:
                                      TextStyle(fontSize: 13, color: c.sub)),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'One chapter forward',
                        onPressed: s.total == null || s.read < s.total!
                            ? () => run(lib.setProgress(s, s.read + 1))
                            : null,
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ProgressLine(value: s.progress ?? 0),
                  const SizedBox(height: 8),
                  Text('Last read ${timeAgo(s.lastReadAt ?? s.updatedAt)}',
                      style: TextStyle(fontSize: 12, color: c.sub)),
                ],
              ),
            ),

          // Link
          if (s.hasLink) ...[
            const SizedBox(height: 16),
            ContinueButton(story: s),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(s.link,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: c.sub)),
                ),
                TextButton(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: s.link));
                    if (context.mounted) showSnack(context, 'Link copied!');
                  },
                  child: const Text('Copy'),
                ),
              ],
            ),
          ],

          // Rating
          if (s.status == StoryStatus.finished) ...[
            const SizedBox(height: 16),
            CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SmallLabel('My rating'),
                  StarRow(
                    rating: s.rating,
                    size: 30,
                    onChanged: (r) => run(lib.setRating(s, r), 'Rating saved.'),
                  ),
                ],
              ),
            ),
          ],

          // Notes
          const SizedBox(height: 16),
          CardBox(
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => StoryFormScreen(existing: s))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SmallLabel('My notes'),
                const SizedBox(height: 6),
                Text(
                  s.notes.isEmpty ? 'No notes yet. Tap to add some.' : s.notes,
                  style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: s.notes.isEmpty ? c.sub : c.text),
                ),
              ],
            ),
          ),

          // Shelves
          const SizedBox(height: 16),
          CardBox(
            onTap: () => _shelfSheet(context, s.id),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SmallLabel('Shelves'),
                const SizedBox(height: 8),
                if (shelves.isEmpty)
                  Text('Not on a shelf. Tap to add it to one.',
                      style: TextStyle(fontSize: 14, color: c.sub))
                else
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final sh in shelves)
                        Chip(
                          label: Text(sh.name),
                          backgroundColor: sh.palette.tint,
                          side: BorderSide.none,
                          labelStyle: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: sh.palette.color),
                        ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Added ${formatDate(s.createdAt)}',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: c.sub)),
        ],
      ),
    );
  }
}

/// Bottom sheet with checkboxes for each shelf.
void _shelfSheet(BuildContext context, String storyId) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      final lib = ctx.watch<LibraryViewModel>();
      final s = lib.storyById(storyId);
      if (s == null) return const SizedBox.shrink();
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text('Add to shelves',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              ),
              if (lib.shelves.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text('You have no shelves yet.',
                      style: TextStyle(color: ctx.c.sub)),
                ),
              for (final sh in lib.shelves)
                CheckboxListTile(
                  value: s.shelfIds.contains(sh.id),
                  title: Text(sh.name,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  secondary: CircleAvatar(
                      radius: 10, backgroundColor: sh.palette.color),
                  onChanged: (v) => lib.setInShelf(s.id, sh.id, v ?? false),
                ),
              TextButton.icon(
                onPressed: () => Navigator.push(ctx,
                    MaterialPageRoute(builder: (_) => const ShelfFormScreen())),
                icon: const Icon(Icons.add_rounded),
                label: const Text('New shelf'),
              ),
              const SizedBox(height: 8),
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
