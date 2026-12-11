import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/notifications/reminder_planner.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';

/// Reminder preferences (P15-04). Toggles persist on-device and drive the
/// local notification engine: enabling the first reminder requests the
/// Android 13+ permission; the system settings button deep-links to the
/// per-app page Android controls.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  var _dueReminders = true;
  var _weeklySummary = true;
  var _followUps = true;
  var _backupNudge = false;
  var _quietHours = true;
  var _permissionEnabled = false;
  late final AppPreferences _preferences;

  @override
  void initState() {
    super.initState();
    _preferences = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(appPreferencesProvider);
    final saved = _preferences.loadReminderPreferences();
    _dueReminders = saved.dueReminders;
    _followUps = saved.followUps;
    _weeklySummary = saved.weeklySummary;
    _backupNudge = saved.backupNudge;
    _quietHours = saved.quietHours;
    _refreshPermission();
  }

  Future<void> _refreshPermission() async {
    final enabled = await NotificationService.areEnabled();
    if (!mounted) return;
    setState(() => _permissionEnabled = enabled);
  }

  Future<void> _update({
    bool? due,
    bool? followUps,
    bool? weekly,
    bool? backup,
    bool? quiet,
  }) async {
    setState(() {
      if (due != null) _dueReminders = due;
      if (followUps != null) _followUps = followUps;
      if (weekly != null) _weeklySummary = weekly;
      if (backup != null) _backupNudge = backup;
      if (quiet != null) _quietHours = quiet;
    });
    final wantsReminder =
        due == true || followUps == true || weekly == true || backup == true;
    if (wantsReminder && !_permissionEnabled) {
      final granted = await NotificationService.requestPermission();
      if (mounted) setState(() => _permissionEnabled = granted);
    }
    await _saveAndReschedule();
  }

  Future<void> _saveAndReschedule() async {
    final prefs = ReminderPreferences(
      dueReminders: _dueReminders,
      followUps: _followUps,
      weeklySummary: _weeklySummary,
      backupNudge: _backupNudge,
      quietHours: _quietHours,
    );
    final container = ProviderScope.containerOf(context);
    await _preferences.saveReminderPreferences(prefs);
    final planned = ReminderPlanner.plan(
      bills: container.read(billsProvider),
      complaints: container.read(complaintsProvider),
      prefs: prefs,
      now: DateTime.now(),
    );
    await NotificationService.reschedule(planned);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final horizontal = MediaQuery.sizeOf(context).width >= 900
        ? Space.xxl
        : Space.md;

    return Scaffold(
      appBar: AppBar(title: const Text('Reminders')),
      body: SafeArea(
        top: false,
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(horizontal, Space.md, horizontal, 80),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppCard(
                      borderColor: colors.info.withValues(alpha: 0.3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.notifications_active_outlined,
                            size: 20,
                            color: colors.info,
                          ),
                          const SizedBox(width: Space.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _permissionEnabled
                                      ? 'Reminders are on'
                                      : 'Notifications are off',
                                  style: theme.textTheme.titleSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _permissionEnabled
                                      ? 'CourierDesk will remind you about '
                                            'unpaid bills, complaint follow-ups '
                                            'and your weekly settlement — all '
                                            'on this phone, nothing is sent '
                                            'anywhere else.'
                                      : 'Android has notifications for '
                                            'CourierDesk turned off. Turning a '
                                            'reminder on below asks for '
                                            'permission; you can also enable '
                                            'them in system settings using '
                                            'the button below.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(
                      title: 'Money',
                      subtitle: 'Keep dues from slipping',
                    ),
                    AppCard(
                      padding: EdgeInsets.zero,
                      clip: true,
                      child: Column(
                        children: [
                          _ReminderRow(
                            icon: Icons.schedule_rounded,
                            title: 'Dues follow-up',
                            subtitle:
                                'Remind me when a bill is unpaid after 7 days.',
                            value: _dueReminders,
                            onChanged: (value) => _update(due: value),
                          ),
                          const Divider(height: 1),
                          _ReminderRow(
                            icon: Icons.event_repeat_rounded,
                            title: 'Weekly summary',
                            subtitle:
                                'Monday morning recap of bookings, dues and '
                                'what to remit.',
                            value: _weeklySummary,
                            onChanged: (value) => _update(weekly: value),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(
                      title: 'Operations',
                      subtitle: 'Small nudges, no noise',
                    ),
                    AppCard(
                      padding: EdgeInsets.zero,
                      clip: true,
                      child: Column(
                        children: [
                          _ReminderRow(
                            icon: Icons.support_agent_outlined,
                            title: 'Complaint follow-ups',
                            subtitle:
                                'Ping me when a complaint follow-up date '
                                'arrives.',
                            value: _followUps,
                            onChanged: (value) => _update(followUps: value),
                          ),
                          const Divider(height: 1),
                          _ReminderRow(
                            icon: Icons.backup_outlined,
                            title: 'Backup nudge',
                            subtitle:
                                'Remind me when no backup has been taken for '
                                'seven days.',
                            value: _backupNudge,
                            onChanged: (value) => _update(backup: value),
                          ),
                          const Divider(height: 1),
                          _ReminderRow(
                            icon: Icons.bedtime_outlined,
                            title: 'Quiet hours',
                            subtitle:
                                'Stay silent between 21:00 and 08:00. Urgent '
                                'complaints still show in the app.',
                            value: _quietHours,
                            onChanged: (value) => _update(quiet: value),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(
                      title: 'Channels',
                      subtitle: 'On this device',
                    ),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Android notifications',
                                  style: theme.textTheme.titleSmall,
                                ),
                              ),
                              StatusPill(
                                label: _permissionEnabled ? 'On' : 'Off',
                                tone: _permissionEnabled
                                    ? PillTone.success
                                    : PillTone.warning,
                                dense: true,
                                icon: _permissionEnabled
                                    ? Icons.notifications_active_outlined
                                    : Icons.lock_clock_outlined,
                              ),
                            ],
                          ),
                          const SizedBox(height: Space.xs),
                          Text(
                            'CourierDesk never uses email, SMS or cloud push. '
                            'Everything is a local Android notification. '
                            'Permission is requested only when you enable the '
                            'first reminder.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: Space.md),
                          OutlinedButton.icon(
                            onPressed: () async {
                              Haptics.tap();
                              try {
                                await const MethodChannel(
                                  'courierdesk/notifications',
                                ).invokeMethod<void>(
                                  'openNotificationSettings',
                                );
                              } on PlatformException {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Open Settings > Apps > CourierDesk > '
                                      'Notifications and turn them on.',
                                    ),
                                  ),
                                );
                              }
                            },
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 48),
                            ),
                            icon: const Icon(Icons.settings_outlined, size: 18),
                            label: const Text(
                              'Open Android notification settings',
                            ),
                          ),
                          const SizedBox(height: Space.sm),
                          OutlinedButton.icon(
                            onPressed: () async {
                              Haptics.tap();
                              await _saveAndReschedule();
                              await _refreshPermission();
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    _permissionEnabled
                                        ? 'Reminder preferences saved and '
                                              'scheduled.'
                                        : 'Preferences saved. Android '
                                              'notifications are still off — '
                                              'use the settings button above.',
                                  ),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 48),
                            ),
                            icon: const Icon(Icons.check_rounded, size: 18),
                            label: const Text('Save preferences'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () {
        Haptics.tap();
        onChanged(!value);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                icon,
                size: 19,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Space.xs),
            Switch.adaptive(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}
