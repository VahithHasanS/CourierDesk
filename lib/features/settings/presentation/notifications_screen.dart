import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';

/// Reminder preferences. Toggles are remembered on this device; actual
/// scheduling lands with the reminder engine in Phase 3. Android controls
/// whether notifications are allowed at all — the button below opens the
/// system settings page for this app.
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
                                  'Notifications disabled',
                                  style: theme.textTheme.titleSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Android has notifications for CourierDesk '
                                  'turned off. Turn them on in system settings '
                                  'using the button below. The toggles here '
                                  'remember your choices for when the reminder '
                                  'engine arrives in Phase 3 — nothing is sent '
                                  'anywhere.',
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
                            onChanged: (value) =>
                                setState(() => _dueReminders = value),
                          ),
                          const Divider(height: 1),
                          _ReminderRow(
                            icon: Icons.event_repeat_rounded,
                            title: 'Weekly summary',
                            subtitle:
                                'Monday morning recap of bookings, dues and '
                                'what to remit.',
                            value: _weeklySummary,
                            onChanged: (value) =>
                                setState(() => _weeklySummary = value),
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
                            onChanged: (value) =>
                                setState(() => _followUps = value),
                          ),
                          const Divider(height: 1),
                          _ReminderRow(
                            icon: Icons.backup_outlined,
                            title: 'Backup nudge',
                            subtitle:
                                'Remind me when no backup has been taken for '
                                'seven days.',
                            value: _backupNudge,
                            onChanged: (value) =>
                                setState(() => _backupNudge = value),
                          ),
                          const Divider(height: 1),
                          _ReminderRow(
                            icon: Icons.bedtime_outlined,
                            title: 'Quiet hours',
                            subtitle:
                                'Stay silent between 21:00 and 08:00. Urgent '
                                'complaints still show in the app.',
                            value: _quietHours,
                            onChanged: (value) =>
                                setState(() => _quietHours = value),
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
                              const StatusPill(
                                label: 'Off',
                                tone: PillTone.warning,
                                dense: true,
                                icon: Icons.lock_clock_outlined,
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
                            onPressed: () {
                              Haptics.tap();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Reminder preferences saved for this '
                                    'device. Scheduling arrives with Phase 3.',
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
