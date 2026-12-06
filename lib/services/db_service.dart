import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/report.dart';
import '../models/shelf.dart';
import '../models/story.dart';
import '../models/user_profile.dart';

/// Steps a new reader goes through: consent, then Choose your Buddy.
enum AccountStep { consent, chooseBuddy, ready }

/// All Cloud Firestore reads and writes.
///
/// Data layout (each user only sees their own data):
///   users/{uid}                 profile, goal, streak
///   users/{uid}/stories/{id}    books and stories
///   users/{uid}/shelves/{id}    custom shelves
///   users/{uid}/reports/{id}    problem reports and feedback
class DbService {
  DbService._();
  static final DbService instance = DbService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get _uid {
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) throw StateError('Not logged in');
    return u.uid;
  }

  DocumentReference<Map<String, dynamic>> _userRef([String? uid]) =>
      _db.collection('users').doc(uid ?? _uid);
  CollectionReference<Map<String, dynamic>> get _stories =>
      _userRef().collection('stories');
  CollectionReference<Map<String, dynamic>> get _shelves =>
      _userRef().collection('shelves');
  CollectionReference<Map<String, dynamic>> get _reports =>
      _userRef().collection('reports');

  // ---------------------------------------------------------------- profile

  Future<void> createProfile(User user,
      {required String name, required String buddy}) {
    return _userRef(user.uid).set({
      'name': name.trim(),
      'email': user.email ?? '',
      'handle': '',
      'city': '',
      'bio': '',
      'buddy': buddy,
      'goal': 12,
      'streak': 0,
      'bestStreak': 0,
      'lastReadDay': '',
      'readDays': <String>[],
      'privacyConsentAt': FieldValue.serverTimestamp(),
      'needsBuddy': true, // new account: show Choose your Buddy once
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// For Google sign-in: make a profile only the first time.
  Future<void> ensureProfile(User user, {String buddy = 'nestie'}) async {
    final doc = await _userRef(user.uid).get();
    if (!doc.exists) {
      await createProfile(user,
          name: user.displayName ?? 'Reader', buddy: buddy);
    }
  }

  /// What a signed-in reader still has to do before using the app.
  /// (The consent time is a server timestamp, so check the key, not the value.)
  Stream<AccountStep> accountStep(String uid) =>
      _userRef(uid).snapshots().map((d) {
        final m = d.data();
        if (!d.exists || m == null || !m.containsKey('privacyConsentAt')) {
          return AccountStep.consent;
        }
        if (m['needsBuddy'] == true) return AccountStep.chooseBuddy;
        return AccountStep.ready;
      });

  /// Saves the Buddy picked by a new account.
  Future<void> chooseFirstBuddy(String buddy) =>
      _userRef().set({'buddy': buddy, 'needsBuddy': false}, SetOptions(merge: true));

  /// Makes the profile after the user agrees on the consent screen.
  Future<void> createProfileAfterConsent({required String buddy}) {
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) throw StateError('Not logged in');
    return createProfile(u,
        name: (u.displayName ?? '').trim().isEmpty ? 'Reader' : u.displayName!,
        buddy: buddy);
  }

  Stream<UserProfile?> profile() => _userRef()
      .snapshots()
      .map((d) => d.exists ? UserProfile.fromDoc(d) : null);

  Future<void> updateProfile(Map<String, dynamic> data) =>
      _userRef().set(data, SetOptions(merge: true));

  /// Call when the user reads (moves a chapter or finishes a story).
  Future<void> recordReadingToday() async {
    final ref = _userRef();
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final m = snap.data() ?? {};
      final now = DateTime.now();
      final today = dayKey(now);
      final yesterday = dayKey(now.subtract(const Duration(days: 1)));
      final last = (m['lastReadDay'] ?? '') as String;
      if (last == today) return;
      final oldStreak = (m['streak'] as num?)?.toInt() ?? 0;
      final best = (m['bestStreak'] as num?)?.toInt() ?? 0;
      final streak = last == yesterday ? oldStreak + 1 : 1;
      final days = List<String>.from(m['readDays'] ?? const [])..add(today);
      while (days.length > 60) {
        days.removeAt(0);
      }
      tx.set(
        ref,
        {
          'lastReadDay': today,
          'streak': streak,
          'bestStreak': streak > best ? streak : best,
          'readDays': days,
        },
        SetOptions(merge: true),
      );
    });
  }

  // ---------------------------------------------------------------- stories

  Stream<List<Story>> stories() => _stories.snapshots().map((q) {
        final list = q.docs.map(Story.fromDoc).toList();
        list.sort((a, b) => b.sortDate.compareTo(a.sortDate));
        return list;
      });

  Stream<Story?> story(String id) => _stories
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? Story.fromDoc(d) : null);

  Future<String> addStory(Story s) async {
    final data = s.toMap()
      ..['shelfIds'] = <String>[]
      ..['createdAt'] = FieldValue.serverTimestamp()
      ..['updatedAt'] = FieldValue.serverTimestamp();
    if (s.status == StoryStatus.finished) {
      data['finishedAt'] = FieldValue.serverTimestamp();
    }
    if (s.status == StoryStatus.reading && s.read > 0) {
      data['lastReadAt'] = FieldValue.serverTimestamp();
    }
    final ref = await _stories.add(data);
    return ref.id;
  }

  /// Saves edits. Pass [before] so finish dates and streaks update correctly.
  Future<void> updateStory(Story s, {Story? before}) async {
    final data = s.toMap()..['updatedAt'] = FieldValue.serverTimestamp();
    var didRead = false;
    if (s.status == StoryStatus.finished &&
        before?.status != StoryStatus.finished) {
      data['finishedAt'] = FieldValue.serverTimestamp();
      didRead = true;
    }
    if (s.status != StoryStatus.finished &&
        before?.status == StoryStatus.finished) {
      data['finishedAt'] = null;
    }
    if (before != null && s.read > before.read) {
      data['lastReadAt'] = FieldValue.serverTimestamp();
      didRead = true;
    }
    await _stories.doc(s.id).set(data, SetOptions(merge: true));
    if (didRead) await recordReadingToday();
  }

  Future<void> setStatus(Story s, StoryStatus status) =>
      updateStory(s.copyWith(status: status), before: s);

  Future<void> setProgress(Story s, int read) {
    var next = s.copyWith(read: read);
    // Reached the last chapter: mark as finished.
    if (s.total != null && read >= s.total! && s.status != StoryStatus.finished) {
      next = next.copyWith(status: StoryStatus.finished);
    } else if (s.status == StoryStatus.toread && read > 0) {
      next = next.copyWith(status: StoryStatus.reading);
    }
    return updateStory(next, before: s);
  }

  Future<void> setRating(Story s, int rating) =>
      _stories.doc(s.id).update({'rating': rating});

  Future<void> deleteStory(String id) => _stories.doc(id).delete();

  // ---------------------------------------------------------------- shelves

  Stream<List<Shelf>> shelves() => _shelves.snapshots().map((q) {
        final list = q.docs.map(Shelf.fromDoc).toList();
        list.sort((a, b) => (a.createdAt ?? DateTime.now())
            .compareTo(b.createdAt ?? DateTime.now()));
        return list;
      });

  Stream<Shelf?> shelf(String id) => _shelves
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? Shelf.fromDoc(d) : null);

  Future<String> addShelf(Shelf s) async {
    final ref = await _shelves.add(
        s.toMap()..['createdAt'] = FieldValue.serverTimestamp());
    return ref.id;
  }

  Future<void> updateShelf(Shelf s) => _shelves.doc(s.id).update(s.toMap());

  /// Deletes the shelf only. Stories stay in the library.
  Future<void> deleteShelf(String shelfId) async {
    final inShelf =
        await _stories.where('shelfIds', arrayContains: shelfId).get();
    final batch = _db.batch();
    for (final d in inShelf.docs) {
      batch.update(d.reference, {
        'shelfIds': FieldValue.arrayRemove([shelfId])
      });
    }
    batch.delete(_shelves.doc(shelfId));
    await batch.commit();
  }

  Future<void> setInShelf(String storyId, String shelfId, bool inShelf) {
    return _stories.doc(storyId).update({
      'shelfIds': inShelf
          ? FieldValue.arrayUnion([shelfId])
          : FieldValue.arrayRemove([shelfId]),
    });
  }

  // ---------------------------------------------------------------- reports

  Stream<List<Report>> reports() => _reports.snapshots().map((q) {
        final list = q.docs.map(Report.fromDoc).toList();
        list.sort((a, b) => (b.createdAt ?? DateTime.now())
            .compareTo(a.createdAt ?? DateTime.now()));
        return list;
      });

  /// Saves the report with the sender's name and email so the admin
  /// knows who sent it and can reply.
  Future<void> addReport(Report r) async {
    final user = FirebaseAuth.instance.currentUser;
    final profile = await _userRef().get();
    final name = (profile.data()?['name'] ?? user?.displayName ?? '') as String;
    await _reports.add(r.toMap()
      ..['userId'] = _uid
      ..['userName'] = name
      ..['userEmail'] = user?.email ?? ''
      ..['adminReply'] = ''
      ..['createdAt'] = FieldValue.serverTimestamp()
      ..['appVersion'] = '1.0.0');
  }

  // ---------------------------------------------------------- privacy tools

  /// All of the user's data as readable JSON (Data Privacy Act: right to access).
  Future<String> exportMyData() async {
    String conv(dynamic v) => v is Timestamp ? v.toDate().toIso8601String() : '$v';
    Map<String, dynamic> clean(Map<String, dynamic> m) => m.map((k, v) =>
        MapEntry(k, v is Timestamp ? conv(v) : v));

    final profile = await _userRef().get();
    final stories = await _stories.get();
    final shelves = await _shelves.get();
    final reports = await _reports.get();
    final data = {
      'exportedAt': DateTime.now().toIso8601String(),
      'profile': clean(profile.data() ?? {}),
      'stories': stories.docs.map((d) => clean(d.data())).toList(),
      'shelves': shelves.docs.map((d) => clean(d.data())).toList(),
      'reports': reports.docs.map((d) => clean(d.data())).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  /// Deletes every document that belongs to the user.
  Future<void> deleteAllMyData() async {
    for (final col in [_stories, _shelves, _reports]) {
      final snap = await col.get();
      var batch = _db.batch();
      var count = 0;
      for (final d in snap.docs) {
        batch.delete(d.reference);
        count++;
        if (count == 400) {
          await batch.commit();
          batch = _db.batch();
          count = 0;
        }
      }
      await batch.commit();
    }
    await _userRef().delete();
  }
}
