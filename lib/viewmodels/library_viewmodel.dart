import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:my_personal_app/models/shelf.dart';
import 'package:my_personal_app/models/story.dart';
import 'package:my_personal_app/services/auth_service.dart';
import 'package:my_personal_app/services/db_service.dart';

/// Stories and shelves of the logged-in user, kept live from Firestore.
/// Used by Home, Library, Story details, Shelves and Goals.
class LibraryViewModel extends ChangeNotifier {
  LibraryViewModel({DbService? db}) : _db = db ?? DbService.instance {
    _storiesSub = _db.stories().listen((list) {
      stories = list;
      loading = false;
      error = null;
      notifyListeners();
    }, onError: (Object e) {
      loading = false;
      error = friendlyError(e);
      notifyListeners();
    });
    _shelvesSub = _db.shelves().listen((list) {
      shelves = list;
      notifyListeners();
    }, onError: (Object e) {
      error = friendlyError(e);
      notifyListeners();
    });
  }

  final DbService _db;
  late final StreamSubscription<List<Story>> _storiesSub;
  late final StreamSubscription<List<Shelf>> _shelvesSub;

  List<Story> stories = [];
  List<Shelf> shelves = [];
  bool loading = true;
  String? error;

  @override
  void dispose() {
    _storiesSub.cancel();
    _shelvesSub.cancel();
    super.dispose();
  }

  // ------------------------------------------------------------ lookups

  Story? storyById(String id) {
    for (final s in stories) {
      if (s.id == id) return s;
    }
    return null;
  }

  Shelf? shelfById(String id) {
    for (final s in shelves) {
      if (s.id == id) return s;
    }
    return null;
  }

  List<Story> withStatus(StoryStatus status) =>
      stories.where((s) => s.status == status).toList();

  List<Story> get reading => withStatus(StoryStatus.reading);

  Story? get continueReading => reading.isEmpty ? null : reading.first;

  List<Story> get recentlyAdded {
    final list = [...stories];
    list.sort((a, b) => (b.createdAt ?? DateTime.now())
        .compareTo(a.createdAt ?? DateTime.now()));
    return list.take(8).toList();
  }

  List<Story> storiesInShelf(String shelfId) =>
      stories.where((s) => s.shelfIds.contains(shelfId)).toList();

  List<Shelf> shelvesOf(Story s) =>
      shelves.where((sh) => s.shelfIds.contains(sh.id)).toList();

  int finishedInYear(int year) => stories
      .where((s) =>
          s.status == StoryStatus.finished &&
          (s.finishedAt ?? DateTime.now()).year == year)
      .length;

  /// 12 numbers: books finished in Jan..Dec of [year].
  List<int> finishedPerMonth(int year) {
    final counts = List<int>.filled(12, 0);
    for (final s in stories) {
      if (s.status != StoryStatus.finished) continue;
      final d = s.finishedAt ?? DateTime.now();
      if (d.year == year) counts[d.month - 1]++;
    }
    return counts;
  }

  // ------------------------------------------------- Library tab: filter/sort

  StoryStatus? tab; // null = All
  bool sortByTitle = false;

  void setTab(StoryStatus? value) {
    tab = value;
    notifyListeners();
  }

  void toggleSort() {
    sortByTitle = !sortByTitle;
    notifyListeners();
  }

  int countFor(StoryStatus? status) => status == null
      ? stories.length
      : stories.where((s) => s.status == status).length;

  List<Story> get libraryList {
    final list = stories.where((s) => tab == null || s.status == tab).toList();
    if (sortByTitle) {
      list.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    }
    return list;
  }

  // ---------------------------------------------------------------- actions
  // Each returns null on success, or an error message to show.

  Future<String?> _try(Future<void> Function() job) async {
    try {
      await job();
      return null;
    } catch (e) {
      return friendlyError(e);
    }
  }

  Future<String?> setStatus(Story s, StoryStatus status) =>
      _try(() => _db.setStatus(s, status));

  Future<String?> setProgress(Story s, int read) =>
      _try(() => _db.setProgress(s, read < 0 ? 0 : read));

  Future<String?> setRating(Story s, int rating) =>
      _try(() => _db.setRating(s, rating));

  Future<String?> deleteStory(String id) => _try(() => _db.deleteStory(id));

  Future<String?> setInShelf(String storyId, String shelfId, bool inShelf) =>
      _try(() => _db.setInShelf(storyId, shelfId, inShelf));

  bool shelfNameTaken(String name, {String? exceptId}) => shelves.any((s) =>
      s.id != exceptId &&
      s.name.trim().toLowerCase() == name.trim().toLowerCase());

  Future<String?> saveShelf(Shelf shelf) => _try(() async {
        if (shelf.id.isEmpty) {
          await _db.addShelf(shelf);
        } else {
          await _db.updateShelf(shelf);
        }
      });

  Future<String?> deleteShelf(String id) => _try(() => _db.deleteShelf(id));
}
