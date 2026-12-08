import 'dart:math' as math;
import 'package:flutter/material.dart';

class CalculatorDiagram extends StatelessWidget {
  const CalculatorDiagram({
    super.key,
    required this.type,
    required this.data,
  });

  final String type;
  final Map<String, double> data;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: SizedBox(
          height: 112,
          width: double.infinity,
          child: CustomPaint(
            painter: _SchematicPainter(
              type: type,
              data: data,
              primary: cs.primary,
              onSurface: cs.onSurface,
              outline: cs.outlineVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _SchematicPainter extends CustomPainter {
  _SchematicPainter({
    required this.type,
    required this.data,
    required this.primary,
    required this.onSurface,
    required this.outline,
  });

  final String type;
  final Map<String, double> data;
  final Color primary;
  final Color onSurface;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    // Design on a virtual 280x112 canvas and scale to fit any device width safely.
    const double virtualW = 280.0;
    const double virtualH = 112.0;
    final scale = math.min(size.width / virtualW, size.height / virtualH).clamp(0.5, 1.4);
    final dx = (size.width - virtualW * scale) / 2;
    final dy = (size.height - virtualH * scale) / 2;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale, scale);

    final stroke = Paint()
      ..color = primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final fill = Paint()
      ..color = primary.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;

    final guide = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const virtualSize = Size(virtualW, virtualH);
    switch (type) {
      case 'slab':
        _drawSlab(canvas, virtualSize, stroke, fill, guide);
        break;
      case 'column':
        _drawColumn(canvas, virtualSize, stroke, fill);
        break;
      case 'wall':
        _drawWall(canvas, virtualSize, stroke, fill, guide);
        break;
      case 'stairs':
        _drawStairs(canvas, virtualSize, stroke, guide);
        break;
      case 'roof':
        _drawRoof(canvas, virtualSize, stroke, fill, guide);
        break;
    }

    canvas.restore();
  }

  void _drawSlab(Canvas canvas, Size size, Paint stroke, Paint fill, Paint guide) {
    final cx = size.width / 2;
    final top = Path()
      ..moveTo(cx - 70, 42)
      ..lineTo(cx - 22, 16)
      ..lineTo(cx + 80, 16)
      ..lineTo(cx + 32, 42)
      ..close();
    final front = Path()
      ..moveTo(cx - 70, 42)
      ..lineTo(cx + 32, 42)
      ..lineTo(cx + 32, 68)
      ..lineTo(cx - 70, 68)
      ..close();
    final side = Path()
      ..moveTo(cx + 32, 42)
      ..lineTo(cx + 80, 16)
      ..lineTo(cx + 80, 42)
      ..lineTo(cx + 32, 68)
      ..close();

    canvas.drawPath(top, fill);
    canvas.drawPath(front, fill);
    canvas.drawPath(side, fill);
    canvas.drawPath(top, stroke);
    canvas.drawPath(front, stroke);
    canvas.drawPath(side, stroke);

    _drawText(canvas, 'L = ${(data['l'] ?? 0).toStringAsFixed(1)}', Offset(cx - 38, 76));
    _drawText(canvas, 'W = ${(data['w'] ?? 0).toStringAsFixed(1)}', Offset(cx + 50, 58));
    _drawText(canvas, 'T = ${(data['t'] ?? 0).toStringAsFixed(1)}', Offset(cx - 128, 48));
  }

  void _drawColumn(Canvas canvas, Size size, Paint stroke, Paint fill) {
    final cx = size.width / 2;
    final isRound = (data['isRound'] ?? 1) > 0.5;
    if (isRound) {
      final topRect = Rect.fromCenter(center: Offset(cx, 22), width: 64, height: 18);
      final botRect = Rect.fromCenter(center: Offset(cx, 84), width: 64, height: 18);
      final body = Rect.fromLTRB(cx - 32, 22, cx + 32, 84);
      canvas.drawRect(body, fill);
      canvas.drawOval(topRect, fill);
      canvas.drawOval(topRect, stroke);
      canvas.drawLine(Offset(cx - 32, 22), Offset(cx - 32, 84), stroke);
      canvas.drawLine(Offset(cx + 32, 22), Offset(cx + 32, 84), stroke);
      canvas.drawArc(botRect, 0, math.pi, false, stroke);
    } else {
      final rect = Rect.fromCenter(center: Offset(cx, 54), width: 58, height: 70);
      canvas.drawRect(rect, fill);
      canvas.drawRect(rect, stroke);
    }
    _drawText(canvas, 'H = ${(data['h'] ?? 0).toStringAsFixed(1)}', Offset(cx + 46, 48));
    _drawText(canvas, 'D = ${(data['d'] ?? 0).toStringAsFixed(0)}', Offset(cx - 20, 94));
  }

  void _drawWall(Canvas canvas, Size size, Paint stroke, Paint fill, Paint guide) {
    final rect = Rect.fromCenter(center: Offset(size.width / 2 - 12, 48), width: 164, height: 64);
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
    _drawText(canvas, 'L = ${(data['l'] ?? 0).toStringAsFixed(1)}', Offset(rect.center.dx - 22, 88));
    _drawText(canvas, 'H = ${(data['h'] ?? 0).toStringAsFixed(1)}', Offset(rect.right + 8, 42));
  }

  void _drawStairs(Canvas canvas, Size size, Paint stroke, Paint guide) {
    final steps = (data['risers'] ?? 10).clamp(4, 12).round();
    final x0 = size.width / 2 - 90;
    const y0 = 86.0;
    const totalW = 180.0;
    const totalH = 68.0;
    final dx = totalW / steps;
    final dy = totalH / steps;

    canvas.drawLine(Offset(x0, y0), Offset(x0 + totalW, y0), guide);
    canvas.drawLine(Offset(x0 + totalW, y0), Offset(x0 + totalW, y0 - totalH), guide);
    canvas.drawLine(Offset(x0, y0), Offset(x0 + totalW, y0 - totalH), guide);

    final path = Path()..moveTo(x0, y0);
    for (int i = 0; i < steps; i++) {
      final cx = x0 + i * dx;
      final cy = y0 - i * dy;
      path.lineTo(cx, cy - dy);
      path.lineTo(cx + dx, cy - dy);
    }
    canvas.drawPath(path, stroke);
    _drawText(canvas, '${(data['risers'] ?? 0).round()} steps • ${(data['angle'] ?? 0).toStringAsFixed(1)}°', Offset(size.width / 2 - 52, 92));
  }

  void _drawRoof(Canvas canvas, Size size, Paint stroke, Paint fill, Paint guide) {
    final cx = size.width / 2;
    const baseY = 78.0;
    final pitch = (data['pitch'] ?? 6).clamp(1, 16);
    final peakH = (pitch / 12.0 * 52.0).clamp(16.0, 58.0);
    final peakY = baseY - peakH;

    final tri = Path()
      ..moveTo(cx - 88, baseY)
      ..lineTo(cx, peakY)
      ..lineTo(cx + 88, baseY)
      ..close();
    canvas.drawPath(tri, fill);
    canvas.drawLine(Offset(cx - 88, baseY), Offset(cx + 88, baseY), guide);
    canvas.drawLine(Offset(cx, baseY), Offset(cx, peakY), guide);

    final roofLine = Path()
      ..moveTo(cx - 100, baseY + 6)
      ..lineTo(cx, peakY)
      ..lineTo(cx + 100, baseY + 6);
    canvas.drawPath(roofLine, stroke);

    _drawText(canvas, 'Pitch ${pitch.toStringAsFixed(1)}/12 (${(data['angle'] ?? 0).toStringAsFixed(1)}°)', Offset(cx - 58, 86));
  }

  void _drawText(Canvas canvas, String text, Offset offset) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: onSurface.withValues(alpha: 0.78),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _SchematicPainter oldDelegate) =>
      oldDelegate.type != type || oldDelegate.data != data || oldDelegate.primary != primary;
}
