import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/models/story.dart';
import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/library_viewmodel.dart';
import 'package:my_personal_app/viewmodels/profile_viewmodel.dart';
import 'package:my_personal_app/views/screens/library/story_form_screen.dart';
import 'package:my_personal_app/views/screens/shelves/shelves_screen.dart';
import 'package:my_personal_app/views/widgets/common.dart';
import 'package:my_personal_app/views/widgets/story_tile.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final lib = context.watch<LibraryViewModel>();
    final buddy = context.watch<ProfileViewModel>().buddy;
    final list = lib.libraryList;
    final tabs = <StoryStatus?>[null, ...StoryStatus.values];

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Library'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ShelvesScreen())),
            icon: const Icon(Icons.shelves, size: 20),
            label: const Text('Shelves'),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filled(
              tooltip: 'Add a story',
              style: IconButton.styleFrom(
                  backgroundColor: BN.plum, foregroundColor: Colors.white),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const StoryFormScreen())),
              icon: const Icon(Icons.add_rounded),
            ),
          ),
        ],
      ),
      body: lib.loading
          ? const LoadingView()
          : Column(
              children: [
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    children: [
                      for (final t in tabs)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(
                                '${t?.label ?? 'All'} · ${lib.countFor(t)}'),
                            selected: lib.tab == t,
                            onSelected: (_) => lib.setTab(t),
                            showCheckmark: false,
                            selectedColor: BN.plum,
                            labelStyle: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: lib.tab == t ? Colors.white : c.text,
                            ),
                            side: BorderSide(
                                color: lib.tab == t ? BN.plum : c.border),
                            backgroundColor: c.card,
                            shape: const StadiumBorder(),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 4, 12, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                            '${list.length} ${list.length == 1 ? 'story' : 'stories'}',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: c.sub)),
                      ),
                      TextButton.icon(
                        onPressed: lib.toggleSort,
                        icon: const Icon(Icons.swap_vert_rounded, size: 18),
                        label: Text(lib.sortByTitle
                            ? 'Title A–Z'
                            : 'Recently updated'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: list.isEmpty
                      ? SingleChildScrollView(
                          child: EmptyState(
                            buddy: buddy,
                            title: lib.stories.isEmpty
                                ? 'Your nest is empty'
                                : 'Nothing here yet',
                            body: lib.stories.isEmpty
                                ? 'Add a book or a Wattpad story to start your library.'
                                : 'No stories with this status.',
                            actionLabel:
                                lib.stories.isEmpty ? 'Add a story' : null,
                            onAction: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const StoryFormScreen())),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                          itemCount: list.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, i) => StoryTile(story: list[i]),
                        ),
                ),
              ],
            ),
    );
  }
}
