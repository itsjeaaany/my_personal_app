import 'package:flutter/foundation.dart';

import 'package:my_personal_app/models/story.dart';

/// Search text and filters for the Search tab.
class SearchViewModel extends ChangeNotifier {
  String query = '';
  final Set<StoryStatus> statuses = {};
  final Set<StorySource> sources = {};
  final Set<String> genres = {};

  bool get hasFilters =>
      statuses.isNotEmpty || sources.isNotEmpty || genres.isNotEmpty;
  bool get isIdle => query.trim().isEmpty && !hasFilters;
  int get filterCount => statuses.length + sources.length + genres.length;

  void setQuery(String v) {
    query = v;
    notifyListeners();
  }

  void toggleStatus(StoryStatus s) {
    statuses.contains(s) ? statuses.remove(s) : statuses.add(s);
    notifyListeners();
  }

  void toggleSource(StorySource s) {
    sources.contains(s) ? sources.remove(s) : sources.add(s);
    notifyListeners();
  }

  void toggleGenre(String g) {
    genres.contains(g) ? genres.remove(g) : genres.add(g);
    notifyListeners();
  }

  void clearFilters() {
    statuses.clear();
    sources.clear();
    genres.clear();
    notifyListeners();
  }

  List<Story> results(List<Story> all) {
    final q = query.trim().toLowerCase();
    final list = all.where((s) {
      if (statuses.isNotEmpty && !statuses.contains(s.status)) return false;
      if (sources.isNotEmpty && !sources.contains(s.source)) return false;
      if (genres.isNotEmpty && !s.genres.any(genres.contains)) return false;
      if (q.isEmpty) return true;
      final haystack =
          '${s.title} ${s.author} ${s.genres.join(' ')} ${s.notes}'.toLowerCase();
      return haystack.contains(q);
    }).toList();
    list.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return list;
  }
}
