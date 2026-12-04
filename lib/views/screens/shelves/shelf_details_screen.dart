import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/library_viewmodel.dart';
import 'package:my_personal_app/viewmodels/profile_viewmodel.dart';
import 'package:my_personal_app/views/screens/shelves/shelf_form_screen.dart';
import 'package:my_personal_app/views/widgets/common.dart';
import 'package:my_personal_app/views/widgets/story_tile.dart';

class ShelfDetailsScreen extends StatelessWidget {
  final String shelfId;
  const ShelfDetailsScreen({super.key, required this.shelfId});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final lib = context.watch<LibraryViewModel>();
    final buddy = context.watch<ProfileViewModel>().buddy;
    final shelf = lib.shelfById(shelfId);

    if (shelf == null) {
      return Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text('This shelf was deleted.')));
    }

    final items = lib.storiesInShelf(shelf.id);

    Future<void> deleteShelf() async {
      final yes = await confirmDialog(
        context,
        title: 'Delete “${shelf.name}”?',
        body: 'Only the shelf is deleted. Your stories stay in your library.',
        confirmLabel: 'Delete shelf',
        danger: true,
      );
      if (!yes || !context.mounted) return;
      final nav = Navigator.of(context);
      final messenger = ScaffoldMessenger.of(context);
      final err = await lib.deleteShelf(shelf.id);
      if (err != null) {
        if (context.mounted) showError(context, err);
        return;
      }
      nav.pop();
      showNotice(messenger, 'Shelf “${shelf.name}” successfully deleted.',
          kind: Notice.success);
    }

    void addStories() {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (ctx) {
          final l = ctx.watch<LibraryViewModel>();
          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.75),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
                    child: Text('Add stories',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                  ),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final s in l.stories)
                          CheckboxListTile(
                            value: s.shelfIds.contains(shelf.id),
                            title: Text(s.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            subtitle: Text(s.byline),
                            onChanged: (v) =>
                                l.setInShelf(s.id, shelf.id, v ?? false),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: FilledButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Done')),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        actions: [
          PopupMenuButton<String>(
            tooltip: 'More',
            onSelected: (v) {
              if (v == 'edit') {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => ShelfFormScreen(existing: shelf)));
              }
              if (v == 'delete') deleteShelf();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Rename or change color')),
              PopupMenuItem(
                  value: 'delete',
                  child:
                      Text('Delete shelf', style: TextStyle(color: BN.danger))),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
                color: shelf.palette.tint,
                borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(shelf.name,
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: shelf.palette.color)),
                if (shelf.desc.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(shelf.desc,
                      style: const TextStyle(
                          fontSize: 14, color: Color(0xFF4F4650))),
                ],
                const SizedBox(height: 8),
                Text('${items.length} ${items.length == 1 ? 'story' : 'stories'}',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF4F4650))),
              ],
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: addStories,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add stories from my library'),
          ),
          const SizedBox(height: 14),
          if (items.isEmpty)
            EmptyState(
              buddy: buddy,
              title: 'No stories here yet',
              body: 'Tap “Add stories from my library” to fill this shelf.',
            )
          else
            for (final s in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: StoryTile(
                  story: s,
                  trailing: IconButton(
                    tooltip: 'Remove ${s.title} from this shelf',
                    icon: Icon(Icons.remove_circle_outline, color: c.sub),
                    onPressed: () async {
                      final err = await lib.setInShelf(s.id, shelf.id, false);
                      if (!context.mounted) return;
                      if (err != null) {
                        showError(context, err);
                        return;
                      }
                      showSuccess(context, 'Successfully removed from this shelf.',
                          actionLabel: 'Undo',
                          onAction: () => lib.setInShelf(s.id, shelf.id, true));
                    },
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
