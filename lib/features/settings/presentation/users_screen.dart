import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/sync/sync_api.dart';
import '../../../core/sync/sync_engine.dart';
import '../../../core/sync/sync_errors.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';

/// Branch users (Phase 4): the admin-only screen for account management —
/// list/create/disable branch logins, set passwords directly, and approve
/// forgot-password requests (the 6-digit code is shown to the admin once,
/// to hand to the user; there is no email delivery).
class UsersScreen extends ConsumerStatefulWidget {
  const UsersScreen({super.key});

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen> {
  List<ServerUser> _users = const [];
  List<ResetRequestInfo> _requests = const [];
  String? _error;
  var _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _message(Object e) => switch (e) {
    SyncApiException(message: final m) => m,
    SyncAuthException(message: final m) => m,
    _ => describeSyncFailure(e).message,
  };

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final engine = ref.read(syncEngineProvider.notifier);
      final users = await engine.fetchUsers();
      final requests = await engine.fetchResetRequests();
      if (!mounted) return;
      setState(() {
        _users = users;
        _requests = requests;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = _message(e);
        _loading = false;
      });
    }
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _addUser() async {
    final email = TextEditingController();
    final password = TextEditingController();
    var role = 'staff';
    final formKey = GlobalKey<FormState>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add branch user'),
        content: Form(
          key: formKey,
          child: StatefulBuilder(
            builder: (context, setDialogState) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: (v) =>
                      (v ?? '').contains('@') ? null : 'Enter a valid email',
                ),
                const SizedBox(height: Space.sm),
                TextFormField(
                  controller: password,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    hintText: 'At least 8 characters',
                  ),
                  validator: (v) =>
                      (v ?? '').length >= 8 ? null : 'Use 8+ characters',
                ),
                const SizedBox(height: Space.md),
                Text('Role', style: Theme.of(context).textTheme.labelMedium),
                const SizedBox(height: Space.xs),
                Wrap(
                  spacing: Space.xs,
                  children: [
                    for (final option in ['staff', 'owner'])
                      ChoiceChip(
                        label: Text(option == 'owner' ? 'Admin' : 'Staff'),
                        selected: role == option,
                        onSelected: (_) => setDialogState(() => role = option),
                      ),
                  ],
                ),
                const SizedBox(height: Space.sm),
                Text(
                  'Admins manage users and business settings. Staff can '
                  'do everything else.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(context).pop(true);
              }
            },
            child: const Text('Create user'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      Haptics.success();
      await ref
          .read(syncEngineProvider.notifier)
          .createUser(
            email: email.text.trim(),
            password: password.text,
            role: role,
          );
      _snack('User created for ${email.text.trim()}.');
      await _load();
    } catch (e) {
      _snack(_message(e));
    }
  }

  Future<void> _resetPassword(ServerUser user) async {
    final password = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reset password — ${user.email}'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: password,
            obscureText: true,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'New password',
              hintText: 'At least 8 characters',
            ),
            validator: (v) =>
                (v ?? '').length >= 8 ? null : 'Use 8+ characters',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(context).pop(true);
              }
            },
            child: const Text('Set password'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref
          .read(syncEngineProvider.notifier)
          .adminResetPassword(user.id, password.text);
      Haptics.success();
      _snack('Password reset for ${user.email}. Tell them the new password.');
    } catch (e) {
      _snack(_message(e));
    }
  }

  Future<void> _setDisabled(ServerUser user, bool disabled) async {
    try {
      await ref
          .read(syncEngineProvider.notifier)
          .setUserDisabled(user.id, disabled: disabled);
      Haptics.success();
      _snack(
        disabled
            ? '${user.email} disabled. They cannot sign in now.'
            : '${user.email} enabled.',
      );
      await _load();
    } catch (e) {
      _snack(_message(e));
    }
  }

  Future<void> _approve(ResetRequestInfo request) async {
    final String code;
    try {
      code = await ref
          .read(syncEngineProvider.notifier)
          .approveResetRequest(request.id);
    } catch (e) {
      _snack(_message(e));
      return;
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reset code for ${request.email}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Give this code to ${request.email}:'),
            const SizedBox(height: Space.md),
            Center(
              child: Text(
                code,
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 6),
              ),
            ),
            const SizedBox(height: Space.md),
            const Text(
              'Valid for 15 minutes, one use. It will not be shown again.',
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Code copied.')));
              }
            },
            icon: const Icon(Icons.copy_rounded, size: 16),
            label: const Text('Copy code'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = ref.watch(syncEngineProvider);
    final horizontal = MediaQuery.sizeOf(context).width >= 900
        ? Space.xxl
        : Space.md;

    if (!state.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Users & access')),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 40,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: Space.md),
                  Text(
                    'Only the branch admin can manage users.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users & access'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Add user',
            onPressed: _addUser,
            icon: const Icon(Icons.person_add_alt_1_rounded),
          ),
        ],
      ),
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
                    const SectionHeader(
                      title: 'Branch users',
                      subtitle: 'Who can sign in to this branch account',
                    ),
                    if (_loading)
                      const Padding(
                        padding: EdgeInsets.all(Space.xl),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_error != null)
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              _error!,
                              style: TextStyle(color: scheme.error),
                            ),
                            const SizedBox(height: Space.sm),
                            OutlinedButton(
                              onPressed: _load,
                              child: const Text('Try again'),
                            ),
                          ],
                        ),
                      )
                    else if (_users.isEmpty)
                      const EmptyState(
                        title: 'No users yet',
                        message: 'Add the first branch login.',
                        icon: Icons.group_outlined,
                      )
                    else
                      AppCard(
                        padding: EdgeInsets.zero,
                        clip: true,
                        child: Column(
                          children: [
                            for (final (index, user) in _users.indexed) ...[
                              if (index > 0) const Divider(height: 1),
                              ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: scheme.primaryContainer,
                                  child: Text(
                                    user.email.isEmpty
                                        ? '?'
                                        : user.email[0].toUpperCase(),
                                    style: TextStyle(
                                      color: scheme.onPrimaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  user.email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Wrap(
                                  spacing: Space.xs,
                                  runSpacing: Space.xxs,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    StatusPill(
                                      label: user.isAdmin ? 'Admin' : 'Staff',
                                      tone: user.isAdmin
                                          ? PillTone.success
                                          : PillTone.neutral,
                                      dense: true,
                                    ),
                                    if (user.disabled)
                                      const StatusPill(
                                        label: 'Disabled',
                                        tone: PillTone.danger,
                                        dense: true,
                                      ),
                                  ],
                                ),
                                trailing: PopupMenuButton<String>(
                                  icon: const Icon(Icons.more_vert_rounded),
                                  onSelected: (value) {
                                    switch (value) {
                                      case 'reset':
                                        _resetPassword(user);
                                      case 'disable':
                                        _setDisabled(user, true);
                                      case 'enable':
                                        _setDisabled(user, false);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'reset',
                                      child: ListTile(
                                        leading: Icon(
                                          Icons.password_rounded,
                                          size: 20,
                                        ),
                                        title: Text('Reset password…'),
                                      ),
                                    ),
                                    if (user.disabled)
                                      const PopupMenuItem(
                                        value: 'enable',
                                        child: ListTile(
                                          leading: Icon(
                                            Icons.lock_open_rounded,
                                            size: 20,
                                          ),
                                          title: Text('Enable user'),
                                        ),
                                      )
                                    else
                                      const PopupMenuItem(
                                        value: 'disable',
                                        child: ListTile(
                                          leading: Icon(
                                            Icons.block_rounded,
                                            size: 20,
                                          ),
                                          title: Text('Disable user'),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    const SizedBox(height: Space.xl),
                    const SectionHeader(
                      title: 'Password resets',
                      subtitle:
                          'When someone taps “Forgot password?”, their '
                          'request appears here for approval',
                    ),
                    if (_requests.isEmpty)
                      const AppCard(
                        child: Text(
                          'No pending requests. Approved codes stay here '
                          'until they are used or expire.',
                        ),
                      )
                    else
                      AppCard(
                        padding: EdgeInsets.zero,
                        clip: true,
                        child: Column(
                          children: [
                            for (final (index, request)
                                in _requests.indexed) ...[
                              if (index > 0) const Divider(height: 1),
                              ListTile(
                                leading: const Icon(
                                  Icons.mark_email_unread_outlined,
                                ),
                                title: Text(request.email),
                                subtitle: Text(
                                  request.approved
                                      ? 'Code issued · expires '
                                            '${request.expiresAt == null ? '' : Dates.dateTime(request.expiresAt!)}'
                                      : 'Requested ${Dates.relative(request.requestedAt)} · awaiting approval',
                                ),
                                trailing: request.approved
                                    ? null
                                    : FilledButton.tonal(
                                        onPressed: () => _approve(request),
                                        child: const Text('Approve'),
                                      ),
                              ),
                            ],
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
