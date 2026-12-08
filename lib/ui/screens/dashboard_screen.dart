import 'package:material_ui/material_ui.dart';
import 'package:sleeplog/models/sleep_night.dart';
import 'package:sleeplog/state/sleep_provider.dart';
import 'package:sleeplog/ui/theme/app_colors.dart';
import 'package:sleeplog/utils/time_formatter.dart';
import 'package:sleeplog/ui/widgets/dashboard_cards.dart';
import 'package:sleeplog/ui/widgets/metric_card.dart';
import 'package:sleeplog/ui/screens/log_edit_sleep_screen.dart';

class DashboardScreen extends StatelessWidget {
  final SleepProvider provider;

  const DashboardScreen({super.key, required this.provider});

  void _openLogScreen(BuildContext context, [SleepNight? night]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => LogEditSleepScreen(
          provider: provider,
          existingNight: night,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stats = provider.stats;
    final settings = provider.settings;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkSurfaceLow,
        title: const Row(
          children: [
            Icon(Icons.nightlight_round, color: AppColors.accentAmber, size: 22),
            SizedBox(width: 10),
            Text('SleepLog'),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.darkCard,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.darkBorder),
              ),
              child: const Text(
                'Tonight',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero card: last night's sleep
            LastNightCard(
              night: provider.lastNight,
              goalHours: settings.goalHours,
              use24Hour: settings.use24HourFormat,
              onLogTap: () => _openLogScreen(context),
            ),
            const SizedBox(height: 14),

            // Bento metrics row: target bedtime + weekly average
            Row(
              children: [
                Expanded(
                  child: TargetBedtimeCard(settings: settings),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: WeeklyAverageCard(
                    averageDuration: stats.averageDuration7Days,
                    goalHours: settings.goalHours,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Full-width goal streak card
            StreakCard(streak: stats.currentGoalStreak),
            const SizedBox(height: 14),

            // Supporting consistency & sleep debt row
            Row(
              children: [
                Expanded(
                  child: MetricCard(
                    title: 'Bedtime Consistency',
                    value: '${stats.bedtimeConsistencyScore.toStringAsFixed(0)}%',
                    subtitle: stats.bedtimeConsistencyStdDevMinutes > 0
                        ? '±${stats.bedtimeConsistencyStdDevMinutes.toStringAsFixed(0)} min variance'
                        : 'Consistent schedule',
                    icon: Icons.sync_rounded,
                    iconColor: AppColors.secondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricCard(
                    title: '7-Day Sleep Debt',
                    value: TimeFormatter.formatDebt(stats.sleepDebt7Days),
                    subtitle: 'vs ${settings.goalHours.toStringAsFixed(1)}h nightly goal',
                    icon: Icons.hourglass_bottom_rounded,
                    iconColor: stats.sleepDebt7Days.inMinutes > 0 ? AppColors.danger : AppColors.accentAmber,
                    accentColor: stats.sleepDebt7Days.inMinutes > 0 ? AppColors.danger : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Primary moonlight gold CTA button
            QuickActionSection(onLogSleep: () => _openLogScreen(context)),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
