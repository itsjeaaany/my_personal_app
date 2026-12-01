import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:my_personal_app/models/report.dart';
import 'package:my_personal_app/models/user_profile.dart';
import 'package:my_personal_app/services/auth_service.dart';
import 'package:my_personal_app/services/db_service.dart';

/// The user's profile, reading goal, streak, buddy and reports.
class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({DbService? db}) : _db = db ?? DbService.instance {
    _profileSub = _db.profile().listen((p) {
      profile = p;
      loading = false;
      notifyListeners();
    }, onError: (Object e) {
      loading = false;
      error = friendlyError(e);
      notifyListeners();
    });
    _reportsSub = _db.reports().listen((list) {
      reports = list;
      notifyListeners();
    }, onError: (_) {});
  }

  final DbService _db;
  late final StreamSubscription<UserProfile?> _profileSub;
  late final StreamSubscription<List<Report>> _reportsSub;

  UserProfile? profile;
  List<Report> reports = [];
  bool loading = true;
  String? error;

  @override
  void dispose() {
    _profileSub.cancel();
    _reportsSub.cancel();
    super.dispose();
  }

  // Safe getters while the profile is still loading
  String get name =>
      profile?.name.isNotEmpty == true
          ? profile!.name
          : (FirebaseAuth.instance.currentUser?.displayName ?? 'Reader');
  String get firstName => name.trim().split(RegExp(r'\s+')).first;
  String get initials => (profile ?? UserProfile(uid: '', name: name)).initials;
  String get buddy => profile?.buddy ?? 'nestie';
  int get goal => profile?.goal ?? 12;
  int get streak => profile?.currentStreak ?? 0;
  int get bestStreak => profile?.bestStreak ?? 0;
  List<String> get readDays => profile?.readDays ?? const [];

  String greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }

  String buddyTip() {
    if (streak >= 2) return '$streak days in a row! Keep your streak going.';
    if (streak == 1) return 'You read today. Come back tomorrow for a streak!';
    return 'Read a chapter today to start your streak!';
  }

  Future<String?> _try(Future<void> Function() job) async {
    try {
      await job();
      return null;
    } catch (e) {
      return friendlyError(e);
    }
  }

  Future<String?> saveProfile({
    required String name,
    required String handle,
    required String city,
    required String bio,
  }) =>
      _try(() async {
        var h = handle.trim();
        if (h.isNotEmpty && !h.startsWith('@')) h = '@$h';
        await _db.updateProfile({
          'name': name.trim(),
          'handle': h,
          'city': city.trim(),
          'bio': bio.trim(),
        });
        await FirebaseAuth.instance.currentUser?.updateDisplayName(name.trim());
      });

  Future<String?> setBuddy(String id) =>
      _try(() => _db.updateProfile({'buddy': id}));

  Future<String?> setGoal(int goal) =>
      _try(() => _db.updateProfile({'goal': goal}));

  Future<String?> sendReport(Report r) => _try(() => _db.addReport(r));

  Future<String> exportMyData() => _db.exportMyData();
}
