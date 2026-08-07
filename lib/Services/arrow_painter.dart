// arrow_painter.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:path_drawing/path_drawing.dart';
import 'dart:math';

class ArrowPainter extends CustomPainter {
  final double originalSvgWidth;
  final double originalSvgHeight;
  final String pathData; // Accepts the specific stroke string
  final double animationValue; 

  ArrowPainter({
    required this.originalSvgWidth, 
    required this.originalSvgHeight,
    required this.pathData,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (pathData.isEmpty) return;

    final double scaleX = size.width / originalSvgWidth;
    final double scaleY = size.height / originalSvgHeight;
    canvas.scale(scaleX, scaleY);

    final paint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.stroke 
      ..strokeWidth = 20.0 // Visually correct for a 109x109 grid
      ..strokeCap = StrokeCap.round 
      ..strokeJoin = StrokeJoin.round; 

    Path basePath = parseSvgPathData(pathData);
    Path animatedPath = Path();
    
    // 2. Calculate how much of the path to extract based on the 0.0 -> 1.0 value
    for (final metric in basePath.computeMetrics()) {
      final double extractLength = metric.length * animationValue;
      // 3. Extract from 0.0 up to the current animation length
      animatedPath.addPath(metric.extractPath(0.0, extractLength), Offset.zero);
    }

    // 4. Send the partially drawn path to your arrow logic
    // The arrow will now dynamically travel along the line as it draws!
    Path finalPath = addArrowhead(animatedPath);
    
    canvas.drawPath(finalPath, paint);

    
  }


  Path addArrowhead(Path path) {
    final List<PathMetric> metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return path;

    final PathMetric metric = metrics.last;
    if (metric.length == 0) return path;

    final Tangent? tangent = metric.getTangentForOffset(metric.length - 0.1);
    if (tangent == null) return path;

    // DYNAMIC ARROW SIZE: 25% of the stroke length, bounded between 5.0 and 15.0
    final double arrowLength = (metric.length * 0.25).clamp(5.0, 80.0); 
    const double arrowAngle = pi / 4; 

    final Offset endPoint = tangent.position;
    final double angle = -tangent.angle; // Inverted as you noticed earlier

    final Offset wing1 = Offset(
      endPoint.dx - arrowLength * cos(angle - arrowAngle),
      endPoint.dy - arrowLength * sin(angle - arrowAngle),
    );

    final Offset wing2 = Offset(
      endPoint.dx - arrowLength * cos(angle + arrowAngle),
      endPoint.dy - arrowLength * sin(angle + arrowAngle),
    );

    path.moveTo(endPoint.dx, endPoint.dy);
    path.lineTo(wing1.dx, wing1.dy);

    path.moveTo(endPoint.dx, endPoint.dy);
    path.lineTo(wing2.dx, wing2.dy);

    return path;
  }

  @override
  bool shouldRepaint(covariant ArrowPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue || 
           oldDelegate.pathData != pathData;
  }
}