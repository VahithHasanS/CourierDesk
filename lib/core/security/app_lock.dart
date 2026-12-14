import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../platform/app_platform.dart';
import '../platform/lock_service.dart';
import '../platform/platform_providers.dart';
import '../providers/app_providers.dart';
import '../security/pin_lock_service.dart';
import '../../app/shell/brand_mark.dart';
import '../../app/theme/app_tokens.dart';

/// Idle timeout choices (0 = lock only at launch).
const List<int> kIdleLockMinutes = [0, 5, 15, 30, 60];

/// The current lock state, kept in sync with [LockService].
class AppLockController extends Notifier<LockStatus> {
  LockService get _service => ref.read(lockServiceProvider);

  @override
  LockStatus build() {
    scheduleMicrotask(_init);
    // The first frame must already be locked when a PIN exists, or the app
    // would flash its content. The hash in secure storage stays authoritative.
    final enabled = ref.read(appPreferencesProvider).appLockEnabled;
    final capability = _service.capability;
    return LockStatus(
      capability: capability,
      configured: enabled,
      locked: enabled,
    );
  }

  Future<void> _init() async {
    final service = _service;
    final status = await service.status();
    // Lock on launch when a PIN is configured.
    if (status.configured) await service.lock();
    state = await service.status();
  }

  Future<void> refresh() async => state = await _service.status();

  Future<void> lock() async {
    await _service.lock();
    await refresh();
  }

  Future<bool> unlock(String pin) async {
    final ok = await _service.verifyPin(pin);
    await refresh();
    return ok;
  }

  Future<bool> unlockWithBiometrics() async {
    final ok = await _service.unlockWithBiometrics();
    await refresh();
    return ok;
  }

  Future<void> setPin(String pin) async {
    await _service.setPin(pin);
    await ref.read(appPreferencesProvider).setAppLockEnabled(true);
    await refresh();
  }

  Future<void> clear() async {
    await _service.clear();
    await ref.read(appPreferencesProvider).setAppLockEnabled(false);
    await refresh();
  }

  /// Remaining backoff after wrong attempts.
  Future<Duration> backoff() async {
    final service = _service;
    return service is PinLockService
        ? service.remainingBackoff()
        : Future.value(Duration.zero);
  }
}

final appLockProvider = NotifierProvider<AppLockController, LockStatus>(
  AppLockController.new,
);

/// Idle auto-lock delay from preferences (0 = only at launch).
final idleLockMinutesProvider = Provider<int>(
  (ref) => ref.watch(appPreferencesProvider).idleLockMinutes,
);

/// Wraps the app: shows the lock screen while locked and locks after the
/// configured idle time. Touch and key input reset the idle timer.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> {
  Timer? _idle;

  void _resetIdle() {
    _idle?.cancel();
    final minutes = ref.read(idleLockMinutesProvider);
    final status = ref.read(appLockProvider);
    if (!status.configured || minutes <= 0 || status.locked) return;
    _idle = Timer(Duration(minutes: minutes), () {
      ref.read(appLockProvider.notifier).lock();
    });
  }

  @override
  void initState() {
    super.initState();
    ref.listenManual(idleLockMinutesProvider, (_, _) => _resetIdle());
    WidgetsBinding.instance.addPostFrameCallback((_) => _resetIdle());
  }

  @override
  void dispose() {
    _idle?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(appLockProvider);
    ref.watch(idleLockMinutesProvider);
    return Listener(
      onPointerDown: (_) => _resetIdle(),
      onPointerSignal: (_) => _resetIdle(),
      child: Focus(
        onKeyEvent: (node, event) {
          _resetIdle();
          return KeyEventResult.ignored;
        },
        child: status.locked ? const AppLockScreen() : widget.child,
      ),
    );
  }
}

/// The lock screen: PIN pad, biometric unlock where available, backoff.
class AppLockScreen extends ConsumerStatefulWidget {
  const AppLockScreen({super.key});

  @override
  ConsumerState<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends ConsumerState<AppLockScreen> {
  final _pin = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _unlock() async {
    final pin = _pin.text;
    if (pin.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final controller = ref.read(appLockProvider.notifier);
    final ok = await controller.unlock(pin);
    final backoff = ok ? Duration.zero : await controller.backoff();
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!ok) {
        _pin.clear();
        _error = backoff > Duration.zero
            ? 'Too many tries. Wait ${backoff.inSeconds} s.'
            : 'Wrong PIN.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = ref.watch(appLockProvider);
    return Scaffold(
      backgroundColor: scheme.surface,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Space.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandMark(size: 48, showGlow: true),
                const SizedBox(height: Space.md),
                Text(
                  'CourierDesk is locked',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: Space.xs),
                Text(
                  'Enter your PIN to continue.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Space.lg),
                TextField(
                  controller: _pin,
                  autofocus: true,
                  obscureText: true,
                  enabled: !_busy,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(8),
                  ],
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _unlock(),
                  decoration: InputDecoration(
                    labelText: 'PIN',
                    errorText: _error,
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                  ),
                ),
                const SizedBox(height: Space.sm),
                FilledButton(
                  onPressed: _busy ? null : _unlock,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: const Text('Unlock'),
                ),
                if (status.canUseBiometrics) ...[
                  const SizedBox(height: Space.xs),
                  OutlinedButton.icon(
                    onPressed: _busy
                        ? null
                        : () => ref
                              .read(appLockProvider.notifier)
                              .unlockWithBiometrics(),
                    icon: const Icon(Icons.fingerprint_rounded, size: 18),
                    label: Text(
                      AppPlatform.current.isWindows
                          ? 'Use Windows Hello'
                          : 'Use biometrics',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Settings page: set/change/remove the PIN, biometrics, idle timeout.
class AppLockPage extends ConsumerWidget {
  const AppLockPage({super.key});

  Future<String?> _askPin(BuildContext context, String title) async {
    final pin = TextEditingController();
    final confirm = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: pin,
              autofocus: true,
              obscureText: true,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(8),
              ],
              decoration: const InputDecoration(labelText: 'PIN (4–8 digits)'),
            ),
            const SizedBox(height: Space.xs),
            TextField(
              controller: confirm,
              obscureText: true,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(8),
              ],
              decoration: const InputDecoration(labelText: 'Confirm PIN'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = pin.text;
              if (value.length < 4 || value != confirm.text) {
                Navigator.of(context).pop('');
                return;
              }
              Navigator.of(context).pop(value);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    pin.dispose();
    confirm.dispose();
    if (result == null) return null;
    if (result.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Use 4–8 digits and the same PIN twice.'),
            ),
          );
      }
      return null;
    }
    return result;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = ref.watch(appLockProvider);
    final prefs = ref.watch(appPreferencesProvider);
    final idle = ref.watch(idleLockMinutesProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Space.md),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('App lock', style: theme.textTheme.titleLarge),
              const SizedBox(height: Space.xs),
              Text(
                AppPlatform.current.supportsBiometricUnlock
                    ? 'PIN plus Windows Hello.'
                    : 'PIN only on this platform.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Space.md),
              Material(
                color: scheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Radii.lg),
                  side: BorderSide(color: scheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(Space.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              status.configured
                                  ? 'App lock is on'
                                  : 'App lock is off',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (status.configured)
                            TextButton(
                              onPressed: () async {
                                final pin = await _askPin(
                                  context,
                                  'Change PIN',
                                );
                                if (pin == null) return;
                                await ref
                                    .read(appLockProvider.notifier)
                                    .setPin(pin);
                              },
                              child: const Text('Change PIN'),
                            ),
                          FilledButton.tonal(
                            onPressed: () async {
                              if (status.configured) {
                                await ref
                                    .read(appLockProvider.notifier)
                                    .clear();
                                return;
                              }
                              final pin = await _askPin(context, 'Set a PIN');
                              if (pin == null) return;
                              await ref
                                  .read(appLockProvider.notifier)
                                  .setPin(pin);
                            },
                            child: Text(
                              status.configured ? 'Turn off' : 'Set up',
                            ),
                          ),
                        ],
                      ),
                      if (status.canUseBiometrics) ...[
                        const SizedBox(height: Space.xs),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Unlock with biometrics'),
                          subtitle: Text(
                            AppPlatform.current.isWindows
                                ? 'Windows Hello'
                                : 'The device biometric',
                          ),
                          value: false,
                          onChanged: status.configured
                              ? (value) async {
                                  final service = ref.read(lockServiceProvider);
                                  if (service is PinLockService) {
                                    await service.setBiometricsEnabled(value);
                                  }
                                }
                              : null,
                        ),
                      ],
                      const SizedBox(height: Space.xs),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Lock after inactivity',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          DropdownButton<int>(
                            value: kIdleLockMinutes.contains(idle) ? idle : 15,
                            items: [
                              for (final minutes in kIdleLockMinutes)
                                DropdownMenuItem(
                                  value: minutes,
                                  child: Text(
                                    minutes == 0
                                        ? 'Only at launch'
                                        : '$minutes min',
                                  ),
                                ),
                            ],
                            onChanged: (value) async {
                              if (value == null) return;
                              await prefs.setIdleLockMinutes(value);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: Space.xs),
                      Text(
                        'The lock protects what is on screen. The database '
                        'stays readable on disk, so keep the device itself '
                        'protected too.',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
