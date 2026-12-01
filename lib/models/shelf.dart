import 'package:cloud_firestore/cloud_firestore.dart';

import '../theme/app_colors.dart';

class Shelf {
  final String id;
  final String name;
  final String desc;
  final int colorIndex;
  final DateTime? createdAt;

  const Shelf({
    this.id = '',
    required this.name,
    this.desc = '',
    this.colorIndex = 0,
    this.createdAt,
  });

  ShelfColor get palette =>
      kShelfColors[colorIndex.clamp(0, kShelfColors.length - 1)];

  factory Shelf.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    final ts = m['createdAt'];
    return Shelf(
      id: doc.id,
      name: (m['name'] ?? '') as String,
      desc: (m['desc'] ?? '') as String,
      colorIndex: (m['colorIndex'] as num?)?.toInt() ?? 0,
      createdAt: ts is Timestamp ? ts.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name.trim(),
        'desc': desc.trim(),
        'colorIndex': colorIndex,
      };
}
