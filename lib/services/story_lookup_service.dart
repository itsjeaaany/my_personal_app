import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/story.dart';

/// Details found online for a pasted story link.
class StoryInfo {
  final String title;
  final String author;
  final int? totalChapters;
  final List<String> genres; // only names from kGenres
  final String coverUrl; // cover image of the story, if any
  final String site; // e.g. "Wattpad"

  const StoryInfo({
    required this.title,
    this.author = '',
    this.totalChapters,
    this.genres = const [],
    this.coverUrl = '',
    this.site = '',
  });
}

/// Looks up the title, author and chapters of a story from its link.
///
/// Wattpad links use Wattpad's public story API. Other sites are read
/// from the page's preview tags (the same ones used when you share a
/// link in Messenger). Returns null when nothing could be found; the
/// user can still type the details by hand.
class StoryLookupService {
  StoryLookupService._();
  static final StoryLookupService instance = StoryLookupService._();

  static const _timeout = Duration(seconds: 10);
  static const _headers = {
    'User-Agent':
        'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Mobile Safari/537.36',
    'Accept-Language': 'en',
  };

  Future<StoryInfo?> lookup(String link) async {
    final uri = Uri.tryParse(link.trim());
    if (uri == null || uri.host.isEmpty) return null;
    try {
      if (_isWattpad(uri.host)) {
        final info = await _wattpad(uri);
        if (info != null) return info;
      }
      return await _fromPage(uri);
    } catch (_) {
      return null; // no internet, blocked, or page changed
    }
  }

  static bool _isWattpad(String host) {
    final h = host.toLowerCase();
    return h == 'w.tt' || h == 'wattpad.com' || h.endsWith('.wattpad.com');
  }

  // ------------------------------------------------------------- Wattpad

  Future<StoryInfo?> _wattpad(Uri uri) async {
    // Story page:   wattpad.com/story/123456789-the-title
    // Chapter page: wattpad.com/987654321-chapter-title
    final path = uri.path;
    var storyId = RegExp(r'/story/(\d+)').firstMatch(path)?.group(1);
    if (storyId == null) {
      final partId = RegExp(r'^/(\d+)(?:-|/|$)').firstMatch(path)?.group(1);
      if (partId != null) storyId = await _storyIdFromPart(partId);
    }
    if (storyId == null) return null;
    final api = Uri.https('www.wattpad.com', '/api/v3/stories/$storyId', {
      'fields':
          'id,title,user(name,username),numParts,tags,categories,language(id,name),cover,completed',
    });
    final res = await http.get(api, headers: _headers).timeout(_timeout);
    if (res.statusCode != 200) return null;
    final m = jsonDecode(res.body) as Map<String, dynamic>;
    final title = (m['title'] ?? '').toString().trim();
    if (title.isEmpty) return null;
    final user = (m['user'] as Map?) ?? {};
    final name = (user['name'] ?? '').toString().trim();
    final username = (user['username'] ?? '').toString().trim();
    final parts = (m['numParts'] as num?)?.toInt();
    final tags = [for (final t in (m['tags'] as List? ?? const [])) '$t'];
    // Wattpad's own category numbers (more reliable than the tags).
    final cats = [
      for (final c in (m['categories'] as List? ?? const []))
        if (c is num) _wattpadCategories[c.toInt()]
    ].whereType<String>().toList();
    final lang = ((m['language'] as Map?)?['name'] ?? '').toString().toLowerCase();
    if (lang == 'filipino' || lang == 'tagalog') cats.add('Taglish');
    final genres = <String>[];
    for (final g in [...cats, ...matchGenres(tags)]) {
      if (!genres.contains(g)) genres.add(g);
    }
    return StoryInfo(
      title: title,
      // Wattpad username, e.g. @4reuminct (falls back to the display name).
      author: username.isNotEmpty ? '@$username' : name,
      totalChapters: parts == null || parts == 0 ? null : parts,
      genres: genres.take(3).toList(),
      coverUrl: (m['cover'] ?? '').toString(),
      site: 'Wattpad',
    );
  }

  Future<String?> _storyIdFromPart(String partId) async {
    final api = Uri.https('www.wattpad.com', '/api/v3/story_parts/$partId',
        {'fields': 'groupId'});
    final res = await http.get(api, headers: _headers).timeout(_timeout);
    if (res.statusCode != 200) return null;
    final m = jsonDecode(res.body) as Map<String, dynamic>;
    final id = m['groupId'];
    return id == null ? null : '$id';
  }

  // ---------------------------------------------------------- other sites

  Future<StoryInfo?> _fromPage(Uri uri) async {
    final res = await http.get(uri, headers: _headers).timeout(_timeout);
    if (res.statusCode != 200) return null;
    final html = res.body;

    // A short link (w.tt) leads to a Wattpad page: try the API with it.
    final ogUrl = _meta(html, 'og:url');
    if (ogUrl != null && _isWattpad(uri.host)) {
      final u = Uri.tryParse(ogUrl);
      if (u != null && u.path != uri.path) {
        final info = await _wattpad(u);
        if (info != null) return info;
      }
    }

    var title = _meta(html, 'og:title') ??
        _meta(html, 'twitter:title') ??
        RegExp(r'<title[^>]*>([^<]+)</title>', caseSensitive: false)
            .firstMatch(html)
            ?.group(1);
    if (title == null) return null;
    title = _clean(title);
    var author = _meta(html, 'author') ??
        _meta(html, 'book:author') ??
        _meta(html, 'article:author') ??
        '';
    author = _clean(author);
    if (author.startsWith('http')) author = ''; // a profile link, not a name

    // "Title - Author - Wattpad" / "Title | Site" → keep only the title.
    final site = _clean(_meta(html, 'og:site_name') ?? '');
    final pieces = title.split(RegExp(r'\s+[|\-–—]\s+'));
    if (pieces.length > 1) {
      final last = pieces.last.toLowerCase();
      if ((site.isNotEmpty && last == site.toLowerCase()) || last == 'wattpad') {
        pieces.removeLast();
      }
      if (pieces.length == 2 && author.isEmpty) author = pieces.removeLast();
      title = pieces.join(' - ');
    }
    if (title.isEmpty) return null;
    final keywords = (_meta(html, 'keywords') ?? '').split(',');
    final image = _meta(html, 'og:image') ?? '';
    return StoryInfo(
      title: title,
      author: author,
      genres: matchGenres(keywords),
      coverUrl: image.startsWith('https://') ? image : '',
      site: site,
    );
  }

  /// Reads <meta property="og:title" content="..."> (any attribute order).
  static String? _meta(String html, String key) {
    final k = RegExp.escape(key);
    final a = RegExp(
        '<meta[^>]+(?:property|name)=["\']$k["\'][^>]*content=["\']([^"\']*)["\']',
        caseSensitive: false);
    final b = RegExp(
        '<meta[^>]+content=["\']([^"\']*)["\'][^>]*(?:property|name)=["\']$k["\']',
        caseSensitive: false);
    final v = (a.firstMatch(html) ?? b.firstMatch(html))?.group(1)?.trim();
    return v == null || v.isEmpty ? null : v;
  }

  static String _clean(String s) => s
      .replaceAll('&amp;', '&')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&#x27;', "'")
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&nbsp;', ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  /// Wattpad category numbers → BookNest genres.
  static const Map<int, String> _wattpadCategories = {
    1: 'Teen Fiction',
    2: 'Poetry',
    3: 'Fantasy',
    4: 'Romance',
    5: 'Sci-Fi',
    7: 'Comedy', // Humor
    8: 'Mystery', // Mystery / Thriller
    9: 'Horror',
    10: 'Classic',
    12: 'Fantasy', // Paranormal
    16: 'Non-fiction',
    18: 'Fantasy', // Vampire
    21: 'Drama', // General Fiction
    22: 'Fantasy', // Werewolf
    23: 'Romance', // Chick Lit
  };

  /// Turns site tags like "teenfiction", "lovestory", "scifi" into
  /// BookNest genres (at most 3).
  static List<String> matchGenres(List<String> tags) {
    const words = {
      'Romance': ['romance', 'love', 'romcom', 'kilig', 'enemiestolovers', 'bl', 'boyslove', 'gl'],
      'Drama': ['drama', 'angst', 'family', 'tragedy', 'heartbreak', 'generalfiction'],
      'Comedy': ['comedy', 'humor', 'funny', 'romcom'],
      'Horror': ['horror', 'scary', 'ghost'],
      'Mystery': ['mystery', 'thriller', 'detective', 'suspense', 'crime', 'mafia'],
      'Fantasy': ['fantasy', 'magic', 'vampire', 'werewolf', 'paranormal', 'supernatural', 'mythology'],
      'Sci-Fi': ['scifi', 'sciencefiction', 'sci-fi', 'dystopia'],
      'Teen Fiction': ['teenfiction', 'teen', 'highschool', 'campus', 'school', 'youngadult', 'ya'],
      'Classic': ['classic'],
      'Taglish': ['taglish', 'tagalog', 'filipino', 'pinoy'],
      'Non-fiction': ['nonfiction', 'non-fiction', 'biography'],
      'Poetry': ['poetry', 'poem', 'poems', 'tula'],
    };
    final clean = [
      for (final t in tags) t.toLowerCase().replaceAll(RegExp(r'[\s_#]'), '')
    ];
    final out = <String>[];
    for (final g in kGenres) {
      final keys = words[g] ?? const <String>[];
      if (clean.any((t) => keys.any((k) => t == k || t.contains(k)))) {
        out.add(g);
      }
      if (out.length == 3) break;
    }
    return out;
  }
}
