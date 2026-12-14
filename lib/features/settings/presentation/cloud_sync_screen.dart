import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/database/app_database.dart';
import '../../../core/sync/sync_api.dart';
import '../../../core/sync/sync_engine.dart';
import '../../../core/sync/sync_errors.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import 'users_screen.dart';

/// Cloud sync: sign in to the branch server, see sync status, resolve
/// conflicts. Everything here is optional — the app works fully offline
/// without an account; sync only ever runs when signed in.
class CloudSyncScreen extends ConsumerStatefulWidget {
  const CloudSyncScreen({super.key});

  @override
  ConsumerState<CloudSyncScreen> createState() => _CloudSyncScreenState();
}

class _CloudSyncScreenState extends ConsumerState<CloudSyncScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _serverUrl = TextEditingController(text: kDefaultServerUrl);
  final _deviceName = TextEditingController(text: 'This phone');
  var _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _serverUrl.dispose();
    _deviceName.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      Haptics.warning();
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(syncEngineProvider.notifier)
          .login(
            email: _email.text.trim(),
            password: _password.text,
            serverUrl: _serverUrl.text.trim(),
            deviceName: _deviceName.text.trim().isEmpty
                ? 'This device'
                : _deviceName.text.trim(),
          );
      Haptics.success();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Signed in. Syncing…')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sign-in failed: ${_friendlyError(e)}')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _friendlyError(Object e) {
    final text = e.toString();
    if (text.contains('401') || text.contains('Unauthorized')) {
      return 'email or password is wrong.';
    }
    // Everything else goes through the shared classifier: a hosting-provider
    // pause (409 machine_cooldown) must not read like a wrong server address.
    return describeSyncFailure(e).message;
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out of cloud sync?'),
        content: const Text(
          'This device stops syncing. Your data on this phone is kept, '
          'but changes not yet uploaded will stay only here.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(syncEngineProvider.notifier).logout();
    if (mounted) setState(() {});
  }

  Future<void> _changePassword() async {
    final current = TextEditingController();
    final next = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: current,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Current password'),
            ),
            const SizedBox(height: Space.sm),
            TextField(
              controller: next,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'New password',
                helperText: 'At least 8 characters. Other devices sign out.',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Change'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await ref
          .read(syncEngineProvider.notifier)
          .changePassword(current.text, next.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password changed on this device.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not change the password.')),
        );
      }
    } finally {
      current.dispose();
      next.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final state = ref.watch(syncEngineProvider);
    final horizontal = MediaQuery.sizeOf(context).width >= 900
        ? Space.xxl
        : Space.md;

    return Scaffold(
      appBar: AppBar(title: const Text('Cloud sync')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(horizontal, Space.md, horizontal, 80),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _IntroCard(signedIn: state.isSignedIn),
                    const SizedBox(height: Space.xl),
                    if (!state.isSignedIn) ...[
                      _SignInForm(
                        formKey: _formKey,
                        email: _email,
                        password: _password,
                        serverUrl: _serverUrl,
                        deviceName: _deviceName,
                        busy: _busy,
                        onSubmit: _signIn,
                      ),
                      const SizedBox(height: Space.xl),
                      const _ForgotPasswordCard(),
                    ] else ...[
                      SectionHeader(
                        title: 'Account',
                        subtitle: 'Synced with your branch server',
                      ),
                      _AccountCard(state: state),
                      const SizedBox(height: Space.md),
                      _StatusCard(
                        state: state,
                        onSyncNow: () {
                          Haptics.tap();
                          ref.read(syncEngineProvider.notifier).syncNow();
                        },
                      ),
                      const SizedBox(height: Space.xl),
                      _AnalysisSection(state: state),
                      const SizedBox(height: Space.xl),
                      _ConflictsSection(onChanged: () => setState(() {})),
                      const SizedBox(height: Space.xl),
                      SectionHeader(title: 'Security'),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (state.isAdmin) ...[
                              OutlinedButton.icon(
                                onPressed: () {
                                  Haptics.tap();
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const UsersScreen(),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.group_outlined,
                                  size: 18,
                                ),
                                label: const Text('Users & access'),
                              ),
                              const SizedBox(height: Space.sm),
                            ],
                            OutlinedButton.icon(
                              onPressed: _changePassword,
                              icon: const Icon(
                                Icons.password_rounded,
                                size: 18,
                              ),
                              label: const Text('Change password'),
                            ),
                            const SizedBox(height: Space.sm),
                            OutlinedButton.icon(
                              onPressed: _confirmSignOut,
                              icon: const Icon(Icons.logout_rounded, size: 18),
                              label: const Text('Sign out of cloud sync'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: colors.danger,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (state.message != null &&
                        state.phase == SyncPhase.failed) ...[
                      const SizedBox(height: Space.md),
                      Container(
                        padding: const EdgeInsets.all(Space.sm),
                        decoration: BoxDecoration(
                          color: colors.dangerSurface,
                          borderRadius: BorderRadius.circular(Radii.md),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              size: 18,
                              color: colors.danger,
                            ),
                            const SizedBox(width: Space.xs),
                            Expanded(
                              child: Text(
                                state.message!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.danger,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _IntroCard extends StatelessWidget {
  const _IntroCard({required this.signedIn});

  final bool signedIn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        gradient: colors.heroGradient,
        borderRadius: BorderRadius.circular(Radii.xl),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            signedIn ? Icons.cloud_done_rounded : Icons.cloud_sync_rounded,
            size: 30,
            color: colors.heroForeground,
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  signedIn
                      ? 'Cloud sync is on'
                      : 'Work offline, sync when online',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.heroForeground,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Bills, payments and customers are saved on this device '
                  'first — with or without internet. When you are online, '
                  'changes sync privately to your own PC-4 server on the '
                  'instabox, so every device shows the same records.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.heroMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SignInForm extends StatelessWidget {
  const _SignInForm({
    required this.formKey,
    required this.email,
    required this.password,
    required this.serverUrl,
    required this.deviceName,
    required this.busy,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController email;
  final TextEditingController password;
  final TextEditingController serverUrl;
  final TextEditingController deviceName;
  final bool busy;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Sign in',
            subtitle: 'Use the owner login created on your server',
          ),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
                  ),
                  validator: (v) =>
                      (v ?? '').contains('@') ? null : 'Enter a valid email',
                ),
                const SizedBox(height: Space.sm),
                TextFormField(
                  controller: password,
                  obscureText: true,
                  autofillHints: const [AutofillHints.password],
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock_outline_rounded, size: 20),
                  ),
                  validator: (v) =>
                      (v ?? '').isEmpty ? 'Enter your password' : null,
                  onFieldSubmitted: (_) => onSubmit(),
                ),
                const SizedBox(height: Space.sm),
                TextFormField(
                  controller: deviceName,
                  decoration: const InputDecoration(
                    labelText: 'Device name',
                    helperText: 'Shown in the server when this device signs in',
                    prefixIcon: Icon(Icons.devices_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: Space.sm),
                TextFormField(
                  controller: serverUrl,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Server address',
                    helperText: 'Your instabox published URL',
                    prefixIcon: Icon(Icons.cloud_outlined, size: 20),
                  ),
                  validator: (v) {
                    final text = (v ?? '').trim();
                    return text.startsWith('http')
                        ? null
                        : 'Enter the server URL';
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.md),
          FilledButton.icon(
            onPressed: busy ? null : onSubmit,
            style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
            icon: busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cloud_upload_outlined, size: 19),
            label: Text(busy ? 'Signing in…' : 'Sign in and sync'),
          ),
          const SizedBox(height: Space.sm),
          const Text(
            'No account yet? Sign-in is created once on the server by the '
            'owner — there is no public sign-up.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.state});

  final SyncUiState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.successSurface,
              borderRadius: BorderRadius.circular(Radii.md),
            ),
            child: Icon(Icons.person_rounded, color: colors.success),
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.email ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  state.serverUrl,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.state, required this.onSyncNow});

  final SyncUiState state;
  final VoidCallback onSyncNow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final (icon, label, tint) = switch (state.phase) {
      SyncPhase.syncing => (Icons.cloud_sync_rounded, 'Syncing…', colors.info),
      SyncPhase.failed => (
        Icons.cloud_off_rounded,
        'Not synced',
        colors.warning,
      ),
      SyncPhase.idle => (
        Icons.cloud_done_rounded,
        'Up to date',
        colors.success,
      ),
      SyncPhase.signedOut => (
        Icons.cloud_off_outlined,
        'Not signed in',
        theme.colorScheme.onSurfaceVariant,
      ),
    };
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: tint),
              const SizedBox(width: Space.xs),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: tint,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (state.phase == SyncPhase.syncing)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: Space.sm),
          _StatusRow(
            label: 'Last synced',
            value: state.lastSyncAt == null
                ? 'Not yet on this device'
                : Dates.relative(state.lastSyncAt!),
          ),
          _StatusRow(
            label: 'Waiting to upload',
            value: state.pendingOps == 0
                ? 'Nothing pending'
                : '${state.pendingOps} change${state.pendingOps == 1 ? '' : 's'}',
          ),
          _StatusRow(
            label: 'Needs your decision',
            value: state.conflicts == 0
                ? 'No conflicts'
                : '${state.conflicts} conflict${state.conflicts == 1 ? '' : 's'}',
            last: true,
          ),
          const SizedBox(height: Space.sm),
          FilledButton.icon(
            onPressed: state.phase == SyncPhase.syncing ? null : onSyncNow,
            icon: const Icon(Icons.cloud_sync_rounded, size: 18),
            label: const Text('Sync now'),
          ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.value,
    this.last = false,
  });

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : Space.xxs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConflictsSection extends ConsumerWidget {
  const _ConflictsSection({required this.onChanged});

  final VoidCallback onChanged;

  String _summary(Map<String, dynamic> payload) {
    final actual = payload['actualPaise'] as num?;
    return [
      ?(payload['billNo'] as String?),
      if (actual != null) Money.format(actual.toInt()),
      ?(payload['name'] as String?),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Conflicts',
          subtitle:
              'The same record changed on two devices. Nothing was '
              'overwritten silently — choose which version stands.',
        ),
        FutureBuilder<List<SyncConflictRow>>(
          future: ref.read(syncEngineProvider.notifier).loadConflicts(),
          builder: (context, snapshot) {
            final conflicts = snapshot.data ?? const <SyncConflictRow>[];
            if (conflicts.isEmpty) {
              return const EmptyState(
                compact: true,
                title: 'No conflicts',
                message:
                    'When two devices edit the same bill at once, the '
                    'choice appears here.',
                icon: Icons.cloud_done_outlined,
              );
            }
            return Column(
              children: [
                for (final conflict in conflicts) ...[
                  AppCard(
                    borderColor: colors.warning.withValues(alpha: 0.5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              size: 18,
                              color: colors.warning,
                            ),
                            const SizedBox(width: Space.xxs),
                            Expanded(
                              child: Text(
                                '${conflict.entity} · ${conflict.entityId}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: Space.xs),
                        Text(
                          'This device: ${_summary(jsonDecode(conflict.localPayloadJson) as Map<String, dynamic>)}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                        if (conflict.serverPayloadJson != null)
                          Text(
                            'Cloud: ${_summary(jsonDecode(conflict.serverPayloadJson!) as Map<String, dynamic>)}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        const SizedBox(height: Space.sm),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  await ref
                                      .read(syncEngineProvider.notifier)
                                      .resolveConflict(
                                        conflict.id,
                                        keepMine: true,
                                      );
                                  onChanged();
                                },
                                child: const Text('Keep mine'),
                              ),
                            ),
                            const SizedBox(width: Space.xs),
                            Expanded(
                              child: FilledButton(
                                onPressed: () async {
                                  await ref
                                      .read(syncEngineProvider.notifier)
                                      .resolveConflict(
                                        conflict.id,
                                        keepMine: false,
                                      );
                                  onChanged();
                                },
                                child: const Text('Use cloud'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Space.sm),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Sync analysis: last result, pending uploads by type, and the recent
/// activity history recorded by the engine.
class _AnalysisSection extends ConsumerWidget {
  const _AnalysisSection({required this.state});

  final SyncUiState state;

  static const _entityLabels = {
    'bills': 'Bills',
    'bill_payments': 'Payments',
    'bulk_documents': 'Bulk documents',
    'customers': 'Customers',
    'expenses': 'Expenses',
    'complaints': 'Complaints',
    'bill_activity': 'Bill activity',
    'remittances': 'Remittances',
    'invoices': 'Invoices',
  };

  String _durationText(int ms) {
    if (ms <= 0) return '—';
    if (ms < 1000) return '$ms ms';
    return '${(ms / 1000).toStringAsFixed(1)} s';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final pending = state.pendingByEntity.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          title: 'Sync analysis',
          subtitle: 'What is waiting, and what happened recently',
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _AnalysisRow(
                label: 'Last sync result',
                value: state.lastSyncAt == null
                    ? 'No completed sync yet'
                    : '${state.lastPushed} uploaded · '
                          '${state.lastPulled} downloaded · '
                          '${_durationText(state.lastDurationMs)}',
              ),
              const SizedBox(height: Space.xs),
              Text(
                'WAITING TO UPLOAD',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.7,
                ),
              ),
              const SizedBox(height: Space.xxs),
              if (pending.isEmpty)
                Text(
                  'Nothing waiting — this device is fully uploaded.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              else
                Wrap(
                  spacing: Space.xxs,
                  runSpacing: Space.xxs,
                  children: [
                    for (final entry in pending)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Space.xs,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.warningSurface,
                          borderRadius: BorderRadius.circular(Radii.pill),
                        ),
                        child: Text(
                          '${_entityLabels[entry.key] ?? entry.key}: ${entry.value}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.warning,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: Space.sm),
              Text(
                'RECENT ACTIVITY',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.7,
                ),
              ),
              const SizedBox(height: Space.xs),
              FutureBuilder<List<SyncEventRow>>(
                future: ref.read(syncEngineProvider.notifier).loadEvents(),
                builder: (context, snapshot) {
                  final events = snapshot.data ?? const <SyncEventRow>[];
                  if (events.isEmpty) {
                    return Text(
                      'No sync activity recorded yet.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (var i = 0; i < events.length; i++) ...[
                        _EventRow(event: events[i]),
                        if (i != events.length - 1)
                          Divider(height: 1, color: colors.outlineSoft),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AnalysisRow extends StatelessWidget {
  const _AnalysisRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.event});

  final SyncEventRow event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final (icon, tint) = switch (event.kind) {
      'sync_success' => (Icons.cloud_done_rounded, colors.success),
      'sync_failed' => (Icons.cloud_off_rounded, colors.danger),
      'sync_rejected' => (Icons.error_outline_rounded, colors.warning),
      'conflict_detected' => (Icons.warning_amber_rounded, colors.warning),
      'conflict_resolved' => (
        Icons.check_circle_outline_rounded,
        colors.success,
      ),
      'signed_in' => (Icons.person_rounded, colors.info),
      'signed_out' => (
        Icons.logout_rounded,
        theme.colorScheme.onSurfaceVariant,
      ),
      _ => (Icons.cloud_outlined, theme.colorScheme.onSurfaceVariant),
    };
    final counts = [
      if (event.pushed > 0) '${event.pushed} up',
      if (event.pulled > 0) '${event.pulled} down',
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 17, color: tint),
          const SizedBox(width: Space.xs),
          Expanded(
            child: Text(
              event.summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ),
          const SizedBox(width: Space.xs),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                Dates.relative(event.at),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (counts.isNotEmpty)
                Text(
                  counts,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Forgot-password flow (Phase 4): there is no email delivery — the user
/// files a request here, the branch admin approves it in Users & access
/// and hands over the 6-digit code, then the user sets a new password.
class _ForgotPasswordCard extends ConsumerStatefulWidget {
  const _ForgotPasswordCard();

  @override
  ConsumerState<_ForgotPasswordCard> createState() =>
      _ForgotPasswordCardState();
}

class _ForgotPasswordCardState extends ConsumerState<_ForgotPasswordCard> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _newPassword = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _newPassword.dispose();
    super.dispose();
  }

  String _message(Object e) => switch (e) {
    SyncApiException(message: final m) => m,
    SyncAuthException(message: final m) => m,
    _ => describeSyncFailure(e).message,
  };

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _request() async {
    final email = _email.text.trim();
    if (!email.contains('@')) {
      _snack('Enter your account email first.');
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(syncEngineProvider.notifier).requestPasswordReset(email);
      if (!mounted) return;
      _snack(
        'Ask the branch admin to approve a reset code in Users & access, '
        'then enter it below.',
      );
    } catch (e) {
      if (!mounted) return;
      _snack(_message(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reset() async {
    final code = _code.text.trim();
    if (code.length != 6) {
      _snack('Enter the 6-digit code from your admin.');
      return;
    }
    if (_newPassword.text.length < 8) {
      _snack('Use a new password of at least 8 characters.');
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(syncEngineProvider.notifier)
          .resetPasswordWithCode(
            email: _email.text.trim(),
            code: code,
            newPassword: _newPassword.text,
          );
      if (!mounted) return;
      Haptics.success();
      _snack('Password changed. Sign in with your new password.');
      _code.clear();
      _newPassword.clear();
    } catch (e) {
      if (!mounted) return;
      _snack(_message(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Forgot your password?', style: theme.textTheme.titleSmall),
          const SizedBox(height: Space.xs),
          Text(
            'Enter your account email and ask the branch admin to approve '
            'a reset code — there is no email delivery.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Space.md),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Account email',
              prefixIcon: Icon(Icons.email_outlined, size: 20),
            ),
          ),
          const SizedBox(height: Space.sm),
          OutlinedButton.icon(
            onPressed: _busy ? null : _request,
            icon: const Icon(Icons.send_rounded, size: 18),
            label: const Text('Request reset code'),
          ),
          const SizedBox(height: Space.md),
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: 'Reset code',
              hintText: '6 digits from your admin',
              prefixIcon: Icon(Icons.pin_rounded, size: 20),
              counterText: '',
            ),
          ),
          const SizedBox(height: Space.sm),
          TextField(
            controller: _newPassword,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'New password',
              hintText: 'At least 8 characters',
              prefixIcon: Icon(Icons.lock_outline_rounded, size: 20),
            ),
          ),
          const SizedBox(height: Space.md),
          FilledButton(
            onPressed: _busy ? null : _reset,
            style: FilledButton.styleFrom(minimumSize: const Size(0, 50)),
            child: Text(_busy ? 'Working…' : 'Reset password'),
          ),
        ],
      ),
    );
  }
}
