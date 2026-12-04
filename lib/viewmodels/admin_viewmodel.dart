import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:my_personal_app/models/report.dart';
import 'package:my_personal_app/services/admin_service.dart';
import 'package:my_personal_app/services/auth_service.dart';

/// Data for the admin screens: all reports and feedback from readers.
class AdminViewModel extends ChangeNotifier {
  AdminViewModel({AdminService? service})
      : _service = service ?? AdminService.instance {
    _sub = _service.allReports().listen((list) {
      reports = list;
      loading = false;
      error = null;
      notifyListeners();
    }, onError: (Object e) {
      loading = false;
      error =
          'Could not load reports. Check that the Firestore rules for admins are published.';
      notifyListeners();
    });
    refreshReaders();
  }

  final AdminService _service;
  StreamSubscription<List<Report>>? _sub;

  List<Report> reports = [];
  bool loading = true;
  String? error;
  int? readers;

  List<Report> get problems => reports.where((r) => r.isProblem).toList();
  List<Report> get feedback => reports.where((r) => !r.isProblem).toList();

  int countProblems(String status) =>
      problems.where((r) => r.status == status).length;
  int get newFeedback => feedback.where((r) => r.isNew).length;

  /// Reports from this week.
  int get thisWeek {
    final since = DateTime.now().subtract(const Duration(days: 7));
    return reports
        .where((r) => r.createdAt == null || r.createdAt!.isAfter(since))
        .length;
  }

  /// Most reported problem categories, biggest first.
  List<MapEntry<String, int>> get topCategories {
    final m = <String, int>{};
    for (final r in problems) {
      m[r.category] = (m[r.category] ?? 0) + 1;
    }
    final list = m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return list.take(5).toList();
  }

  Future<void> refreshReaders() async {
    try {
      readers = await _service.readerCount();
    } catch (_) {
      readers = null;
    }
    notifyListeners();
  }

  /// Returns an error message, or null when saved.
  Future<String?> updateReport(Report r,
      {required String status, required String reply}) async {
    try {
      await _service.updateReport(r, status: status, reply: reply);
      return null;
    } catch (e) {
      return friendlyError(e);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
