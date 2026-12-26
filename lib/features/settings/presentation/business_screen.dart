import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/utils/display_case.dart';
import '../../../core/sync/sync_engine.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';

/// Business profile. Commission is the one figure CourierDesk will never
/// invent, so it is entered explicitly and previewed live before saving.
class BusinessProfileScreen extends ConsumerStatefulWidget {
  const BusinessProfileScreen({super.key});

  @override
  ConsumerState<BusinessProfileScreen> createState() =>
      _BusinessProfileScreenState();
}

class _BusinessProfileScreenState extends ConsumerState<BusinessProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _rate;
  late final TextEditingController _address;
  late final TextEditingController _phone;
  late final TextEditingController _gstin;
  final _formKey = GlobalKey<FormState>();
  var _saving = false;

  @override
  void initState() {
    super.initState();
    final setup = ref.read(setupControllerProvider);
    _name = TextEditingController(text: setup.businessName);
    _rate = TextEditingController(
      text: setup.commissionRateBp == null
          ? ''
          : _trimPercent(Money.basisPointsToPercent(setup.commissionRateBp!)),
    );
    _address = TextEditingController(text: setup.businessAddress);
    _phone = TextEditingController(text: setup.businessPhone);
    _gstin = TextEditingController(text: setup.businessGstin);
  }

  static String _trimPercent(double value) {
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _name.dispose();
    _rate.dispose();
    _address.dispose();
    _phone.dispose();
    _gstin.dispose();
    super.dispose();
  }

  int? get _basisPoints {
    final text = _rate.text.trim();
    if (text.isEmpty) return null;
    final percent = double.tryParse(text);
    if (percent == null || percent <= 0 || percent > 100) return null;
    return Money.percentToBasisPoints(percent);
  }

  Future<void> _save() async {
    // Staff lock (Phase 4): view-only for non-admin signed-in accounts.
    final sync = ref.read(syncEngineProvider);
    if (sync.isSignedIn && !sync.isAdmin) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      Haptics.warning();
      return;
    }
    setState(() => _saving = true);
    final controller = ref.read(setupControllerProvider.notifier);
    await controller.setBusinessName(_name.text);
    await controller.setBusinessDetails(
      address: _address.text,
      phone: _phone.text,
      gstin: _gstin.text,
    );
    await controller.setCommissionRate(_basisPoints);
    Haptics.success();
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Business profile updated.')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final setup = ref.watch(setupControllerProvider);
    // Phase 4: staff accounts can view but never edit business details or
    // the commission rate — only the branch admin (owner role) may.
    final sync = ref.watch(syncEngineProvider);
    final locked = sync.isSignedIn && !sync.isAdmin;
    final example = _basisPoints == null
        ? null
        : Money.commissionPaise(10000, _basisPoints!);
    final horizontal = MediaQuery.sizeOf(context).width >= 900
        ? Space.xxl
        : Space.md;

    return Scaffold(
      appBar: AppBar(title: const Text('Business profile')),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.fromLTRB(horizontal, Space.md, horizontal, 80),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (locked) ...[
                        AppCard(
                          borderColor: colors.warning.withValues(alpha: 0.35),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.lock_outline_rounded,
                                size: 20,
                                color: colors.warning,
                              ),
                              const SizedBox(width: Space.sm),
                              Expanded(
                                child: Text(
                                  'Only the branch admin can change these '
                                  'details and the commission rate.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: Space.lg),
                      ],
                      SectionHeader(
                        title: 'Branch identity',
                        subtitle: 'Printed on bills and shown across the app',
                      ),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _name,
                              enabled: !locked,
                              inputFormatters: kUppercaseInputFormatters,
                              textCapitalization: TextCapitalization.characters,
                              decoration: const InputDecoration(
                                labelText: 'Business name',
                                hintText: AppPreferences.defaultBusinessName,
                                prefixIcon: Icon(
                                  Icons.storefront_outlined,
                                  size: 20,
                                ),
                              ),
                              validator: (value) => (value ?? '').trim().isEmpty
                                  ? 'Give the branch a name'
                                  : null,
                            ),
                            const SizedBox(height: Space.sm),
                            TextFormField(
                              controller: _address,
                              enabled: !locked,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Branch address',
                                hintText: 'PC-4, NAMAKKAL, TAMIL NADU',
                                helperText:
                                    'Printed on bills and PDFs. Leave blank '
                                    'to keep the short branch line.',
                                prefixIcon: Icon(
                                  Icons.place_outlined,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(height: Space.sm),
                            TextFormField(
                              controller: _phone,
                              enabled: !locked,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Branch phone',
                                hintText: 'Optional',
                                prefixIcon: Icon(
                                  Icons.phone_outlined,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(height: Space.sm),
                            TextFormField(
                              controller: _gstin,
                              enabled: !locked,
                              inputFormatters: kUppercaseInputFormatters,
                              textCapitalization: TextCapitalization.characters,
                              decoration: const InputDecoration(
                                labelText: 'GSTIN',
                                hintText: 'Optional, e.g. 33ABCDE1234F1Z5',
                                prefixIcon: Icon(
                                  Icons.receipt_long_outlined,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(height: Space.sm),
                            const _ReadOnlyField(
                              label: 'Currency and timezone',
                              value: 'INR ₹ · Asia/Kolkata',
                              icon: Icons.public_rounded,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Space.xl),
                      SectionHeader(
                        title: 'Commission rate',
                        subtitle: 'The share the branch keeps from each bill',
                      ),
                      AppCard(
                        borderColor: setup.hasCommission
                            ? colors.outlineSoft
                            : colors.warning.withValues(alpha: 0.35),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _rate,
                              enabled: !locked,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.]'),
                                ),
                              ],
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                labelText: 'Percentage of actual',
                                hintText: 'For example 20',
                                prefixIcon: Icon(
                                  Icons.percent_rounded,
                                  size: 20,
                                ),
                                suffixText: '%',
                                helperText:
                                    'Leave blank if you do not know it yet.',
                              ),
                              validator: (value) {
                                final text = (value ?? '').trim();
                                if (text.isEmpty) return null;
                                final percent = double.tryParse(text);
                                if (percent == null ||
                                    percent <= 0 ||
                                    percent > 100) {
                                  return 'Enter a percentage between 0 and 100';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: Space.xs),
                            Text(
                              'CourierDesk will not guess this figure. Reports '
                              'and remittance stay marked as unset until you '
                              'enter it.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: Space.md),
                            Container(
                              padding: const EdgeInsets.all(Space.sm),
                              decoration: BoxDecoration(
                                color: colors.sunkenSurface,
                                borderRadius: BorderRadius.circular(Radii.md),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _Example(
                                      label: 'On a ₹100 bill',
                                      value: example == null
                                          ? 'Add a rate'
                                          : 'Branch keeps '
                                                '${Money.format(example)}',
                                    ),
                                  ),
                                  const SizedBox(width: Space.xs),
                                  Expanded(
                                    child: _Example(
                                      label: 'Remit to courier',
                                      value: example == null
                                          ? '—'
                                          : Money.format(10000 - example),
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
                        title: 'Bills and numbering',
                        subtitle: 'Defaults you can change later',
                      ),
                      AppCard(
                        padding: EdgeInsets.zero,
                        clip: true,
                        child: Column(
                          children: const [
                            _LockedRow(
                              icon: Icons.numbers_rounded,
                              title: 'Bill number format',
                              value: 'CD-YYMM-####',
                            ),
                            Divider(height: 1),
                            _LockedRow(
                              icon: Icons.location_city_outlined,
                              title: 'Default from city',
                              value: 'NAMAKKAL · 637001',
                            ),
                            Divider(height: 1),
                            _LockedRow(
                              icon: Icons.account_balance_outlined,
                              title: 'Default booking account',
                              value: 'Cash',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Space.lg),
                      FilledButton.icon(
                        onPressed: _saving || locked ? null : _save,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 52),
                        ),
                        icon: _saving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.check_rounded, size: 18),
                        label: const Text('Save profile'),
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

class _ReadOnlyField extends StatelessWidget {
  const _ReadOnlyField({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm,
        vertical: Space.sm,
      ),
      decoration: BoxDecoration(
        color: context.palette.sunkenSurface,
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(value, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          const StatusPill(
            label: 'Fixed',
            tone: PillTone.neutral,
            dense: true,
            icon: Icons.lock_outline_rounded,
          ),
        ],
      ),
    );
  }
}

class _Example extends StatelessWidget {
  const _Example({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _LockedRow extends StatelessWidget {
  const _LockedRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.sm,
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: Space.sm),
          Expanded(child: Text(title, style: theme.textTheme.bodyMedium)),
          const SizedBox(width: Space.xs),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kept so the widget can be reused by the onboarding summary.
class CommissionPreview extends StatelessWidget {
  const CommissionPreview({
    super.key,
    required this.actualPaise,
    required this.rateBasisPoints,
  });

  final int actualPaise;
  final int rateBasisPoints;

  @override
  Widget build(BuildContext context) {
    final commission = Money.commissionPaise(actualPaise, rateBasisPoints);
    return Row(
      children: [
        Expanded(child: MoneyText(commission)),
        Expanded(child: MoneyText(actualPaise - commission)),
      ],
    );
  }
}
