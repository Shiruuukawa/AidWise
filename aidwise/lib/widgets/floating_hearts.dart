import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class FloatingHearts extends StatefulWidget {
  const FloatingHearts({super.key});
  @override
  State<FloatingHearts> createState() => _FloatingHeartsState();
}

class _FloatingHeartsState extends State<FloatingHearts>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..forward();
  final _random = math.Random();
  late final List<List<double>> _particles = List.generate(
    65,
    (_) => [
      _random.nextDouble(),
      _random.nextDouble(),
      _random.nextDouble(),
      _random.nextDouble(),
    ],
  );
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            painter: _HeartPainter(_controller.value, _particles),
            size: Size.infinite,
          ),
        ),
      ),
    ),
  );
}

class _HeartPainter extends CustomPainter {
  final double progress;
  final List<List<double>> particles;
  const _HeartPainter(this.progress, this.particles);
  @override
  void paint(Canvas canvas, Size size) {
    const colors = [
      Color(0xff7e22ce),
      Color(0xffa855f7),
      Color(0xffc084fc),
      Color(0xff8b5cf6),
    ];
    for (var i = 0; i < particles.length; i++) {
      final p = particles[i];
      final t = (progress - p[1] * .4) / (.6 - p[2] * .15);
      if (t <= 0 || t >= 1) continue;
      final opacity = math.min(1.0, math.min(t * 8, (1 - t) * 6));
      final x = p[0] * size.width + math.sin(t * math.pi * 2 + p[2] * 8) * 15;
      final y = size.height + 30 - t * (size.height + 70);
      final r = 7 + p[3] * 12;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(math.sin(t * 4 + p[0]) * .4);
      canvas.scale(r);
      final path = Path()
        ..moveTo(0, .9)
        ..cubicTo(-1.8, -.2, -.9, -1.4, 0, -.5)
        ..cubicTo(.9, -1.4, 1.8, -.2, 0, .9)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..color = colors[i % colors.length].withValues(alpha: opacity * .82),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _HeartPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
