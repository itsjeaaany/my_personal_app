import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/theme/app_colors.dart';
import 'package:my_personal_app/viewmodels/library_viewmodel.dart';
import 'package:my_personal_app/viewmodels/profile_viewmodel.dart';
import 'package:my_personal_app/views/screens/shelves/shelf_details_screen.dart';
import 'package:my_personal_app/views/screens/shelves/shelf_form_screen.dart';
import 'package:my_personal_app/views/widgets/buddy.dart';
import 'package:my_personal_app/views/widgets/common.dart';

class ShelvesScreen extends StatelessWidget {
  const ShelvesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final lib = context.watch<LibraryViewModel>();
    final buddy = context.watch<ProfileViewModel>().buddy;

    void newShelf() => Navigator.push(
        context, MaterialPageRoute(builder: (_) => const ShelfFormScreen()));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My shelves'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filled(
              tooltip: 'Create a shelf',
              style: IconButton.styleFrom(
                  backgroundColor: BN.plum, foregroundColor: Colors.white),
              onPressed: newShelf,
              icon: const Icon(Icons.add_rounded),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
                color: c.tint, borderRadius: BorderRadius.circular(20)),
            child: BuddySays(
                buddy: buddy,
                text: 'Shelves are your own groups, like playlists for books!'),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.92,
            children: [
              for (final sh in lib.shelves)
                Builder(builder: (_) {
                  final items = lib.storiesInShelf(sh.id);
                  return CardBox(
                    padding: const EdgeInsets.all(14),
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => ShelfDetailsScreen(shelfId: sh.id))),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                            decoration: BoxDecoration(
                                color: sh.palette.tint,
                                borderRadius: BorderRadius.circular(12)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (items.isEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 20),
                                    child: Icon(Icons.shelves,
                                        color: sh.palette.color),
                                  ),
                                for (var i = 0; i < items.length && i < 4; i++)
                                  Container(
                                    width: [16.0, 13.0, 18.0, 14.0][i],
                                    height: [62.0, 54.0, 70.0, 48.0][i],
                                    margin:
                                        const EdgeInsets.symmetric(horizontal: 2),
                                    decoration: BoxDecoration(
                                        color: items[i].coverColor,
                                        borderRadius: BorderRadius.circular(4)),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(sh.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w800)),
                        Text(
                            '${items.length} ${items.length == 1 ? 'story' : 'stories'}',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: c.sub)),
                      ],
                    ),
                  );
                }),
              InkWell(
                onTap: newShelf,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFC9B3C5), width: 2),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: c.tint,
                        child: Icon(Icons.add_rounded, color: c.accent),
                      ),
                      const SizedBox(height: 8),
                      Text('New shelf',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, color: c.accent)),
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
