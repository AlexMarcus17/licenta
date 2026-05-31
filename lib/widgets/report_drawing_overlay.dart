import 'package:flutter/material.dart';

class DrawStroke {
  final Color color;
  final List<Offset> points;

  const DrawStroke({
    required this.color,
    required this.points,
  });

  DrawStroke copyWith({Color? color, List<Offset>? points}) {
    return DrawStroke(
      color: color ?? this.color,
      points: points ?? this.points,
    );
  }
}

class ReportDrawingPainter extends CustomPainter {
  final List<DrawStroke> strokes;
  final double strokeWidth;

  ReportDrawingPainter({
    required this.strokes,
    this.strokeWidth = 4,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;

      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      if (stroke.points.length == 1) {
        canvas.drawCircle(stroke.points.first, strokeWidth / 2, paint);
        continue;
      }

      final path = Path()..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (var i = 1; i < stroke.points.length; i++) {
        path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant ReportDrawingPainter oldDelegate) {
    if (oldDelegate.strokes.length != strokes.length ||
        oldDelegate.strokeWidth != strokeWidth) {
      return true;
    }
    for (var i = 0; i < strokes.length; i++) {
      if (oldDelegate.strokes[i].points.length != strokes[i].points.length) {
        return true;
      }
    }
    return false;
  }
}

class ReportDrawingOverlay extends StatelessWidget {
  final List<DrawStroke> strokes;
  final DrawStroke? activeStroke;
  final VoidCallback onPanStart;
  final ValueChanged<Offset> onPanUpdate;
  final VoidCallback onPanEnd;

  const ReportDrawingOverlay({
    super.key,
    required this.strokes,
    required this.activeStroke,
    required this.onPanStart,
    required this.onPanUpdate,
    required this.onPanEnd,
  });

  List<DrawStroke> get _allStrokes {
    if (activeStroke == null) return strokes;
    return [...strokes, activeStroke!];
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: ReportDrawingPainter(strokes: _allStrokes),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (_) => onPanStart(),
          onPanUpdate: (details) => onPanUpdate(details.localPosition),
          onPanEnd: (_) => onPanEnd(),
        ),
      ],
    );
  }
}
