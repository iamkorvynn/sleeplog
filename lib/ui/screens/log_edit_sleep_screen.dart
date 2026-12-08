import 'package:material_ui/material_ui.dart';
import 'package:sleeplog/models/sleep_night.dart';
import 'package:sleeplog/state/sleep_provider.dart';
import 'package:sleeplog/ui/theme/app_colors.dart';
import 'package:sleeplog/ui/theme/app_typography.dart';
import 'package:sleeplog/utils/time_formatter.dart';
import 'package:sleeplog/ui/widgets/star_rating_bar.dart';
import 'package:sleeplog/ui/widgets/goal_progress_badge.dart';

class LogEditSleepScreen extends StatefulWidget {
  final SleepProvider provider;
  final SleepNight? existingNight;

  const LogEditSleepScreen({
    super.key,
    required this.provider,
    this.existingNight,
  });

  @override
  State<LogEditSleepScreen> createState() => _LogEditSleepScreenState();
}

class _LogEditSleepScreenState extends State<LogEditSleepScreen> {
  late DateTime _bedtime;
  late DateTime _wakeTime;
  late int _quality;
  late TextEditingController _notesController;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingNight;
    if (existing != null) {
      _bedtime = existing.bedtime;
      _wakeTime = existing.wakeTime;
      _quality = existing.quality;
      _notesController = TextEditingController(text: existing.notes ?? '');
    } else {
      // Default to last night: yesterday 23:00 to today 07:00
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));
      _bedtime = DateTime(yesterday.year, yesterday.month, yesterday.day, 23, 0);
      _wakeTime = DateTime(now.year, now.month, now.day, 7, 0);
      _quality = 4;
      _notesController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Duration get _currentDuration => _wakeTime.difference(_bedtime);

  Future<void> _pickBedtime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _bedtime,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _bedtime.hour, minute: _bedtime.minute),
    );
    if (pickedTime == null || !mounted) return;

    setState(() {
      _bedtime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
      _validationError = null;
    });
  }

  Future<void> _pickWakeTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _wakeTime,
      firstDate: _bedtime.subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 2)),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _wakeTime.hour, minute: _wakeTime.minute),
    );
    if (pickedTime == null || !mounted) return;

    setState(() {
      _wakeTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
      _validationError = null;
    });
  }

  Future<void> _save() async {
    final duration = _currentDuration;
    if (duration.inMinutes <= 0) {
      setState(() => _validationError = 'Wake time must be after bedtime');
      return;
    }
    if (duration.inMinutes < 15) {
      setState(() => _validationError = 'Sleep duration must be at least 15 minutes');
      return;
    }
    if (duration.inHours > 24) {
      setState(() => _validationError = 'Sleep duration cannot exceed 24 hours');
      return;
    }

    final notes = _notesController.text.trim();
    final nightId = widget.existingNight?.id ?? DateTime.now().microsecondsSinceEpoch.toString();

    final night = SleepNight(
      id: nightId,
      bedtime: _bedtime,
      wakeTime: _wakeTime,
      quality: _quality,
      notes: notes.isEmpty ? null : notes,
      createdAt: widget.existingNight?.createdAt,
      updatedAt: DateTime.now(),
    );

    if (widget.existingNight != null) {
      await widget.provider.updateNight(night);
    } else {
      await widget.provider.addNight(night);
    }

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.existingNight != null ? 'Sleep log updated' : 'Sleep logged successfully!'),
        ),
      );
    }
  }

  String _qualitySummary(int rating) {
    switch (rating) {
      case 1:
        return 'Poor (1/5)';
      case 2:
        return 'Fair (2/5)';
      case 3:
        return 'Good (3/5)';
      case 4:
        return 'Restful (4/5)';
      case 5:
        return 'Excellent (5/5)';
      default:
        return 'Rated ($rating/5)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingNight != null;
    final use24Hour = widget.provider.settings.use24HourFormat;
    final goalHours = widget.provider.settings.goalHours;
    final duration = _currentDuration;
    final isPositive = duration.inMinutes > 0;
    final isMet = isPositive && (duration.inMinutes / 60.0 >= goalHours);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkSurfaceLow,
        title: Text(isEditing ? 'Edit Sleep' : 'Log Sleep'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text(
              'Save',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: Icon(Icons.nightlight_round, color: AppColors.accentAmber, size: 20),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Date Pill
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.darkCard,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.darkBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.secondary),
                    const SizedBox(width: 8),
                    Text(
                      '${TimeFormatter.formatRelativeNight(_bedtime)} • ${TimeFormatter.formatDate(_bedtime, includeWeekday: true)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Auto-calculated duration hero card
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(
                  children: [
                    const Text(
                      'CALCULATED DURATION',
                      style: AppTypography.sectionLabel,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isPositive ? TimeFormatter.formatDuration(duration) : '--:--',
                      style: AppTypography.displayHero,
                    ),
                    const SizedBox(height: 12),
                    if (isPositive)
                      GoalProgressBadge(
                        isMet: isMet,
                        label: isMet
                            ? 'Goal Met (≥ ${TimeFormatter.formatDurationHours(goalHours)})'
                            : 'Under Goal (< ${TimeFormatter.formatDurationHours(goalHours)})',
                      ),
                  ],
                ),
              ),
            ),

            if (_validationError != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.danger.withAlpha(25),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.danger.withAlpha(90)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _validationError!,
                        style: const TextStyle(color: AppColors.danger, fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),

            // Side-by-side interactive Bedtime & Wake-up Time picker cards
            Row(
              children: [
                Expanded(
                  child: _TimePickerCard(
                    label: 'Bedtime',
                    timeText: TimeFormatter.formatTime(_bedtime, use24HourFormat: use24Hour),
                    dateText: TimeFormatter.formatDate(_bedtime, includeWeekday: true),
                    icon: Icons.nightlight_round,
                    iconTint: AppColors.secondary,
                    onTap: _pickBedtime,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TimePickerCard(
                    label: 'Wake-up Time',
                    timeText: TimeFormatter.formatTime(_wakeTime, use24HourFormat: use24Hour),
                    dateText: TimeFormatter.formatDate(_wakeTime, includeWeekday: true),
                    icon: Icons.alarm_rounded,
                    iconTint: AppColors.accentAmber,
                    onTap: _pickWakeTime,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 5-Star Sleep Quality selector card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Sleep Quality',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.accentAmber.withAlpha(24),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            _qualitySummary(_quality),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accentAmber,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: StarRatingBar(
                        rating: _quality,
                        starSize: 36,
                        readOnly: false,
                        showLabel: false,
                        onRatingChanged: (newRating) {
                          setState(() => _quality = newRating);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Calm multiline Notes card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Notes (Optional)',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                        Text(
                          'Optional',
                          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _notesController,
                      maxLines: 3,
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                      decoration: const InputDecoration(
                        hintText: 'How did you feel waking up? Any dreams or disturbances...',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Primary Moonlight Gold Save Button
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check_rounded, size: 20),
              label: Text(
                isEditing ? 'Update Night' : 'Save Night',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accentAmber,
                foregroundColor: AppColors.onGold,
                minimumSize: const Size.fromHeight(54),
                shape: const StadiumBorder(),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: const StadiumBorder(),
              ),
              child: const Text('Cancel'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _TimePickerCard extends StatelessWidget {
  final String label;
  final String timeText;
  final String dateText;
  final IconData icon;
  final Color iconTint;
  final VoidCallback onTap;

  const _TimePickerCard({
    required this.label,
    required this.timeText,
    required this.dateText,
    required this.icon,
    required this.iconTint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: iconTint.withAlpha(32),
                    ),
                    child: Icon(icon, color: iconTint, size: 20),
                  ),
                  const Icon(Icons.edit_rounded, size: 17, color: AppColors.textMuted),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                label,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 4),
              Text(
                timeText,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                dateText,
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
