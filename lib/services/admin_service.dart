import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/report.dart';

/// Firestore access for the Developer / Admin account.
///
/// An account is an admin when a document admins/{uid} exists.
/// That document can only be made in the Firebase console, so readers
/// can never turn themselves into admins (see firestore.rules).
class AdminService {
  AdminService._();
  static final AdminService instance = AdminService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<bool> isAdmin(String uid) async {
    try {
      final doc = await _db.collection('admins').doc(uid).get();
      return doc.exists;
    } catch (_) {
      return false; // no permission or offline: treat as a reader
    }
  }

  /// Every report and feedback from every reader, newest first.
  Stream<List<Report>> allReports() =>
      _db.collectionGroup('reports').snapshots().map((q) {
        final list = q.docs.map(Report.fromDoc).toList();
        list.sort((a, b) => (b.createdAt ?? DateTime.now())
            .compareTo(a.createdAt ?? DateTime.now()));
        return list;
      });

  /// Number of reader accounts.
  Future<int> readerCount() async {
    final snap = await _db.collection('users').count().get();
    return snap.count ?? 0;
  }

  /// Changes the status and the reply the reader sees in My reports.
  Future<void> updateReport(Report r,
      {required String status, required String reply}) {
    return _db.doc(r.path).update({
      'status': status,
      'adminReply': reply.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
