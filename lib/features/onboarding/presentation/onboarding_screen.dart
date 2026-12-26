import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/shell/brand_mark.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../core/utils/display_case.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/settings/theme_controller.dart';
import '../../../core/settings/theme_settings.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_segmented.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/section_header.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  final _businessName = TextEditingController(
    text: AppPreferences.defaultBusinessName,
  );
  final _rate = TextEditingController(text: '25');
  final _rateFocus = FocusNode();
  var _page = 0;
  var _rateError = false;
  var _saving = false;

  static const _totalPages = 3;

  @override
  void dispose() {
    _pageController.dispose();
    _businessName.dispose();
    _rate.dispose();
    _rateFocus.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    Haptics.tap();
    _pageController.animateToPage(
      page,
      duration: Motion.standard,
      curve: Motion.move,
    );
  }

  void _next() {
    if (_page == 1) {
      final text = _rate.text.trim();
      if (text.isNotEmpty && Money.tryParseToPaise(text) == null) {
        setState(() => _rateError = true);
        Haptics.warning();
        return;
      }
      final percent = double.tryParse(text);
      if (percent != null && (percent < 0 || percent > 100)) {
        setState(() => _rateError = true);
        Haptics.warning();
        return;
      }
    }
    setState(() => _rateError = false);
    if (_page >= _totalPages - 1) {
      _finish();
      return;
    }
    _goTo(_page + 1);
  }

  int? get _commissionBasisPoints {
    final text = _rate.text.trim();
    if (text.isEmpty) return null;
    final percent = double.tryParse(text);
    if (percent == null || percent <= 0 || percent > 100) return null;
    return Money.percentToBasisPoints(percent);
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    await ref
        .read(setupControllerProvider.notifier)
        .completeOnboarding(
          businessName: _businessName.text,
          commissionRateBp: _commissionBasisPoints,
        );
    Haptics.success();
    if (!mounted) return;
    context.go('/home');
  }

  void _skip() {
    Haptics.light();
    if (_page == 1 && _rate.text.trim().isEmpty) {
      _goTo(_page + 1);
      return;
    }
    _goTo(_page + 1);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final horizontal = MediaQuery.sizeOf(context).width >= 900
        ? Space.xxl
        : Space.lg;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(horizontal, Space.md, horizontal, 0),
              child: Row(
                children: [
                  const BrandMark(size: 34, showGlow: true),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CourierDesk',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        Text(
                          'PC-4 · Namakkal',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Step ${_page + 1} of $_totalPages',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Space.sm),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontal),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Radii.pill),
                child: LinearProgressIndicator(
                  value: (_page + 1) / _totalPages,
                  minHeight: 5,
                  backgroundColor: context.palette.sunkenSurface,
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (page) => setState(() => _page = page),
                children: [
                  _WelcomePage(onStart: () => _goTo(1)),
                  _BusinessPage(
                    businessName: _businessName,
                    rate: _rate,
                    rateFocus: _rateFocus,
                    rateError: _rateError,
                    basisPoints: _commissionBasisPoints,
                    onRateChanged: (_) {
                      if (_rateError) setState(() => _rateError = false);
                      setState(() {});
                    },
                  ),
                  const _AppearancePage(),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(horizontal, Space.xs, horizontal, 0),
              child: Row(
                children: [
                  if (_page == 0)
                    TextButton(
                      onPressed: () => _goTo(2),
                      child: const Text('Skip setup'),
                    )
                  else if (_page == 1)
                    TextButton(
                      onPressed: _skip,
                      child: const Text("I'll add this later"),
                    )
                  else
                    TextButton(
                      onPressed: () => _goTo(0),
                      child: const Text('Back'),
                    ),
                  const Spacer(),
                  if (_page > 0 && _page < _totalPages - 1)
                    TextButton(
                      onPressed: () => _goTo(_page - 1),
                      child: const Text('Back'),
                    ),
                  const SizedBox(width: Space.xxs),
                  FilledButton.icon(
                    onPressed: _saving ? null : _next,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 52),
                      padding: const EdgeInsets.symmetric(horizontal: Space.lg),
                    ),
                    icon: _saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            _page >= _totalPages - 1
                                ? Icons.check_rounded
                                : Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                    label: Text(
                      _page >= _totalPages - 1
                          ? 'Enter CourierDesk'
                          : 'Continue',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Space.xs),
          ],
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        Space.lg,
        Space.xl,
        Space.lg,
        Space.md,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(Space.lg),
                decoration: BoxDecoration(
                  gradient: colors.heroGradient,
                  borderRadius: BorderRadius.circular(Radii.xxl),
                  boxShadow: [
                    BoxShadow(
                      color: colors.glow,
                      blurRadius: 36,
                      offset: const Offset(0, 16),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BrandMark(size: 52, showGlow: true),
                    const SizedBox(height: Space.lg),
                    Text(
                      'Run the branch without the paperwork.',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: colors.heroForeground,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: Space.xs),
                    Text(
                      'Bills, dues, tracking and settlements for PC-4 — '
                      'fast to enter, honest with money, and fully offline.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.heroMuted,
                      ),
                    ),
                    const SizedBox(height: Space.lg),
                    Row(
                      children: [
                        FilledButton.icon(
                          onPressed: onStart,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: colors.heroEnd,
                            minimumSize: const Size(0, 48),
                          ),
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                          label: const Text('Get started'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.xl),
              const _FeatureRow(
                icon: Icons.receipt_long_outlined,
                title: 'A bill in seconds',
                message:
                    'Smart defaults, live balance and a status that is always '
                    'calculated, never typed.',
              ),
              const _FeatureRow(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Every rupee accounted for',
                message:
                    'Collect, part-pay, track dues and see exactly what to remit '
                    'to the courier each week.',
              ),
              const _FeatureRow(
                icon: Icons.lock_outline_rounded,
                title: 'Private by design',
                message:
                    'No cloud, no tracking, no account. Your branch data stays '
                    'on this device.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(Radii.md),
            ),
            child: Icon(
              icon,
              size: 20,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  message,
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

class _BusinessPage extends StatelessWidget {
  const _BusinessPage({
    required this.businessName,
    required this.rate,
    required this.rateFocus,
    required this.rateError,
    required this.basisPoints,
    required this.onRateChanged,
  });

  final TextEditingController businessName;
  final TextEditingController rate;
  final FocusNode rateFocus;
  final bool rateError;
  final int? basisPoints;
  final ValueChanged<String> onRateChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final example = basisPoints == null
        ? null
        : Money.commissionPaise(10000, basisPoints!);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        Space.lg,
        Space.xl,
        Space.lg,
        Space.md,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Your branch',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: Space.xxs),
              Text(
                'This prints on bills and keeps reports labelled correctly. '
                'You can change it any time.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Space.lg),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: businessName,
                      inputFormatters: kUppercaseInputFormatters,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Business name',
                        hintText: AppPreferences.defaultBusinessName,
                        prefixIcon: Icon(Icons.storefront_outlined, size: 20),
                      ),
                    ),
                    const SizedBox(height: Space.md),
                    TextField(
                      controller: rate,
                      focusNode: rateFocus,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: onRateChanged,
                      decoration: InputDecoration(
                        labelText: 'Commission rate',
                        hintText: 'For example 20',
                        prefixIcon: const Icon(Icons.percent_rounded, size: 20),
                        suffixText: '% of actual',
                        errorText: rateError
                            ? 'Enter a percentage between 0 and 100'
                            : null,
                        helperText: 'The share the branch keeps from each actual amount.',
                      ),
                    ),
                    const SizedBox(height: Space.xxs),
                    Text(
                      'Defaults to 25% — the rate your branch confirmed. '
                      'Change it any time in Settings; bills already booked '
                      'keep the rate they were booked at.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.lg),
              AppCard(
                borderColor: example == null
                    ? colors.outlineSoft
                    : colors.success.withValues(alpha: 0.3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: 'Live example',
                      subtitle: 'On a ₹100 bill',
                    ),
                    if (example == null)
                      Text(
                        'Add your rate to see the split.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: _ExampleStat(
                              label: 'Branch keeps',
                              value: example,
                              tone: colors.success,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 36,
                            color: colors.outlineSoft,
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(left: Space.md),
                              child: _ExampleStat(
                                label: 'Remit to courier',
                                value: 10000 - example,
                                tone: colors.info,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExampleStat extends StatelessWidget {
  const _ExampleStat({
    required this.label,
    required this.value,
    required this.tone,
  });

  final String label;
  final int value;
  final Color tone;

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
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: MoneyText(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: tone,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _AppearancePage extends ConsumerWidget {
  const _AppearancePage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(themeControllerProvider);
    final controller = ref.read(themeControllerProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        Space.lg,
        Space.xl,
        Space.lg,
        Space.md,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Make it yours',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: Space.xxs),
              Text(
                'Light, dark or system, seven palettes and comfortable text. '
                'Everything previews instantly and can be changed later.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Space.lg),
              AppSegmented<AppThemeMode>(
                selected: settings.mode,
                onChanged: controller.setMode,
                segments: const [
                  AppSegment(
                    value: AppThemeMode.system,
                    label: 'System',
                    icon: Icons.brightness_auto_outlined,
                  ),
                  AppSegment(
                    value: AppThemeMode.light,
                    label: 'Light',
                    icon: Icons.light_mode_outlined,
                  ),
                  AppSegment(
                    value: AppThemeMode.dark,
                    label: 'Dark',
                    icon: Icons.dark_mode_outlined,
                  ),
                ],
              ),
              const SizedBox(height: Space.lg),
              SectionHeader(
                title: 'Palette',
                subtitle: 'Pick the mood of the app',
              ),
              Wrap(
                spacing: Space.xs,
                runSpacing: Space.xs,
                children: [
                  for (final palette in AppPalette.values)
                    _PaletteSwatch(
                      palette: palette,
                      selected: settings.palette == palette,
                      onTap: () {
                        Haptics.tap();
                        controller.setPalette(palette);
                      },
                    ),
                ],
              ),
              const SizedBox(height: Space.lg),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Text size',
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        Text(
                          '${(settings.textScale * 100).round()}%',
                          style: theme.textTheme.labelMedium,
                        ),
                      ],
                    ),
                    Slider(
                      value: settings.textScale.clamp(0.9, 1.3),
                      min: 0.9,
                      max: 1.3,
                      divisions: 4,
                      label: '${(settings.textScale * 100).round()}%',
                      onChanged: controller.setTextScale,
                    ),
                    Text(
                      'Balance updates stay readable on a busy counter.',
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
      ),
    );
  }
}

class _PaletteSwatch extends StatelessWidget {
  const _PaletteSwatch({
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final AppPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: palette.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.md),
        child: Container(
          width: 76,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radii.md),
            border: Border.all(
              color: selected
                  ? theme.colorScheme.primary
                  : context.palette.outlineSoft,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 34,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      palette.seed,
                      Color.lerp(palette.seed, Colors.black, 0.42)!,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(Radii.sm),
                ),
                child: selected
                    ? Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: Colors.white.withValues(alpha: 0.95),
                      )
                    : null,
              ),
              const SizedBox(height: 4),
              Text(
                palette.label.split(' ').first,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
