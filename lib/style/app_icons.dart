import 'package:flutter/material.dart';
import 'dart:math' as math;

/// ===============================================================
/// Logout (door with outward arrow)
/// ===============================================================
class LogoutIcon extends StatelessWidget {
  final double size;
  final Color? color;
  const LogoutIcon({super.key, this.size = 80, this.color});

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? Theme.of(context).iconTheme.color ?? Colors.black;
    return CustomPaint(size: Size.square(size), painter: _LogoutPainter(iconColor));
  }
}

class _LogoutPainter extends CustomPainter {
  final Color color;
  _LogoutPainter(this.color);

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Door frame (rounded rectangle)
    final door = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.18, h * 0.22, w * 0.40, h * 0.56),
      Radius.circular(w * 0.10),
    );
    canvas.drawRRect(door, stroke);

    // Door knob (small filled dot)
    final fill = Paint()..color = color..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.48, h * 0.50), w * 0.035, fill);

    // Arrow shaft (pointing outward, to the right)
    final y = h * 0.50;
    final xStart = w * 0.52; // just outside the door
    final xEnd = w * 0.85;
    canvas.drawLine(Offset(xStart, y), Offset(xEnd, y), stroke);

    // Arrow head
    final headLen = w * 0.16;
    final headHeight = h * 0.12;
    final tip = Offset(xEnd, y);
    final up = Offset(xEnd - headLen, y - headHeight);
    final down = Offset(xEnd - headLen, y + headHeight);
    final head = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(up.dx, up.dy)
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(down.dx, down.dy);
    canvas.drawPath(head, stroke);

    // Exit hint: short break in the right door edge (visual "opening")
    // (Optional aesthetic line—keeps icon airy)
    canvas.drawLine(
      Offset(w * 0.56, h * 0.35),
      Offset(w * 0.56, h * 0.65),
      stroke..strokeWidth = w * 0.04,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


/// ===============================================================
/// HOME  (simple house outline with door)
/// ===============================================================
class HomeIcon extends StatelessWidget {
  final double size;
  final Color? color;
  const HomeIcon({super.key, this.size = 80, this.color});

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? Theme.of(context).iconTheme.color ?? Colors.black;
    return CustomPaint(size: Size.square(size), painter: _HomePainter(iconColor));
  }
}

class _HomePainter extends CustomPainter {
  final Color color;
  _HomePainter(this.color);

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.07
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Roof
    final roof = Path()
      ..moveTo(w * 0.18, h * 0.48)
      ..lineTo(w * 0.50, h * 0.18)
      ..lineTo(w * 0.82, h * 0.48);
    canvas.drawPath(roof, stroke);

    // House body
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.24, h * 0.48, w * 0.52, h * 0.34),
      Radius.circular(w * 0.06),
    );
    canvas.drawRRect(body, stroke);

    // Door
    final door = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.46, h * 0.58, w * 0.12, h * 0.24),
      Radius.circular(w * 0.02),
    );
    canvas.drawRRect(door, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// ===============================================================
/// AI Forecasts  (rounded card + "AI" + sparkle)
/// ===============================================================
class AIForecastsIcon extends StatelessWidget {
  final double size;
  final Color? color;
  const AIForecastsIcon({super.key, this.size = 80, this.color});

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? Theme.of(context).iconTheme.color ?? Colors.black;
    return CustomPaint(size: Size.square(size), painter: _AIForecastsPainter(iconColor));
  }
}

class _AIForecastsPainter extends CustomPainter {
  final Color color;
  _AIForecastsPainter(this.color);

  @override
  void paint(Canvas canvas, Size s) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.width * 0.07
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = s.width, h = s.height;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * 0.22, w * 0.84, h * 0.62),
      Radius.circular(w * 0.16),
    );
    canvas.drawRRect(rrect, stroke);

    // "A"
    final textPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke.strokeWidth;
    final aPath = Path()
      ..moveTo(w * 0.35, h * 0.65)
      ..lineTo(w * 0.45, h * 0.35)
      ..lineTo(w * 0.55, h * 0.65)
      ..moveTo(w * 0.41, h * 0.54)
      ..lineTo(w * 0.49, h * 0.54);
    canvas.drawPath(aPath, textPaint);

    // "I"
    canvas.drawLine(Offset(w * 0.64, h * 0.38), Offset(w * 0.64, h * 0.65), textPaint);

    // Sparkle
    final cx = w * 0.26, cy = h * 0.20, r = w * 0.05;
    canvas.drawLine(Offset(cx - r, cy), Offset(cx + r, cy), stroke);
    canvas.drawLine(Offset(cx, cy - r), Offset(cx, cy + r), stroke);
    canvas.drawLine(Offset(cx - r * 0.7, cy - r * 0.7),
        Offset(cx + r * 0.7, cy + r * 0.7), stroke..strokeWidth = stroke.strokeWidth * 0.8);
    canvas.drawLine(Offset(cx - r * 0.7, cy + r * 0.7),
        Offset(cx + r * 0.7, cy - r * 0.7), stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// ===============================================================
/// Real-time Status (circular arrow + dashed inner arc + bolt)
/// ===============================================================
class RealtimeStatusIcon extends StatelessWidget {
  final double size;
  final Color? color;
  const RealtimeStatusIcon({super.key, this.size = 80, this.color});

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? Theme.of(context).iconTheme.color ?? Colors.black;
    return CustomPaint(size: Size.square(size), painter: _RealtimeStatusPainter(iconColor));
  }
}

class _RealtimeStatusPainter extends CustomPainter {
  final Color color;
  _RealtimeStatusPainter(this.color);

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final center = Offset(w / 2, h / 2);
    final outerR = w * 0.42;
    final innerR = w * 0.28;

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.08
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Outer arc with arrow
    const start = 220.0 * math.pi / 180.0;
    const sweep = 260.0 * math.pi / 180.0;
    final rect = Rect.fromCircle(center: center, radius: outerR);
    canvas.drawArc(rect, start, sweep, false, stroke);

    // Arrow head
    final endAngle = start + sweep;
    final end = Offset(center.dx + outerR * math.cos(endAngle), center.dy + outerR * math.sin(endAngle));
    final dir = Offset(math.cos(endAngle), math.sin(endAngle));
    final normal = Offset(-dir.dy, dir.dx);
    final headLen = w * 0.12;
    final p1 = end - dir * headLen + normal * (headLen * 0.45);
    final p2 = end - dir * headLen - normal * (headLen * 0.45);
    final headPath = Path()
      ..moveTo(end.dx, end.dy)
      ..lineTo(p1.dx, p1.dy)
      ..moveTo(end.dx, end.dy)
      ..lineTo(p2.dx, p2.dy);
    canvas.drawPath(headPath, stroke);

    // Inner dashed arc
    final dashPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.08
      ..strokeCap = StrokeCap.round;
    final innerRect = Rect.fromCircle(center: center, radius: innerR);
    _drawDashedArc(canvas, innerRect, start + 0.2, sweep - 0.4,
        gapAngle: 0.22, paint: dashPaint);

    // Lightning bolt
    final bolt = Path()
      ..moveTo(w * 0.46, h * 0.34)
      ..lineTo(w * 0.39, h * 0.56)
      ..lineTo(w * 0.52, h * 0.56)
      ..lineTo(w * 0.44, h * 0.74)
      ..lineTo(w * 0.61, h * 0.47)
      ..lineTo(w * 0.48, h * 0.47)
      ..close();
    final fill = Paint()..color = color..style = PaintingStyle.fill;
    canvas.drawPath(bolt, fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

void _drawDashedArc(Canvas canvas, Rect rect, double start, double sweep,
    {required double gapAngle, required Paint paint}) {
  // Draw short arc segments to simulate a dashed inner ring.
  double a = start;
  final end = start + sweep;
  final seg = gapAngle * 0.6; // visible segment length
  while (a < end) {
    final to = (a + seg).clamp(a, end);
    canvas.drawArc(rect, a, to - a, false, paint);
    a += gapAngle; // skip ahead by segment + gap
  }
}

/// ===============================================================
/// Alerts (warning triangle outline + exclamation)
/// ===============================================================
class AlertsIcon extends StatelessWidget {
  final double size;
  final Color? color;
  const AlertsIcon({super.key, this.size = 80, this.color});

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? Theme.of(context).iconTheme.color ?? Colors.black;
    return CustomPaint(size: Size.square(size), painter: _AlertsPainter(iconColor));
  }
}

class _AlertsPainter extends CustomPainter {
  final Color color;
  _AlertsPainter(this.color);

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.08
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final p1 = Offset(w * 0.5, h * 0.1);
    final p2 = Offset(w * 0.08, h * 0.86);
    final p3 = Offset(w * 0.92, h * 0.86);
    final tri = Path()
      ..moveTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..lineTo(p3.dx, p3.dy)
      ..close();
    canvas.drawPath(tri, stroke);

    // Exclamation mark
    canvas.drawLine(Offset(w * 0.5, h * 0.35), Offset(w * 0.5, h * 0.6), stroke);
    final dotPaint = Paint()..color = color..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.5, h * 0.73), w * 0.045, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// ===============================================================
/// Energy Analytics (bars + rising line with arrow + lightning)
/// ===============================================================
class EnergyAnalyticsIcon extends StatelessWidget {
  final double size;
  final Color? color;
  const EnergyAnalyticsIcon({super.key, this.size = 80, this.color});

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? Theme.of(context).iconTheme.color ?? Colors.black;
    return CustomPaint(size: Size.square(size), painter: _EnergyAnalyticsPainter(iconColor));
  }
}

class _EnergyAnalyticsPainter extends CustomPainter {
  final Color color;
  _EnergyAnalyticsPainter(this.color);

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.06
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Bars
    final baseY = h * 0.85;
    final left = w * 0.12;
    final barW = w * 0.04;
    final gap = w * 0.035;
    final heights = [0.18, 0.24, 0.32, 0.40, 0.50, 0.58, 0.64, 0.70, 0.78, 0.86];
    for (int i = 0; i < heights.length; i++) {
      final x = left + i * (barW + gap);
      canvas.drawLine(
        Offset(x, baseY),
        Offset(x, baseY - h * heights[i]),
        stroke..strokeWidth = w * 0.045,
      );
    }

    // Rising line
    final path = Path();
    path.moveTo(left - gap, baseY - h * 0.15);
    path.lineTo(left + (barW + gap) * 3, baseY - h * 0.35);
    path.lineTo(left + (barW + gap) * 6, baseY - h * 0.5);
    path.lineTo(left + (barW + gap) * 9, baseY - h * 0.72);
    canvas.drawPath(path, stroke);

    // Arrow head
    final end = Offset(left + (barW + gap) * 9, baseY - h * 0.72);
    final arrow = Path()
      ..moveTo(end.dx, end.dy)
      ..relativeLineTo(w * 0.10, -h * 0.04)
      ..relativeLineTo(-w * 0.04, h * 0.10)
      ..close();
    final fill = Paint()..color = color..style = PaintingStyle.fill;
    canvas.drawPath(arrow, fill);

    // Lightning bolt
    final bolt = Path()
      ..moveTo(w * 0.18, h * 0.28)
      ..lineTo(w * 0.13, h * 0.42)
      ..lineTo(w * 0.22, h * 0.42)
      ..lineTo(w * 0.16, h * 0.55)
      ..lineTo(w * 0.26, h * 0.35)
      ..lineTo(w * 0.18, h * 0.35)
      ..close();
    canvas.drawPath(bolt, fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


/// ===============================================================
/// Histogram (simple bar chart)
/// ===============================================================
class HistogramIcon extends StatelessWidget {
  final double size;
  final Color? color;
  const HistogramIcon({super.key, this.size = 80, this.color});

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? Theme.of(context).iconTheme.color ?? Colors.black;
    return CustomPaint(size: Size.square(size), painter: _HistogramPainter(iconColor));
  }
}

class _HistogramPainter extends CustomPainter {
  final Color color;
  _HistogramPainter(this.color);

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.1
      ..strokeCap = StrokeCap.round;

    final barW = w * 0.18;
    final gap = w * 0.08;

    final x1 = w * 0.25;
    final x2 = x1 + barW + gap;
    final x3 = x2 + barW + gap;

    canvas.drawLine(Offset(x1, h * 0.8), Offset(x1, h * 0.4), paint);
    canvas.drawLine(Offset(x2, h * 0.8), Offset(x2, h * 0.2), paint);
    canvas.drawLine(Offset(x3, h * 0.8), Offset(x3, h * 0.6), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
