import 'package:cloud_firestore/cloud_firestore.dart';

class Report {
  final String id;
  final String type; // 'problem' or 'feedback'
  final String category;
  final String message;
  final String status; // 'received', 'in_progress', 'fixed'
  final DateTime? createdAt;

  const Report({
    this.id = '',
    required this.type,
    required this.category,
    required this.message,
    this.status = 'received',
    this.createdAt,
  });

  String get statusLabel => switch (status) {
        'in_progress' => 'Looking into it',
        'fixed' => 'Fixed',
        _ => 'Received',
      };

  factory Report.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    final ts = m['createdAt'];
    return Report(
      id: doc.id,
      type: (m['type'] ?? 'problem') as String,
      category: (m['category'] ?? '') as String,
      message: (m['message'] ?? '') as String,
      status: (m['status'] ?? 'received') as String,
      createdAt: ts is Timestamp ? ts.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'type': type,
        'category': category,
        'message': message.trim(),
        'status': status,
      };
}
