import 'package:flutter/material.dart';

/// BookNest color palette, taken from the prototype.
/// Use `context.c.bg`, `context.c.text`, etc. so screens follow light/dark mode.
class BN {
  final Color bg;
  final Color card;
  final Color border;
  final Color text;
  final Color sub;
  final Color accent; // links and highlighted text
  final Color tint; // soft plum background
  final Color track; // empty part of progress bars
  final Color bar; // filled part of progress bars
  final Color goalBg; // dark goal card

  const BN({
    required this.bg,
    required this.card,
    required this.border,
    required this.text,
    required this.sub,
    required this.accent,
    required this.tint,
    required this.track,
    required this.bar,
    required this.goalBg,
  });

  // Brand colors (same in light and dark)
  static const plum = Color(0xFF5B2A55);
  static const plumDark = Color(0xFF3A1535);
  static const amber = Color(0xFFE9A23B);
  static const amberDark = Color(0xFFB9741D);
  static const cream = Color(0xFFFBF6EE);
  static const danger = Color(0xFFB42318);
  static const dangerBg = Color(0xFFFDE8E7);
  static const success = Color(0xFF1F5C3A);
  static const successBg = Color(0xFFDDF0E3);

  static const light = BN(
    bg: Color(0xFFFBF6EE),
    card: Color(0xFFFFFFFF),
    border: Color(0xFFE8DCCF),
    text: Color(0xFF2B1F2A),
    sub: Color(0xFF6B5D6A),
    accent: Color(0xFF5B2A55),
    tint: Color(0xFFF1E4EE),
    track: Color(0xFFF1E4EE),
    bar: Color(0xFF5B2A55),
    goalBg: Color(0xFF3A1535),
  );

  static const dark = BN(
    bg: Color(0xFF1C1520),
    card: Color(0xFF2A2130),
    border: Color(0xFF3D3242),
    text: Color(0xFFF3ECF2),
    sub: Color(0xFFB9AEBA),
    accent: Color(0xFFE6C9E0),
    tint: Color(0xFF3A2A3D),
    track: Color(0xFF3D3242),
    bar: Color(0xFFD9A8CF),
    goalBg: Color(0xFF4A2347),
  );
}

extension BNContext on BuildContext {
  BN get c => Theme.of(this).brightness == Brightness.dark ? BN.dark : BN.light;
}

/// Cover colors a user can pick for a story.
const List<Color> kCoverColors = [
  Color(0xFF5B2A55),
  Color(0xFF2F7D4F),
  Color(0xFF7A5230),
  Color(0xFFC9572E),
  Color(0xFF3B5B8C),
  Color(0xFF2F5D50),
  Color(0xFF6E4E9E),
  Color(0xFF8C2F39),
];

/// Shelf colors: (name, main color, soft tint)
class ShelfColor {
  final String name;
  final Color color;
  final Color tint;
  const ShelfColor(this.name, this.color, this.tint);
}

const List<ShelfColor> kShelfColors = [
  ShelfColor('Plum', Color(0xFF5B2A55), Color(0xFFF1E4EE)),
  ShelfColor('Amber', Color(0xFFB9741D), Color(0xFFFCEFD9)),
  ShelfColor('Green', Color(0xFF2F7D4F), Color(0xFFE3F0E7)),
  ShelfColor('Blue', Color(0xFF3B5B8C), Color(0xFFE3EAF5)),
  ShelfColor('Rust', Color(0xFFC9572E), Color(0xFFFBE7DE)),
  ShelfColor('Gray', Color(0xFF5E5466), Color(0xFFECE8EC)),
];
