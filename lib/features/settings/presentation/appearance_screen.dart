import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/utils/display_case.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/settings/theme_controller.dart';
import '../../../core/settings/theme_settings.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_segmented.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';

class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(themeControllerProvider);
    final controller = ref.read(themeControllerProvider.notifier);
    final setup = ref.watch(setupControllerProvider);
    final horizontal = MediaQuery.sizeOf(context).width >= 900
        ? Space.xxl
        : Space.md;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Appearance'),
        actions: [
          TextButton(
            onPressed: () {
              Haptics.tap();
              controller.reset();
            },
            child: const Text('Reset'),
          ),
          const SizedBox(width: Space.xxs),
        ],
      ),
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
                    _PreviewCard(businessName: setup.businessName),
                    const SizedBox(height: Space.xl),
                    SectionHeader(
                      title: 'Theme',
                      subtitle: 'Follow the system or choose a mode',
                    ),
                    AppSegmented<AppThemeMode>(
                      selected: settings.mode,
                      onChanged: (value) {
                        Haptics.tap();
                        controller.setMode(value);
                      },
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
                    const SizedBox(height: Space.xl),
                    SectionHeader(
                      title: 'Palette',
                      subtitle: 'Seven moods, one consistent layout',
                    ),
                    Wrap(
                      spacing: Space.xs,
                      runSpacing: Space.xs,
                      children: [
                        for (final palette in AppPalette.values)
                          _PaletteTile(
                            palette: palette,
                            selected: settings.palette == palette,
                            onTap: () {
                              Haptics.tap();
                              controller.setPalette(palette);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(
                      title: 'Display',
                      subtitle: 'Comfort on the counter and at night',
                    ),
                    AppCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          _ToggleRow(
                            icon: Icons.contrast_rounded,
                            title: 'Pure black (AMOLED)',
                            subtitle: 'Uses true black surfaces in dark mode to save power.',
                            value: settings.amoled,
                            onChanged: (value) {
                              Haptics.tap();
                              controller.setAmoled(value);
                            },
                          ),
                          const Divider(height: 1),
                          _ToggleRow(
                            icon: Icons.color_lens_outlined,
                            title: 'Wallpaper colours',
                            subtitle: 'Match the Android system colours where available.',
                            value: settings.dynamicColor,
                            onChanged: (value) {
                              Haptics.tap();
                              controller.setDynamicColor(value);
                            },
                          ),
                          const Divider(height: 1),
                          _ToggleRow(
                            icon: Icons.motion_photos_off_outlined,
                            title: 'Reduce motion',
                            subtitle: 'Calms transitions and removes non-essential animation.',
                            value: settings.reduceMotion,
                            onChanged: (value) {
                              Haptics.tap();
                              controller.setReduceMotion(value);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(
                      title: 'Text size',
                      subtitle:
                          '${(settings.textScale * 100).round()}% of system size',
                    ),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.text_fields_rounded, size: 18),
                              Expanded(
                                child: Slider(
                                  value: settings.textScale.clamp(0.9, 1.3),
                                  min: 0.9,
                                  max: 1.3,
                                  divisions: 4,
                                  label:
                                      '${(settings.textScale * 100).round()}%',
                                  onChanged: controller.setTextScale,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'Collected today',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            Money.format(4825000),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Senthil Kumar · Namakkal → Chennai · CD-2612-0142',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(
                      title: 'Density',
                      subtitle: 'How much breathing room to give lists',
                    ),
                    AppSegmented<AppDensity>(
                      selected: settings.density,
                      onChanged: (value) {
                        Haptics.tap();
                        controller.setDensity(value);
                      },
                      segments: const [
                        AppSegment(
                          value: AppDensity.comfortable,
                          label: 'Comfortable',
                          icon: Icons.space_bar_rounded,
                        ),
                        AppSegment(
                          value: AppDensity.compact,
                          label: 'Compact',
                          icon: Icons.compress_rounded,
                        ),
                      ],
                    ),
                    const SizedBox(height: Space.xl),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'A note on text',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: Space.xxs),
                          Text(
                            'CourierDesk respects the Android font size. Your '
                            'choice here multiplies it, then caps at 200% so '
                            'forms never clip on a phone.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: Space.sm),
                          Wrap(
                            spacing: Space.xs,
                            runSpacing: Space.xs,
                            children: const [
                              StatusPill(
                                label: 'Light',
                                tone: PillTone.neutral,
                                dense: true,
                                icon: Icons.light_mode_outlined,
                              ),
                              StatusPill(
                                label: 'Dark',
                                tone: PillTone.brand,
                                dense: true,
                                icon: Icons.dark_mode_outlined,
                              ),
                              StatusPill(
                                label: 'System',
                                tone: PillTone.info,
                                dense: true,
                                icon: Icons.brightness_auto_outlined,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.md),
                    OutlinedButton.icon(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Done'),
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

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.businessName});

  final String businessName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    return Container(
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(
        gradient: colors.heroGradient,
        borderRadius: BorderRadius.circular(Radii.xxl),
        boxShadow: [
          BoxShadow(
            color: colors.glow,
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'LIVE PREVIEW',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.heroMuted,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              const SizedBox(width: Space.xs),
              StatusPill(
                label: 'Paid',
                tone: PillTone.success,
                dense: true,
                icon: Icons.check_rounded,
              ),
            ],
          ),
          const SizedBox(height: Space.xs),
          Text(
            displayUpper(businessName),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.heroForeground,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: Space.xxs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              Money.format(4825000),
              style: theme.textTheme.displaySmall?.copyWith(
                color: colors.heroForeground,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.2,
              ),
            ),
          ),
          Text(
            'Collected today · 12 bookings',
            style: theme.textTheme.bodySmall?.copyWith(color: colors.heroMuted),
          ),
        ],
      ),
    );
  }
}

class _PaletteTile extends StatelessWidget {
  const _PaletteTile({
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
        child: AnimatedContainer(
          duration: Motion.fast,
          width: 112,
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 30,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      palette.seed,
                      Color.lerp(palette.seed, Colors.black, 0.45)!,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(Radii.sm),
                ),
                child: selected
                    ? Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: Colors.white.withValues(alpha: 0.95),
                      )
                    : null,
              ),
              const SizedBox(height: 5),
              Text(
                palette.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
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
      onTap: () => onChanged(!value),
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
