import 'dart:math';
import 'package:flutter/material.dart';
import '../models/sound_event.dart';

class SoundPainter extends CustomPainter {
  final SoundEvent? currentEvent;
  final double phase;
  final double amplitude;

  SoundPainter({
    required this.currentEvent,
    required this.phase,
    required this.amplitude,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (currentEvent == null) {
      _drawIdle(canvas, size);
      return;
    }

    final profile = currentEvent!.profile;
    print(profile.displayName);
    final amp = (amplitude * 0.6 + currentEvent!.amplitude * 0.4).clamp(0.0, 1.0);

    switch (profile.visualStyle) {
      case VisualStyle.sharpPulse:
        _drawSharpPulse(canvas, size, profile, amp);
      case VisualStyle.ripple:
        _drawRipple(canvas, size, profile, amp);
      case VisualStyle.fracture:
        _drawFracture(canvas, size, profile, amp);
      case VisualStyle.softWave:
        _drawSoftWave(canvas, size, profile, amp);
      case VisualStyle.radialBurst:
        _drawRadialBurst(canvas, size, profile, amp);
      case VisualStyle.steadyGlow:
        _drawSteadyGlow(canvas, size, profile, amp);
      case VisualStyle.chaosSpike:
        _drawChaosSpike(canvas, size, profile, amp);
    }
  }

  void _drawIdle(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final breathe = sin(phase * pi * 2);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (int i = 0; i < 3; i++) {
      final r = 24.0 + i * 18 + breathe * 5;
      paint.color = const Color(0xFF37474F).withValues(alpha : .25 - i * 0.06);
      canvas.drawCircle(center, r, paint);
    }
  }

  void _drawSharpPulse(Canvas canvas, Size size, SoundProfile profile, double amp) {
    final center = Offset(size.width / 2, size.height / 2);
    const spikeCount = 16;
    final baseRadius = 28.0 + amp * 50;
    final spikeHeight = 36 + amp * size.height * 0.28;

    final bgPaint = Paint()
      ..shader = RadialGradient(colors: [
        profile.primaryColor.withValues(alpha : 0.12 + amp * 0.18),
        Colors.transparent,
      ]).createShader(Rect.fromCircle(center: center, radius: size.width * 0.65));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < spikeCount; i++) {
      final angle = (i / spikeCount) * 2 * pi + phase * pi * 2;
      final flicker = amp * (0.6 + sin(phase * 8 + i) * 0.4);
      final outerR = baseRadius + spikeHeight * flicker;
      final innerR = baseRadius * 0.5;

      final outerX = center.dx + cos(angle) * outerR;
      final outerY = center.dy + sin(angle) * outerR;
      final left = Offset(
        center.dx + cos(angle - 0.15) * innerR,
        center.dy + sin(angle - 0.15) * innerR,
      );
      final right = Offset(
        center.dx + cos(angle + 0.15) * innerR,
        center.dy + sin(angle + 0.15) * innerR,
      );

      final path = Path()
        ..moveTo(outerX, outerY)
        ..lineTo(left.dx, left.dy)
        ..lineTo(right.dx, right.dy)
        ..close();

      paint.color = (i.isEven ? profile.primaryColor : profile.secondaryColor)
          .withValues(alpha : 0.65 + flicker * 0.35);
      canvas.drawPath(path, paint);
    }

    canvas.drawCircle(
      center,
      baseRadius * 0.4,
      Paint()
        ..color = profile.primaryColor.withValues(alpha : 0.85)
        ..style = PaintingStyle.fill,
    );
  }


  void _drawRipple(Canvas canvas, Size size, SoundProfile profile, double amp) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width * 0.85;

    for (int i = 0; i < 6; i++) {
      final t = ((phase + i / 6) % 1.0);
      final radius = t * maxRadius * (0.45 + amp * 0.55);
      final opacity = (1 - t) * 0.65;

      final paint = Paint()
        ..color = profile.primaryColor.withValues(alpha : opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5 + (1 - t) * 2.5;

      canvas.drawCircle(center, radius, paint);

      if (i % 2 == 0 && radius > 4) {
        canvas.drawCircle(
          center,
          radius * 0.94,
          Paint()
            ..color = profile.secondaryColor.withValues(alpha : opacity * 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );
      }
    }

    canvas.drawCircle(
      center,
      7 + amp * 14,
      Paint()
        ..color = profile.primaryColor.withValues(alpha : 0.55 + amp * 0.4)
        ..style = PaintingStyle.fill,
    );
  }

  void _drawFracture(Canvas canvas, Size size, SoundProfile profile, double amp) {
    final center = Offset(size.width / 2, size.height / 2);
    const shardCount = 20;

    final spreadT = sin(phase * pi).clamp(0.0, 1.0);
    final spread = (0.15 + spreadT * 0.85) * amp * size.width * 0.5;

    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < shardCount; i++) {

      final baseAngle = (i / shardCount) * 2 * pi;
      final angleWobble = sin(i * 2.3 + phase * pi * 2) * 0.25;
      final angle = baseAngle + angleWobble;

      final distRatio = 0.4 + ((i * 7919) % 100) / 100.0 * 0.6;
      final dist = spread * distRatio;

      final shardLen = 18.0 + ((i * 6271) % 100) / 100.0 * 55;
      final shardW = 2.5 + ((i * 3137) % 100) / 100.0 * 7;

      final tipX = center.dx + cos(angle) * dist;
      final tipY = center.dy + sin(angle) * dist;

      final path = Path()
        ..moveTo(tipX, tipY)
        ..lineTo(
          tipX + cos(angle + pi / 2) * shardW,
          tipY + sin(angle + pi / 2) * shardW,
        )
        ..lineTo(
          tipX - cos(angle) * shardLen,
          tipY - sin(angle) * shardLen,
        )
        ..lineTo(
          tipX - cos(angle + pi / 2) * shardW,
          tipY - sin(angle + pi / 2) * shardW,
        )
        ..close();

      final opacity = (0.4 + spreadT * 0.55).clamp(0.0, 1.0);
      paint.color = (i.isEven ? profile.primaryColor : profile.secondaryColor)
          .withValues(alpha : opacity);
      canvas.drawPath(path, paint);
    }

    final flashOpacity = (1.0 - phase).clamp(0.0, 0.6) * amp;
    canvas.drawCircle(
      center,
      10 + amp * 18,
      Paint()
        ..color = profile.primaryColor.withValues(alpha : flashOpacity)
        ..style = PaintingStyle.fill,
    );
  }

  void _drawSoftWave(Canvas canvas, Size size, SoundProfile profile, double amp) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    const layers = 4;
    for (int layer = 0; layer < layers; layer++) {
      final t = layer / layers;
      final yBase = size.height * (0.28 + t * 0.44);
      final waveAmp = (18 + amp * 55) * (1 - t * 0.35);
      final freq = 2.0 + layer * 0.6;
      final phaseOff = phase * 2 * pi + layer * pi / 3;

      paint.color = Color.lerp(profile.primaryColor, profile.secondaryColor, t)!
          .withValues(alpha : 0.38 + (1 - t) * 0.42);

      final path = Path();
      bool first = true;
      for (double x = 0; x <= size.width; x += 2) {
        final y = yBase + sin((x / size.width) * freq * pi * 2 + phaseOff) * waveAmp;
        first ? path.moveTo(x, y) : path.lineTo(x, y);
        first = false;
      }
      canvas.drawPath(path, paint);
    }
  }

  void _drawRadialBurst(Canvas canvas, Size size, SoundProfile profile, double amp) {
    final center = Offset(size.width / 2, size.height / 2);
    const rings = 5;

    for (int i = 0; i < rings; i++) {
      final t = ((phase * 1.8 + i / rings) % 1.0);
      final radius = t * size.width * 0.75 * (0.25 + amp * 0.75);
      final opacity = (1 - t).clamp(0.0, 1.0);

      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = profile.primaryColor.withValues(alpha : opacity * 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (1 - t) * 7,
      );
    }

    canvas.drawCircle(
      center,
      10 + amp * 18,
      Paint()
        ..color = profile.primaryColor.withValues(alpha : 0.85)
        ..style = PaintingStyle.fill,
    );
  }

  void _drawSteadyGlow(Canvas canvas, Size size, SoundProfile profile, double amp) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseR = 38.0 + amp * 48;
    const points = 80;

    final glowPaint = Paint()
      ..shader = RadialGradient(colors: [
        profile.primaryColor.withValues(alpha : 0.2 + amp * 0.18),
        Colors.transparent,
      ]).createShader(Rect.fromCircle(center: center, radius: baseR * 2.4));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), glowPaint);

    final path = Path();
    for (int i = 0; i <= points; i++) {
      final angle = (i / points) * 2 * pi;
      final noise = sin(angle * 3 + phase * 2 * pi) * 0.14 +
          sin(angle * 5 + phase * pi) * 0.09 +
          sin(angle * 7 - phase * 1.5 * pi) * 0.05;
      final r = baseR * (1 + noise * amp);
      final x = center.dx + cos(angle) * r;
      final y = center.dy + sin(angle) * r;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    path.close();

    canvas.drawPath(
      path,
      Paint()
        ..color = profile.primaryColor.withValues(alpha : 0.28 + amp * 0.2)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = profile.primaryColor.withValues(alpha : 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  void _drawChaosSpike(Canvas canvas, Size size, SoundProfile profile, double amp) {
    final center = Offset(size.width / 2, size.height / 2);
    const bolts = 8;
    const segments = 7;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (int b = 0; b < bolts; b++) {
      final baseAngle = (b / bolts) * 2 * pi;
      final angle = baseAngle + sin(phase * pi * 2 + b * 1.3) * 0.3;
      final length = 55 + amp * size.width * 0.32;
      final segLen = length / segments;

      final path = Path();
      var x = center.dx;
      var y = center.dy;
      path.moveTo(x, y);

      for (int s = 0; s < segments; s++) {

        final jag = sin(phase * pi * 4 + b * 2.7 + s * 1.9) * (14 + amp * 18);
        x += cos(angle) * segLen + cos(angle + pi / 2) * jag;
        y += sin(angle) * segLen + sin(angle + pi / 2) * jag;
        path.lineTo(x, y);
      }

      final brightness = 0.5 + sin(phase * pi * 3 + b) * 0.35;
      paint
        ..color = (b.isEven ? profile.primaryColor : profile.secondaryColor)
            .withValues(alpha : (0.55 + brightness * 0.4).clamp(0.0, 1.0))
        ..strokeWidth = 1.5 + amp * 2.5;

      canvas.drawPath(path, paint);
    }

    final flashR = 6.0 + amp * 12 + sin(phase * pi * 4) * 4;
    canvas.drawCircle(
      center,
      flashR,
      Paint()
        ..color = profile.secondaryColor.withValues(alpha : 0.7 + amp * 0.3)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(SoundPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.amplitude != amplitude ||
      oldDelegate.currentEvent?.profile.label != currentEvent?.profile.label;
}
