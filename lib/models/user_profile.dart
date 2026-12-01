import 'package:cloud_firestore/cloud_firestore.dart';

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class UserProfile {
  final String uid;
  final String name;
  final String email;
  final String handle;
  final String city;
  final String bio;
  final String buddy;
  final int goal; // books this year
  final int streak;
  final int bestStreak;
  final String lastReadDay; // yyyy-mm-dd
  final List<String> readDays; // recent days with reading, yyyy-mm-dd

  const UserProfile({
    required this.uid,
    required this.name,
    this.email = '',
    this.handle = '',
    this.city = '',
    this.bio = '',
    this.buddy = 'nestie',
    this.goal = 12,
    this.streak = 0,
    this.bestStreak = 0,
    this.lastReadDay = '',
    this.readDays = const [],
  });

  String get firstName {
    final n = name.trim();
    if (n.isEmpty) return 'Reader';
    return n.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'BN';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  /// Streak still counts if the user read today or yesterday.
  int get currentStreak {
    final now = DateTime.now();
    final today = dayKey(now);
    final yesterday = dayKey(now.subtract(const Duration(days: 1)));
    if (lastReadDay == today || lastReadDay == yesterday) return streak;
    return 0;
  }

  factory UserProfile.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    return UserProfile(
      uid: doc.id,
      name: (m['name'] ?? '') as String,
      email: (m['email'] ?? '') as String,
      handle: (m['handle'] ?? '') as String,
      city: (m['city'] ?? '') as String,
      bio: (m['bio'] ?? '') as String,
      buddy: (m['buddy'] ?? 'nestie') as String,
      goal: (m['goal'] as num?)?.toInt() ?? 12,
      streak: (m['streak'] as num?)?.toInt() ?? 0,
      bestStreak: (m['bestStreak'] as num?)?.toInt() ?? 0,
      lastReadDay: (m['lastReadDay'] ?? '') as String,
      readDays: List<String>.from(m['readDays'] ?? const []),
    );
  }
}
