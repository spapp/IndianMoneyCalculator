import 'package:flutter/material.dart';

/// A paper colour and the ink printed on it.
@immutable
class NotePair {
  const NotePair({required this.paper, required this.ink});

  final Color paper;
  final Color ink;

  static NotePair lerp(NotePair a, NotePair b, double t) => NotePair(
    paper: Color.lerp(a.paper, b.paper, t)!,
    ink: Color.lerp(a.ink, b.ink, t)!,
  );
}

/// One colour pair per calculator category. The hues follow the current
/// rupee notes: lavender ₹100, blue ₹50, green-yellow ₹20, amber ₹200 and
/// brown ₹10. Ink on paper is at least 4.5:1 (see note_colors_test.dart).
@immutable
class NoteColors extends ThemeExtension<NoteColors> {
  const NoteColors({
    required this.lavender,
    required this.blue,
    required this.green,
    required this.amber,
    required this.brown,
  });

  static const light = NoteColors(
    lavender: NotePair(paper: Color(0xFFDCD6EE), ink: Color(0xFF3B2C6B)),
    blue: NotePair(paper: Color(0xFFC6E3EE), ink: Color(0xFF0B4560)),
    green: NotePair(paper: Color(0xFFDDE7B0), ink: Color(0xFF3C4A0C)),
    amber: NotePair(paper: Color(0xFFF6DCA6), ink: Color(0xFF5E3B00)),
    brown: NotePair(paper: Color(0xFFEBCFC0), ink: Color(0xFF5F2A14)),
  );

  static const dark = NoteColors(
    lavender: NotePair(paper: Color(0xFF2C2640), ink: Color(0xFFCFC3F5)),
    blue: NotePair(paper: Color(0xFF143341), ink: Color(0xFFA5DCF2)),
    green: NotePair(paper: Color(0xFF2C3315), ink: Color(0xFFD3E38F)),
    amber: NotePair(paper: Color(0xFF3D2E12), ink: Color(0xFFF5CD7E)),
    brown: NotePair(paper: Color(0xFF3C251B), ink: Color(0xFFF0BDA3)),
  );

  final NotePair lavender;
  final NotePair blue;
  final NotePair green;
  final NotePair amber;
  final NotePair brown;

  List<NotePair> get all => [lavender, blue, green, amber, brown];

  @override
  NoteColors copyWith({
    NotePair? lavender,
    NotePair? blue,
    NotePair? green,
    NotePair? amber,
    NotePair? brown,
  }) => NoteColors(
    lavender: lavender ?? this.lavender,
    blue: blue ?? this.blue,
    green: green ?? this.green,
    amber: amber ?? this.amber,
    brown: brown ?? this.brown,
  );

  @override
  NoteColors lerp(NoteColors? other, double t) {
    if (other == null) return this;
    return NoteColors(
      lavender: NotePair.lerp(lavender, other.lavender, t),
      blue: NotePair.lerp(blue, other.blue, t),
      green: NotePair.lerp(green, other.green, t),
      amber: NotePair.lerp(amber, other.amber, t),
      brown: NotePair.lerp(brown, other.brown, t),
    );
  }
}
