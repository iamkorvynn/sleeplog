import 'package:material_ui/material_ui.dart';
import 'package:sleeplog/models/sleep_night.dart';
import 'package:sleeplog/state/sleep_provider.dart';
import 'package:sleeplog/ui/theme/app_colors.dart';
import 'package:sleeplog/ui/widgets/night_list_item.dart';
import 'package:sleeplog/ui/widgets/empty_state_view.dart';
import 'package:sleeplog/ui/widgets/confirm_dialog.dart';
import 'package:sleeplog/ui/screens/log_edit_sleep_screen.dart';
import 'package:sleeplog/utils/time_formatter.dart';

class HistoryScreen extends StatefulWidget {
  final SleepProvider provider;

  const HistoryScreen({super.key, required this.provider});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filter = 'all'; // 'all', 'met', 'missed'
  String _timeframe = 'all'; // 'week', 'month', 'all'

  void _openLogScreen(BuildContext context, [SleepNight? night]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => LogEditSleepScreen(
          provider: widget.provider,
          existingNight: night,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, SleepNight night) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Night',
      message: 'Are you sure you want to delete this sleep log? This action cannot be undone.',
      confirmText: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await widget.provider.deleteNight(night.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sleep log deleted')),
      );
    }
  }

  List<SleepNight> _applyTimeframe(List<SleepNight> nights) {
    if (_timeframe == 'all') return nights;
    final days = _timeframe == 'week' ? 7 : 30;
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return nights.where((n) => n.bedtime.isAfter(cutoff)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final allNights = widget.provider.nights;
    final timeframeNights = _applyTimeframe(allNights);
    final goalHours = widget.provider.settings.goalHours;
    final use24Hour = widget.provider.settings.use24HourFormat;
    final avgDuration = widget.provider.stats.averageDurationAllTime;

    final filteredNights = timeframeNights.where((n) {
      if (_filter == 'met') return n.isGoalMet(goalHours);
      if (_filter == 'missed') return !n.isGoalMet(goalHours);
      return true;
    }).toList();

    final metCount = timeframeNights.where((n) => n.isGoalMet(goalHours)).length;
    final missedCount = timeframeNights.where((n) => !n.isGoalMet(goalHours)).length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkSurfaceLow,
        title: const Text('Sleep History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, color: AppColors.accentAmber),
            tooltip: 'Add Sleep Log',
            onPressed: () => _openLogScreen(context),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary header & goal pill
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  allNights.isEmpty
                      ? '0 nights logged'
                      : '${timeframeNights.length} ${timeframeNights.length == 1 ? 'night' : 'nights'} logged • Avg ${TimeFormatter.formatDuration(avgDuration)}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withAlpha(28),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Goal: ${TimeFormatter.formatDurationHours(goalHours)}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondaryLight,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Timeframe filter pills (Week / Month / All)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _TimeframePill(
                    label: 'Week',
                    selected: _timeframe == 'week',
                    onTap: () => setState(() => _timeframe = 'week'),
                  ),
                  const SizedBox(width: 8),
                  _TimeframePill(
                    label: 'Month',
                    selected: _timeframe == 'month',
                    onTap: () => setState(() => _timeframe = 'month'),
                  ),
                  const SizedBox(width: 8),
                  _TimeframePill(
                    label: 'All Time',
                    selected: _timeframe == 'all',
                    onTap: () => setState(() => _timeframe = 'all'),
                  ),
                ],
              ),
            ),
          ),

          // Goal status FilterChips row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: Text('All (${timeframeNights.length})'),
                    selected: _filter == 'all',
                    onSelected: (_) => setState(() => _filter = 'all'),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: Text('Goal Met ($metCount)'),
                    selected: _filter == 'met',
                    onSelected: (_) => setState(() => _filter = 'met'),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: Text('Missed ($missedCount)'),
                    selected: _filter == 'missed',
                    onSelected: (_) => setState(() => _filter = 'missed'),
                  ),
                ],
              ),
            ),
          ),

          // Nights List or Empty State
          Expanded(
            child: filteredNights.isEmpty
                ? EmptyStateView(
                    icon: Icons.nights_stay_outlined,
                    title: allNights.isEmpty ? 'No sleep logged yet' : 'No nights match filter',
                    description: allNights.isEmpty
                        ? 'Tap below or the + button in the corner to log your first night.'
                        : 'Try selecting a different timeframe or goal filter above.',
                    actionText: allNights.isEmpty ? 'Log First Night' : null,
                    onAction: allNights.isEmpty ? () => _openLogScreen(context) : null,
                  )
                : ListView.builder(
                    itemCount: filteredNights.length,
                    padding: const EdgeInsets.only(top: 4, bottom: 88),
                    itemBuilder: (ctx, index) {
                      final night = filteredNights[index];
                      return NightListItem(
                        night: night,
                        goalHours: goalHours,
                        use24Hour: use24Hour,
                        onTap: () => _openLogScreen(context, night),
                        onDelete: () => _confirmDelete(context, night),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _TimeframePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TimeframePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.secondary.withAlpha(38) : AppColors.darkCard,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.secondary : AppColors.darkBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? AppColors.secondaryLight : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
