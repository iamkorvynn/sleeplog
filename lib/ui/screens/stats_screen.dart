import 'package:material_ui/material_ui.dart';
import 'package:sleeplog/state/sleep_provider.dart';
import 'package:sleeplog/ui/theme/app_colors.dart';
import 'package:sleeplog/ui/theme/app_typography.dart';
import 'package:sleeplog/utils/time_formatter.dart';
import 'package:sleeplog/ui/widgets/metric_card.dart';
import 'package:sleeplog/ui/widgets/empty_state_view.dart';
import 'package:sleeplog/ui/widgets/sleep_charts.dart';
import 'package:sleeplog/ui/screens/log_edit_sleep_screen.dart';

class StatsScreen extends StatelessWidget {
  final SleepProvider provider;

  const StatsScreen({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final stats = provider.stats;
    final settings = provider.settings;
    final nights = provider.nights;

    if (nights.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.darkSurfaceLow,
          title: const Text('Sleep Statistics'),
        ),
        body: EmptyStateView(
          icon: Icons.bar_chart_rounded,
          title: 'No stats yet',
          description: 'Log your sleep nights to unlock insights, averages, bedtime consistency, and sleep debt trends.',
          actionText: 'Log First Night',
          onAction: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (ctx) => LogEditSleepScreen(provider: provider)),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkSurfaceLow,
        title: const Text('Sleep Statistics'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.darkCard,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.darkBorder),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.calendar_today_rounded, size: 13, color: AppColors.textSecondary),
                  SizedBox(width: 6),
                  Text(
                    'Last 30d',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section 1: Averages Overview
            const Text('AVERAGES', style: AppTypography.sectionLabel),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: MetricCard(
                    title: '7-Day Average',
                    value: TimeFormatter.formatDuration(stats.averageDuration7Days),
                    subtitle: 'Past week',
                    icon: Icons.schedule_rounded,
                    iconColor: AppColors.accentAmber,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricCard(
                    title: '30-Day Average',
                    value: TimeFormatter.formatDuration(stats.averageDuration30Days),
                    subtitle: '${((stats.averageDuration30Days.inMinutes / (settings.goalHours * 60)) * 100).round()}% of goal',
                    icon: Icons.date_range_rounded,
                    iconColor: AppColors.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Weekly Sleep Balance (Sleep-debt indicator card)
            WeeklySleepBalanceCard(
              stats: stats,
              settings: settings,
              nights: nights,
            ),
            const SizedBox(height: 14),

            // Bedtime Consistency chart card
            BedtimeConsistencyChartCard(
              nights: nights,
              settings: settings,
              stats: stats,
            ),
            const SizedBox(height: 14),

            // Quality Trend line chart card
            QualityTrendChartCard(
              nights: nights,
              averageQuality: stats.averageQuality7Days > 0
                  ? stats.averageQuality7Days
                  : stats.averageQualityAllTime,
            ),
            const SizedBox(height: 14),

            // Consistency & Records summary row
            Row(
              children: [
                Expanded(
                  child: MetricCard(
                    title: 'Consistency',
                    value: '${stats.bedtimeConsistencyScore.toStringAsFixed(0)}%',
                    subtitle: '±${stats.bedtimeConsistencyStdDevMinutes.toStringAsFixed(0)}m std dev',
                    icon: Icons.sync_rounded,
                    iconColor: AppColors.secondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricCard(
                    title: 'Longest Night',
                    value: stats.longestNight != null ? TimeFormatter.formatDuration(stats.longestNight!.duration) : '--',
                    subtitle: stats.longestNight != null ? TimeFormatter.formatDate(stats.longestNight!.bedtime) : null,
                    icon: Icons.arrow_upward_rounded,
                    iconColor: AppColors.accentAmber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            MetricCard(
              title: 'Shortest Night',
              value: stats.shortestNight != null ? TimeFormatter.formatDuration(stats.shortestNight!.duration) : '--',
              subtitle: stats.shortestNight != null ? TimeFormatter.formatDate(stats.shortestNight!.bedtime) : null,
              icon: Icons.arrow_downward_rounded,
              iconColor: AppColors.danger,
            ),
            const SizedBox(height: 20),

            // Goal Performance section
            const Text('GOAL PERFORMANCE', style: AppTypography.sectionLabel),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Goal Met Rate', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                        Text(
                          '${stats.goalMetPercentage.toStringAsFixed(1)}%',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: stats.goalMetPercentage / 100.0,
                      backgroundColor: AppColors.darkBorder,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accentAmber),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Current Streak: ${stats.currentGoalStreak} nights', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                        Text('Best Streak: ${stats.bestGoalStreak} nights', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Sleep Quality Ratings Distribution
            const Text('SLEEP QUALITY RATINGS', style: AppTypography.sectionLabel),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Average Rating', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded, size: 18, color: AppColors.accentAmber),
                            const SizedBox(width: 4),
                            Text(
                              '${stats.averageQualityAllTime.toStringAsFixed(1)} / 5',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ...List.generate(5, (index) {
                      final star = 5 - index;
                      final count = stats.qualityDistribution[star] ?? 0;
                      final total = stats.totalNights > 0 ? stats.totalNights : 1;
                      final pct = count / total;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 30,
                              child: Text(
                                '$star ★',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: LinearProgressIndicator(
                                value: pct,
                                backgroundColor: AppColors.darkBorder,
                                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accentAmber),
                                minHeight: 6,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 32,
                              child: Text(
                                '$count',
                                textAlign: TextAlign.end,
                                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}
