import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../app/theme/desktop_theme.dart';
import '../../../core/utils/display_case.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/notifications/reminder_scheduler.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/desktop/data_grid/desktop_data_grid.dart';
import '../../../core/widgets/desktop/ledger_page.dart';
import '../../../core/widgets/desktop/desktop_search_field.dart';
import '../../../core/widgets/desktop/desktop_filter_chip.dart';
import '../../../core/widgets/desktop/desktop_workspace_header.dart';
import '../../../core/widgets/desktop/master_detail_scaffold.dart';
import '../../../core/widgets/status_pill.dart';
import '../../complaints/presentation/complaints_screen.dart'
    show showComplaintSheet;
import 'complaints_stats_strip.dart';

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
        displayUpper(complaint.customerName),
        displayUpper(complaint.category),
        displayUpper(complaint.description),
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
        DesktopWorkspaceHeader(
          title: 'Complaints',
          subtitle: '${all.length} total · $open open · $high high priority',
          actions: [
            FilledButton.icon(
              onPressed: () async {
                await showComplaintSheet(context, ref);
                _afterChange();
              },
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Log complaint'),
            ),
          ],
          toolbar: Wrap(
            spacing: Space.xs,
            runSpacing: Space.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DesktopSearchField(
                controller: _searchController,
                hintText: 'Search customer, category, bill…',
                onChanged: (value) => setState(() => _query = value),
                onClear: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
              for (final (label, value) in [
                ('All', null),
                for (final status in ComplaintStatus.values)
                  (status.label, status),
              ])
                DesktopFilterChip(
                  label: value == null
                      ? label
                      : '$label · ${all.where((c) => c.status == value).length}',
                  selected: _status == value,
                  onTap: () => setState(() => _status = value),
                ),
            ],
          ),
        ),
        ComplaintsStatsStrip(stats: ComplaintsStats.fromComplaints(all)),
        Expanded(
          child: MasterDetailScaffold(
            storageKey: 'complaints-workspace',
            masterMin: 560,
            masterMax: 980,
            masterInitial: 940,
            detailMin: 360,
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
                  minWidth: 96,
                  label: 'Date',
                  width: 100,
                  sortKey: (complaint) => complaint.createdAt,
                  cell: (context, complaint) =>
                      Text(Dates.date(complaint.createdAt)),
                ),
                DesktopGridColumn(
                  id: 'customer',
                  label: 'Customer',
                  width: 115,
                  minWidth: 100,
                  sortKey: (complaint) => displayUpper(complaint.customerName),
                  cell: (context, complaint) =>
                      Text(displayUpper(complaint.customerName)),
                ),
                DesktopGridColumn(
                  id: 'category',
                  label: 'Category',
                  width: 100,
                  minWidth: 88,
                  sortKey: (complaint) => displayUpper(complaint.category),
                  cell: (context, complaint) =>
                      Text(displayUpper(complaint.category)),
                ),
                DesktopGridColumn(
                  id: 'description',
                  label: 'Description',
                  width: 120,
                  minWidth: 100,
                  sortKey: (complaint) => displayUpper(complaint.description),
                  cell: (context, complaint) => Text(
                    complaint.description.isEmpty
                        ? '—'
                        : displayUpper(complaint.description),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                DesktopGridColumn(
                  id: 'priority',
                  minWidth: 104,
                  label: 'Priority',
                  width: 104,
                  sortKey: (complaint) => complaint.priority.index,
                  cell: (context, complaint) =>
                      StatusPill.priority(complaint.priority, dense: true),
                ),
                DesktopGridColumn(
                  id: 'status',
                  minWidth: 104,
                  label: 'Status',
                  width: 110,
                  sortKey: (complaint) => complaint.status.index,
                  cell: (context, complaint) =>
                      StatusPill.complaint(complaint.status, dense: true),
                ),
                DesktopGridColumn(
                  id: 'followUp',
                  label: 'Follow-up',
                  width: 110,
                  sortKey: (complaint) =>
                      complaint.followUpAt ?? complaint.createdAt,
                  cell: (context, complaint) {
                    final followUp = complaint.followUpAt;
                    if (followUp == null) return const Text('—');
                    final resolved =
                        complaint.status == ComplaintStatus.resolved;
                    final dueNow = !resolved && complaintFollowUpDue(followUp);
                    final scheme = Theme.of(context).colorScheme;
                    return Text(
                      complaintFollowUpLabel(followUp),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: resolved
                            ? scheme.onSurfaceVariant
                            : dueNow
                            ? scheme.error
                            : scheme.onSurface,
                        fontWeight: dueNow ? FontWeight.w700 : null,
                      ),
                    );
                  },
                ),
                DesktopGridColumn(
                  id: 'billNo',
                  minWidth: 128,
                  label: 'Bill',
                  width: 120,
                  sortKey: (complaint) => complaint.billNo ?? '',
                  cell: (context, complaint) => Text(complaint.billNo ?? '—'),
                ),
                DesktopGridColumn(
                  id: 'tracking',
                  label: 'Tracking',
                  width: 120,
                  minWidth: 110,
                  sortKey: (complaint) => complaint.trackingId ?? '',
                  cell: (context, complaint) =>
                      Text(complaint.trackingId ?? '—'),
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
          child: LedgerSheet(
            padding: const EdgeInsets.all(Space.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        displayUpper(complaint.customerName),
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
                    displayUpper(complaint.category),
                    'logged ${Dates.date(complaint.createdAt)}',
                    if (complaint.billNo != null) 'bill ${complaint.billNo}',
                    if (complaint.trackingId != null)
                      'tracking ${complaint.trackingId}',
                  ].join(' · '),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Space.md),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(Space.md),
                  decoration: BoxDecoration(
                    color: DesktopTheme.of(context).panelSurface,
                    borderRadius: BorderRadius.circular(Radii.md),
                    border: Border.all(
                      color: DesktopTheme.of(context).panelBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Complaint details',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: Space.xs),
                      Text(
                        displayUpper(complaint.description),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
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
                const SizedBox(height: Space.md),
                _ComplaintTimeline(complaint: complaint),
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

/// Display-only timeline derived from the complaint's own dates/status
/// (no new stored events): logged -> follow-up due -> current state.
class _ComplaintTimeline extends StatelessWidget {
  const _ComplaintTimeline({required this.complaint});

  final Complaint complaint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final desktop = DesktopTheme.of(context);
    final (String stateTitle, String stateBody) = switch (complaint.status) {
      ComplaintStatus.open => (
        'Awaiting follow-up action',
        'Start the follow-up when you pick this up.',
      ),
      ComplaintStatus.inProgress => (
        'Follow-up in progress',
        'This complaint is being worked on.',
      ),
      ComplaintStatus.resolved => ('Resolved', 'No further action needed.'),
    };
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: desktop.panelSurface,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: desktop.panelBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Timeline',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: Space.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Complaint logged · ${Dates.date(complaint.createdAt)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${displayUpper(complaint.category)}'
                      '${complaint.followUpAt == null ? '' : ' · follow-up ${Dates.date(complaint.followUpAt!)}'}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: Space.xs),
                    Text(
                      stateTitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      stateBody,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
