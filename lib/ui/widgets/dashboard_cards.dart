import 'package:material_ui/material_ui.dart';
import 'package:sleeplog/models/sleep_night.dart';
import 'package:sleeplog/models/sleep_settings.dart';
import 'package:sleeplog/ui/theme/app_colors.dart';
import 'package:sleeplog/ui/theme/app_typography.dart';
import 'package:sleeplog/utils/time_formatter.dart';
import 'package:sleeplog/ui/widgets/moon_icon_widget.dart';
import 'package:sleeplog/ui/widgets/star_rating_bar.dart';
import 'package:sleeplog/ui/widgets/goal_progress_badge.dart';

class LastNightCard extends StatelessWidget {
  final SleepNight? night;
  final double goalHours;
  final bool use24Hour;
  final VoidCallback? onLogTap;

  const LastNightCard({
    super.key,
    required this.night,
    required this.goalHours,
    required this.use24Hour,
    this.onLogTap,
  });

  @override
  Widget build(BuildContext context) {
    if (night == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(22.0),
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
                        "Last Night's Sleep",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withAlpha(28),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'No Log Yet',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.secondaryLight,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const MoonIconWidget(size: 24),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Track your sleep to monitor duration, bedtime consistency, and reach your nightly goals.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.45),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: onLogTap,
                icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                label: const Text('Log Last Night'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.accentAmber,
                  side: BorderSide(color: AppColors.accentAmber.withAlpha(140)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final isMet = night!.isGoalMet(goalHours);
    final bedtimeStr = TimeFormatter.formatTime(night!.bedtime, use24HourFormat: use24Hour);
    final wakeStr = TimeFormatter.formatTime(night!.wakeTime, use24HourFormat: use24Hour);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            "Last Night's Sleep",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          GoalProgressBadge(isMet: isMet),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        TimeFormatter.formatDuration(night!.duration),
                        style: AppTypography.displayHero,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const MoonIconWidget(size: 26),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.schedule_rounded, size: 16, color: AppColors.secondary),
                const SizedBox(width: 6),
                Text(
                  '$bedtimeStr → $wakeStr',
                  style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Sleep quality',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                ),
                StarRatingBar(
                  rating: night!.quality,
                  starSize: 19,
                  readOnly: true,
                  showLabel: false,
                ),
              ],
            ),
            if (night!.notes != null && night!.notes!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                night!.notes!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class TargetBedtimeCard extends StatelessWidget {
  final SleepSettings settings;

  const TargetBedtimeCard({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    final bedtimeStr = TimeFormatter.formatTimeOfDay(
      settings.targetBedtimeHour,
      settings.targetBedtimeMinute,
      use24HourFormat: settings.use24HourFormat,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    "Tonight's Target Bedtime",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.nights_stay_outlined, color: AppColors.secondary, size: 18),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              bedtimeStr,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              settings.bedtimeReminderEnabled
                  ? '${settings.bedtimeReminderMinutesBefore}m reminder on'
                  : 'Reminder off',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: settings.bedtimeReminderEnabled ? AppColors.secondaryLight : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WeeklyAverageCard extends StatelessWidget {
  final Duration averageDuration;
  final double goalHours;

  const WeeklyAverageCard({
    super.key,
    required this.averageDuration,
    required this.goalHours,
  });

  @override
  Widget build(BuildContext context) {
    final avgMinutes = averageDuration.inMinutes;
    final goalMinutes = (goalHours * 60).round();
    final progress = goalMinutes > 0 ? (avgMinutes / goalMinutes).clamp(0.0, 1.0) : 0.0;
    final diffHours = (avgMinutes - goalMinutes) / 60.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '7-Day Average',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
                ),
                Icon(Icons.bar_chart_rounded, size: 18, color: AppColors.secondary),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              TimeFormatter.formatDuration(averageDuration),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.darkBorder,
              valueColor: AlwaysStoppedAnimation<Color>(
                avgMinutes >= goalMinutes ? AppColors.accentAmber : AppColors.secondary,
              ),
              borderRadius: BorderRadius.circular(999),
              minHeight: 5,
            ),
            const SizedBox(height: 6),
            Text(
              diffHours >= 0
                  ? '+${diffHours.toStringAsFixed(1)}h vs goal'
                  : '${diffHours.abs().toStringAsFixed(1)}h below goal',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: diffHours >= 0 ? AppColors.accentAmber : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StreakCard extends StatelessWidget {
  final int streak;

  const StreakCard({super.key, required this.streak});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.darkCardHover,
                border: Border.all(
                  color: (streak > 0 ? AppColors.accentAmber : AppColors.darkBorder).withAlpha(80),
                ),
              ),
              child: Icon(
                Icons.local_fire_department_rounded,
                size: 22,
                color: streak > 0 ? AppColors.accentAmber : AppColors.textMuted,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Goal Streak',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$streak ${streak == 1 ? "night" : "nights"}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.darkCardHover,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                streak > 0 ? 'On track' : 'Start tonight',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: streak > 0 ? AppColors.accentAmber : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class QuickActionSection extends StatelessWidget {
  final VoidCallback onLogSleep;

  const QuickActionSection({super.key, required this.onLogSleep});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onLogSleep,
        icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
        label: const Text(
          'Log Last Night Sleep',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accentAmber,
          foregroundColor: AppColors.onGold,
          minimumSize: const Size.fromHeight(54),
          shape: const StadiumBorder(),
        ),
      ),
    );
  }
}
