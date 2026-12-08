import 'package:material_ui/material_ui.dart';
import 'package:sleeplog/state/sleep_provider.dart';
import 'package:sleeplog/ui/theme/app_colors.dart';
import 'package:sleeplog/ui/theme/app_typography.dart';
import 'package:sleeplog/utils/time_formatter.dart';
import 'package:sleeplog/ui/widgets/confirm_dialog.dart';

class SettingsScreen extends StatelessWidget {
  final SleepProvider provider;

  const SettingsScreen({super.key, required this.provider});

  Future<void> _updateBedtime(BuildContext context) async {
    final s = provider.settings;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: s.targetBedtimeHour, minute: s.targetBedtimeMinute),
    );
    if (picked != null) {
      await provider.updateSettings(s.copyWith(
        targetBedtimeHour: picked.hour,
        targetBedtimeMinute: picked.minute,
      ));
    }
  }

  Future<void> _updateMorningSummaryTime(BuildContext context) async {
    final s = provider.settings;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: s.morningSummaryHour, minute: s.morningSummaryMinute),
    );
    if (picked != null) {
      await provider.updateSettings(s.copyWith(
        morningSummaryHour: picked.hour,
        morningSummaryMinute: picked.minute,
      ));
    }
  }

  void _stepGoal(double delta) {
    final s = provider.settings;
    final next = ((s.goalHours + delta) * 2).round() / 2.0;
    final clamped = next.clamp(4.0, 12.0);
    if (clamped != s.goalHours) {
      provider.updateSettings(s.copyWith(goalHours: clamped));
    }
  }

  void _showExportDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Export Sleep Data',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            const Text(
              'Export your logs to backup or transfer your sleep data.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.code_rounded, color: AppColors.accentAmber),
              title: const Text('Export as JSON', style: TextStyle(color: AppColors.textPrimary)),
              subtitle: const Text('Complete backup with settings', style: TextStyle(color: AppColors.textSecondary)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.darkBorder),
              ),
              tileColor: AppColors.darkCard,
              onTap: () {
                Navigator.of(ctx).pop();
                final jsonStr = provider.exportJson();
                _showRawDataModal(context, 'JSON Backup', jsonStr);
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              leading: const Icon(Icons.table_chart_rounded, color: AppColors.secondary),
              title: const Text('Export as CSV', style: TextStyle(color: AppColors.textPrimary)),
              subtitle: const Text('Spreadsheet compatible format', style: TextStyle(color: AppColors.textSecondary)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.darkBorder),
              ),
              tileColor: AppColors.darkCard,
              onTap: () {
                Navigator.of(ctx).pop();
                final csvStr = provider.exportCsv();
                _showRawDataModal(context, 'CSV Export', csvStr);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showRawDataModal(BuildContext context, String title, String data) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              data,
              style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: AppColors.textSecondary),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showImportDialog(BuildContext context) {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Import Sleep Data'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Paste JSON or CSV sleep data below to import past nights.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: textController,
              maxLines: 6,
              style: const TextStyle(fontSize: 12, fontFamily: 'monospace', color: AppColors.textPrimary),
              decoration: const InputDecoration(
                hintText: 'Paste exported JSON or CSV here...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final raw = textController.text.trim();
              if (raw.isEmpty) return;
              try {
                int imported;
                if (raw.startsWith('{')) {
                  imported = await provider.importJson(raw);
                } else {
                  imported = await provider.importCsv(raw);
                }
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Successfully imported $imported sleep logs!')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Import failed: $e')),
                  );
                }
              }
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClearData(BuildContext context) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Clear All Data',
      message: 'Are you sure you want to delete all sleep records and reset the app? This cannot be undone.',
      confirmText: 'Clear All',
      isDestructive: true,
    );
    if (confirmed) {
      await provider.deleteAllNights();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All sleep records have been cleared')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final s = provider.settings;

        return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.darkSurfaceLow,
        title: const Text('Settings'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.darkCardHover,
                border: Border.all(color: AppColors.darkBorder),
              ),
              child: const Icon(Icons.nightlight_outlined, size: 18, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Customize your sleep schedule & app preferences',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 18),

            // SLEEP GOAL SECTION
            const Text('SLEEP GOAL', style: AppTypography.sectionLabel),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.darkSurfaceLow,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Nightly Sleep Goal',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Target nightly duration',
                                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _StepperButton(
                                icon: Icons.remove_rounded,
                                tooltip: 'Decrease sleep goal',
                                onTap: () => _stepGoal(-0.5),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  '${s.goalHours.toStringAsFixed(1)} hrs',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.accentAmber,
                                  ),
                                ),
                              ),
                              _StepperButton(
                                icon: Icons.add_rounded,
                                tooltip: 'Increase sleep goal',
                                onTap: () => _stepGoal(0.5),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Slider(
                      value: s.goalHours,
                      min: 4.0,
                      max: 12.0,
                      divisions: 16,
                      label: '${s.goalHours.toStringAsFixed(1)}h',
                      onChanged: (val) {
                        provider.updateSettings(s.copyWith(goalHours: val));
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // BEDTIME SCHEDULE & REMINDER SECTION
            const Text('BEDTIME & REMINDERS', style: AppTypography.sectionLabel),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.schedule_rounded, color: AppColors.secondary),
                    title: const Text('Target Bedtime', style: TextStyle(color: AppColors.textPrimary)),
                    subtitle: const Text('Your intended sleep time each night', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.darkCardHover,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        TimeFormatter.formatTimeOfDay(s.targetBedtimeHour, s.targetBedtimeMinute, use24HourFormat: s.use24HourFormat),
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.accentAmber),
                      ),
                    ),
                    onTap: () => _updateBedtime(context),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  SwitchListTile(
                    title: const Text('Bedtime Reminder', style: TextStyle(color: AppColors.textPrimary)),
                    subtitle: Text(
                      '${s.bedtimeReminderMinutesBefore} minutes before target bedtime',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                    value: s.bedtimeReminderEnabled,
                    onChanged: (val) {
                      provider.updateSettings(s.copyWith(bedtimeReminderEnabled: val));
                    },
                  ),
                  if (s.bedtimeReminderEnabled) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Reminder timing', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                          DropdownButton<int>(
                            value: s.bedtimeReminderMinutesBefore,
                            dropdownColor: AppColors.darkCardHover,
                            underline: const SizedBox(),
                            items: const [
                              DropdownMenuItem(value: 15, child: Text('15 min before')),
                              DropdownMenuItem(value: 30, child: Text('30 min before')),
                              DropdownMenuItem(value: 45, child: Text('45 min before')),
                              DropdownMenuItem(value: 60, child: Text('60 min before')),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                provider.updateSettings(s.copyWith(bedtimeReminderMinutesBefore: val));
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                  const Divider(indent: 16, endIndent: 16),
                  SwitchListTile(
                    title: const Text('Morning Summary', style: TextStyle(color: AppColors.textPrimary)),
                    subtitle: Text(
                      'Daily sleep recap at ${TimeFormatter.formatTimeOfDay(s.morningSummaryHour, s.morningSummaryMinute, use24HourFormat: s.use24HourFormat)}',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                    value: s.morningSummaryEnabled,
                    onChanged: (val) {
                      provider.updateSettings(s.copyWith(morningSummaryEnabled: val));
                    },
                  ),
                  if (s.morningSummaryEnabled)
                    ListTile(
                      title: const Text('Morning Reminder Time', style: TextStyle(color: AppColors.textPrimary)),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.darkCardHover,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          TimeFormatter.formatTimeOfDay(s.morningSummaryHour, s.morningSummaryMinute, use24HourFormat: s.use24HourFormat),
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.accentAmber),
                        ),
                      ),
                      onTap: () => _updateMorningSummaryTime(context),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // DISPLAY PREFERENCES SECTION
            const Text('DISPLAY PREFERENCES', style: AppTypography.sectionLabel),
            const SizedBox(height: 8),
            Card(
              child: SwitchListTile(
                title: const Text('24-Hour Clock', style: TextStyle(color: AppColors.textPrimary)),
                subtitle: Text(
                  s.use24HourFormat ? '24h format • Displaying 23:00' : '12h format • Displaying 11:00 PM',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                value: s.use24HourFormat,
                onChanged: (val) {
                  provider.updateSettings(s.copyWith(use24HourFormat: val));
                },
              ),
            ),
            const SizedBox(height: 18),

            // DATA MANAGEMENT SECTION
            const Text('DATA & PRIVACY', style: AppTypography.sectionLabel),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.download_rounded, color: AppColors.secondary),
                    title: const Text('Export Sleep Data', style: TextStyle(color: AppColors.textPrimary)),
                    subtitle: const Text('Save backup as JSON or CSV', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                    onTap: () => _showExportDialog(context),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.upload_rounded, color: AppColors.accentAmber),
                    title: const Text('Import Sleep Data', style: TextStyle(color: AppColors.textPrimary)),
                    subtitle: const Text('Restore records from backup', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                    onTap: () => _showImportDialog(context),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.delete_forever_outlined, color: AppColors.danger),
                    title: const Text('Clear All Data', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
                    subtitle: const Text('Erase all sleep records from this device', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    trailing: Icon(Icons.chevron_right_rounded, color: AppColors.danger.withAlpha(180)),
                    onTap: () => _confirmClearData(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ABOUT / LOCAL PRIVACY COMMITMENT
            const Center(
              child: Column(
                children: [
                  Icon(Icons.shield_outlined, size: 26, color: AppColors.textMuted),
                  SizedBox(height: 6),
                  Text(
                    'SleepLog v1.1.0',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                  ),
                  SizedBox(height: 2),
                  Text(
                    '100% Local & Private. No accounts, no network calls.',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
      },
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _StepperButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.darkCardHover,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 32,
            height: 32,
            child: Icon(icon, size: 18, color: AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}
