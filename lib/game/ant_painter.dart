import 'dart:math';
import 'dart:ui';

/// Draws one cute ant facing +x at [c], [s] long, rotated by [angle].
/// [phase] drives the leg wiggle. Used by the game and the menus.
void drawAnt(Canvas canvas, Offset c, double s, Color color, {double angle = 0, double phase = 0}) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.rotate(angle);
  final dark = Color.lerp(color, const Color(0xFF29243A), 0.45)!;
  final leg = Paint()
    ..color = dark
    ..strokeWidth = max(1.0, s * 0.06)
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  // Three pairs of legs, alternating like a real walk.
  for (var i = 0; i < 3; i++) {
    final x = s * (-0.08 + i * 0.12);
    final swing = sin(phase + i * pi) * s * 0.09;
    canvas.drawLine(Offset(x, 0), Offset(x - s * 0.06 + swing, -s * 0.3), leg);
    canvas.drawLine(Offset(x, 0), Offset(x - s * 0.06 - swing, s * 0.3), leg);
  }
  // Antennae.
  canvas.drawLine(Offset(s * 0.3, -s * 0.05), Offset(s * 0.48, -s * 0.2), leg);
  canvas.drawLine(Offset(s * 0.3, s * 0.05), Offset(s * 0.48, s * 0.2), leg);
  final body = Paint()..color = color;
  final edge = Paint()
    ..color = dark
    ..style = PaintingStyle.stroke
    ..strokeWidth = max(1.0, s * 0.04);
  for (final (x, rx, ry) in [(-0.27, 0.2, 0.16), (0.0, 0.11, 0.09), (0.24, 0.14, 0.13)]) {
    final r = Rect.fromCenter(center: Offset(s * x, 0), width: s * rx * 2, height: s * ry * 2);
    canvas.drawOval(r, body);
    canvas.drawOval(r, edge);
  }
  // Shine on the abdomen.
  canvas.drawOval(
    Rect.fromCenter(center: Offset(-s * 0.31, -s * 0.06), width: s * 0.12, height: s * 0.06),
    Paint()..color = const Color(0x88FFFFFF),
  );
  // Big friendly eyes.
  final white = Paint()..color = const Color(0xFFFFFFFF);
  final pupil = Paint()..color = const Color(0xFF29243A);
  for (final y in [-0.055, 0.055]) {
    canvas.drawCircle(Offset(s * 0.28, s * y), s * 0.045, white);
    canvas.drawCircle(Offset(s * 0.295, s * y), s * 0.024, pupil);
  }
  canvas.restore();
}

/// One food pixel: rounded tile with a soft shine and a darker base.
void drawPixel(Canvas canvas, Rect r, Color color, [double alpha = 1]) {
  final rr = RRect.fromRectAndRadius(r.deflate(r.width * 0.04), Radius.circular(r.width * 0.22));
  canvas.drawRRect(rr, Paint()..color = Color.lerp(color, const Color(0xFF29243A), 0.18)!.withValues(alpha: alpha));
  final top = RRect.fromRectAndRadius(
    Rect.fromLTWH(rr.left, rr.top, rr.width, rr.height * 0.84),
    Radius.circular(r.width * 0.22),
  );
  canvas.drawRRect(top, Paint()..color = color.withValues(alpha: alpha));
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(rr.left + r.width * 0.16, rr.top + r.height * 0.12, r.width * 0.3, r.height * 0.16),
      Radius.circular(r.width * 0.1),
    ),
    Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.45 * alpha),
  );
}
