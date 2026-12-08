import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:sleeplog/models/sleep_night.dart';
import 'package:sleeplog/models/sleep_settings.dart';
import 'package:sleeplog/models/sleep_stats.dart';
import 'package:sleeplog/ui/theme/app_colors.dart';
import 'package:sleeplog/utils/time_formatter.dart';

class WeeklySleepBalanceCard extends StatelessWidget {
  final SleepStats stats;
  final SleepSettings settings;
  final List<SleepNight> nights;

  const WeeklySleepBalanceCard({
    super.key,
    required this.stats,
    required this.settings,
    required this.nights,
  });

  @override
  Widget build(BuildContext context) {
    final debtMinutes = stats.sleepDebt7Days.inMinutes;
    final hasDebt = debtMinutes > 0;
    final badgeColor = hasDebt ? AppColors.danger : AppColors.accentAmber;
    final badgeText = TimeFormatter.formatDebt(stats.sleepDebt7Days);

    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    final recentNights = nights.where((n) => n.bedtime.isAfter(cutoff)).toList();
    final loggedMinutes = recentNights.fold<int>(0, (sum, n) => sum + n.durationMinutes);
    final weeklyTargetMinutes = (settings.goalHours * 60 * 7).round();
    final progress = weeklyTargetMinutes > 0
        ? (loggedMinutes / weeklyTargetMinutes).clamp(0.0, 1.0)
        : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.hourglass_bottom_rounded, color: AppColors.secondary, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Weekly Sleep Balance',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeColor.withAlpha(28),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: badgeColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              hasDebt
                  ? 'Slightly behind your ${TimeFormatter.formatDurationHours(settings.goalHours)} nightly goal. An earlier bedtime will restore balance.'
                  : 'Meeting your ${TimeFormatter.formatDurationHours(settings.goalHours)} nightly target this week.',
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 10,
                child: Stack(
                  children: [
                    Container(color: AppColors.darkBackground),
                    FractionallySizedBox(
                      widthFactor: progress,
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.secondary, AppColors.accentAmber],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${TimeFormatter.formatDuration(Duration(minutes: loggedMinutes))} logged',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                Text(
                  '${TimeFormatter.formatDurationHours(settings.goalHours * 7)} weekly goal',
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class BedtimeConsistencyChartCard extends StatefulWidget {
  final List<SleepNight> nights;
  final SleepSettings settings;
  final SleepStats stats;

  const BedtimeConsistencyChartCard({
    super.key,
    required this.nights,
    required this.settings,
    required this.stats,
  });

  @override
  State<BedtimeConsistencyChartCard> createState() => _BedtimeConsistencyChartCardState();
}

class _BedtimeConsistencyChartCardState extends State<BedtimeConsistencyChartCard> {
  int? _selectedIndex;

  int _normalizedBedtimeMinute(DateTime dt) {
    final min = dt.hour * 60 + dt.minute;
    return min < 720 ? min + 1440 : min; // Shift post-midnight (e.g. 00:30 -> 24:30)
  }

  @override
  Widget build(BuildContext context) {
    final recent = widget.nights.take(7).toList().reversed.toList();
    final targetMin = widget.settings.targetBedtimeHour * 60 + widget.settings.targetBedtimeMinute;
    final normalizedTarget = targetMin < 720 ? targetMin + 1440 : targetMin;

    final onTargetCount = recent.where((n) {
      final diff = (_normalizedBedtimeMinute(n.bedtime) - normalizedTarget).abs();
      return diff <= 30;
    }).length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Bedtime Consistency',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Target: ${TimeFormatter.formatTimeOfDay(widget.settings.targetBedtimeHour, widget.settings.targetBedtimeMinute, use24HourFormat: widget.settings.use24HourFormat)} (±30m)',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withAlpha(32),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '±${widget.stats.bedtimeConsistencyStdDevMinutes.toStringAsFixed(0)}m avg',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondaryLight,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Row(
              children: [
                _LegendDot(color: AppColors.accentAmber, label: 'On Target'),
                SizedBox(width: 16),
                _LegendDot(color: AppColors.secondary, label: 'Variance'),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 130,
              child: Stack(
                children: [
                  // Target window band
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 38,
                    height: 28,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.accentAmber.withAlpha(18),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.symmetric(
                          horizontal: BorderSide(color: AppColors.accentAmber.withAlpha(55)),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: recent.asMap().entries.map((entry) {
                      final i = entry.key;
                      final night = entry.value;
                      final normMin = _normalizedBedtimeMinute(night.bedtime);
                      final diff = (normMin - normalizedTarget).clamp(-120, 120);
                      final isOnTarget = diff.abs() <= 30;
                      // Map diff [-120..+120] to bar height [28..96]
                      final barHeight = (62.0 + (diff / 120.0) * 34.0).clamp(24.0, 98.0);
                      final dotColor = isOnTarget ? AppColors.accentAmber : AppColors.secondary;
                      final isSelected = _selectedIndex == i;

                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedIndex = i),
                          behavior: HitTestBehavior.opaque,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Stack(
                                alignment: Alignment.topCenter,
                                children: [
                                  Container(
                                    width: isSelected ? 10 : 8,
                                    height: barHeight,
                                    margin: const EdgeInsets.only(top: 5),
                                    decoration: BoxDecoration(
                                      color: AppColors.secondary.withAlpha(isSelected ? 140 : 95),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                  Container(
                                    width: isSelected ? 13 : 11,
                                    height: isSelected ? 13 : 11,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: dotColor,
                                      border: Border.all(color: AppColors.darkCard, width: 2),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                TimeFormatter.formatDate(night.bedtime, includeWeekday: true).substring(0, 1),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                  color: isSelected ? AppColors.accentAmber : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    _selectedIndex != null && _selectedIndex! < recent.length
                        ? '${TimeFormatter.formatDate(recent[_selectedIndex!].bedtime, includeWeekday: true)}: ${TimeFormatter.formatTime(recent[_selectedIndex!].bedtime, use24HourFormat: widget.settings.use24HourFormat)}'
                        : 'Tap a night to inspect bedtime',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ),
                Text(
                  '$onTargetCount of ${recent.length} on target',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accentAmber,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class QualityTrendChartCard extends StatelessWidget {
  final List<SleepNight> nights;
  final double averageQuality;

  const QualityTrendChartCard({
    super.key,
    required this.nights,
    required this.averageQuality,
  });

  @override
  Widget build(BuildContext context) {
    final recent = nights.take(7).toList().reversed.toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quality Trend',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Recent perceived restfulness',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.darkCardHover,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded, size: 15, color: AppColors.accentAmber),
                      const SizedBox(width: 4),
                      Text(
                        '${averageQuality.toStringAsFixed(1)} / 5',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 110,
              width: double.infinity,
              child: CustomPaint(
                painter: _QualityTrendPainter(
                  qualities: recent.map((n) => n.quality.toDouble()).toList(),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: recent.asMap().entries.map((entry) {
                final isLast = entry.key == recent.length - 1;
                final label = TimeFormatter.formatDate(entry.value.bedtime, includeWeekday: true).split(',').first;
                return Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isLast ? FontWeight.w700 : FontWeight.w500,
                    color: isLast ? AppColors.accentAmber : AppColors.textSecondary,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _QualityTrendPainter extends CustomPainter {
  final List<double> qualities;

  _QualityTrendPainter({required this.qualities});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppColors.darkBorder.withAlpha(150)
      ..strokeWidth = 1;

    for (final factor in [0.2, 0.5, 0.8]) {
      final y = size.height * factor;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (qualities.isEmpty) return;

    const topPad = 12.0;
    const bottomPad = 12.0;
    final usableHeight = math.max(1.0, size.height - topPad - bottomPad);
    final points = <Offset>[];

    if (qualities.length == 1) {
      final y = topPad + ((5.0 - qualities.first) / 4.0) * usableHeight;
      points.add(Offset(size.width / 2, y));
    } else {
      const hPad = 10.0;
      final usableWidth = math.max(1.0, size.width - hPad * 2);
      for (int i = 0; i < qualities.length; i++) {
        final x = hPad + (i / (qualities.length - 1)) * usableWidth;
        final y = topPad + ((5.0 - qualities[i]) / 4.0) * usableHeight;
        points.add(Offset(x, y));
      }
    }

    if (points.length > 1) {
      final linePath = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 0; i < points.length - 1; i++) {
        final p0 = points[i];
        final p1 = points[i + 1];
        final midX = (p0.dx + p1.dx) / 2;
        linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
      }

      final areaPath = Path.from(linePath)
        ..lineTo(points.last.dx, size.height)
        ..lineTo(points.first.dx, size.height)
        ..close();

      final areaPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.accentAmber.withAlpha(75),
            AppColors.accentAmber.withAlpha(0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

      canvas.drawPath(areaPath, areaPaint);

      final strokePaint = Paint()
        ..color = AppColors.accentAmber
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round;

      canvas.drawPath(linePath, strokePaint);
    }

    final dotFill = Paint()..color = AppColors.accentAmber;
    final dotStroke = Paint()
      ..color = AppColors.darkCard
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (int i = 0; i < points.length; i++) {
      final radius = i == points.length - 1 ? 4.8 : 3.6;
      canvas.drawCircle(points[i], radius, dotFill);
      canvas.drawCircle(points[i], radius, dotStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _QualityTrendPainter oldDelegate) {
    if (oldDelegate.qualities.length != qualities.length) return true;
    for (int i = 0; i < qualities.length; i++) {
      if (oldDelegate.qualities[i] != qualities[i]) return true;
    }
    return false;
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}
