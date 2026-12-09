import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../core/widgets.dart';

final _popPlayer = AudioPlayer();
final _farewellPlayer = AudioPlayer();
Future<void> _playSound(AudioPlayer player, String filename) async {
  try {
    await player.stop();
    await player.play(AssetSource('sounds/$filename'), volume: 0.1);
  } catch (_) {}
}

class ChatEntrance extends StatefulWidget {
  const ChatEntrance({super.key});
  @override
  State<ChatEntrance> createState() => _ChatEntranceState();
}

class _ChatEntranceState extends State<ChatEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation;
  bool _popped = false;
  @override
  void initState() {
    super.initState();
    _animation =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 950),
          )
          ..addListener(() {
            if (!_popped && _animation.value >= 500 / 950) {
              _popped = true;
              unawaited(_playSound(_popPlayer, 'pop.mp3'));
            }
          })
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && mounted) {
              Navigator.of(context).pop();
            }
          })
          ..forward();
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: AbsorbPointer(
      child: Material(
        color: Colors.transparent,
        child: LayoutBuilder(
          builder: (context, bounds) => AnimatedBuilder(
            animation: _animation,
            builder: (context, _) {
              final t = _animation.value;
              final balloonWidth = context.u(155);
              final balloonHeight = balloonWidth * 1.3;
              final rise = Curves.easeOutCubic.transform(
                (t / .73).clamp(0.0, 1.0).toDouble(),
              );
              final burst = ((t - .73) / .27).clamp(0.0, 1.0).toDouble();
              return Stack(
                children: [
                  if (t < .73)
                    Positioned(
                      left: (bounds.maxWidth - balloonWidth) / 2,
                      top:
                          bounds.maxHeight -
                          (bounds.maxHeight * .5 + balloonHeight * .36) * rise,
                      child: Transform.scale(
                        scale: 1 + .08 * rise,
                        child: const Balloon(size: 155),
                      ),
                    ),
                  if (t >= .73)
                    Center(
                      child: CustomPaint(
                        size: Size(context.u(240), context.u(240)),
                        painter: _BurstPainter(burst),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _BurstPainter extends CustomPainter {
  final double t;
  _BurstPainter(this.t);
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..color = AppColors.red.withValues(alpha: 1 - t)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 10; i++) {
      final a = i * math.pi / 5;
      final direction = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        center + direction * (18 + 40 * t),
        center + direction * (32 + 42 * t),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter oldDelegate) => oldDelegate.t != t;
}

class ChatFarewell extends StatefulWidget {
  const ChatFarewell({super.key});
  @override
  State<ChatFarewell> createState() => _ChatFarewellState();
}

class _ChatFarewellState extends State<ChatFarewell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wave;
  @override
  void initState() {
    super.initState();
    _wave =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 800),
          )
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed &&
                mounted &&
                ModalRoute.of(context)?.isCurrent == true) {
              Navigator.of(context).pop();
            }
          })
          ..forward();
    unawaited(_playSound(_farewellPlayer, 'byebye.mp3'));
  }

  @override
  void dispose() {
    _wave.dispose();
    unawaited(_farewellPlayer.stop().catchError((Object _) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _wave,
            child: const CustomPaint(
              size: Size(128, 144),
              painter: _GlovePainter(),
            ),
            builder: (context, child) => Transform.rotate(
              angle: math.sin(_wave.value * math.pi * 6) * .42,
              alignment: const Alignment(0, .85),
              child: child,
            ),
          ),
        ],
      ),
    ),
  );
}

class _GlovePainter extends CustomPainter {
  const _GlovePainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 160, size.height / 160);
    final hand = Path()
      ..moveTo(58, 119)
      ..cubicTo(45, 108, 31, 88, 26, 79)
      ..cubicTo(20, 67, 30, 59, 39, 66)
      ..lineTo(52, 80)
      ..lineTo(35, 39)
      ..cubicTo(30, 25, 44, 19, 51, 33)
      ..lineTo(66, 65)
      ..lineTo(59, 20)
      ..cubicTo(57, 6, 73, 5, 77, 19)
      ..lineTo(85, 61)
      ..lineTo(92, 24)
      ..cubicTo(95, 10, 111, 14, 109, 29)
      ..lineTo(104, 68)
      ..lineTo(119, 43)
      ..cubicTo(127, 30, 140, 39, 134, 52)
      ..lineTo(119, 91)
      ..cubicTo(115, 106, 106, 117, 100, 122)
      ..close();
    final cuff = Path()
      ..moveTo(54, 119)
      ..quadraticBezierTo(80, 125, 104, 119)
      ..lineTo(103, 138)
      ..quadraticBezierTo(80, 145, 55, 138)
      ..close();
    final outline = Paint()
      ..color = const Color(0xff333333)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    for (final p in [hand, cuff]) {
      canvas.drawPath(p, Paint()..color = Colors.white);
      canvas.drawPath(p, outline);
    }
    canvas.drawPath(
      Path()
        ..moveTo(66, 89)
        ..quadraticBezierTo(85, 75, 102, 90),
      outline,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ThinkingDots extends StatefulWidget {
  const ThinkingDots({super.key});
  @override
  State<ThinkingDots> createState() => _ThinkingDotsState();
}

class _ThinkingDotsState extends State<ThinkingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Waiting for Mr. P. Wise',
    child: RepaintBoundary(
      child: SizedBox(
        height: 24,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 3; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Transform.translate(
                    offset: Offset(
                      0,
                      -4 *
                          math.max(
                            0.0,
                            math.sin((_c.value - i * .16) * 2 * math.pi),
                          ),
                    ),
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.red,
                      ),
                      child: SizedBox.square(dimension: 7),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
