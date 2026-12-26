import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/utils/display_case.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/documents/bill_pdf.dart';
import '../../../core/platform/platform_providers.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/money.dart';
import '../../../core/demo/insights.dart';
import '../../../core/widgets/desktop/data_grid/desktop_data_grid.dart';
import '../../../core/widgets/desktop/desktop_stats_strip.dart';
import '../../../core/widgets/desktop/desktop_workspace_header.dart';
import '../../../features/bills/presentation/bill_detail_screen.dart'
    show showPaymentSheet;
import '../../money/presentation/money_screen.dart' show showExpenseSheet;
import '../../../core/widgets/desktop/desktop_breakdown_panel.dart';

/// Desktop Money workspace: dues, payments, expenses and the settlement
/// summary, each as a full-width grid with its own statement/export action.
///
/// The ledger stays the authority: dues come from the bills' derived payment
/// status, payments from the payment ledger, and amount-pending bills never
/// inflate a total.
class MoneyDesktopWorkspace extends ConsumerStatefulWidget {
  const MoneyDesktopWorkspace({super.key});

  @override
  ConsumerState<MoneyDesktopWorkspace> createState() =>
      _MoneyDesktopWorkspaceState();
}

class _MoneyDesktopWorkspaceState extends ConsumerState<MoneyDesktopWorkspace>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 4, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bills = ref.watch(billsProvider);
    final payments = ref.watch(paymentsProvider);
    final expenses = ref.watch(expensesProvider);

    final outstanding = bills.fold<int>(0, (sum, bill) => sum + bill.duePaise);
    final now = DateTime.now();
    final collectedThisMonth = payments
        .where((p) => p.paidAt.year == now.year && p.paidAt.month == now.month)
        .fold<int>(0, (sum, p) => sum + p.amountPaise);
    final spentThisMonth = expenses
        .where(
          (e) => e.spentAt.year == now.year && e.spentAt.month == now.month,
        )
        .fold<int>(0, (sum, e) => sum + e.amountPaise);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesktopWorkspaceHeader(
          title: 'Money',
          subtitle:
              '${Money.format(outstanding)} outstanding · '
              '${Money.format(collectedThisMonth)} collected this month · '
              '${Money.format(spentThisMonth)} spent',
          toolbar: TabBar(
            controller: _tabs,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            dividerColor: Colors.transparent,
            tabs: const [
              Tab(height: 36, text: 'Dues'),
              Tab(height: 36, text: 'Payments'),
              Tab(height: 36, text: 'Expenses'),
              Tab(height: 36, text: 'Settlement'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: const [
              _DuesTab(),
              _PaymentsTab(),
              _ExpensesTab(),
              _SettlementTab(),
            ],
          ),
        ),
      ],
    );
  }
}

/// Small toolbar shared by the tabs: a total on the left, actions on the right.
class _TabToolbar extends StatelessWidget {
  const _TabToolbar({required this.summary, required this.actions});

  final String summary;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.md,
        Space.xs,
        Space.md,
        Space.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              summary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

double _agingDays(Bill bill) =>
    DateTime.now().difference(bill.bookingDate).inDays.toDouble();

// ---------------------------------------------------------------------------
// Dues
// ---------------------------------------------------------------------------

class _DuesTab extends ConsumerWidget {
  const _DuesTab();

  Future<void> _print(
    BuildContext context,
    WidgetRef ref,
    List<Bill> dues,
  ) async {
    final setup = ref.read(setupControllerProvider);
    final total = dues.fold<int>(0, (sum, bill) => sum + bill.duePaise);
    try {
      await Printing.layoutPdf(
        onLayout: (_) => BillPdf.buildStatement(
          title: 'Dues statement',
          periodLabel: '${dues.length} bills with dues',
          businessName: setup.businessName,
          headers: const [
            'Bill no',
            'Date',
            'Customer',
            'Amount',
            'Paid',
            'Due',
          ],
          rows: [
            for (final bill in dues)
              [
                bill.billNo,
                Dates.date(bill.bookingDate),
                displayUpper(bill.toName),
                Money.format(bill.actualPaise),
                Money.format(bill.paidPaise),
                Money.format(bill.duePaise),
              ],
          ],
          totalLabel: 'Total due',
          totalText: Money.format(total),
        ),
      );
    } on Object {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open printing.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bills = ref.watch(billsProvider);
    final dues = bills.where((bill) => bill.duePaise > 0).toList()
      ..sort((a, b) => b.duePaise.compareTo(a.duePaise));
    final total = dues.fold<int>(0, (sum, bill) => sum + bill.duePaise);
    final scheme = Theme.of(context).colorScheme;
    // Same aging buckets the mobile reports use (Insights.aging).
    final aging = Insights.aging(bills);

    return Column(
      children: [
        _TabToolbar(
          summary:
              '${dues.length} bill${dues.length == 1 ? '' : 's'} with dues',
          actions: [
            TextButton.icon(
              onPressed: dues.isEmpty ? null : () => _print(context, ref, dues),
              icon: const Icon(Icons.print_outlined, size: 16),
              label: const Text('Print statement'),
            ),
          ],
        ),
        DesktopStatsStrip(
          cardStyle: true,
          semanticsLabel:
              'Dues: ${dues.length} bills, ${Money.format(total)} due'
              '${aging.where((b) => b.amountPaise > 0).map((b) => '. ${b.label}: ${Money.format(b.amountPaise)} (${b.count} bookings)').join()}',
          cells: [
            DesktopStatCellData(label: 'With dues', value: '${dues.length}'),
            DesktopStatCellData(
              label: 'Total due',
              value: Money.format(total),
              valueColor: total > 0 ? scheme.error : null,
            ),
            for (final bucket in aging.where((b) => b.amountPaise > 0))
              DesktopStatCellData(
                label: bucket.label,
                value: Money.format(bucket.amountPaise),
              ),
          ],
        ),
        Expanded(
          child: DesktopDataGrid<Bill>(
            storageKey: 'money-dues',
            rows: dues,
            rowKey: (bill) => bill.id,
            actions: [
              DesktopGridAction(
                id: 'pay',
                label: 'Record payment',
                icon: Icons.payments_outlined,
                onRun: (context, bill) => showPaymentSheet(context, ref, bill),
              ),
            ],
            columns: [
              DesktopGridColumn(
                id: 'billNo',
                label: 'Bill no',
                width: 130,
                sortKey: (bill) => bill.billNo,
                cell: (context, bill) => Text(bill.billNo),
              ),
              DesktopGridColumn(
                id: 'customer',
                label: 'Customer',
                width: 160,
                sortKey: (bill) => displayUpper(bill.toName),
                cell: (context, bill) =>
                    Text(bill.toName.isEmpty ? '—' : displayUpper(bill.toName)),
              ),
              DesktopGridColumn(
                id: 'date',
                label: 'Booked',
                width: 110,
                sortKey: (bill) => bill.bookingDate,
                cell: (context, bill) => Text(Dates.date(bill.bookingDate)),
              ),
              DesktopGridColumn(
                id: 'amount',
                label: 'Amount',
                width: 110,
                numeric: true,
                sortKey: (bill) => bill.actualPaise,
                cell: (context, bill) => Text(Money.format(bill.actualPaise)),
              ),
              DesktopGridColumn(
                id: 'paid',
                label: 'Paid',
                width: 110,
                numeric: true,
                sortKey: (bill) => bill.paidPaise,
                cell: (context, bill) => Text(Money.format(bill.paidPaise)),
              ),
              DesktopGridColumn(
                id: 'due',
                label: 'Due',
                width: 110,
                numeric: true,
                sortKey: (bill) => bill.duePaise,
                cell: (context, bill) => Text(
                  Money.format(bill.duePaise),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
              DesktopGridColumn(
                id: 'aging',
                label: 'Aging',
                width: 90,
                numeric: true,
                sortKey: (bill) => _agingDays(bill),
                cell: (context, bill) => Text('${_agingDays(bill).round()} d'),
              ),
            ],
            emptyTitle: 'No dues',
            emptyMessage: 'Every bill is settled.',
            emptyIcon: Icons.check_circle_outline_rounded,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Payments
// ---------------------------------------------------------------------------

class _PaymentsTab extends ConsumerWidget {
  const _PaymentsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payments = [...ref.watch(paymentsProvider)]
      ..sort((a, b) => b.paidAt.compareTo(a.paidAt));
    final bills = {for (final bill in ref.watch(billsProvider)) bill.id: bill};
    final total = payments.fold<int>(0, (sum, p) => sum + p.amountPaise);
    final byMethod = <String, int>{};
    for (final payment in payments) {
      byMethod[payment.method] =
          (byMethod[payment.method] ?? 0) + payment.amountPaise;
    }
    final methodEntries = [
      for (final e in byMethod.entries)
        DesktopBreakdownEntry(label: e.key, amountPaise: e.value),
    ]..sort((a, b) => b.amountPaise.compareTo(a.amountPaise));
    final month = ref.watch(monthMetricsProvider);
    final collectionRate = (month.collectionRate * 100).round();

    return Column(
      children: [
        _TabToolbar(
          summary: '${payments.length} payments',
          actions: [
            TextButton.icon(
              onPressed: payments.isEmpty
                  ? null
                  : () => _export(context, ref, payments, bills),
              icon: const Icon(Icons.table_view_outlined, size: 16),
              label: const Text('Export CSV'),
            ),
          ],
        ),
        DesktopStatsStrip(
          cardStyle: true,
          semanticsLabel:
              'Payments: ${payments.length} payments, ${Money.format(total)} collected. '
              'This month ${Money.format(month.collectedPaise)}, '
              '$collectionRate% of booked value collected.',
          cells: [
            DesktopStatCellData(label: 'Payments', value: '${payments.length}'),
            DesktopStatCellData(label: 'Collected', value: Money.format(total)),
            DesktopStatCellData(
              label: 'This month',
              value: Money.format(month.collectedPaise),
            ),
            DesktopStatCellData(
              label: 'Collection rate',
              value: '$collectionRate%',
            ),
          ],
        ),
        DesktopBreakdownPanel(
          title: 'Collected by method',
          entries: methodEntries,
        ),
        Expanded(
          child: DesktopDataGrid<BillPayment>(
            storageKey: 'money-payments',
            rows: payments,
            rowKey: (payment) => payment.id,
            columns: [
              DesktopGridColumn(
                id: 'date',
                label: 'Date',
                width: 150,
                sortKey: (payment) => payment.paidAt,
                cell: (context, payment) =>
                    Text(Dates.dateTime(payment.paidAt)),
              ),
              DesktopGridColumn(
                id: 'bill',
                label: 'Bill',
                width: 140,
                sortKey: (payment) => bills[payment.billId]?.billNo ?? '',
                cell: (context, payment) =>
                    Text(bills[payment.billId]?.billNo ?? '—'),
              ),
              DesktopGridColumn(
                id: 'customer',
                label: 'Customer',
                width: 160,
                sortKey: (payment) =>
                    displayUpper(bills[payment.billId]?.toName ?? ''),
                cell: (context, payment) =>
                    Text(displayUpper(bills[payment.billId]?.toName ?? '')),
              ),
              DesktopGridColumn(
                id: 'amount',
                label: 'Amount',
                width: 120,
                numeric: true,
                sortKey: (payment) => payment.amountPaise,
                cell: (context, payment) =>
                    Text(Money.format(payment.amountPaise)),
              ),
              DesktopGridColumn(
                id: 'method',
                label: 'Method',
                width: 120,
                sortKey: (payment) => payment.method,
                cell: (context, payment) => Text(displayUpper(payment.method)),
              ),
              DesktopGridColumn(
                id: 'note',
                label: 'Note',
                width: 200,
                sortKey: (payment) => payment.note,
                cell: (context, payment) => Text(
                  payment.note.isEmpty ? '—' : displayUpper(payment.note),
                ),
              ),
            ],
            emptyTitle: 'No payments yet',
            emptyMessage: 'Record a payment on a bill and it appears here.',
            emptyIcon: Icons.payments_outlined,
          ),
        ),
      ],
    );
  }

  Future<void> _export(
    BuildContext context,
    WidgetRef ref,
    List<BillPayment> payments,
    Map<String, Bill> bills,
  ) async {
    String cell(Object? value) {
      final text = '$value';
      final needsQuotes =
          text.contains(',') || text.contains('"') || text.contains('\n');
      return needsQuotes ? '"${text.replaceAll('"', '""')}"' : text;
    }

    final rows = <List<Object?>>[
      ['Date', 'Bill', 'Customer', 'Amount', 'Method', 'Note'],
      for (final payment in payments)
        [
          Dates.dateTime(payment.paidAt),
          bills[payment.billId]?.billNo ?? '',
          displayUpper(bills[payment.billId]?.toName ?? ''),
          (payment.amountPaise / 100).toStringAsFixed(2),
          displayUpper(payment.method),
          displayUpper(payment.note),
        ],
    ];
    final csv = rows.map((row) => row.map(cell).join(',')).join('\n');
    final stamp = DateTime.now()
        .toIso8601String()
        .split('T')
        .first
        .replaceAll('-', '');
    final result = await ref
        .read(fileSaveServiceProvider)
        .saveBytes(
          suggestedFileName: 'courierdesk_payments_$stamp.csv',
          bytes: utf8.encode(csv),
          mimeType: 'text/csv',
          dialogTitle: 'Export payments',
        );
    if (!context.mounted || !result.saved) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Exported to ${result.location}.')),
      );
  }
}

// ---------------------------------------------------------------------------
// Expenses
// ---------------------------------------------------------------------------

class _ExpensesTab extends ConsumerWidget {
  const _ExpensesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenses = [...ref.watch(expensesProvider)]
      ..sort((a, b) => b.spentAt.compareTo(a.spentAt));
    final total = expenses.fold<int>(0, (sum, e) => sum + e.amountPaise);
    final byCategory = <ExpenseCategory, int>{};
    for (final expense in expenses) {
      byCategory[expense.category] =
          (byCategory[expense.category] ?? 0) + expense.amountPaise;
    }
    final categoryEntries = [
      for (final e in byCategory.entries)
        DesktopBreakdownEntry(label: e.key.label, amountPaise: e.value),
    ]..sort((a, b) => b.amountPaise.compareTo(a.amountPaise));
    final month = ref.watch(monthMetricsProvider);

    return Column(
      children: [
        _TabToolbar(
          summary: '${expenses.length} expenses',
          actions: [
            FilledButton.tonalIcon(
              onPressed: () => showExpenseSheet(context, ref),
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text('Add expense'),
            ),
          ],
        ),
        DesktopStatsStrip(
          cardStyle: true,
          semanticsLabel:
              'Expenses: ${expenses.length} expenses, ${Money.format(total)} spent. '
              'This month ${Money.format(month.expensesPaise)}.'
              '${categoryEntries.isEmpty ? '' : ' Top category: ${categoryEntries.first.label} ${Money.format(categoryEntries.first.amountPaise)}.'}',
          cells: [
            DesktopStatCellData(label: 'Expenses', value: '${expenses.length}'),
            DesktopStatCellData(
              label: 'Total spent',
              value: Money.format(total),
            ),
            DesktopStatCellData(
              label: 'This month',
              value: Money.format(month.expensesPaise),
            ),
            DesktopStatCellData(
              label: 'Top category',
              value: categoryEntries.isEmpty
                  ? '—'
                  : categoryEntries.first.label,
            ),
          ],
        ),
        DesktopBreakdownPanel(
          title: 'Spent by category',
          entries: categoryEntries,
        ),
        Expanded(
          child: DesktopDataGrid<Expense>(
            storageKey: 'money-expenses',
            rows: expenses,
            rowKey: (expense) => expense.id,
            columns: [
              DesktopGridColumn(
                id: 'date',
                label: 'Date',
                width: 130,
                sortKey: (expense) => expense.spentAt,
                cell: (context, expense) => Text(Dates.date(expense.spentAt)),
              ),
              DesktopGridColumn(
                id: 'category',
                label: 'Category',
                width: 130,
                sortKey: (expense) => displayUpper(expense.category.label),
                cell: (context, expense) =>
                    Text(displayUpper(expense.category.label)),
              ),
              DesktopGridColumn(
                id: 'method',
                label: 'Method',
                width: 120,
                sortKey: (expense) => expense.method,
                cell: (context, expense) => Text(expense.method),
              ),
              DesktopGridColumn(
                id: 'amount',
                label: 'Amount',
                width: 120,
                numeric: true,
                sortKey: (expense) => expense.amountPaise,
                cell: (context, expense) =>
                    Text(Money.format(expense.amountPaise)),
              ),
              DesktopGridColumn(
                id: 'note',
                label: 'Note',
                width: 220,
                sortKey: (expense) => expense.note,
                cell: (context, expense) =>
                    Text(expense.note.isEmpty ? '—' : expense.note),
              ),
            ],
            emptyTitle: 'No expenses',
            emptyMessage: 'Rent, fuel, salary and packaging will appear here.',
            emptyIcon: Icons.receipt_outlined,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Settlement
// ---------------------------------------------------------------------------

class _SettlementTab extends ConsumerWidget {
  const _SettlementTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final setup = ref.watch(setupControllerProvider);
    final bills = ref.watch(billsProvider);

    // Priced bills only: an amount-pending bill has no known value yet.
    final priced = bills.where((bill) => bill.actualKnown).toList();
    final gross = priced.fold<int>(0, (sum, bill) => sum + bill.actualPaise);
    final commission = priced.fold<int>(
      0,
      (sum, bill) =>
          sum +
          (bill.commissionPaiseAmount ??
              (setup.commissionRateBp == null
                  ? 0
                  : (bill.actualPaise * setup.commissionRateBp! / 10000)
                        .round())),
    );
    final remittance = gross - commission;
    final pendingCount = bills.length - priced.length;

    final recentCutoff = DateTime.now().subtract(const Duration(days: 7));
    final recent = priced
        .where((bill) => bill.bookingDate.isAfter(recentCutoff))
        .toList();
    final recentGross = recent.fold<int>(
      0,
      (sum, bill) => sum + bill.actualPaise,
    );
    final recentCommission = recent.fold<int>(
      0,
      (sum, bill) =>
          sum +
          (bill.commissionPaiseAmount ??
              (setup.commissionRateBp == null
                  ? 0
                  : (bill.actualPaise * setup.commissionRateBp! / 10000)
                        .round())),
    );

    Widget fact(String label, String value, {Color? tone}) => Padding(
      padding: const EdgeInsets.only(bottom: Space.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: tone,
            ),
          ),
        ],
      ),
    );

    final week = ref.watch(weekMetricsProvider);
    final hasRate = setup.commissionRateBp != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesktopStatsStrip(
          cardStyle: true,
          semanticsLabel: hasRate
              ? 'This week: payable ${Money.format(week.courierPayablePaise)}, '
                    'commission ${Money.format(week.commissionPaise)}, '
                    'booked ${Money.format(week.grossPaise)}, '
                    '$pendingCount amount pending'
              : 'This week: booked ${Money.format(week.grossPaise)}. '
                    'Commission rate not set, so payable and commission are not shown.',
          cells: [
            DesktopStatCellData(
              label: 'Payable this week',
              value: hasRate ? Money.format(week.courierPayablePaise) : '—',
              valueColor: hasRate ? scheme.error : null,
            ),
            DesktopStatCellData(
              label: 'Commission this week',
              value: hasRate ? Money.format(week.commissionPaise) : '—',
              valueColor: hasRate ? scheme.primary : null,
            ),
            DesktopStatCellData(
              label: 'Booked this week',
              value: Money.format(week.grossPaise),
            ),
            DesktopStatCellData(
              label: 'Amt pending',
              value: '$pendingCount',
              valueColor: pendingCount > 0 ? scheme.error : null,
            ),
          ],
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Space.md),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(Space.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Last 7 days',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: Space.xs),
                            fact('Booked value', Money.format(recentGross)),
                            fact(
                              'Commission',
                              Money.format(recentCommission),
                              tone: scheme.primary,
                            ),
                            fact(
                              'Remit to courier',
                              Money.format(recentGross - recentCommission),
                              tone: scheme.error,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: Space.md),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(Space.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'All time',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: Space.xs),
                            fact('Booked value', Money.format(gross)),
                            fact(
                              'Commission',
                              Money.format(commission),
                              tone: scheme.primary,
                            ),
                            fact(
                              'Remit to courier',
                              Money.format(remittance),
                              tone: scheme.error,
                            ),
                            if (pendingCount > 0) ...[
                              const SizedBox(height: Space.xs),
                              Text(
                                '$pendingCount bill${pendingCount == 1 ? '' : 's'} '
                                'with an unknown amount are excluded until priced.',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                            if (setup.commissionRateBp == null) ...[
                              const SizedBox(height: Space.xs),
                              Text(
                                'No commission rate is set: commission shows 0 until '
                                'you set it in Business profile.',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.tertiary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
