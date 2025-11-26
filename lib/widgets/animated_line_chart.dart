import 'package:flutter/material.dart';
import 'package:task_strategy_app/theme/theme.dart';

class AnimatedLineChart extends StatefulWidget {
  final List<double> data;
  final List<String> labels;
  final double maxValue;

  const AnimatedLineChart({
    super.key,
    required this.data,
    required this.labels,
    required this.maxValue,
  });

  @override
  State<AnimatedLineChart> createState() => _AnimatedLineChartState();
}

class _AnimatedLineChartState extends State<AnimatedLineChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return CustomPaint(
          painter: LineChartPainter(
            data: widget.data,
            labels: widget.labels,
            maxValue: widget.maxValue,
            animationValue: _animation.value,
          ),
          child: Container(),
        );
      },
    );
  }
}

class LineChartPainter extends CustomPainter {
  final List<double> data;
  final List<String> labels;
  final double maxValue;
  final double animationValue;

  LineChartPainter({
    required this.data,
    required this.labels,
    required this.maxValue,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint =
        Paint()
          ..color = AppTheme.statusInProgress
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;

    final fillPaint =
        Paint()
          ..color = AppTheme.statusInProgress.withOpacity(0.1)
          ..style = PaintingStyle.fill;

    final dotPaint =
        Paint()
          ..color = AppTheme.statusInProgress
          ..style = PaintingStyle.fill;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    // Calculate positions
    final chartHeight = size.height - 30; // Leave space for labels
    final chartWidth = size.width - 40; // Padding
    final spacing = chartWidth / (data.length - 1);

    final points = <Offset>[];
    for (int i = 0; i < data.length; i++) {
      final x = 20 + (i * spacing);
      final normalizedValue = maxValue > 0 ? data[i] / maxValue : 0;
      final y = chartHeight - (normalizedValue * chartHeight * animationValue);
      points.add(Offset(x, y));
    }

    // Draw gradient fill under the line
    if (points.length > 1) {
      final fillPath = Path();
      fillPath.moveTo(points.first.dx, chartHeight);
      for (var point in points) {
        fillPath.lineTo(point.dx, point.dy);
      }
      fillPath.lineTo(points.last.dx, chartHeight);
      fillPath.close();
      canvas.drawPath(fillPath, fillPaint);
    }

    // Draw smooth curve line
    if (points.length > 1) {
      final path = Path();
      path.moveTo(points[0].dx, points[0].dy);

      for (int i = 0; i < points.length - 1; i++) {
        final current = points[i];
        final next = points[i + 1];

        // Calculate control points for smooth curve
        final controlPointX = current.dx + (next.dx - current.dx) / 2;

        path.cubicTo(
          controlPointX,
          current.dy,
          controlPointX,
          next.dy,
          next.dx,
          next.dy,
        );
      }

      canvas.drawPath(path, paint);
    }

    // Draw dots and labels
    for (int i = 0; i < points.length; i++) {
      final point = points[i];

      // Draw dot
      canvas.drawCircle(point, 5, dotPaint);
      canvas.drawCircle(point, 3, Paint()..color = Colors.white);

      // Draw label
      textPainter.text = TextSpan(
        text: labels[i],
        style: const TextStyle(color: Colors.grey, fontSize: 12),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(point.dx - textPainter.width / 2, chartHeight + 10),
      );
    }
  }

  @override
  bool shouldRepaint(LineChartPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.data != data;
  }
}
