import 'package:flutter/material.dart';
import 'dart:math' as math;

class AnimatedTimerRing extends StatefulWidget {
  final double progress;
  final bool isRunning;
  final bool isBreakTime;
  final String timeDisplay;
  final double size;

  const AnimatedTimerRing({
    super.key,
    required this.progress,
    required this.isRunning,
    required this.isBreakTime,
    required this.timeDisplay,
    this.size = 280,
  });

  @override
  State<AnimatedTimerRing> createState() => _AnimatedTimerRingState();
}

class _AnimatedTimerRingState extends State<AnimatedTimerRing>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isRunning ? _pulseAnimation.value : 1.0,
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Background circle with subtle gradient
                Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.grey.shade50, Colors.white],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                ),
                // Progress ring
                CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: _TimerRingPainter(
                    progress: widget.progress,
                    isBreakTime: widget.isBreakTime,
                  ),
                ),
                // Center content
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Time display
                    Text(
                      widget.timeDisplay,
                      style: TextStyle(
                        fontSize: widget.size * 0.18,
                        fontWeight: FontWeight.bold,
                        color:
                            widget.isBreakTime
                                ? Colors.green.shade700
                                : Colors.indigo.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Status text
                    Text(
                      widget.isBreakTime ? 'Break Time' : 'Focus Time',
                      style: TextStyle(
                        fontSize: widget.size * 0.06,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TimerRingPainter extends CustomPainter {
  final double progress;
  final bool isBreakTime;

  _TimerRingPainter({required this.progress, required this.isBreakTime});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 20;

    // Background ring
    final backgroundPaint =
        Paint()
          ..color = Colors.grey.shade200
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    // Progress ring with gradient
    final progressPaint =
        Paint()
          ..shader = LinearGradient(
            colors:
                isBreakTime
                    ? [Colors.green.shade400, Colors.green.shade600]
                    : [Colors.indigo.shade400, Colors.indigo.shade600],
          ).createShader(Rect.fromCircle(center: center, radius: radius))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2, // Start from top
      2 * math.pi * progress,
      false,
      progressPaint,
    );

    // Glow effect on progress end
    if (progress > 0) {
      final glowPaint =
          Paint()
            ..color = (isBreakTime ? Colors.green : Colors.indigo).withOpacity(
              0.3,
            )
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

      final endAngle = -math.pi / 2 + (2 * math.pi * progress);
      final glowX = center.dx + radius * math.cos(endAngle);
      final glowY = center.dy + radius * math.sin(endAngle);

      canvas.drawCircle(Offset(glowX, glowY), 8, glowPaint);
    }
  }

  @override
  bool shouldRepaint(_TimerRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isBreakTime != isBreakTime;
  }
}
