import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../providers/health_controller.dart';

class WeeklyBarChart extends StatelessWidget {
  final List<DailyMetricPoint> points;
  final double goalValue;
  final Color barColor;
  final Color todayBarColor;
  final String Function(double value) valueFormatter;
  final double height;

  const WeeklyBarChart({
    super.key,
    required this.points,
    required this.goalValue,
    required this.barColor,
    Color? todayBarColor,
    required this.valueFormatter,
    this.height = 175,
  }) : todayBarColor = todayBarColor ?? barColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final activeTextColor =
        isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
    final trackColor = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.black.withValues(alpha: 0.045);

    double maxValue = goalValue > 0 ? goalValue : 1;
    for (final p in points) {
      maxValue = math.max(maxValue, p.value);
    }
    maxValue *= 1.15;

    return SizedBox(
      height: height,
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final goalRatio = (goalValue / maxValue).clamp(0.0, 1.0);
                final goalTop = constraints.maxHeight * (1 - goalRatio);

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (goalValue > 0)
                      Positioned(
                        left: 0,
                        right: 0,
                        top: goalTop,
                        child: CustomPaint(
                          size: Size(constraints.maxWidth, 1),
                          painter: _DashedLinePainter(
                            color: barColor.withValues(alpha: 0.45),
                          ),
                        ),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: points.map((point) {
                        final ratio = (point.value / maxValue).clamp(0.0, 1.0);
                        final reachedGoal =
                            goalValue > 0 && point.value >= goalValue;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  point.value > 0
                                      ? valueFormatter(point.value)
                                      : '—',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: point.isToday
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: point.isToday
                                        ? activeTextColor
                                        : labelColor,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Expanded(
                                  child: LayoutBuilder(
                                    builder: (context, barBox) {
                                      final barHeight = math.max(
                                        point.value > 0 ? 6.0 : 0.0,
                                        barBox.maxHeight * ratio,
                                      );
                                      return Align(
                                        alignment: Alignment.bottomCenter,
                                        child: Container(
                                          width: double.infinity,
                                          height: barBox.maxHeight,
                                          decoration: BoxDecoration(
                                            color: trackColor,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          alignment: Alignment.bottomCenter,
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 450,
                                            ),
                                            curve: Curves.easeOutCubic,
                                            width: double.infinity,
                                            height: barHeight,
                                            decoration: BoxDecoration(
                                              color: point.isToday
                                                  ? todayBarColor
                                                  : reachedGoal
                                                      ? barColor
                                                      : barColor.withValues(
                                                          alpha: 0.45,
                                                        ),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: points.map((point) {
              return Expanded(
                child: Text(
                  point.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight:
                        point.isToday ? FontWeight.w800 : FontWeight.w500,
                    color: point.isToday ? todayBarColor : labelColor,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;

  const _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2;

    const dashWidth = 5.0;
    const dashGap = 4.0;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(math.min(x + dashWidth, size.width), 0),
        paint,
      );
      x += dashWidth + dashGap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
