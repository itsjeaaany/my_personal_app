import 'package:flutter/foundation.dart';

import 'package:my_personal_app/models/story.dart';
import 'package:my_personal_app/services/auth_service.dart';
import 'package:my_personal_app/services/db_service.dart';
import 'package:my_personal_app/services/story_lookup_service.dart';
import 'package:my_personal_app/theme/app_colors.dart';

/// Result of checking the story link.
class LinkCheck {
  final bool ok;
  final String message;
  final bool isError;
  const LinkCheck(this.ok, this.message, {this.isError = false});
}

/// Add story / Edit story form.
class StoryFormViewModel extends ChangeNotifier {
  StoryFormViewModel({Story? existing, DbService? db})
      : _db = db ?? DbService.instance,
        original = existing {
    final s = existing;
    if (s != null) {
      source = s.source;
      link = s.link;
      title = s.title;
      author = s.author;
      status = s.status;
      read = s.read;
      total = s.total;
      rating = s.rating;
      genres = [...s.genres];
      notes = s.notes;
      color = s.color;
      coverUrl = s.coverUrl;
    } else {
      color = kCoverColors[DateTime.now().millisecond % kCoverColors.length]
          .toARGB32();
    }
  }

  final DbService _db;
  final Story? original;
  bool get isEdit => original != null;

  StorySource source = StorySource.wattpad;
  String link = '';
  String title = '';
  String author = '';
  StoryStatus status = StoryStatus.toread;
  int read = 0;
  int? total;
  int rating = 0;
  List<String> genres = [];
  String notes = '';
  int color = 0xFF5B2A55;
  String coverUrl = ''; // cover image from the story page

  bool saving = false;
  String? error;

  // ------------------------------------------------ auto-fill from link

  /// True while the story details are being looked up online.
  bool lookingUp = false;

  /// Result message under the link, e.g. "Filled in from Wattpad".
  String? lookupMessage;
  bool lookupFailed = false;

  String _lastLookup = '';
  String _autoTitle = '';
  String _autoAuthor = '';

  /// Fills in the title, author, total chapters and genres from the
  /// pasted link. Only empty fields (or fields that were auto-filled
  /// before) are changed, so the reader's own typing is never lost.
  /// Returns true when something was filled in.
  Future<bool> autofill({bool force = false}) async {
    final l = link.trim();
    if (l.isEmpty || !linkCheck.ok || lookingUp) return false;
    if (!force && l == _lastLookup) return false;
    _lastLookup = l;
    lookingUp = true;
    lookupMessage = null;
    lookupFailed = false;
    notifyListeners();

    final info = await StoryLookupService.instance.lookup(l);
    lookingUp = false;
    if (link.trim() != l) {
      notifyListeners(); // link changed while loading; ignore this result
      return false;
    }
    if (info == null) {
      lookupFailed = true;
      lookupMessage =
          'Couldn\'t get the details from this link. Please type them in.';
      notifyListeners();
      return false;
    }
    final filled = <String>[];
    if (title.trim().isEmpty || title == _autoTitle) {
      title = info.title;
      _autoTitle = info.title;
      filled.add('title');
    }
    if (info.author.isNotEmpty &&
        (author.trim().isEmpty || author == _autoAuthor)) {
      author = info.author;
      _autoAuthor = info.author;
      filled.add('author');
    }
    if (info.totalChapters != null && total == null) {
      total = info.totalChapters;
      filled.add('chapters');
    }
    if (info.coverUrl.isNotEmpty && coverUrl.isEmpty) {
      coverUrl = info.coverUrl;
      filled.add('cover');
    }
    if (info.genres.isNotEmpty && genres.isEmpty) {
      genres = info.genres.take(maxGenres).toList();
      filled.add('genres');
    }
    final from = info.site.isEmpty ? 'the link' : info.site;
    lookupMessage = filled.isEmpty
        ? 'Found “${info.title}” on $from.'
        : 'Filled in the ${_joinWords(filled)} from $from. You can still edit them.';
    notifyListeners();
    return filled.isNotEmpty;
  }

  static String _joinWords(List<String> w) => w.length == 1
      ? w.first
      : '${w.sublist(0, w.length - 1).join(', ')} and ${w.last}';

  static const maxGenres = 3;

  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  void toggleGenre(String g) {
    if (genres.contains(g)) {
      genres.remove(g);
    } else if (genres.length < maxGenres) {
      genres.add(g);
    }
    notifyListeners();
  }

  bool get showChapters =>
      status == StoryStatus.reading || status == StoryStatus.dropped;
  bool get showRating => status == StoryStatus.finished;

  bool get chaptersBad => total != null && read > total!;

  LinkCheck get linkCheck {
    final v = link.trim();
    if (v.isEmpty) {
      return source.needsLink
          ? const LinkCheck(false,
              'Tip: in Wattpad, tap Share › Copy link, then tap Paste here.')
          : const LinkCheck(true, 'Optional. Add one if you also read it online.');
    }
    final uri = Uri.tryParse(v);
    if (uri == null ||
        !(uri.scheme == 'https' || uri.scheme == 'http') ||
        uri.host.isEmpty) {
      return const LinkCheck(
          false, 'This doesn\'t look like a link. It should start with https://',
          isError: true);
    }
    final host = uri.host.toLowerCase().replaceFirst(RegExp(r'^(www\.|m\.)'), '');
    final isWattpad = host == 'wattpad.com' ||
        host.endsWith('.wattpad.com') ||
        host == 'w.tt';
    if (source == StorySource.wattpad && !isWattpad) {
      return LinkCheck(false,
          'This link goes to $host, not Wattpad. Pick "Other site" or paste a Wattpad link.',
          isError: true);
    }
    if (uri.scheme == 'http') {
      return const LinkCheck(true,
          'This link is not secure (http). It will still open.');
    }
    return LinkCheck(true, 'Looks good! Opens $host.');
  }

  /// Why the Save button is off, or null if the form is ready.
  String? get blocker {
    if (title.trim().isEmpty) return 'Add a title to save.';
    if (!linkCheck.ok) {
      return link.trim().isEmpty ? 'Add the story link to save.' : 'Fix the link to save.';
    }
    if (chaptersBad) return 'Your chapter can\'t be higher than the total.';
    return null;
  }

  Story _build() => (original ??
          const Story(title: ''))
      .copyWith(
        source: source,
        link: link.trim(),
        title: title.trim(),
        author: author.trim(),
        status: status,
        read: status == StoryStatus.finished && total != null ? total : read,
        total: total,
        clearTotal: total == null,
        rating: showRating ? rating : 0,
        genres: genres,
        notes: notes.trim(),
        color: color,
        coverUrl: coverUrl,
      );

  /// Returns true when saved.
  Future<bool> save() async {
    if (blocker != null) return false;
    saving = true;
    error = null;
    notifyListeners();
    try {
      final s = _build();
      if (isEdit) {
        await _db.updateStory(s, before: original);
      } else {
        await _db.addStory(s);
      }
      return true;
    } catch (e) {
      error = friendlyError(e);
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
