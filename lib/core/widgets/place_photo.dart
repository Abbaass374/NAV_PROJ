import 'package:flutter/material.dart';

/// Header and thumbnail artwork for a place.
///
/// The Figma screens use building photographs. Until real photos are added
/// to the campus data, this paints a soft illustrated facade in the same
/// spot, tinted per place so different buildings are easy to tell apart.
class PlacePhoto extends StatelessWidget {
  const PlacePhoto({super.key, required this.seed, this.borderRadius});

  /// Usually the place code; picks the tint and window layout.
  final String seed;
  final BorderRadius? borderRadius;

  static const _palettes = [
    (Color(0xFFC9D8E6), Color(0xFFE9EEF2), Color(0xFFB8A58C)), // stone
    (Color(0xFFCFDCE8), Color(0xFFEEF1F4), Color(0xFF9FA9B3)), // concrete
    (Color(0xFFD3E0E9), Color(0xFFF1F2EE), Color(0xFFC49A7A)), // brick
    (Color(0xFFC7D6E4), Color(0xFFEDF0F3), Color(0xFFA7B49E)), // sage
  ];

  @override
  Widget build(BuildContext context) {
    final hash = seed.codeUnits.fold<int>(
      7,
      (h, c) => (h * 31 + c) & 0x7fffffff,
    );
    final palette = _palettes[hash % _palettes.length];
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: CustomPaint(
        painter: _FacadePainter(
          sky: palette.$1,
          haze: palette.$2,
          wall: palette.$3,
          columns: 5 + hash % 3,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _FacadePainter extends CustomPainter {
  _FacadePainter({
    required this.sky,
    required this.haze,
    required this.wall,
    required this.columns,
  });

  final Color sky;
  final Color haze;
  final Color wall;
  final int columns;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [sky, haze],
        ).createShader(rect),
    );

    // Building block
    final top = size.height * 0.28;
    final ground = size.height * 0.9;
    final left = size.width * 0.06;
    final right = size.width * 0.94;
    final body = Rect.fromLTRB(left, top, right, ground);
    canvas.drawRect(body, Paint()..color = wall);
    // Roof line
    canvas.drawRect(
      Rect.fromLTRB(
        left - size.width * 0.02,
        top - size.height * 0.05,
        right + size.width * 0.02,
        top,
      ),
      Paint()..color = Color.lerp(wall, Colors.white, 0.35)!,
    );

    // Windows
    final glass = Paint()..color = const Color(0xFF5F7C96);
    final frame = Paint()..color = Color.lerp(wall, Colors.white, 0.55)!;
    final colW = body.width / columns;
    for (var c = 0; c < columns; c++) {
      for (var r = 0; r < 2; r++) {
        final x = body.left + colW * c + colW * 0.18;
        final y = top + body.height * (0.12 + r * 0.42);
        final win = Rect.fromLTWH(x, y, colW * 0.64, body.height * 0.3);
        canvas.drawRect(win.inflate(1.5), frame);
        canvas.drawRect(win, glass);
      }
      // Pillars
      canvas.drawRect(
        Rect.fromLTWH(body.left + colW * c - 1.5, top, 3, body.height),
        frame,
      );
    }

    // Ground and shrubs
    canvas.drawRect(
      Rect.fromLTRB(0, ground, size.width, size.height),
      Paint()..color = const Color(0xFFB9C3B4),
    );
    final shrub = Paint()..color = const Color(0xFF7F9A78);
    for (var i = 0; i < 9; i++) {
      final cx = size.width * (i + 0.5) / 9;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, ground),
          width: size.width * 0.09,
          height: size.height * 0.08,
        ),
        shrub,
      );
    }
  }

  @override
  bool shouldRepaint(_FacadePainter old) =>
      old.sky != sky || old.wall != wall || old.columns != columns;
}
