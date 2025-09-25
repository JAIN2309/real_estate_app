import 'package:flutter/material.dart';

class DashedBorderWidget extends StatelessWidget {
  final Widget child;
  final Color color;
  final double strokeWidth;
  final double dashLength;
  final double dashGap;
  final BorderRadius? borderRadius;

  const DashedBorderWidget({
    super.key,
    required this.child,
    this.color = Colors.grey,
    this.strokeWidth = 1.0,
    this.dashLength = 5.0,
    this.dashGap = 3.0,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: DashedBorderPainter(
        color: color,
        strokeWidth: strokeWidth,
        dashLength: dashLength,
        dashGap: dashGap,
        borderRadius: borderRadius,
      ),
      child: child,
    );
  }
}

class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashLength;
  final double dashGap;
  final BorderRadius? borderRadius;

  DashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.dashLength,
    required this.dashGap,
    this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    if (borderRadius != null) {
      _drawDashedRRect(canvas, size, paint);
    } else {
      _drawDashedRect(canvas, size, paint);
    }
  }

  void _drawDashedRect(Canvas canvas, Size size, Paint paint) {
    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    _drawDashedPath(canvas, path, paint);
  }

  void _drawDashedRRect(Canvas canvas, Size size, Paint paint) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = borderRadius!.toRRect(rect);
    final path = Path()..addRRect(rrect);
    _drawDashedPath(canvas, path, paint);
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    final pathMetrics = path.computeMetrics();
    for (final pathMetric in pathMetrics) {
      double distance = 0.0;
      bool draw = true;
      while (distance < pathMetric.length) {
        final length = draw ? dashLength : dashGap;
        if (distance + length > pathMetric.length) {
          if (draw) {
            final extractPath = pathMetric.extractPath(distance, pathMetric.length);
            canvas.drawPath(extractPath, paint);
          }
          break;
        } else {
          if (draw) {
            final extractPath = pathMetric.extractPath(distance, distance + length);
            canvas.drawPath(extractPath, paint);
          }
          distance += length;
          draw = !draw;
        }
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
