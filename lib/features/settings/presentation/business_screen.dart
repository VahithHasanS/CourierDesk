import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/settings/setup_controller.dart';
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
    if (!(_formKey.currentState?.validate() ?? false)) {
      Haptics.warning();
      return;
    }
    setState(() => _saving = true);
    final controller = ref.read(setupControllerProvider.notifier);
    await controller.setBusinessName(_name.text);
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
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Business name',
                                hintText: 'PC-4 Courier Desk',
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
                            const _ReadOnlyField(
                              label: 'Branch',
                              value: 'PC-4 · Namakkal, Tamil Nadu',
                              icon: Icons.place_outlined,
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
                      const SizedBox(height: Space.md),
                      const _ComingSoon(
                        message:
                            'Address, phone, logo and bill numbering become '
                            'editable once the database lands in Phase 1.',
                      ),
                      const SizedBox(height: Space.lg),
                      FilledButton.icon(
                        onPressed: _saving ? null : _save,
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

class _ComingSoon extends StatelessWidget {
  const _ComingSoon({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.schedule_rounded, size: 16, color: colors.info),
        const SizedBox(width: Space.xs),
        Expanded(
          child: Text(
            message,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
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
