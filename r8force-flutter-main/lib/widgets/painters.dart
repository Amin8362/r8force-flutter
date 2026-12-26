import 'dart:math';
import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/format.dart';

/// تایمر شمارش معکوس دایره‌ای — معادل widgets/progress_ring.py (CircularTimer).
class CircularTimer extends StatelessWidget {
  final double progress; // 0..1 (1 = زمان کامل باقی مانده)
  final String label; // متن وسط، مثلاً "۰۱:۲۴"
  final Color ringColor;
  final Color trackColor;
  final double size;

  const CircularTimer({
    super.key,
    required this.progress,
    required this.label,
    required this.ringColor,
    this.trackColor = const Color(0x22000000),
    this.size = 120,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _RingPainter(progress: progress, ringColor: ringColor, trackColor: trackColor),
          ),
          Text(
            label,
            style: TextStyle(fontSize: size * 0.2, fontWeight: FontWeight.w800, color: ringColor),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color ringColor;
  final Color trackColor;

  _RingPainter({required this.progress, required this.ringColor, required this.trackColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = min(size.width, size.height) / 2 - 8;
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;
    canvas.drawCircle(center, radius, trackPaint);

    final ringPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    final sweep = 2 * pi * progress.clamp(0, 1);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      sweep,
      false,
      ringPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.ringColor != ringColor;
}

/// نمودار دونات درصد — معادل widgets/donut.py (DonutChart).
class DonutChart extends StatelessWidget {
  final int percent; // 0..100
  final String subText; // مثلاً "۳ از ۴۰"
  final Palette palette;
  final double size;

  const DonutChart({
    super.key,
    required this.percent,
    required this.subText,
    required this.palette,
    this.size = 140,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _DonutPainter(
              percent: percent,
              color: percent >= 70 ? palette.success : (percent >= 40 ? palette.warning : palette.danger),
              trackColor: palette.textMuted.withOpacity(0.2),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${toPersianDigits(percent)}٪',
                  style: TextStyle(fontSize: size * 0.18, fontWeight: FontWeight.w800, color: palette.text)),
              Text(subText, style: TextStyle(fontSize: size * 0.08, color: palette.textMuted)),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final int percent;
  final Color color;
  final Color trackColor;

  _DonutPainter({required this.percent, required this.color, required this.trackColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = min(size.width, size.height) / 2 - 10;
    final strokeWidth = size.width * 0.12;

    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, track);

    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final sweep = 2 * pi * (percent.clamp(0, 100) / 100);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -pi / 2, sweep, false, arc);
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) => oldDelegate.percent != percent;
}

/// پس‌زمینهٔ «مدار» دیجیتال برای صفحات دسکتاپ R8Force — معادل circuit_background.py.
class CircuitBackground extends StatelessWidget {
  final Widget child;
  const CircuitBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.3),
                radius: 1.3,
                colors: [Color(0xFF15283F), Color(0xFF070F1A)],
              ),
            ),
          ),
        ),
        Positioned.fill(child: CustomPaint(painter: _CircuitPainter())),
        child,
      ],
    );
  }
}

class _CircuitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0x1A5FD0C4)
      ..strokeWidth = 1;
    const step = 42.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final nodePaint = Paint()..color = const Color(0x445FD0C4);
    final rnd = Random(7);
    for (var i = 0; i < 26; i++) {
      final p = Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height);
      canvas.drawCircle(p, 2.2, nodePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CircuitPainter oldDelegate) => false;
}

/// نشان لوزی‌شکل طلایی/فیروزه‌ای با متن R8 — معادل widgets/r8_logo.py.
class R8Logo extends StatelessWidget {
  final double size;
  const R8Logo({super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _R8LogoPainter()),
    );
  }
}

class _R8LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height / 2)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(0, size.height / 2)
      ..close();
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFC9A227), Color(0xFF5FD0C4)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(path, paint);

    final textPainter = TextPainter(
      text: TextSpan(
        text: 'R8',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: size.width * 0.32,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset((size.width - textPainter.width) / 2, (size.height - textPainter.height) / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _R8LogoPainter oldDelegate) => false;
}

/// گرهٔ یک مرحله در نقشهٔ بازی — معادل widgets/stage_node.py.
class StageNode extends StatelessWidget {
  final int stage;
  final bool locked;
  final bool current;
  final int stars; // 0..3
  final VoidCallback? onTap;

  const StageNode({
    super.key,
    required this.stage,
    required this.locked,
    required this.current,
    required this.stars,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = locked
        ? const Color(0xFFB9C4C8)
        : (current ? const Color(0xFF2F8FD8) : const Color(0xFF3FBF6F));
    return GestureDetector(
      onTap: locked ? null : onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!locked)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                3,
                (i) => Icon(
                  Icons.star_rounded,
                  size: 14,
                  color: i < stars ? const Color(0xFFFFC94D) : Colors.white.withOpacity(0.4),
                ),
              ),
            ),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: bg,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [BoxShadow(color: bg.withOpacity(0.5), blurRadius: 8)],
            ),
            alignment: Alignment.center,
            child: locked
                ? const Icon(Icons.lock_rounded, color: Colors.white)
                : Text(
                    toPersianDigits(stage),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
                  ),
          ),
        ],
      ),
    );
  }
}
