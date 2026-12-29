import 'dart:math' as math;
import 'package:flutter/material.dart';

class CalculatorDiagram extends StatelessWidget {
  const CalculatorDiagram({
    super.key,
    required this.type,
    required this.data,
    required this.accentColor,
  });

  final String type;
  final Map<String, double> data;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF0E1A22)
              : const Color(0xFFF9F8F4),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: SizedBox(
          height: 122,
          width: double.infinity,
          child: CustomPaint(
            painter: _BlueprintSchematicPainter(
              type: type,
              data: data,
              accent: accentColor,
              onSurface: cs.onSurface,
              gridColor: cs.outlineVariant.withValues(alpha: isDark ? 0.32 : 0.55),
              guideColor: cs.onSurfaceVariant.withValues(alpha: 0.45),
            ),
          ),
        ),
      ),
    );
  }
}

class _BlueprintSchematicPainter extends CustomPainter {
  _BlueprintSchematicPainter({
    required this.type,
    required this.data,
    required this.accent,
    required this.onSurface,
    required this.gridColor,
    required this.guideColor,
  });

  final String type;
  final Map<String, double> data;
  final Color accent;
  final Color onSurface;
  final Color gridColor;
  final Color guideColor;

  @override
  void paint(Canvas canvas, Size size) {
    // Subtle engineering drafting grid
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 0.7;
    const step = 16.0;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    const double virtualW = 290.0;
    const double virtualH = 122.0;
    final scale = math.min(size.width / virtualW, size.height / virtualH).clamp(0.55, 1.35);
    final dx = (size.width - virtualW * scale) / 2;
    final dy = (size.height - virtualH * scale) / 2;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale, scale);

    final stroke = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final fill = Paint()
      ..color = accent.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;

    final fillDark = Paint()
      ..color = accent.withValues(alpha: 0.24)
      ..style = PaintingStyle.fill;

    final guide = Paint()
      ..color = guideColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    const virtualSize = Size(virtualW, virtualH);
    switch (type) {
      case 'slab':
        _drawSlab(canvas, virtualSize, stroke, fill, fillDark);
        break;
      case 'column':
        _drawColumn(canvas, virtualSize, stroke, fill, fillDark);
        break;
      case 'wall':
        _drawWall(canvas, virtualSize, stroke, fill, guide);
        break;
      case 'stairs':
        _drawStairs(canvas, virtualSize, stroke, fill, guide);
        break;
      case 'roof':
        _drawRoof(canvas, virtualSize, stroke, fill, guide);
        break;
      case 'beam':
        _drawBeam(canvas, virtualSize, stroke, fill, guide);
        break;
      case 'trench':
        _drawTrench(canvas, virtualSize, stroke, fill, guide);
        break;
      case 'tank':
        _drawTank(canvas, virtualSize, stroke, fill, fillDark);
        break;
      case 'diagonal':
        _drawDiagonal(canvas, virtualSize, stroke, fill, guide);
        break;
    }

    canvas.restore();
  }

  void _drawSlab(Canvas canvas, Size size, Paint stroke, Paint fill, Paint fillDark) {
    final cx = size.width / 2;
    final top = Path()
      ..moveTo(cx - 72, 46)
      ..lineTo(cx - 22, 18)
      ..lineTo(cx + 84, 18)
      ..lineTo(cx + 34, 46)
      ..close();
    final front = Path()
      ..moveTo(cx - 72, 46)
      ..lineTo(cx + 34, 46)
      ..lineTo(cx + 34, 74)
      ..lineTo(cx - 72, 74)
      ..close();
    final side = Path()
      ..moveTo(cx + 34, 46)
      ..lineTo(cx + 84, 18)
      ..lineTo(cx + 84, 46)
      ..lineTo(cx + 34, 74)
      ..close();

    canvas.drawPath(top, fill);
    canvas.drawPath(front, fillDark);
    canvas.drawPath(side, fill);
    canvas.drawPath(top, stroke);
    canvas.drawPath(front, stroke);
    canvas.drawPath(side, stroke);

    _drawBadge(canvas, 'L ${(data['l'] ?? 0).toStringAsFixed(1)}', Offset(cx - 42, 84));
    _drawBadge(canvas, 'W ${(data['w'] ?? 0).toStringAsFixed(1)}', Offset(cx + 50, 62));
    _drawBadge(canvas, 'T ${(data['t'] ?? 0).toStringAsFixed(1)}', Offset(cx - 130, 50));
  }

  void _drawColumn(Canvas canvas, Size size, Paint stroke, Paint fill, Paint fillDark) {
    final cx = size.width / 2;
    final isRound = (data['isRound'] ?? 1) > 0.5;
    if (isRound) {
      final topRect = Rect.fromCenter(center: Offset(cx, 24), width: 66, height: 18);
      final botRect = Rect.fromCenter(center: Offset(cx, 88), width: 66, height: 18);
      final body = Rect.fromLTRB(cx - 33, 24, cx + 33, 88);
      canvas.drawRect(body, fill);
      canvas.drawOval(topRect, fillDark);
      canvas.drawOval(topRect, stroke);
      canvas.drawLine(Offset(cx - 33, 24), Offset(cx - 33, 88), stroke);
      canvas.drawLine(Offset(cx + 33, 24), Offset(cx + 33, 88), stroke);
      canvas.drawArc(botRect, 0, math.pi, false, stroke);
    } else {
      final rect = Rect.fromCenter(center: Offset(cx, 56), width: 60, height: 74);
      canvas.drawRect(rect, fill);
      canvas.drawRect(rect, stroke);
    }
    _drawBadge(canvas, 'H ${(data['h'] ?? 0).toStringAsFixed(1)}', Offset(cx + 46, 48));
    _drawBadge(canvas, 'D ${(data['d'] ?? 0).toStringAsFixed(0)}', Offset(cx - 22, 100));
  }

  void _drawWall(Canvas canvas, Size size, Paint stroke, Paint fill, Paint guide) {
    final rect = Rect.fromCenter(center: Offset(size.width / 2 - 14, 52), width: 170, height: 66);
    canvas.drawRect(rect, fill);
    for (int r = 1; r < 4; r++) {
      final y = rect.top + (rect.height / 4) * r;
      canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), guide);
    }
    for (int r = 0; r < 4; r++) {
      final yTop = rect.top + (rect.height / 4) * r;
      final yBot = rect.top + (rect.height / 4) * (r + 1);
      final offset = (r % 2) * 16.0;
      for (double x = rect.left + 24 + offset; x < rect.right - 8; x += 34) {
        canvas.drawLine(Offset(x, yTop), Offset(x, yBot), guide);
      }
    }
    canvas.drawRect(rect, stroke);
    _drawBadge(canvas, 'L ${(data['l'] ?? 0).toStringAsFixed(1)}', Offset(rect.center.dx - 22, 94));
    _drawBadge(canvas, 'H ${(data['h'] ?? 0).toStringAsFixed(1)}', Offset(rect.right + 10, 44));
  }

  void _drawStairs(Canvas canvas, Size size, Paint stroke, Paint fill, Paint guide) {
    final steps = (data['risers'] ?? 10).clamp(4, 12).round();
    final x0 = size.width / 2 - 92;
    const y0 = 92.0;
    const totalW = 184.0;
    const totalH = 72.0;
    final dx = totalW / steps;
    final dy = totalH / steps;

    canvas.drawLine(Offset(x0, y0), Offset(x0 + totalW, y0), guide);
    canvas.drawLine(Offset(x0 + totalW, y0), Offset(x0 + totalW, y0 - totalH), guide);

    final path = Path()..moveTo(x0, y0);
    for (int i = 0; i < steps; i++) {
      final cx = x0 + i * dx;
      final cy = y0 - i * dy;
      path.lineTo(cx, cy - dy);
      path.lineTo(cx + dx, cy - dy);
    }
    final filled = Path.from(path)
      ..lineTo(x0 + totalW, y0)
      ..close();
    canvas.drawPath(filled, fill);
    canvas.drawPath(path, stroke);

    _drawBadge(
      canvas,
      '${(data['risers'] ?? 0).round()} steps • ${(data['angle'] ?? 0).toStringAsFixed(1)}°',
      Offset(size.width / 2 - 58, 98),
    );
  }

  void _drawRoof(Canvas canvas, Size size, Paint stroke, Paint fill, Paint guide) {
    final cx = size.width / 2;
    const baseY = 84.0;
    final pitch = (data['pitch'] ?? 6).clamp(1, 16);
    final peakH = (pitch / 12.0 * 54.0).clamp(18.0, 62.0);
    final peakY = baseY - peakH;

    final tri = Path()
      ..moveTo(cx - 90, baseY)
      ..lineTo(cx, peakY)
      ..lineTo(cx + 90, baseY)
      ..close();
    canvas.drawPath(tri, fill);
    canvas.drawLine(Offset(cx - 90, baseY), Offset(cx + 90, baseY), guide);
    canvas.drawLine(Offset(cx, baseY), Offset(cx, peakY), guide);

    final roofLine = Path()
      ..moveTo(cx - 104, baseY + 6)
      ..lineTo(cx, peakY)
      ..lineTo(cx + 104, baseY + 6);
    canvas.drawPath(roofLine, stroke);

    _drawBadge(
      canvas,
      'Pitch ${pitch.toStringAsFixed(1)}/12 (${(data['angle'] ?? 0).toStringAsFixed(1)}°)',
      Offset(cx - 64, 94),
    );
  }

  void _drawBeam(Canvas canvas, Size size, Paint stroke, Paint fill, Paint guide) {
    final cx = size.width / 2;
    final beam = Rect.fromCenter(center: Offset(cx - 28, 54), width: 150, height: 34);
    canvas.drawRect(beam, fill);
    canvas.drawRect(beam, stroke);
    // Cross-section box on right showing 4 rebar dots
    final sec = Rect.fromCenter(center: Offset(cx + 88, 54), width: 42, height: 56);
    canvas.drawRect(sec, fill);
    canvas.drawRect(sec, stroke);
    final dot = Paint()..color = accent;
    for (final dx in [-11.0, 11.0]) {
      for (final dy in [-18.0, 18.0]) {
        canvas.drawCircle(sec.center.translate(dx, dy), 3.2, dot);
      }
    }
    _drawBadge(canvas, 'Span ${(data['span'] ?? 0).toStringAsFixed(1)}', Offset(beam.center.dx - 28, 82));
    _drawBadge(canvas, 'Section', Offset(sec.left - 2, 90));
  }

  void _drawTrench(Canvas canvas, Size size, Paint stroke, Paint fill, Paint guide) {
    final cx = size.width / 2;
    final trap = Path()
      ..moveTo(cx - 76, 26)
      ..lineTo(cx + 76, 26)
      ..lineTo(cx + 42, 86)
      ..lineTo(cx - 42, 86)
      ..close();
    canvas.drawPath(trap, fill);
    canvas.drawPath(trap, stroke);
    // Pipe cross-section at bottom
    canvas.drawCircle(Offset(cx, 72), 10, stroke);
    _drawBadge(canvas, 'Top ${(data['top'] ?? 0).toStringAsFixed(1)}', Offset(cx - 24, 6));
    _drawBadge(canvas, 'Base ${(data['base'] ?? 0).toStringAsFixed(1)}', Offset(cx - 26, 94));
  }

  void _drawTank(Canvas canvas, Size size, Paint stroke, Paint fill, Paint fillDark) {
    final cx = size.width / 2;
    final topOval = Rect.fromCenter(center: Offset(cx, 26), width: 92, height: 20);
    final botOval = Rect.fromCenter(center: Offset(cx, 84), width: 92, height: 20);
    canvas.drawRect(Rect.fromLTRB(cx - 46, 26, cx + 46, 84), fill);
    canvas.drawOval(topOval, fillDark);
    canvas.drawOval(topOval, stroke);
    canvas.drawLine(Offset(cx - 46, 26), Offset(cx - 46, 84), stroke);
    canvas.drawLine(Offset(cx + 46, 26), Offset(cx + 46, 84), stroke);
    canvas.drawArc(botOval, 0, math.pi, false, stroke);
    _drawBadge(canvas, 'A ${(data['a'] ?? 0).toStringAsFixed(1)}', Offset(cx - 18, 98));
    _drawBadge(canvas, 'B ${(data['b'] ?? 0).toStringAsFixed(1)}', Offset(cx + 56, 48));
  }

  void _drawDiagonal(Canvas canvas, Size size, Paint stroke, Paint fill, Paint guide) {
    final rect = Rect.fromCenter(center: Offset(size.width / 2 - 6, 54), width: 162, height: 68);
    canvas.drawRect(rect, fill);
    canvas.drawRect(rect, stroke);
    // 90-degree square marker in bottom-left corner
    const sq = 12.0;
    canvas.drawLine(
      Offset(rect.left + sq, rect.bottom),
      Offset(rect.left + sq, rect.bottom - sq),
      guide,
    );
    canvas.drawLine(
      Offset(rect.left, rect.bottom - sq),
      Offset(rect.left + sq, rect.bottom - sq),
      guide,
    );
    // Diagonal line
    final diagPaint = Paint()
      ..color = accent
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(rect.bottomLeft, rect.topRight, diagPaint);
    _drawBadge(canvas, 'A ${(data['a'] ?? 0).toStringAsFixed(1)}', Offset(rect.center.dx - 16, 94));
    _drawBadge(canvas, 'B ${(data['b'] ?? 0).toStringAsFixed(1)}', Offset(rect.right + 8, 46));
    _drawBadge(canvas, 'Diag ${(data['d'] ?? 0).toStringAsFixed(2)}', Offset(rect.left + 32, 10));
  }

  void _drawBadge(Canvas canvas, String text, Offset offset) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: onSurface.withValues(alpha: 0.85),
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _BlueprintSchematicPainter oldDelegate) =>
      oldDelegate.type != type ||
      oldDelegate.data != data ||
      oldDelegate.accent != accent;
}
