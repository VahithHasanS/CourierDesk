import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/notifications/reminder_scheduler.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/desktop/data_grid/desktop_data_grid.dart';
import '../../../core/widgets/desktop/master_detail_scaffold.dart';
import '../../../core/widgets/status_pill.dart';
import '../../complaints/presentation/complaints_screen.dart'
    show showComplaintSheet;

/// Desktop Complaints workspace: the complaint grid with status filters and
/// search, and the selected complaint's detail with its follow-up actions.
class ComplaintsDesktopWorkspace extends ConsumerStatefulWidget {
  const ComplaintsDesktopWorkspace({super.key});

  @override
  ConsumerState<ComplaintsDesktopWorkspace> createState() =>
      _ComplaintsDesktopWorkspaceState();
}

class _ComplaintsDesktopWorkspaceState
    extends ConsumerState<ComplaintsDesktopWorkspace> {
  final _searchController = TextEditingController();
  String _query = '';
  ComplaintStatus? _status;
  String? _selectedId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Complaint> _filtered(List<Complaint> complaints) {
    final term = _query.trim().toLowerCase();
    return complaints.where((complaint) {
      if (_status != null && complaint.status != _status) return false;
      if (term.isEmpty) return true;
      return [
        complaint.customerName,
        complaint.category,
        complaint.description,
        complaint.billNo ?? '',
      ].join(' ').toLowerCase().contains(term);
    }).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Complaints feed the reminder planner, so a change re-plans reminders.
  void _afterChange() {
    rescheduleReminders(
      ref.read(appPreferencesProvider),
      ref.read(billsProvider),
      ref.read(complaintsProvider),
    );
  }

  void _setStatus(Complaint complaint, ComplaintStatus status) {
    ref.read(complaintsProvider.notifier).setStatus(complaint.id, status);
    _afterChange();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final all = ref.watch(complaintsProvider);
    final filtered = _filtered(all);
    final open = all.where((c) => c.status != ComplaintStatus.resolved).length;
    final high = all
        .where(
          (c) =>
              c.status != ComplaintStatus.resolved &&
              c.priority == ComplaintPriority.high,
        )
        .length;
    final selectedId = _selectedId;
    final selected = selectedId == null
        ? null
        : all.where((complaint) => complaint.id == selectedId).firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.md,
            Space.sm,
            Space.md,
            Space.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Complaints',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          '${all.length} total · $open open · $high high priority',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () async {
                      await showComplaintSheet(context, ref);
                      _afterChange();
                    },
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Log complaint'),
                  ),
                ],
              ),
              const SizedBox(height: Space.sm),
              Wrap(
                spacing: Space.xs,
                runSpacing: Space.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 240,
                    height: 36,
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      style: theme.textTheme.bodySmall,
                      decoration: InputDecoration(
                        hintText: 'Search customer, category, bill…',
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: Space.sm,
                        ),
                        prefixIcon: const Icon(Icons.search_rounded, size: 17),
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 32,
                        ),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                iconSize: 15,
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                                icon: const Icon(Icons.close_rounded),
                              ),
                        suffixIconConstraints: const BoxConstraints(
                          minWidth: 28,
                        ),
                        filled: true,
                        fillColor: context.palette.sunkenSurface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(Radii.sm),
                          borderSide: BorderSide(color: scheme.outlineVariant),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(Radii.sm),
                          borderSide: BorderSide(color: scheme.outlineVariant),
                        ),
                      ),
                    ),
                  ),
                  for (final (label, value) in [
                    ('All', null),
                    for (final status in ComplaintStatus.values)
                      (status.label, status),
                  ])
                    _Chip(
                      label: value == null
                          ? label
                          : '$label · ${all.where((c) => c.status == value).length}',
                      selected: _status == value,
                      onTap: () => setState(() => _status = value),
                    ),
                ],
              ),
            ],
          ),
        ),
        Divider(height: 1, color: scheme.outlineVariant),
        Expanded(
          child: MasterDetailScaffold(
            storageKey: 'complaints-workspace',
            masterMin: 420,
            masterMax: 620,
            masterInitial: 500,
            detailMin: 400,
            master: DesktopDataGrid<Complaint>(
              storageKey: 'complaints',
              rows: filtered,
              rowKey: (complaint) => complaint.id,
              selectedKeys: selectedId == null ? const {} : {selectedId},
              onSelectionChanged: (keys) {
                final id = keys.isEmpty ? null : keys.last;
                final compact = _isCompact(context);
                setState(() => _selectedId = id);
                if (id != null && compact) _openDetailDialog(all, id);
              },
              columns: [
                DesktopGridColumn(
                  id: 'date',
                  label: 'Date',
                  width: 110,
                  sortKey: (complaint) => complaint.createdAt,
                  cell: (context, complaint) =>
                      Text(Dates.date(complaint.createdAt)),
                ),
                DesktopGridColumn(
                  id: 'customer',
                  label: 'Customer',
                  width: 160,
                  sortKey: (complaint) => complaint.customerName,
                  cell: (context, complaint) => Text(complaint.customerName),
                ),
                DesktopGridColumn(
                  id: 'category',
                  label: 'Category',
                  width: 130,
                  sortKey: (complaint) => complaint.category,
                  cell: (context, complaint) => Text(complaint.category),
                ),
                DesktopGridColumn(
                  id: 'priority',
                  label: 'Priority',
                  width: 100,
                  sortKey: (complaint) => complaint.priority.index,
                  cell: (context, complaint) =>
                      StatusPill.priority(complaint.priority, dense: true),
                ),
                DesktopGridColumn(
                  id: 'status',
                  label: 'Status',
                  width: 130,
                  sortKey: (complaint) => complaint.status.index,
                  cell: (context, complaint) =>
                      StatusPill.complaint(complaint.status, dense: true),
                ),
                DesktopGridColumn(
                  id: 'followUp',
                  label: 'Follow-up',
                  width: 120,
                  sortKey: (complaint) =>
                      complaint.followUpAt ?? complaint.createdAt,
                  cell: (context, complaint) => Text(
                    complaint.followUpAt == null
                        ? '—'
                        : Dates.date(complaint.followUpAt!),
                  ),
                ),
                DesktopGridColumn(
                  id: 'billNo',
                  label: 'Bill',
                  width: 120,
                  sortKey: (complaint) => complaint.billNo ?? '',
                  cell: (context, complaint) => Text(complaint.billNo ?? '—'),
                ),
              ],
              emptyTitle: _query.isEmpty && _status == null
                  ? 'No complaints logged'
                  : 'No complaints match these filters',
              emptyMessage: _query.isEmpty && _status == null
                  ? 'Log a complaint when a customer reports a problem.'
                  : 'Adjust the search or pick another status.',
              emptyIcon: Icons.support_agent_outlined,
              emptyAction: _query.isEmpty && _status == null
                  ? FilledButton.tonalIcon(
                      onPressed: () => showComplaintSheet(context, ref),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Log complaint'),
                    )
                  : TextButton(
                      onPressed: () => setState(() {
                        _searchController.clear();
                        _query = '';
                        _status = null;
                      }),
                      child: const Text('Clear filters'),
                    ),
            ),
            detail: selected == null
                ? null
                : _ComplaintDetail(
                    complaint: selected,
                    onStatus: (status) => _setStatus(selected, status),
                  ),
            detailPlaceholder: const _SelectComplaint(),
          ),
        ),
      ],
    );
  }

  bool _isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 1000;

  /// No detail pane below the split breakpoint: show the same detail in a
  /// dialog instead.
  void _openDetailDialog(List<Complaint> complaints, String id) {
    final complaint = complaints.where((c) => c.id == id).firstOrNull;
    if (complaint == null) return;
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 560),
          child: _ComplaintDetail(
            complaint: complaint,
            onStatus: (status) {
              _setStatus(complaint, status);
              Navigator.of(context).pop();
            },
          ),
        ),
      ),
    );
  }
}

class _ComplaintDetail extends StatelessWidget {
  const _ComplaintDetail({required this.complaint, required this.onStatus});

  final Complaint complaint;
  final ValueChanged<ComplaintStatus> onStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final resolved = complaint.status == ComplaintStatus.resolved;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Space.md),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      complaint.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  StatusPill.priority(complaint.priority, dense: true),
                  const SizedBox(width: Space.xs),
                  StatusPill.complaint(complaint.status, dense: true),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                [
                  complaint.category,
                  'logged ${Dates.date(complaint.createdAt)}',
                  if (complaint.billNo != null) 'bill ${complaint.billNo}',
                ].join(' · '),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Space.md),
              Text(complaint.description, style: theme.textTheme.bodyMedium),
              if (complaint.followUpAt != null) ...[
                const SizedBox(height: Space.md),
                Row(
                  children: [
                    Icon(
                      Icons.event_outlined,
                      size: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Follow-up ${Dates.date(complaint.followUpAt!)}',
                      style: theme.textTheme.labelMedium,
                    ),
                  ],
                ),
              ],
              const SizedBox(height: Space.lg),
              if (!resolved)
                Wrap(
                  spacing: Space.xs,
                  children: [
                    if (complaint.status == ComplaintStatus.open)
                      OutlinedButton.icon(
                        onPressed: () => onStatus(ComplaintStatus.inProgress),
                        icon: const Icon(Icons.play_arrow_rounded, size: 18),
                        label: const Text('Start follow-up'),
                      ),
                    if (complaint.status == ComplaintStatus.inProgress)
                      OutlinedButton.icon(
                        onPressed: () => onStatus(ComplaintStatus.open),
                        icon: const Icon(Icons.undo_rounded, size: 18),
                        label: const Text('Reopen'),
                      ),
                    FilledButton.tonalIcon(
                      onPressed: () => onStatus(ComplaintStatus.resolved),
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Resolve'),
                    ),
                  ],
                )
              else
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () => onStatus(ComplaintStatus.open),
                    icon: const Icon(Icons.undo_rounded, size: 18),
                    label: const Text('Reopen complaint'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Radii.pill),
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: Space.sm),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? scheme.primaryContainer.withValues(alpha: 0.7)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(Radii.pill),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _SelectComplaint extends StatelessWidget {
  const _SelectComplaint();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.support_agent_outlined,
            size: 32,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(height: Space.sm),
          Text('Select a complaint', style: theme.textTheme.titleSmall),
          Text(
            'Pick a complaint to read it and move it through follow-up.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
