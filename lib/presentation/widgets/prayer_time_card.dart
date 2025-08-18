import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'glassmorphic_container.dart';
import 'neumorphic_button.dart';
import 'dart:math' as math;

class ModernPrayerTimeCard extends StatelessWidget {
  final String prayerName;
  final String prayerTime;
  final IconData icon;
  final bool isNext;
  final bool isPassed;
  final Duration? timeRemaining;
  final VoidCallback? onNotificationToggle;
  final bool notificationEnabled;
  final int index;

  const ModernPrayerTimeCard({
    Key? key,
    required this.prayerName,
    required this.prayerTime,
    required this.icon,
    this.isNext = false,
    this.isPassed = false,
    this.timeRemaining,
    this.onNotificationToggle,
    this.notificationEnabled = true,
    this.index = 0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GlassmorphicCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      borderRadius: 24,
      child: Row(
        children: [
          // Prayer Icon
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isNext
                    ? [colorScheme.primary, colorScheme.primary.withOpacity(0.7)]
                    : isPassed
                        ? [Colors.grey, Colors.grey.withOpacity(0.7)]
                        : [colorScheme.secondary, colorScheme.secondary.withOpacity(0.7)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                if (isNext)
                  BoxShadow(
                    color: colorScheme.primary.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
              ],
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 28,
            ),
          ).animate()
              .scale(
                delay: (100 * index).ms,
                duration: 400.ms,
                curve: Curves.easeOutBack,
              ),

          const SizedBox(width: 16),

          // Prayer Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      prayerName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isPassed
                            ? colorScheme.onSurface.withOpacity(0.5)
                            : colorScheme.onSurface,
                      ),
                    ),
                    if (isNext) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'NEXT',
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ).animate()
                          .scale(
                            duration: 300.ms,
                            curve: Curves.easeOutBack,
                          )
                          .then()
                          .animate(onPlay: (controller) => controller.repeat())
                          .shimmer(duration: 2.seconds),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  prayerTime,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isPassed
                        ? colorScheme.onSurface.withOpacity(0.5)
                        : colorScheme.onSurface,
                  ),
                ),
                if (timeRemaining != null && isNext) ...[
                  const SizedBox(height: 4),
                  Text(
                    _formatTimeRemaining(timeRemaining!),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Notification Toggle
          if (onNotificationToggle != null)
            NeumorphicIconButton(
              icon: notificationEnabled
                  ? Icons.notifications_active
                  : Icons.notifications_off_outlined,
              onPressed: onNotificationToggle,
              size: 40,
              iconColor: notificationEnabled
                  ? colorScheme.primary
                  : colorScheme.onSurface.withOpacity(0.5),
            ),
        ],
      ),
    ).animate()
        .fadeIn(
          delay: (100 * index).ms,
          duration: 600.ms,
        )
        .slideX(
          begin: 0.1,
          end: 0,
          delay: (100 * index).ms,
          duration: 600.ms,
          curve: Curves.easeOutCubic,
        );
  }

  String _formatTimeRemaining(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    
    if (hours > 0) {
      return 'in ${hours}h ${minutes}m';
    } else {
      return 'in ${minutes} minutes';
    }
  }
}

// Circular Prayer Progress Widget
class PrayerProgressWidget extends StatefulWidget {
  final List<Map<String, dynamic>> prayers;
  final String currentPrayer;
  final double progress;

  const PrayerProgressWidget({
    Key? key,
    required this.prayers,
    required this.currentPrayer,
    required this.progress,
  }) : super(key: key);

  @override
  State<PrayerProgressWidget> createState() => _PrayerProgressWidgetState();
}

class _PrayerProgressWidgetState extends State<PrayerProgressWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _progressAnimation = Tween<double>(
      begin: 0,
      end: widget.progress,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));
    _controller.forward();
  }

  @override
  void didUpdateWidget(PrayerProgressWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _progressAnimation = Tween<double>(
        begin: oldWidget.progress,
        end: widget.progress,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ));
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GlassmorphicContainer(
      width: 280,
      height: 280,
      borderRadius: 140,
      padding: const EdgeInsets.all(20),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Circle
          CustomPaint(
            size: const Size(240, 240),
            painter: CircularProgressPainter(
              progress: 1.0,
              color: colorScheme.onSurface.withOpacity(0.1),
              strokeWidth: 8,
            ),
          ),

          // Progress Arc
          AnimatedBuilder(
            animation: _progressAnimation,
            builder: (context, child) {
              return CustomPaint(
                size: const Size(240, 240),
                painter: CircularProgressPainter(
                  progress: _progressAnimation.value,
                  color: colorScheme.primary,
                  strokeWidth: 12,
                ),
              );
            },
          ),

          // Prayer Markers
          ...List.generate(widget.prayers.length, (index) {
            final angle = (index / widget.prayers.length) * 2 * math.pi - math.pi / 2;
            final prayer = widget.prayers[index];
            final isActive = prayer['name'] == widget.currentPrayer;
            
            return Transform.translate(
              offset: Offset(
                100 * math.cos(angle),
                100 * math.sin(angle),
              ),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isActive
                      ? colorScheme.primary
                      : colorScheme.surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colorScheme.primary,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isActive
                          ? colorScheme.primary.withOpacity(0.3)
                          : Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    prayer['icon'],
                    color: isActive
                        ? Colors.white
                        : colorScheme.primary,
                    size: 20,
                  ),
                ),
              ).animate()
                  .scale(
                    delay: (100 * index).ms,
                    duration: 400.ms,
                    curve: Curves.easeOutBack,
                  ),
            );
          }),

          // Center Content
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.currentPrayer,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${(widget.progress * 100).toInt()}%',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate()
        .scale(
          duration: 800.ms,
          curve: Curves.easeOutBack,
        )
        .fadeIn(duration: 600.ms);
  }
}

// Custom Painter for Circular Progress
class CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;

  CircularProgressPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}