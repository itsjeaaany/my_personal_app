import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum StoryStatus { reading, toread, finished, dropped }

enum StorySource { wattpad, book, ebook, other }

extension StoryStatusX on StoryStatus {
  String get label => switch (this) {
        StoryStatus.reading => 'Reading',
        StoryStatus.toread => 'To Read',
        StoryStatus.finished => 'Finished',
        StoryStatus.dropped => 'Dropped',
      };

  Color get chipBg => switch (this) {
        StoryStatus.reading => const Color(0xFFF1E4EE),
        StoryStatus.toread => const Color(0xFFFCEFD9),
        StoryStatus.finished => const Color(0xFFDDF0E3),
        StoryStatus.dropped => const Color(0xFFECE8EC),
      };

  Color get chipText => switch (this) {
        StoryStatus.reading => const Color(0xFF5B2A55),
        StoryStatus.toread => const Color(0xFF7A4A0C),
        StoryStatus.finished => const Color(0xFF1F5C3A),
        StoryStatus.dropped => const Color(0xFF4F4650),
      };
}

extension StorySourceX on StorySource {
  String get label => switch (this) {
        StorySource.wattpad => 'Wattpad',
        StorySource.book => 'Book',
        StorySource.ebook => 'E-book',
        StorySource.other => 'Other site',
      };

  /// Wattpad and other sites need a link. Books and e-books don't.
  bool get needsLink => this == StorySource.wattpad || this == StorySource.other;
}

const List<String> kGenres = [
  'Romance',
  'Drama',
  'Comedy',
  'Horror',
  'Mystery',
  'Fantasy',
  'Sci-Fi',
  'Teen Fiction',
  'Classic',
  'Taglish',
  'Non-fiction',
  'Poetry',
];

DateTime? _date(dynamic v) => v is Timestamp ? v.toDate() : null;

class Story {
  final String id;
  final String title;
  final String author;
  final StorySource source;
  final String link;
  final StoryStatus status;
  final int read; // chapter I'm on
  final int? total; // total chapters (optional)
  final int rating; // 0 to 5
  final List<String> genres;
  final String notes;
  final int color; // cover color (ARGB int)
  final String coverUrl; // cover image from the story page (optional)
  final List<String> shelfIds;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? finishedAt;
  final DateTime? lastReadAt;

  const Story({
    this.id = '',
    required this.title,
    this.author = '',
    this.source = StorySource.wattpad,
    this.link = '',
    this.status = StoryStatus.toread,
    this.read = 0,
    this.total,
    this.rating = 0,
    this.genres = const [],
    this.notes = '',
    this.color = 0xFF5B2A55,
    this.coverUrl = '',
    this.shelfIds = const [],
    this.createdAt,
    this.updatedAt,
    this.finishedAt,
    this.lastReadAt,
  });

  Color get coverColor => Color(color);

  /// 0.0 to 1.0, or null when total chapters is unknown.
  double? get progress {
    final t = total;
    if (t == null || t <= 0) return null;
    return (read / t).clamp(0.0, 1.0);
  }

  int get percent => ((progress ?? 0) * 100).round();

  String get chapterText =>
      total != null ? 'Chapter $read of $total' : 'Chapter $read';

  String get byline {
    final a = author.trim().isEmpty ? 'Unknown author' : author.trim();
    return '$a · ${source.label}';
  }

  bool get hasLink => link.trim().isNotEmpty;

  /// Sort key for "recently updated".
  DateTime get sortDate =>
      lastReadAt ?? updatedAt ?? createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

  factory Story.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    return Story(
      id: doc.id,
      title: (m['title'] ?? '') as String,
      author: (m['author'] ?? '') as String,
      source: StorySource.values.asNameMap()[m['source']] ?? StorySource.other,
      link: (m['link'] ?? '') as String,
      status: StoryStatus.values.asNameMap()[m['status']] ?? StoryStatus.toread,
      read: (m['read'] as num?)?.toInt() ?? 0,
      total: (m['total'] as num?)?.toInt(),
      rating: (m['rating'] as num?)?.toInt() ?? 0,
      genres: List<String>.from(m['genres'] ?? const []),
      notes: (m['notes'] ?? '') as String,
      color: (m['color'] as num?)?.toInt() ?? 0xFF5B2A55,
      coverUrl: (m['coverUrl'] ?? '') as String,
      shelfIds: List<String>.from(m['shelfIds'] ?? const []),
      createdAt: _date(m['createdAt']),
      updatedAt: _date(m['updatedAt']),
      finishedAt: _date(m['finishedAt']),
      lastReadAt: _date(m['lastReadAt']),
    );
  }

  /// Fields the user edits. Dates are added by DbService.
  Map<String, dynamic> toMap() => {
        'title': title.trim(),
        'titleLower': title.trim().toLowerCase(),
        'author': author.trim(),
        'source': source.name,
        'link': link.trim(),
        'status': status.name,
        'read': read,
        'total': total,
        'rating': rating,
        'genres': genres,
        'notes': notes.trim(),
        'color': color,
        'coverUrl': coverUrl,
      };

  Story copyWith({
    String? title,
    String? author,
    StorySource? source,
    String? link,
    StoryStatus? status,
    int? read,
    int? total,
    bool clearTotal = false,
    int? rating,
    List<String>? genres,
    String? notes,
    int? color,
    String? coverUrl,
    List<String>? shelfIds,
  }) {
    return Story(
      id: id,
      title: title ?? this.title,
      author: author ?? this.author,
      source: source ?? this.source,
      link: link ?? this.link,
      status: status ?? this.status,
      read: read ?? this.read,
      total: clearTotal ? null : (total ?? this.total),
      rating: rating ?? this.rating,
      genres: genres ?? this.genres,
      notes: notes ?? this.notes,
      color: color ?? this.color,
      coverUrl: coverUrl ?? this.coverUrl,
      shelfIds: shelfIds ?? this.shelfIds,
      createdAt: createdAt,
      updatedAt: updatedAt,
      finishedAt: finishedAt,
      lastReadAt: lastReadAt,
    );
  }
}
