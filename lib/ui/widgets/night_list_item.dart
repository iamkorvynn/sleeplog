import 'package:material_ui/material_ui.dart';
import 'package:sleeplog/models/sleep_night.dart';
import 'package:sleeplog/ui/theme/app_colors.dart';
import 'package:sleeplog/utils/time_formatter.dart';
import 'package:sleeplog/ui/widgets/star_rating_bar.dart';
import 'package:sleeplog/ui/widgets/goal_progress_badge.dart';

class NightListItem extends StatelessWidget {
  final SleepNight night;
  final double goalHours;
  final bool use24Hour;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const NightListItem({
    super.key,
    required this.night,
    required this.goalHours,
    required this.use24Hour,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isMet = night.isGoalMet(goalHours);
    final bedtimeStr = TimeFormatter.formatTime(night.bedtime, use24HourFormat: use24Hour);
    final wakeStr = TimeFormatter.formatTime(night.wakeTime, use24HourFormat: use24Hour);
    final dateStr = TimeFormatter.formatDate(night.bedtime, includeWeekday: true, includeYear: true);
    final goalPct = goalHours > 0 ? ((night.durationHours / goalHours) * 100).round() : 0;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              dateStr,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            GoalProgressBadge(isMet: isMet),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.bedtime_outlined, size: 14, color: AppColors.secondary),
                            const SizedBox(width: 5),
                            Text(bedtimeStr, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 6.0),
                              child: Text('→', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                            ),
                            Text(wakeStr, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        StarRatingBar(
                          rating: night.quality,
                          starSize: 16,
                          readOnly: true,
                          showLabel: false,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        TimeFormatter.formatDuration(night.duration),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$goalPct% of goal',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isMet ? AppColors.textSecondary : AppColors.danger,
                        ),
                      ),
                      if (onDelete != null) ...[
                        const SizedBox(height: 6),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.textMuted),
                          onPressed: onDelete,
                          tooltip: 'Delete sleep log',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              if (night.notes != null && night.notes!.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.darkSurfaceLow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    night.notes!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
