import 'package:cloud_firestore/cloud_firestore.dart';

/// A problem report or a piece of feedback sent by a reader.
///
/// Saved at users/{uid}/reports/{id}. The admin reads all of them with a
/// collection-group query and can change [status] and [adminReply].
class Report {
  final String id;
  final String type; // 'problem' or 'feedback'
  final String category;
  final String message;
  final String status; // 'received', 'in_progress', 'fixed'
  final DateTime? createdAt;

  // Who sent it (filled in automatically when sending).
  final String userId;
  final String userName;
  final String userEmail;
  final String appVersion;

  // Set by the admin.
  final String adminReply;
  final DateTime? updatedAt;

  /// Full Firestore path, used by the admin to update the right report.
  final String path;

  const Report({
    this.id = '',
    required this.type,
    required this.category,
    required this.message,
    this.status = 'received',
    this.createdAt,
    this.userId = '',
    this.userName = '',
    this.userEmail = '',
    this.appVersion = '',
    this.adminReply = '',
    this.updatedAt,
    this.path = '',
  });

  bool get isProblem => type == 'problem';
  bool get isNew => status == 'received';

  static const statuses = ['received', 'in_progress', 'fixed'];

  /// Label for a status. Feedback uses softer words than problems.
  static String labelFor(String status, {bool problem = true}) =>
      switch (status) {
        'in_progress' => problem ? 'In review' : 'Seen by the team',
        'fixed' => problem ? 'Fixed' : 'Done',
        _ => problem ? 'Sent' : 'Received',
      };

  String get statusLabel => labelFor(status, problem: isProblem);

  factory Report.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    DateTime? date(dynamic v) => v is Timestamp ? v.toDate() : null;
    return Report(
      id: doc.id,
      type: (m['type'] ?? 'problem') as String,
      category: (m['category'] ?? '') as String,
      message: (m['message'] ?? '') as String,
      status: (m['status'] ?? 'received') as String,
      createdAt: date(m['createdAt']),
      // Older reports have no userId: it is the parent user document.
      userId: (m['userId'] ?? doc.reference.parent.parent?.id ?? '') as String,
      userName: (m['userName'] ?? '') as String,
      userEmail: (m['userEmail'] ?? '') as String,
      appVersion: (m['appVersion'] ?? '') as String,
      adminReply: (m['adminReply'] ?? '') as String,
      updatedAt: date(m['updatedAt']),
      path: doc.reference.path,
    );
  }

  Map<String, dynamic> toMap() => {
        'type': type,
        'category': category,
        'message': message.trim(),
        'status': status,
      };
}
