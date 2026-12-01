import 'package:flutter/material.dart';

import 'package:my_personal_app/theme/app_colors.dart';

class BuddyInfo {
  final String id;
  final String name;
  final String desc;
  final Color color;
  final Color belly;
  const BuddyInfo(this.id, this.name, this.desc, this.color, this.belly);
}

const List<BuddyInfo> kBuddies = [
  BuddyInfo('nestie', 'Nestie', 'A cozy little bird who loves bedtime stories.',
      Color(0xFFE9A23B), Color(0xFFF6D8A2)),
  BuddyInfo('hoot', 'Hoot', 'A wise owl who never forgets a chapter.',
      Color(0xFF7A5230), Color(0xFFD9BFA0)),
  BuddyInfo('wiggle', 'Wiggle', 'A bookworm who eats plot twists for breakfast.',
      Color(0xFF6FAE5B), Color(0xFFCDE8BE)),
  BuddyInfo('mochi', 'Mochi', 'A sleepy cat who reads in sunny spots.',
      Color(0xFF8A7F96), Color(0xFFE2DCE8)),
  BuddyInfo('pip', 'Pip', 'A bouncy bunny who hops between genres.',
      Color(0xFFE8C9D9), Color(0xFFFFF4F9)),
];

BuddyInfo buddyInfo(String id) =>
    kBuddies.firstWhere((b) => b.id == id, orElse: () => kBuddies.first);

/// Draws the reading buddy.
class BuddyAvatar extends StatelessWidget {
  final String id;
  final double size;
  const BuddyAvatar({super.key, required this.id, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Your reading buddy, ${buddyInfo(id).name}',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _BuddyPainter(buddyInfo(id))),
      ),
    );
  }
}

/// Buddy with a speech bubble next to it.
class BuddySays extends StatelessWidget {
  final String buddy;
  final String text;
  final double size;
  const BuddySays(
      {super.key, required this.buddy, required this.text, this.size = 56});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      children: [
        BuddyAvatar(id: buddy, size: size),
        const SizedBox(width: 10),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              border: Border.all(color: c.border),
            ),
            child: Text(
              text,
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600, color: c.text),
            ),
          ),
        ),
      ],
    );
  }
}

class _BuddyPainter extends CustomPainter {
  final BuddyInfo info;
  _BuddyPainter(this.info);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final cx = s / 2;
    final cy = s * 0.58;
    final r = s * 0.36;
    final p = Paint()..isAntiAlias = true;
    const ink = Color(0xFF2B1F2A);
    const pink = Color(0xFFE9637E);

    // Ears, tufts and antennae (drawn behind the body)
    p.color = info.color;
    switch (info.id) {
      case 'hoot':
        for (final dir in [-1.0, 1.0]) {
          final path = Path()
            ..moveTo(cx + dir * r * 0.85, cy - r * 0.45)
            ..lineTo(cx + dir * r * 0.95, cy - r * 1.3)
            ..lineTo(cx + dir * r * 0.25, cy - r * 0.85)
            ..close();
          canvas.drawPath(path, p);
        }
        break;
      case 'mochi':
        for (final dir in [-1.0, 1.0]) {
          final outer = Path()
            ..moveTo(cx + dir * r * 0.95, cy - r * 0.3)
            ..lineTo(cx + dir * r * 0.8, cy - r * 1.3)
            ..lineTo(cx + dir * r * 0.15, cy - r * 0.9)
            ..close();
          p.color = info.color;
          canvas.drawPath(outer, p);
          final inner = Path()
            ..moveTo(cx + dir * r * 0.78, cy - r * 0.55)
            ..lineTo(cx + dir * r * 0.72, cy - r * 1.08)
            ..lineTo(cx + dir * r * 0.38, cy - r * 0.85)
            ..close();
          p.color = pink.withValues(alpha: 0.55);
          canvas.drawPath(inner, p);
        }
        break;
      case 'pip':
        for (final dir in [-1.0, 1.0]) {
          p.color = info.color;
          canvas.drawOval(
              Rect.fromCenter(
                  center: Offset(cx + dir * r * 0.42, cy - r * 1.15),
                  width: r * 0.5,
                  height: r * 1.25),
              p);
          p.color = pink.withValues(alpha: 0.45);
          canvas.drawOval(
              Rect.fromCenter(
                  center: Offset(cx + dir * r * 0.42, cy - r * 1.1),
                  width: r * 0.22,
                  height: r * 0.85),
              p);
        }
        break;
      case 'wiggle':
        final line = Paint()
          ..color = ink
          ..strokeWidth = s * 0.03
          ..strokeCap = StrokeCap.round;
        for (final dir in [-1.0, 1.0]) {
          final tip = Offset(cx + dir * r * 0.55, cy - r * 1.35);
          canvas.drawLine(Offset(cx + dir * r * 0.3, cy - r * 0.85), tip, line);
          p.color = info.color;
          canvas.drawCircle(tip, s * 0.05, p);
        }
        break;
      default: // nestie
        p.color = info.color;
        for (final dx in [-0.2, 0.0, 0.2]) {
          canvas.drawOval(
              Rect.fromCenter(
                  center: Offset(cx + dx * r, cy - r * 1.02),
                  width: r * 0.22,
                  height: r * 0.5),
              p);
        }
    }

    // Body
    p.color = info.color;
    canvas.drawCircle(Offset(cx, cy), r, p);

    // Belly
    p.color = info.belly;
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(cx, cy + r * 0.38),
            width: r * 1.15,
            height: r * 0.85),
        p);

    // Eyes
    final eyeR = info.id == 'hoot' ? r * 0.26 : r * 0.17;
    for (final dir in [-1.0, 1.0]) {
      final center = Offset(cx + dir * r * 0.38, cy - r * 0.15);
      p.color = Colors.white;
      canvas.drawCircle(center, eyeR, p);
      p.color = ink;
      canvas.drawCircle(center + Offset(0, eyeR * 0.1), eyeR * 0.58, p);
      p.color = Colors.white;
      canvas.drawCircle(
          center + Offset(-eyeR * 0.2, -eyeR * 0.15), eyeR * 0.2, p);
    }

    // Cheeks
    p.color = pink.withValues(alpha: 0.35);
    for (final dir in [-1.0, 1.0]) {
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(cx + dir * r * 0.62, cy + r * 0.15),
              width: r * 0.28,
              height: r * 0.16),
          p);
    }

    // Mouth or beak
    if (info.id == 'nestie' || info.id == 'hoot') {
      p.color = const Color(0xFFC9572E);
      final beak = Path()
        ..moveTo(cx - r * 0.13, cy + r * 0.08)
        ..lineTo(cx + r * 0.13, cy + r * 0.08)
        ..lineTo(cx, cy + r * 0.3)
        ..close();
      canvas.drawPath(beak, p);
    } else {
      final smile = Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.028
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
          Rect.fromCenter(
              center: Offset(cx, cy + r * 0.1), width: r * 0.36, height: r * 0.3),
          0.3,
          2.5,
          false,
          smile);
    }
  }

  @override
  bool shouldRepaint(covariant _BuddyPainter old) => old.info.id != info.id;
}

/// Lets the user pick a buddy. Used in onboarding and Profile.
class BuddyPicker extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onPick;
  const BuddyPicker({super.key, required this.selected, required this.onPick});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      children: [
        for (final b in kBuddies)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Semantics(
                selected: b.id == selected,
                button: true,
                label: 'Choose ${b.name}',
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => onPick(b.id),
                  child: Container(
                    height: 96,
                    decoration: BoxDecoration(
                      color: b.id == selected ? c.tint : c.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                          color: b.id == selected ? BN.plum : c.border,
                          width: 2),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        BuddyAvatar(id: b.id, size: 48),
                        const SizedBox(height: 4),
                        Text(b.name,
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
