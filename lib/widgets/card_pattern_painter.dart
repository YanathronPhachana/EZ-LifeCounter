import 'dart:math' as math;
import 'package:flutter/material.dart';

class CardPatternOption {
  final String id;
  final String label;
  final String category; // 'geometric' or 'tcg'

  const CardPatternOption({
    required this.id,
    required this.label,
    required this.category,
  });
}

class CardPatterns {
  static const String none = 'none';
  static const String stripes = 'stripes';
  static const String hex = 'hex';
  static const String diamond = 'diamond';
  static const String waves = 'waves';
  static const String dots = 'dots';
  static const String starburst = 'starburst';
  static const String magicCircle = 'magic_circle';
  static const String cyberBolt = 'cyber_bolt';

  static const List<CardPatternOption> all = [
    CardPatternOption(id: none, label: 'ไม่มีลาย', category: 'geometric'),
    CardPatternOption(id: stripes, label: 'เส้นทแยง', category: 'geometric'),
    CardPatternOption(id: hex, label: 'รังผึ้ง', category: 'geometric'),
    CardPatternOption(id: diamond, label: 'ตารางเพชร', category: 'geometric'),
    CardPatternOption(id: waves, label: 'คลื่นน้ำ', category: 'geometric'),
    CardPatternOption(id: dots, label: 'จุดดอท', category: 'geometric'),
    CardPatternOption(id: starburst, label: 'รัศมีพลัง', category: 'tcg'),
    CardPatternOption(id: magicCircle, label: 'วงเวทมนตร์', category: 'tcg'),
    CardPatternOption(id: cyberBolt, label: 'สายฟ้า/ไซเบอร์', category: 'tcg'),
  ];

  static String labelOf(String id) {
    for (final item in all) {
      if (item.id == id) return item.label;
    }
    return 'ไม่มีลาย';
  }
}

/// Curated Pastel, Earth-Tone, and Classic palettes.
class PlayerPalettes {
  static const List<Color> pastel = [
    Color(0xFFF4A7B9), // Sakura Pink
    Color(0xFFF7B79C), // Peach Blossom
    Color(0xFFF3D186), // Buttercream
    Color(0xFF9BD3B5), // Matcha Mint
    Color(0xFF8EC9CE), // Aqua Foam
    Color(0xFF93C6E7), // Sky Mist
    Color(0xFFA6B1E1), // Periwinkle
    Color(0xFFC8A8E9), // Lavender Haze
    Color(0xFFE2A9BE), // Lilac Rose
    Color(0xFFF09EA0), // Coral Blush
  ];

  static const List<Color> earth = [
    Color(0xFFC86D51), // Terracotta
    Color(0xFFA85743), // Clay Rust
    Color(0xFFC8A27A), // Warm Sand
    Color(0xFFBF9545), // Ochre Mustard
    Color(0xFF7D9B76), // Sage Green
    Color(0xFF5E7453), // Olive Moss
    Color(0xFF3B6257), // Pine Forest
    Color(0xFF607482), // Slate Stone
    Color(0xFF7A5C4D), // Mocha Espresso
    Color(0xFF8F8177), // Taupe Pebble
  ];

  static const List<Color> classic = [
    Color(0xFF00A3E0), // Cyan Blue
    Color(0xFFD32F2F), // Crimson Red
    Color(0xFF2E7D32), // Emerald Green
    Color(0xFFEF6C00), // Amber Orange
    Color(0xFF7B1FA2), // Royal Purple
    Color(0xFF009688), // Deep Teal
    Color(0xFF3F51B5), // Indigo
    Color(0xFF455A64), // Blue Grey
  ];

  static List<Color> get all => [...pastel, ...earth, ...classic];
}

class CardPatternPainter extends CustomPainter {
  final String patternId;
  final Color inkColor;
  final bool isPreview;

  const CardPatternPainter({
    required this.patternId,
    required this.inkColor,
    this.isPreview = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (patternId == CardPatterns.none || size.isEmpty) return;

    switch (patternId) {
      case CardPatterns.stripes:
        _paintStripes(canvas, size);
        break;
      case CardPatterns.hex:
        _paintHexagons(canvas, size);
        break;
      case CardPatterns.diamond:
        _paintDiamonds(canvas, size);
        break;
      case CardPatterns.waves:
        _paintWaves(canvas, size);
        break;
      case CardPatterns.dots:
        _paintDots(canvas, size);
        break;
      case CardPatterns.starburst:
        _paintStarburst(canvas, size);
        break;
      case CardPatterns.magicCircle:
        _paintMagicCircle(canvas, size);
        break;
      case CardPatterns.cyberBolt:
        _paintCyberBolt(canvas, size);
        break;
    }
  }

  void _paintStripes(Canvas canvas, Size size) {
    final step = isPreview ? 10.0 : 24.0;
    final thinPaint = Paint()
      ..color = inkColor
      ..strokeWidth = isPreview ? 1.5 : 3.0
      ..style = PaintingStyle.stroke;
    final accentPaint = Paint()
      ..color = inkColor.withValues(alpha: (inkColor.a * 0.55).clamp(0.0, 1.0))
      ..strokeWidth = isPreview ? 0.8 : 1.2
      ..style = PaintingStyle.stroke;

    final maxSpan = size.width + size.height;
    int idx = 0;
    for (double d = -size.height; d < maxSpan; d += step) {
      final p = (idx % 2 == 0) ? thinPaint : accentPaint;
      canvas.drawLine(
        Offset(d, 0),
        Offset(d + size.height, size.height),
        p,
      );
      idx++;
    }
  }

  void _paintHexagons(Canvas canvas, Size size) {
    final r = isPreview ? 9.0 : 22.0;
    final paint = Paint()
      ..color = inkColor
      ..strokeWidth = isPreview ? 1.0 : 1.4
      ..style = PaintingStyle.stroke;

    final dx = r * 1.5;
    final dy = r * math.sqrt(3);

    int col = 0;
    for (double x = 0; x <= size.width + r; x += dx) {
      final yOffset = (col % 2 == 1) ? dy / 2 : 0.0;
      for (double y = -dy + yOffset; y <= size.height + dy; y += dy) {
        final path = Path();
        for (int i = 0; i < 6; i++) {
          final angle = (math.pi / 3) * i;
          final px = x + r * math.cos(angle);
          final py = y + r * math.sin(angle);
          if (i == 0) {
            path.moveTo(px, py);
          } else {
            path.lineTo(px, py);
          }
        }
        path.close();
        canvas.drawPath(path, paint);
      }
      col++;
    }
  }

  void _paintDiamonds(Canvas canvas, Size size) {
    final step = isPreview ? 14.0 : 32.0;
    final linePaint = Paint()
      ..color = inkColor
      ..strokeWidth = isPreview ? 1.0 : 1.3
      ..style = PaintingStyle.stroke;
    final dotPaint = Paint()
      ..color = inkColor
      ..style = PaintingStyle.fill;

    final maxSpan = size.width + size.height;
    for (double d = -size.height; d <= maxSpan; d += step) {
      canvas.drawLine(Offset(d, 0), Offset(d + size.height, size.height), linePaint);
      canvas.drawLine(Offset(d, size.height), Offset(d + size.height, 0), linePaint);
    }

    if (!isPreview) {
      for (double x = step / 2; x < size.width; x += step) {
        for (double y = step / 2; y < size.height; y += step) {
          canvas.drawCircle(Offset(x, y), 1.8, dotPaint);
        }
      }
    }
  }

  void _paintWaves(Canvas canvas, Size size) {
    final rowGap = isPreview ? 10.0 : 24.0;
    final waveLen = isPreview ? 22.0 : 56.0;
    final amp = isPreview ? 3.2 : 6.5;

    final paint = Paint()
      ..color = inkColor
      ..strokeWidth = isPreview ? 1.2 : 1.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    int row = 0;
    for (double baseY = rowGap * 0.5; baseY < size.height + amp; baseY += rowGap) {
      final path = Path();
      final phase = (row % 2 == 0) ? 0.0 : math.pi;
      path.moveTo(0, baseY + math.sin(phase) * amp);
      for (double x = 0; x <= size.width + 6; x += 6) {
        final y = baseY + math.sin((x / waveLen) * 2 * math.pi + phase) * amp;
        path.lineTo(x, y);
      }
      canvas.drawPath(path, paint);
      row++;
    }
  }

  void _paintDots(Canvas canvas, Size size) {
    final spacing = isPreview ? 9.5 : 22.0;
    final radius = isPreview ? 1.5 : 2.6;
    final paint = Paint()
      ..color = inkColor
      ..style = PaintingStyle.fill;

    int row = 0;
    for (double y = spacing * 0.5; y < size.height; y += spacing * 0.86) {
      final xOffset = (row % 2 == 1) ? spacing * 0.5 : 0.0;
      for (double x = spacing * 0.5 - xOffset; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
      row++;
    }
  }

  void _paintStarburst(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = math.sqrt(size.width * size.width + size.height * size.height) * 0.6;
    final innerR = math.min(size.width, size.height) * (isPreview ? 0.16 : 0.24);
    const rayCount = 16;

    final fillPaint = Paint()
      ..color = inkColor.withValues(alpha: (inkColor.a * 0.75).clamp(0.0, 1.0))
      ..style = PaintingStyle.fill;

    final ringPaint = Paint()
      ..color = inkColor
      ..strokeWidth = isPreview ? 1.0 : 1.4
      ..style = PaintingStyle.stroke;

    const sweep = (2 * math.pi) / (rayCount * 2);
    for (int i = 0; i < rayCount; i++) {
      final a1 = i * 2 * sweep;
      final a2 = a1 + sweep * 0.72;
      final path = Path()
        ..moveTo(center.dx + innerR * math.cos(a1), center.dy + innerR * math.sin(a1))
        ..lineTo(center.dx + maxR * math.cos(a1), center.dy + maxR * math.sin(a1))
        ..lineTo(center.dx + maxR * math.cos(a2), center.dy + maxR * math.sin(a2))
        ..lineTo(center.dx + innerR * math.cos(a2), center.dy + innerR * math.sin(a2))
        ..close();
      canvas.drawPath(path, fillPaint);
    }

    canvas.drawCircle(center, innerR, ringPaint);
  }

  void _paintMagicCircle(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final shortest = math.min(size.width, size.height);
    final outerR = shortest * (isPreview ? 0.44 : 0.43);
    final midR = outerR * 0.80;
    final innerR = outerR * 0.48;

    final stroke = Paint()
      ..color = inkColor
      ..strokeWidth = isPreview ? 1.1 : 1.6
      ..style = PaintingStyle.stroke;

    final softStroke = Paint()
      ..color = inkColor.withValues(alpha: (inkColor.a * 0.65).clamp(0.0, 1.0))
      ..strokeWidth = isPreview ? 0.8 : 1.1
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, outerR, stroke);
    canvas.drawCircle(center, midR, softStroke);
    canvas.drawCircle(center, innerR, softStroke);

    // Two overlapping triangles (Hexagram) inscribed in midR
    for (int t = 0; t < 2; t++) {
      final path = Path();
      final offsetAngle = (t == 0) ? -math.pi / 2 : math.pi / 2;
      for (int i = 0; i < 3; i++) {
        final angle = offsetAngle + (2 * math.pi / 3) * i;
        final pt = Offset(
          center.dx + midR * math.cos(angle),
          center.dy + midR * math.sin(angle),
        );
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(path, softStroke);
    }

    // Rune ticks between midR and outerR
    const ticks = 12;
    for (int i = 0; i < ticks; i++) {
      final a = (2 * math.pi / ticks) * i;
      canvas.drawLine(
        Offset(center.dx + midR * math.cos(a), center.dy + midR * math.sin(a)),
        Offset(center.dx + outerR * math.cos(a), center.dy + outerR * math.sin(a)),
        stroke,
      );
    }
  }

  void _paintCyberBolt(Canvas canvas, Size size) {
    final boltPaint = Paint()
      ..color = inkColor
      ..strokeWidth = isPreview ? 1.3 : 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final nodePaint = Paint()
      ..color = inkColor
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // Angular cyber/lightning traces on left & right wings (leaving center readable)
    final traces = <List<Offset>>[
      [
        Offset(w * 0.06, h * 0.18),
        Offset(w * 0.24, h * 0.18),
        Offset(w * 0.32, h * 0.36),
        Offset(w * 0.20, h * 0.54),
        Offset(w * 0.34, h * 0.82),
      ],
      [
        Offset(w * 0.94, h * 0.82),
        Offset(w * 0.76, h * 0.82),
        Offset(w * 0.68, h * 0.64),
        Offset(w * 0.80, h * 0.46),
        Offset(w * 0.66, h * 0.18),
      ],
      [
        Offset(0, h * 0.68),
        Offset(w * 0.14, h * 0.68),
        Offset(w * 0.22, h * 0.86),
      ],
      [
        Offset(w, h * 0.32),
        Offset(w * 0.86, h * 0.32),
        Offset(w * 0.78, h * 0.14),
      ],
    ];

    final nodeR = isPreview ? 1.8 : 3.0;
    for (final pts in traces) {
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (int i = 1; i < pts.length; i++) {
        path.lineTo(pts[i].dx, pts[i].dy);
      }
      canvas.drawPath(path, boltPaint);
      canvas.drawCircle(pts.first, nodeR, nodePaint);
      canvas.drawCircle(pts.last, nodeR, nodePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CardPatternPainter oldDelegate) {
    return oldDelegate.patternId != patternId ||
        oldDelegate.inkColor != inkColor ||
        oldDelegate.isPreview != isPreview;
  }
}
