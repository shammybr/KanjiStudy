import 'dart:ui';
import 'package:flutter/material.dart';

class UserDrawingCanvas extends CustomPainter {
  final List<Offset?> points;

  UserDrawingCanvas({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue // Color of the user's drawing ink
      ..strokeWidth = 10.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < points.length - 1; i++) {
      // If two consecutive points exist, draw a line between them
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      } 
      // If a single point is tapped without dragging, draw a dot
      else if (points[i] != null && points[i + 1] == null) {
        canvas.drawPoints(PointMode.points, [points[i]!], paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant UserDrawingCanvas oldDelegate) => true;
}