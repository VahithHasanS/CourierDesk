import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/utils/display_case.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/customer_avatar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';

const _categories = [
  'Delay',
  'Damage',
  'Billing',
  'Pickup',
  'Behaviour',
  'Other',
];

class ComplaintsScreen extends ConsumerStatefulWidget {
  const ComplaintsScreen({super.key});

  @override
  ConsumerState<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends ConsumerState<ComplaintsScreen> {
  ComplaintStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final complaints = ref.watch(complaintsProvider);
    final filtered = _filter == null
        ? complaints
        : complaints.where((complaint) => complaint.status == _filter).toList();
    final open = complaints
        .where((complaint) => complaint.status != ComplaintStatus.resolved)
        .length;
    final high = complaints
        .where(
          (complaint) =>
              complaint.priority == ComplaintPriority.high &&
              complaint.status != ComplaintStatus.resolved,
        )
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Complaints'),
        actions: [
          IconButton(
            tooltip: 'Log complaint',
            onPressed: () => showComplaintSheet(context, ref),
            icon: const Icon(Icons.add_comment_outlined, size: 20),
          ),
          const SizedBox(width: Space.xxs),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                Space.md,
                Space.md,
                Space.md,
                80,
              ),
              sliver: SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _StatCard(
                                label: 'Open',
                                value: '$open',
                                tone: colors.warning,
                                icon: Icons.pending_actions_outlined,
                              ),
                            ),
                            const SizedBox(width: Space.xs),
                            Expanded(
                              child: _StatCard(
                                label: 'High priority',
                                value: '$high',
                                tone: colors.danger,
                                icon: Icons.priority_high_rounded,
                              ),
                            ),
                            const SizedBox(width: Space.xs),
                            Expanded(
                              child: _StatCard(
                                label: 'Total',
                                value: '${complaints.length}',
                                tone: theme.colorScheme.primary,
                                icon: Icons.forum_outlined,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: Space.md),
                        SizedBox(
                          height: 44,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              _FilterChip(
                                label: 'All',
                                selected: _filter == null,
                                onTap: () => setState(() => _filter = null),
                              ),
                              for (final status in ComplaintStatus.values)
                                _FilterChip(
                                  label: status.label,
                                  selected: _filter == status,
                                  onTap: () => setState(() => _filter = status),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: Space.sm),
                        if (filtered.isEmpty)
                          EmptyState(
                            title: _filter == null
                                ? 'No complaints logged'
                                : 'Nothing ${_filter!.label.toLowerCase()}',
                            message: _filter == null
                                ? 'When a customer reports a delay, damage or '
                                      'billing issue, log it here and track the '
                                      'follow-up.'
                                : 'Try another filter or log a new complaint.',
                            icon: Icons.support_agent_rounded,
                            actionLabel: _filter == null
                                ? 'Log complaint'
                                : null,
                            onAction: _filter == null
                                ? () => showComplaintSheet(context, ref)
                                : null,
                          )
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SectionHeader(
                                title: '${filtered.length} shown',
                                subtitle: _filter == null
                                    ? 'Newest first'
                                    : 'Filtered by ${_filter!.label.toLowerCase()}',
                              ),
                              for (final complaint in filtered) ...[
                                _ComplaintCard(complaint: complaint),
                                const SizedBox(height: Space.xs),
                              ],
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.tone,
    required this.icon,
  });

  final String label;
  final String value;
  final Color tone;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(Space.sm + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: tone),
          const SizedBox(height: Space.xxs),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: Space.xs),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) {
          Haptics.tap();
          onTap();
        },
      ),
    );
  }
}

class _ComplaintCard extends ConsumerWidget {
  const _ComplaintCard({required this.complaint});

  final Complaint complaint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final resolved = complaint.status == ComplaintStatus.resolved;
    final priorityTone = switch (complaint.priority) {
      ComplaintPriority.low => PillTone.info,
      ComplaintPriority.medium => PillTone.warning,
      ComplaintPriority.high => PillTone.danger,
    };
    final statusTone = switch (complaint.status) {
      ComplaintStatus.open => PillTone.warning,
      ComplaintStatus.inProgress => PillTone.info,
      ComplaintStatus.resolved => PillTone.success,
    };

    return AppCard(
      borderColor: resolved
          ? colors.outlineSoft
          : complaint.priority == ComplaintPriority.high
          ? colors.danger.withValues(alpha: 0.26)
          : colors.outlineSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomerAvatar(
                name: displayUpper(complaint.customerName),
                size: 38,
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayUpper(complaint.customerName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      [
                        displayUpper(complaint.category),
                        if (complaint.billNo != null) complaint.billNo!,
                        if (complaint.trackingId != null) complaint.trackingId!,
                        Dates.relative(complaint.createdAt),
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Space.xs),
              StatusPill(
                label: complaint.priority.label,
                tone: priorityTone,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: Space.sm),
          Text(
            displayUpper(complaint.description),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Space.sm),
          Wrap(
            spacing: Space.xs,
            runSpacing: Space.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusPill(
                label: complaint.status.label,
                tone: statusTone,
                dense: true,
                icon: switch (complaint.status) {
                  ComplaintStatus.open => Icons.pending_outlined,
                  ComplaintStatus.inProgress => Icons.autorenew_rounded,
                  ComplaintStatus.resolved => Icons.check_rounded,
                },
              ),
              if (complaint.followUpAt != null && !resolved)
                StatusPill(
                  label: 'Follow up ${Dates.relative(complaint.followUpAt!)}',
                  tone: PillTone.neutral,
                  dense: true,
                  icon: Icons.notifications_active_outlined,
                ),
            ],
          ),
          if (!resolved) ...[
            const SizedBox(height: Space.sm),
            Row(
              children: [
                if (complaint.status == ComplaintStatus.open)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Haptics.tap();
                        ref
                            .read(complaintsProvider.notifier)
                            .setStatus(
                              complaint.id,
                              ComplaintStatus.inProgress,
                            );
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 42),
                      ),
                      child: const Text('Start follow-up'),
                    ),
                  ),
                if (complaint.status == ComplaintStatus.inProgress) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Haptics.tap();
                        ref
                            .read(complaintsProvider.notifier)
                            .setStatus(complaint.id, ComplaintStatus.open);
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 42),
                      ),
                      child: const Text('Reopen'),
                    ),
                  ),
                  const SizedBox(width: Space.xs),
                ],
                Expanded(
                  child: FilledButton.tonal(
                    onPressed: () {
                      Haptics.success();
                      ref
                          .read(complaintsProvider.notifier)
                          .setStatus(complaint.id, ComplaintStatus.resolved);
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 42),
                    ),
                    child: const Text('Resolve'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Opens a complaint prefilled from [bill] (raise-from-bill): customer,
/// bill number and a description seed carrying route, account type,
/// tracking ID so the complaint is useful before typing a word.
Future<void> showComplaintSheetForBill(
  BuildContext context,
  WidgetRef ref,
  Bill bill,
) {
  final facts = [
    bill.routeSummary,
    bill.account,
    if (bill.trackingId != null && bill.trackingId!.isNotEmpty)
      'Tracking ${bill.trackingId}',
  ];
  return showComplaintSheet(
    context,
    ref,
    initialCustomerName: displayUpper(bill.toName),
    initialBillNo: bill.billNo,
    initialTrackingId: bill.trackingId,
    initialDescription:
        'Complaint about bill ${bill.billNo} (${facts.join(' · ')}). ',
  );
}

Future<void> showComplaintSheet(
  BuildContext context,
  WidgetRef ref, {
  String? initialCustomerName,
  String? initialBillNo,
  String? initialTrackingId,
  String? initialDescription,
}) async {
  final customers = ref.read(customersProvider);
  var customerNameValue = initialCustomerName ?? '';
  final billNo = TextEditingController(text: initialBillNo ?? '');
  final tracking = TextEditingController(text: initialTrackingId ?? '');
  final description = TextEditingController(text: initialDescription ?? '');
  final formKey = GlobalKey<FormState>();
  final messenger = ScaffoldMessenger.of(context);
  var category = 'Delay';
  var priority = ComplaintPriority.medium;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return _DisposesControllers(
        controllers: [billNo, tracking, description],
        child: StatefulBuilder(
          builder: (context, setState) {
            final theme = Theme.of(context);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                Space.md,
                Space.xs,
                Space.md,
                MediaQuery.viewInsetsOf(context).bottom + Space.md,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Log complaint', style: theme.textTheme.titleLarge),
                      const SizedBox(height: Space.md),
                      Autocomplete<Customer>(
                        initialValue: TextEditingValue(text: customerNameValue),
                        optionsBuilder: (value) {
                          final term = value.text.trim().toLowerCase();
                          final matches = term.isEmpty
                              ? customers.take(8)
                              : customers.where(
                                  (c) =>
                                      c.name.toLowerCase().contains(term) ||
                                      c.phone.contains(term),
                                );
                          return matches.take(8);
                        },
                        displayStringForOption: (c) => displayUpper(c.name),
                        onSelected: (customer) {
                          customerNameValue = displayUpper(customer.name);
                        },
                        fieldViewBuilder:
                            (context, controller, focusNode, onFieldSubmitted) {
                              return TextFormField(
                                controller: controller,
                                focusNode: focusNode,
                                autofocus: initialCustomerName == null,
                                textCapitalization:
                                    TextCapitalization.characters,
                                inputFormatters: kUppercaseInputFormatters,
                                decoration: const InputDecoration(
                                  labelText: 'Customer name *',
                                  hintText: 'Start typing to pick a customer',
                                ),
                                onChanged: (value) => customerNameValue = value,
                                validator: (value) =>
                                    (value ?? '').trim().isEmpty
                                    ? 'Customer name is required'
                                    : null,
                              );
                            },
                        optionsViewBuilder: (context, onSelected, options) {
                          return Align(
                            alignment: Alignment.topLeft,
                            child: Material(
                              elevation: 4,
                              borderRadius: BorderRadius.circular(Radii.md),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxHeight: 240,
                                ),
                                child: ListView(
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  children: [
                                    for (final customer in options)
                                      ListTile(
                                        dense: true,
                                        leading: CustomerAvatar(
                                          name: displayUpper(customer.name),
                                          customer: customer,
                                          size: 34,
                                        ),
                                        title: Text(
                                          displayUpper(customer.name),
                                        ),
                                        subtitle: Text(
                                          [
                                                customer.phone,
                                                displayUpper(customer.city),
                                              ]
                                              .where((s) => s.isNotEmpty)
                                              .join(' · '),
                                        ),
                                        onTap: () => onSelected(customer),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: Space.sm),
                      TextFormField(
                        controller: billNo,
                        inputFormatters: kUppercaseInputFormatters,
                        decoration: const InputDecoration(
                          labelText: 'Bill number',
                          hintText: 'Optional',
                        ),
                      ),
                      const SizedBox(height: Space.sm),
                      TextFormField(
                        controller: tracking,
                        inputFormatters: kUppercaseInputFormatters,
                        decoration: const InputDecoration(
                          labelText: 'Tracking ID',
                          hintText: 'Optional — e.g. NKL637001',
                        ),
                      ),
                      const SizedBox(height: Space.md),
                      Text(
                        'Category',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: Space.xs),
                      Wrap(
                        spacing: Space.xs,
                        runSpacing: Space.xs,
                        children: [
                          for (final option in _categories)
                            ChoiceChip(
                              label: Text(option),
                              selected: category == option,
                              onSelected: (_) {
                                Haptics.tap();
                                setState(() => category = option);
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: Space.md),
                      Text(
                        'Priority',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: Space.xs),
                      Wrap(
                        spacing: Space.xs,
                        runSpacing: Space.xs,
                        children: [
                          for (final option in ComplaintPriority.values)
                            ChoiceChip(
                              label: Text(option.label),
                              selected: priority == option,
                              onSelected: (_) {
                                Haptics.tap();
                                setState(() => priority = option);
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: Space.md),
                      TextFormField(
                        controller: description,
                        maxLines: 3,
                        textCapitalization: TextCapitalization.characters,
                        inputFormatters: kUppercaseInputFormatters,
                        decoration: const InputDecoration(
                          labelText: 'What happened? *',
                          alignLabelWithHint: true,
                        ),
                        validator: (value) => (value ?? '').trim().isEmpty
                            ? 'Describe the issue'
                            : null,
                      ),
                      const SizedBox(height: Space.md),
                      FilledButton(
                        onPressed: () {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            Haptics.warning();
                            return;
                          }
                          ref
                              .read(complaintsProvider.notifier)
                              .add(
                                Complaint(
                                  id: 'cm-${DateTime.now().microsecondsSinceEpoch}',
                                  customerName: customerNameValue.trim(),
                                  billNo: billNo.text.trim().isEmpty
                                      ? null
                                      : billNo.text.trim(),
                                  trackingId: tracking.text.trim().isEmpty
                                      ? null
                                      : tracking.text.trim(),
                                  category: category,
                                  description: description.text.trim(),
                                  priority: priority,
                                  status: ComplaintStatus.open,
                                  createdAt: DateTime.now(),
                                ),
                              );
                          Haptics.success();
                          Navigator.of(sheetContext).pop();
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                'Complaint logged for ${customerNameValue.trim()}.',
                              ),
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 52),
                        ),
                        child: const Text('Save complaint'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    },
  );
}

/// Disposes controllers only when the sheet is really gone from the tree
/// (after its exit animation), never while it is still rebuilding.
class _DisposesControllers extends StatefulWidget {
  const _DisposesControllers({required this.controllers, required this.child});

  final List<TextEditingController> controllers;
  final Widget child;

  @override
  State<_DisposesControllers> createState() => _DisposesControllersState();
}

class _DisposesControllersState extends State<_DisposesControllers> {
  @override
  void dispose() {
    for (final controller in widget.controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
