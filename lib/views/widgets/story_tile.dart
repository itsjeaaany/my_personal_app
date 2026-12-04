import 'package:flutter/material.dart';

import 'package:my_personal_app/models/story.dart';
import 'package:my_personal_app/views/screens/library/story_details_screen.dart';
import 'package:my_personal_app/theme/app_colors.dart';
import 'common.dart';

/// One row in Library, Search and Shelf lists.
class StoryTile extends StatelessWidget {
  final Story story;
  final Widget? trailing;
  const StoryTile({super.key, required this.story, this.trailing});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final s = story;
    return CardBox(
      radius: 18,
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => StoryDetailsScreen(storyId: s.id)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BookCover(
              title: s.title, color: s.coverColor, imageUrl: s.coverUrl),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(s.title,
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              height: 1.3)),
                    ),
                    const SizedBox(width: 8),
                    StatusChip(s.status),
                  ],
                ),
                const SizedBox(height: 4),
                Text(s.byline, style: TextStyle(fontSize: 12, color: c.sub)),
                const SizedBox(height: 6),
                if (s.status == StoryStatus.reading)
                  Row(
                    children: [
                      Expanded(
                          child: ProgressLine(
                              value: s.progress ?? 0, height: 5)),
                      const SizedBox(width: 8),
                      Text(
                        s.total != null ? 'Ch. ${s.read}/${s.total}' : 'Ch. ${s.read}',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: c.sub),
                      ),
                    ],
                  )
                else if (s.status == StoryStatus.finished && s.rating > 0)
                  StarRow(rating: s.rating, size: 15)
                else if (s.status == StoryStatus.dropped && s.read > 0)
                  Text(
                    s.total != null
                        ? 'Stopped at chapter ${s.read} of ${s.total}'
                        : 'Stopped at chapter ${s.read}',
                    style: TextStyle(fontSize: 12, color: c.sub),
                  )
                else
                  Text('Added ${formatDate(s.createdAt)}',
                      style: TextStyle(fontSize: 12, color: c.sub)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
