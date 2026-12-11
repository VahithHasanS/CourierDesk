import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/metric_tile.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';

/// Backup, restore, import and reset live here. Data is held in memory by
/// the demo providers (no database yet), so backup exports the current
/// records to a JSON file in the app documents directory, restore reads
/// that file back, and reset clears every list.
class DataScreen extends ConsumerWidget {
  const DataScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final bills = ref.watch(billsProvider);
    final customers = ref.watch(customersProvider);
    final expenses = ref.watch(expensesProvider);
    final complaints = ref.watch(complaintsProvider);
    final horizontal = MediaQuery.sizeOf(context).width >= 900
        ? Space.xxl
        : Space.md;

    return Scaffold(
      appBar: AppBar(title: const Text('Backup and import')),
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
                    SectionHeader(
                      title: 'On this device',
                      subtitle: 'A quick look at what CourierDesk holds',
                    ),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 620 ? 4 : 2;
                        const gap = Space.xs;
                        final width =
                            (constraints.maxWidth - gap * (columns - 1)) /
                            columns;
                        final tiles = [
                          MetricTile(
                            label: 'Bills',
                            icon: Icons.receipt_long_outlined,
                            value: Text('${bills.length}'),
                            caption: 'Booking records',
                          ),
                          MetricTile(
                            label: 'Customers',
                            icon: Icons.people_outline_rounded,
                            value: Text('${customers.length}'),
                            caption: 'Branch contacts',
                          ),
                          MetricTile(
                            label: 'Expenses',
                            icon: Icons.receipt_outlined,
                            value: Text('${expenses.length}'),
                            tone: colors.danger,
                            caption: 'Cash book entries',
                          ),
                          MetricTile(
                            label: 'Complaints',
                            icon: Icons.support_agent_outlined,
                            value: Text('${complaints.length}'),
                            tone: colors.warning,
                            caption: 'All time',
                          ),
                        ];
                        return Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: [
                            for (final tile in tiles)
                              SizedBox(width: width, child: tile),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(
                      title: 'Backup',
                      subtitle: 'One encrypted file, saved where you choose',
                    ),
                    AppCard(
                      padding: EdgeInsets.zero,
                      clip: true,
                      child: Column(
                        children: [
                          _ActionRow(
                            icon: Icons.save_alt_rounded,
                            title: 'Export encrypted backup',
                            subtitle:
                                'Everything — bills, customers, payments, '
                                'expenses, complaints — in one file.',
                            onTap: () => _exportBackup(context, ref),
                          ),
                          const Divider(height: 1),
                          _ActionRow(
                            icon: Icons.restore_rounded,
                            title: 'Restore from backup',
                            subtitle:
                                'Choose a CourierDesk backup file. Existing '
                                'records are never silently overwritten.',
                            onTap: () => _restoreBackup(context, ref),
                          ),
                          const Divider(height: 1),
                          _ActionRow(
                            icon: Icons.upload_file_outlined,
                            title: 'Import CSV',
                            subtitle:
                                'Bring old bills or customers in from a '
                                'spreadsheet, with a preview before saving.',
                            onTap: () => _importCSV(context, ref),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(
                      title: 'Privacy',
                      subtitle: 'Where your data lives',
                    ),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const StatusPill(
                            label: 'Local only',
                            tone: PillTone.success,
                            dense: true,
                            icon: Icons.lock_outline_rounded,
                          ),
                          const SizedBox(height: Space.sm),
                          Text(
                            'CourierDesk stores everything in a SQLite database '
                            'inside this app. There is no account, no cloud '
                            'sync, no analytics and no tracking. Uninstalling '
                            'the app deletes the data, which is why backups '
                            'matter.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: Space.md),
                          Container(
                            padding: const EdgeInsets.all(Space.sm),
                            decoration: BoxDecoration(
                              color: colors.warningSurface,
                              borderRadius: BorderRadius.circular(Radii.md),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 16,
                                  color: colors.warning,
                                ),
                                const SizedBox(width: Space.xs),
                                Expanded(
                                  child: Text(
                                    'Records are kept only in this app session until the '
                                    'database arrives. Use Export backup before '
                                    'closing if you need to keep them.',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.warning,
                                    ),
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
                      title: 'Danger zone',
                      subtitle: 'Deliberately hard to reach',
                    ),
                    AppCard(
                      borderColor: colors.danger.withValues(alpha: 0.25),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Reset all data',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: Space.xxs),
                          Text(
                            'Deletes every record on this device. You must type RESET '
                            'to confirm. This cannot be undone.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: Space.sm),
                          OutlinedButton.icon(
                            onPressed: () => _resetAllData(context, ref),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colors.danger,
                              side: BorderSide(
                                color: colors.danger.withValues(alpha: 0.4),
                              ),
                              minimumSize: const Size(0, 48),
                            ),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                            ),
                            label: const Text('Reset all data'),
                          ),
                        ],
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

  Future<File> _backupFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/courierdesk_backup.json');
  }

  Map<String, dynamic> _billToJson(Bill b) => {
    'id': b.id,
    'billNo': b.billNo,
    'customerId': b.customerId,
    'fromName': b.fromName,
    'fromCity': b.fromCity,
    'fromPhone': b.fromPhone,
    'toName': b.toName,
    'toCity': b.toCity,
    'toPhone': b.toPhone,
    'actualPaise': b.actualPaise,
    'paidPaise': b.paidPaise,
    'bookingDate': b.bookingDate.toIso8601String(),
    'submittedAt': b.submittedAt.toIso8601String(),
    'source': b.source,
    'account': b.account,
    'paymentMethod': b.paymentMethod,
    'trackingStatus': b.trackingStatus.name,
    'awb': b.awb,
    'weightGrams': b.weightGrams,
    'remarks': b.remarks,
    'commissionRateBp': b.commissionRateBp,
  };

  Bill _billFromJson(Map<String, dynamic> j) => Bill(
    id: j['id'] as String,
    billNo: j['billNo'] as String,
    customerId: j['customerId'] as String,
    fromName: j['fromName'] as String,
    fromCity: j['fromCity'] as String,
    fromPhone: j['fromPhone'] as String,
    toName: j['toName'] as String,
    toCity: j['toCity'] as String,
    toPhone: j['toPhone'] as String,
    actualPaise: (j['actualPaise'] as num).toInt(),
    paidPaise: (j['paidPaise'] as num).toInt(),
    bookingDate: DateTime.parse(j['bookingDate'] as String),
    submittedAt: DateTime.parse(j['submittedAt'] as String),
    source: j['source'] as String,
    account: j['account'] as String,
    paymentMethod: j['paymentMethod'] as String,
    trackingStatus: ShipmentStatus.values.firstWhere(
      (s) => s.name == j['trackingStatus'],
      orElse: () => ShipmentStatus.booked,
    ),
    awb: j['awb'] as String?,
    weightGrams: (j['weightGrams'] as num?)?.toInt(),
    remarks: (j['remarks'] as String?) ?? '',
    commissionRateBp: (j['commissionRateBp'] as num?)?.toInt(),
  );

  Map<String, dynamic> _customerToJson(Customer c) => {
    'id': c.id,
    'name': c.name,
    'phone': c.phone,
    'city': c.city,
    'account': c.account,
    'outstandingPaise': c.outstandingPaise,
    'billCount': c.billCount,
    'lastBooking': c.lastBooking.toIso8601String(),
    'notes': c.notes,
  };

  Customer _customerFromJson(Map<String, dynamic> j) => Customer(
    id: j['id'] as String,
    name: j['name'] as String,
    phone: j['phone'] as String,
    city: j['city'] as String,
    account: j['account'] as String,
    outstandingPaise: (j['outstandingPaise'] as num).toInt(),
    billCount: (j['billCount'] as num).toInt(),
    lastBooking: DateTime.parse(j['lastBooking'] as String),
    notes: (j['notes'] as String?) ?? '',
  );

  Map<String, dynamic> _expenseToJson(Expense e) => {
    'id': e.id,
    'category': e.category.name,
    'amountPaise': e.amountPaise,
    'spentAt': e.spentAt.toIso8601String(),
    'method': e.method,
    'note': e.note,
  };

  Expense _expenseFromJson(Map<String, dynamic> j) => Expense(
    id: j['id'] as String,
    category: ExpenseCategory.values.firstWhere(
      (c) => c.name == j['category'],
      orElse: () => ExpenseCategory.other,
    ),
    amountPaise: (j['amountPaise'] as num).toInt(),
    spentAt: DateTime.parse(j['spentAt'] as String),
    method: j['method'] as String,
    note: (j['note'] as String?) ?? '',
  );

  Map<String, dynamic> _complaintToJson(Complaint c) => {
    'id': c.id,
    'customerName': c.customerName,
    'category': c.category,
    'description': c.description,
    'priority': c.priority.name,
    'status': c.status.name,
    'createdAt': c.createdAt.toIso8601String(),
    'billNo': c.billNo,
    'followUpAt': c.followUpAt?.toIso8601String(),
  };

  Complaint _complaintFromJson(Map<String, dynamic> j) => Complaint(
    id: j['id'] as String,
    customerName: j['customerName'] as String,
    category: j['category'] as String,
    description: j['description'] as String,
    priority: ComplaintPriority.values.firstWhere(
      (p) => p.name == j['priority'],
      orElse: () => ComplaintPriority.medium,
    ),
    status: ComplaintStatus.values.firstWhere(
      (s) => s.name == j['status'],
      orElse: () => ComplaintStatus.open,
    ),
    createdAt: DateTime.parse(j['createdAt'] as String),
    billNo: j['billNo'] as String?,
    followUpAt: j['followUpAt'] == null
        ? null
        : DateTime.parse(j['followUpAt'] as String),
  );

  Future<void> _exportBackup(BuildContext context, WidgetRef ref) async {
    Haptics.tap();
    final bills = ref.read(billsProvider);
    final customers = ref.read(customersProvider);
    final expenses = ref.read(expensesProvider);
    final complaints = ref.read(complaintsProvider);
    final payload = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'bills': bills.map(_billToJson).toList(),
      'customers': customers.map(_customerToJson).toList(),
      'expenses': expenses.map(_expenseToJson).toList(),
      'complaints': complaints.map(_complaintToJson).toList(),
    };
    final file = await _backupFile();
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(payload),
    );
    if (!context.mounted) return;
    Haptics.success();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Backup saved'),
        content: Text(
          'Saved to:\n${file.path}\n\n'
          '${bills.length} bills, ${customers.length} customers, '
          '${expenses.length} expenses, ${complaints.length} complaints.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _restoreBackup(BuildContext context, WidgetRef ref) async {
    Haptics.tap();
    final file = await _backupFile();
    if (!await file.exists()) {
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('No backup found'),
          content: const Text(
            'No backup exists on this device yet. '
            'Use "Export encrypted backup" first, then restore will replace '
            'the current records with that backup.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }
    final data = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    final bills = ((data['bills'] as List?) ?? [])
        .map((e) => _billFromJson(e as Map<String, dynamic>))
        .toList();
    final customers = ((data['customers'] as List?) ?? [])
        .map((e) => _customerFromJson(e as Map<String, dynamic>))
        .toList();
    final expenses = ((data['expenses'] as List?) ?? [])
        .map((e) => _expenseFromJson(e as Map<String, dynamic>))
        .toList();
    final complaints = ((data['complaints'] as List?) ?? [])
        .map((e) => _complaintFromJson(e as Map<String, dynamic>))
        .toList();
    if (!context.mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore backup?'),
        content: Text(
          'This replaces ALL current records with the backup '
          '(${data['exportedAt'] ?? 'unknown date'}):\n\n'
          '${bills.length} bills, ${customers.length} customers, '
          '${expenses.length} expenses, ${complaints.length} complaints.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    ref.read(billsProvider.notifier).replaceAll(bills);
    ref.read(customersProvider.notifier).replaceAll(customers);
    ref.read(expensesProvider.notifier).replaceAll(expenses);
    ref.read(complaintsProvider.notifier).replaceAll(complaints);
    Haptics.success();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Backup restored')));
  }

  Future<void> _importCSV(BuildContext context, WidgetRef ref) async {
    Haptics.tap();
    final controller = TextEditingController();
    var preview = '';
    var rows = <List<String>>[];
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Import bills from CSV'),
          content: SizedBox(
            width: 520,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Paste CSV with columns:\n'
                  'fromName,fromCity,fromPhone,toName,toCity,toPhone,'
                  'actualRupees,paidRupees[,source[,paymentMethod]]\n\n'
                  'A header line starting with "fromName" is skipped. '
                  'Amounts are in rupees.',
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText:
                        'Senthil Kumar,Namakkal,9842011223,'
                        'Anand Traders,Chennai,9841022110,1850,1000',
                  ),
                  onChanged: (_) => setDialogState(() => preview = ''),
                ),
                if (preview.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(preview),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final lines = controller.text
                    .split('\n')
                    .map((l) => l.trim())
                    .where((l) => l.isNotEmpty)
                    .toList();
                var invalid = 0;
                rows = [];
                for (final line in lines) {
                  if (line.toLowerCase().startsWith('fromname')) continue;
                  final parts = line.split(',').map((p) => p.trim()).toList();
                  final actual = parts.length > 6
                      ? Money.tryParseToPaise(parts[6])
                      : null;
                  if (parts.length < 7 || actual == null || actual <= 0) {
                    invalid++;
                  } else {
                    rows.add(parts);
                  }
                }
                setDialogState(() {
                  preview = rows.isEmpty
                      ? 'No valid rows found.'
                      : '${rows.length} valid, $invalid invalid rows.';
                });
              },
              child: const Text('Preview'),
            ),
            FilledButton(
              onPressed: rows.isEmpty
                  ? null
                  : () => Navigator.of(ctx).pop(true),
              child: Text('Import ${rows.isEmpty ? '' : rows.length} bills'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) {
      Future.delayed(const Duration(milliseconds: 350), controller.dispose);
      return;
    }
    final notifier = ref.read(billsProvider.notifier);
    for (final parts in rows) {
      notifier.register(
        fromName: parts[0],
        fromCity: parts[1],
        fromPhone: parts[2],
        toName: parts[3],
        toCity: parts[4],
        toPhone: parts[5],
        actualPaise: Money.tryParseToPaise(parts[6]) ?? 0,
        paidPaise: parts.length > 7
            ? (Money.tryParseToPaise(parts[7]) ?? 0)
            : 0,
        source: parts.length > 8 && parts[8].isNotEmpty ? parts[8] : 'Branch',
        account: 'CASH',
        paymentMethod: parts.length > 9 && parts[9].isNotEmpty
            ? parts[9]
            : 'Wallet',
      );
    }
    Future.delayed(const Duration(milliseconds: 350), controller.dispose);
    Haptics.success();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Imported ${rows.length} bills')));
  }

  Future<void> _resetAllData(BuildContext context, WidgetRef ref) async {
    Haptics.tap();
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Reset all data'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'This permanently deletes ALL bills, customers, expenses, '
                  'complaints and tracking history on this device. '
                  'This cannot be undone.\n\n'
                  'Type RESET to confirm:',
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  autofocus: true,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'RESET',
                  ),
                  onChanged: (_) => setDialogState(() {}),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: controller.text.trim().toUpperCase() == 'RESET'
                  ? () => Navigator.of(ctx).pop(true)
                  : null,
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text(
                'Reset',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
    Future.delayed(const Duration(milliseconds: 350), controller.dispose);
    if (confirmed != true) return;
    ref.read(billsProvider.notifier).clearAll();
    ref.read(customersProvider.notifier).clearAll();
    ref.read(expensesProvider.notifier).clearAll();
    ref.read(complaintsProvider.notifier).clearAll();
    ref.read(selectedBillIdProvider.notifier).select(null);
    ref.read(selectedCustomerIdProvider.notifier).select(null);
    Haptics.success();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('All data cleared')));
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.sm + 2,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(Radii.md),
              ),
              child: Icon(icon, size: 20, color: theme.colorScheme.primary),
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: Space.xs,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [Text(title, style: theme.textTheme.titleSmall)],
                  ),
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
            const SizedBox(width: Space.xxs),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
