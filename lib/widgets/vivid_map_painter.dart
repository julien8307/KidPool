import 'package:flutter/material.dart';
import '../models/models.dart';

class VividMapPainter extends CustomPainter {
  final TripStatus status;
  VividMapPainter({required this.status});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFFE8ECE9),
    );

    final roadBg = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke;

    final routeGps = Paint()
      ..color = const Color(0xFF2563EB)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(size.width * 0.15, size.height * 0.80)
      ..cubicTo(
        size.width * 0.30,
        size.height * 0.30,
        size.width * 0.60,
        size.height * 0.85,
        size.width * 0.85,
        size.height * 0.25,
      );

    canvas.drawPath(path, roadBg);
    canvas.drawPath(path, routeGps);

    double progress = 0.1;
    if (status == TripStatus.enRoute) progress = 0.40;
    if (status == TripStatus.pickedUp) progress = 0.75;
    if (status == TripStatus.droppedOff) progress = 1.0;

    final metrics = path.computeMetrics().first;
    final tangent = metrics.getTangentForOffset(metrics.length * progress);
    if (tangent != null) {
      canvas.drawCircle(tangent.position, 8, Paint()..color = Colors.white);
      canvas.drawCircle(tangent.position, 6, Paint()..color = const Color(0xFF1D4ED8));
    }
  }

  @override
  bool shouldRepaint(covariant VividMapPainter oldDelegate) => oldDelegate.status != status;
}