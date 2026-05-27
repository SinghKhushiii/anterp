import 'dart:math' as math;
import 'package:flutter/material.dart';

class AntSwarmBackground extends StatefulWidget {
  const AntSwarmBackground({super.key, this.count = 78, this.opacity = 1, this.scale = 1, this.escapeFromLeft = false, this.lightOnDark = false});

  final int count;
  final double opacity;
  final double scale;
  final bool escapeFromLeft;
  final bool lightOnDark;

  @override
  State<AntSwarmBackground> createState() => _AntSwarmBackgroundState();
}

class _AntSwarmBackgroundState extends State<AntSwarmBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 32))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (_, __) => CustomPaint(painter: _AntSwarmPainter(_controller.value, count: widget.count, opacity: widget.opacity, scale: widget.scale, escapeFromLeft: widget.escapeFromLeft, lightOnDark: widget.lightOnDark), size: Size.infinite),
        ),
      );
}

class _AntSwarmPainter extends CustomPainter {
  _AntSwarmPainter(this.t, {required this.count, required this.opacity, required this.scale, required this.escapeFromLeft, required this.lightOnDark});
  final double t;
  final int count;
  final double opacity;
  final double scale;
  final bool escapeFromLeft;
  final bool lightOnDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);

    for (var i = 0; i < count; i++) {
      final seed = i * 47.219;
      final p = (t * (0.18 + (i % 11) * 0.011) + _fract(math.sin(seed) * 981.31)) % 1.0;
      final offset = escapeFromLeft ? _escapePoint(size, seed, p) : _wanderPoint(size, seed, p);
      final ahead = escapeFromLeft ? _escapePoint(size, seed, (p + 0.012) % 1.0) : _wanderPoint(size, seed, (p + 0.012) % 1.0);
      final angle = math.atan2(ahead.dy - offset.dy, ahead.dx - offset.dx);
      final step = math.sin(t * math.pi * (18 + (i % 5) * 2) + seed);
      final antScale = (0.34 + (i % 9) * 0.035) * scale;
      final antOpacity = (0.25 + (i % 6) * 0.04) * opacity;
      _drawAnt(canvas, offset, angle, antScale, antOpacity.clamp(0.0, 1.0), step, lightOnDark);
    }

    canvas.restore();
  }

  Offset _wanderPoint(Size size, double seed, double p) {
    final margin = 28.0;
    final usableW = math.max(1.0, size.width - margin * 2);
    final usableH = math.max(1.0, size.height - margin * 2);
    final loops = 1.0 + (_fract(math.sin(seed * 1.7) * 1000) * 2.0);
    final driftX = p * loops * math.pi * 2 + seed;
    final driftY = p * (loops + 0.65) * math.pi * 2 + seed * 0.61;
    final xNorm = 0.5 + 0.36 * math.sin(driftX) + 0.14 * math.sin(driftY * 1.9);
    final yNorm = 0.5 + 0.34 * math.cos(driftY) + 0.16 * math.sin(driftX * 1.35);
    final smallJitterX = math.sin((p * math.pi * 24) + seed) * 5;
    final smallJitterY = math.cos((p * math.pi * 22) + seed * 0.8) * 5;
    return Offset(
      margin + xNorm.clamp(0.0, 1.0) * usableW + smallJitterX,
      margin + yNorm.clamp(0.0, 1.0) * usableH + smallJitterY,
    );
  }

  Offset _escapePoint(Size size, double seed, double p) {
    final startY = size.height * (0.36 + _fract(math.sin(seed) * 3.7) * 0.28);
    final travel = math.pow(p, 0.82).toDouble();
    final maxX = math.min(size.width * 0.47, 390.0);
    final x = -24 + travel * maxX + math.sin(p * math.pi * 5 + seed) * 18;
    final y = startY + math.sin(p * math.pi * 3.2 + seed * 0.7) * 58 + math.cos(p * math.pi * 8 + seed) * 8;
    return Offset(x.clamp(-28.0, maxX), y.clamp(26.0, size.height - 26.0));
  }
  double _fract(double value) => value - value.floorToDouble();

  void _drawAnt(Canvas canvas, Offset center, double angle, double scale, double opacity, double step, bool lightOnDark) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    canvas.scale(scale);

    final bodyDark = (lightOnDark ? const Color(0xFF6B3A16) : const Color(0xFF100905)).withValues(alpha: opacity);
    final bodyMid = (lightOnDark ? const Color(0xFF9A5A1F) : const Color(0xFF241208)).withValues(alpha: opacity * 0.96);
    final bodyWarm = (lightOnDark ? const Color(0xFFFACC15) : const Color(0xFF4A2814)).withValues(alpha: opacity * 0.45);
    final body = Paint()..color = bodyMid;
    final head = Paint()..color = bodyDark;
    final highlight = Paint()..color = bodyWarm;
    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: opacity * 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.0);
    final leg = Paint()
      ..color = (lightOnDark ? const Color(0xFFD8912F) : const Color(0xFF070403)).withValues(alpha: opacity * 0.90)
      ..strokeWidth = 1.05
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fine = Paint()
      ..color = (lightOnDark ? const Color(0xFFFACC15) : const Color(0xFF070403)).withValues(alpha: opacity * 0.70)
      ..strokeWidth = 0.78
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawOval(const Rect.fromLTWH(-21, -8.4, 17.5, 16.8), shadow);
    canvas.drawOval(const Rect.fromLTWH(-7.4, -6.2, 13.2, 12.4), shadow);
    canvas.drawOval(const Rect.fromLTWH(4.4, -6.9, 13.2, 13.8), shadow);

    _jointedLeg(canvas, leg, const Offset(-6.5, -3.6), Offset(-15 - step * 1.4, -8.5), Offset(-23, -12.5 + step));
    _jointedLeg(canvas, leg, const Offset(-6.5, 3.6), Offset(-15 + step * 1.3, 8.5), Offset(-23, 12.5 - step));
    _jointedLeg(canvas, leg, const Offset(-0.6, -4.0), Offset(-5.5 + step, -13.5), Offset(-13, -20 - step * 0.8));
    _jointedLeg(canvas, leg, const Offset(-0.6, 4.0), Offset(-5.5 - step, 13.5), Offset(-13, 20 + step * 0.8));
    _jointedLeg(canvas, leg, const Offset(7.0, -3.7), Offset(14 - step * 1.3, -11.0), Offset(22, -16 + step));
    _jointedLeg(canvas, leg, const Offset(7.0, 3.7), Offset(14 + step * 1.3, 11.0), Offset(22, 16 - step));

    canvas.drawOval(const Rect.fromLTWH(-22.0, -8.2, 17.6, 16.4), body);
    canvas.drawOval(const Rect.fromLTWH(-7.8, -6.1, 13.5, 12.2), body);
    canvas.drawOval(const Rect.fromLTWH(4.6, -7.1, 13.0, 14.2), head);

    canvas.drawOval(const Rect.fromLTWH(-17.4, -5.7, 8.6, 4.0), highlight);
    canvas.drawOval(const Rect.fromLTWH(-3.8, -4.0, 5.5, 2.7), highlight);
    canvas.drawCircle(const Offset(13.6, -2.1), 0.9, Paint()..color = Colors.black.withValues(alpha: opacity * 0.78));

    _antenna(canvas, fine, const Offset(15.4, -3.5), const Offset(22.5, -9.5), const Offset(28.8, -13.8));
    _antenna(canvas, fine, const Offset(15.4, 3.5), const Offset(22.5, 9.5), const Offset(28.8, 13.8));

    canvas.restore();
  }

  void _jointedLeg(Canvas canvas, Paint paint, Offset start, Offset bend, Offset end) {
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(bend.dx, bend.dy)
      ..lineTo(end.dx, end.dy);
    canvas.drawPath(path, paint);
  }

  void _antenna(Canvas canvas, Paint paint, Offset start, Offset bend, Offset end) {
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(bend.dx, bend.dy, end.dx, end.dy);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _AntSwarmPainter oldDelegate) => oldDelegate.t != t;
}





