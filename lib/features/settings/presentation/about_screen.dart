import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/shell/brand_mark.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _version = '0.1.0 (Phase 0)';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final horizontal = MediaQuery.sizeOf(context).width >= 900
        ? Space.xxl
        : Space.md;

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: SafeArea(
        top: false,
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(horizontal, Space.md, horizontal, 80),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const BrandMark(size: 54, showGlow: true),
                          const SizedBox(height: Space.md),
                          Text(
                            'CourierDesk',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Offline-first operations cockpit for a courier '
                            'branch. Built for PC-4, Namakkal.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: Space.md),
                          Wrap(
                            spacing: Space.xs,
                            runSpacing: Space.xs,
                            children: const [
                              StatusPill(
                                label: 'Version 0.1.0',
                                tone: PillTone.brand,
                                dense: true,
                                icon: Icons.tag_rounded,
                              ),
                              StatusPill(
                                label: 'Phase 0',
                                tone: PillTone.info,
                                dense: true,
                                icon: Icons.construction_rounded,
                              ),
                              StatusPill(
                                label: 'Android',
                                tone: PillTone.neutral,
                                dense: true,
                                icon: Icons.phone_android_rounded,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(
                      title: 'What CourierDesk believes',
                      subtitle: 'The rules that shaped every screen',
                    ),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: const [
                          _Belief(
                            icon: Icons.money_off_csred_outlined,
                            title: 'Money is never approximate',
                            message:
                                'Every amount is stored in paise as a whole '
                                'number. No floating point, no rounding drift.',
                          ),
                          _Belief(
                            icon: Icons.verified_outlined,
                            title: 'Payment status is calculated',
                            message:
                                'Unpaid, Pending and Paid come from the '
                                'payments you record, never from a field that '
                                'can be edited by mistake.',
                          ),
                          _Belief(
                            icon: Icons.tune_rounded,
                            title: 'Your business, your numbers',
                            message:
                                'CourierDesk will not invent your commission '
                                'rate or your bill format. Unknowns stay '
                                'visible as setup prompts.',
                          ),
                          _Belief(
                            icon: Icons.lock_outline_rounded,
                            title: 'Private by default',
                            message:
                                'No cloud, no account, no analytics SDK, no '
                                'tracking. Your branch data stays on your '
                                'device.',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(title: 'App details'),
                    AppCard(
                      padding: EdgeInsets.zero,
                      clip: true,
                      child: Column(
                        children: [
                          _DetailRow(label: 'Version', value: _version),
                          const Divider(height: 1),
                          const _DetailRow(
                            label: 'Platform',
                            value: 'Android · phone and tablet',
                          ),
                          const Divider(height: 1),
                          const _DetailRow(
                            label: 'Language',
                            value: 'English now · Tamil ready',
                          ),
                          const Divider(height: 1),
                          const _DetailRow(
                            label: 'Currency',
                            value: 'INR ₹ · Asia/Kolkata',
                          ),
                          const Divider(height: 1),
                          const _DetailRow(
                            label: 'Storage',
                            value: 'Local SQLite on this device',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(title: 'Built with'),
                    AppCard(
                      child: Text(
                        'Flutter, Riverpod, go_router, Drift and Material 3. '
                        'Typefaces: Plus Jakarta Sans and Inter, used under '
                        'the SIL Open Font License.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(title: 'Credits'),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Designed and built for a family-run courier '
                            'branch in Namakkal, Tamil Nadu.',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: Space.xxs),
                          Text(
                            'Licences and the full privacy statement will be '
                            'bundled before the first release.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: Space.md),
                          OutlinedButton.icon(
                            onPressed: () {
                              Haptics.tap();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Licence page and privacy statement ship '
                                    'with the release build.',
                                  ),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 48),
                            ),
                            icon: const Icon(
                              Icons.description_outlined,
                              size: 18,
                            ),
                            label: const Text('Licences and privacy'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    Center(
                      child: Text(
                        'Made for the counter, not the boardroom.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: Space.md),
                    Center(
                      child: TextButton(
                        onPressed: () => context.pop(),
                        child: const Text('Back to settings'),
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

class _Belief extends StatelessWidget {
  const _Belief({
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
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(Radii.sm + 2),
            ),
            child: Icon(
              icon,
              size: 18,
              color: theme.colorScheme.onPrimaryContainer,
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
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
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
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
