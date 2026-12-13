import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/documents/backup_codec.dart';
import '../../../core/demo/models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/metric_tile.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';

/// Backup, restore, import and reset live here (ADR-016: plain local JSON
/// files, no password encryption). Export writes a dated backup file to the
/// app documents directory; restore picks any backup file, previews its
/// counts, then replaces records; reset clears every list and table.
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
                      subtitle: 'One local file, saved where you choose',
                    ),
                    AppCard(
                      padding: EdgeInsets.zero,
                      clip: true,
                      child: Column(
                        children: [
                          _ActionRow(
                            icon: Icons.save_alt_rounded,
                            title: 'Export backup file',
                            subtitle:
                                'Everything — bills, customers, payments, '
                                'expenses, complaints — in one file.',
                            onTap: () => _exportBackup(context, ref),
                          ),
                          const Divider(height: 1),
                          _ActionRow(
                            icon: Icons.ios_share_rounded,
                            title: 'Share backup file',
                            subtitle:
                                'Send a copy to WhatsApp, Drive or email. '
                                'The file has no password — share it only '
                                'with people you trust.',
                            onTap: () => _shareBackup(context, ref),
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
                                    'Backup files are plain files (no password). '
                                    'Anyone who opens the file can read your '
                                    'records — keep it somewhere safe.',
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
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    return File('${dir.path}/courierdesk_backup_$stamp.json');
  }

  /// Most recent export in the app documents directory (restore fallback
  /// when the user cancels the file picker).
  Future<File?> _latestBackupFile() async {
    final dir = await getApplicationDocumentsDirectory();
    final candidates = dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList();
    if (candidates.isEmpty) return null;
    candidates.sort(
      (a, b) => b.statSync().modified.compareTo(a.statSync().modified),
    );
    return candidates.first;
  }

  Future<Map<String, dynamic>> _backupPayload(WidgetRef ref) async {
    final bills = ref.read(billsProvider);
    final customers = ref.read(customersProvider);
    final expenses = ref.read(expensesProvider);
    final complaints = ref.read(complaintsProvider);
    final payments = ref.read(paymentsProvider);
    final bulkDocuments = ref.read(bulkDocumentsProvider);
    final database = ref.read(appDatabaseProvider);
    final activities = database == null
        ? const <BillActivity>[]
        : await database.loadAllBillActivity();
    return {
      'app': 'courierdesk',
      'version': 4,
      'exportedAt': DateTime.now().toIso8601String(),
      'bills': bills.map(BackupCodec.billToJson).toList(),
      'payments': payments.map(BackupCodec.paymentToJson).toList(),
      'bulkDocuments': bulkDocuments
          .map(BackupCodec.bulkDocumentToJson)
          .toList(),
      'billActivity': activities.map(BackupCodec.billActivityToJson).toList(),
      'customers': customers.map(BackupCodec.customerToJson).toList(),
      'expenses': expenses.map(BackupCodec.expenseToJson).toList(),
      'complaints': complaints.map(BackupCodec.complaintToJson).toList(),
    };
  }

  Future<void> _shareBackup(BuildContext context, WidgetRef ref) async {
    Haptics.tap();
    try {
      // share_plus clears cache/share_plus/ then copies the given files
      // into it — so write our copy in the cache root, NOT inside that
      // folder, or it would delete our own file before sharing.
      final cache = await getTemporaryDirectory();
      final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final file = File('${cache.path}/courierdesk_backup_$stamp.json');
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert(await _backupPayload(ref)),
      );
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text:
              'CourierDesk backup (plain file, no password). '
              'Restore it from Settings \u2192 Backup and import.',
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not share the backup file.')),
      );
    }
  }

  Future<void> _exportBackup(BuildContext context, WidgetRef ref) async {
    Haptics.tap();
    final bills = ref.read(billsProvider);
    final customers = ref.read(customersProvider);
    final expenses = ref.read(expensesProvider);
    final complaints = ref.read(complaintsProvider);
    final payments = ref.read(paymentsProvider);
    final payload = await _backupPayload(ref);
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
          '${bills.length} bills, ${payments.length} payments, '
          '${ref.read(bulkDocumentsProvider).length} bulk documents, '
          '${customers.length} customers, ${expenses.length} expenses, '
          '${complaints.length} complaints.\n\n'
          'This is a plain file (no password) — keep it somewhere safe. '
          'Use Restore and choose this file to bring the records back.',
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
    String? raw;
    var sourceLabel = 'saved backup';
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['json'],
        dialogTitle: 'Choose a CourierDesk backup file',
      );
      if (picked.isNotEmpty) {
        raw = utf8.decode(await picked.first.readAsBytes());
        sourceLabel = picked.first.name;
      }
    } catch (_) {
      // Picker unavailable here — fall back to the latest export below.
    }
    if (raw == null) {
      final file = await _latestBackupFile();
      if (file == null) {
        if (!context.mounted) return;
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('No backup found'),
            content: const Text(
              'No backup file was chosen and none exists on this device '
              'yet. Use "Export backup file" first, then restore will '
              'replace the current records with that backup.',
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
      raw = await file.readAsString();
      sourceLabel = file.path;
    }

    final Map<String, dynamic> data;
    final List<Bill> bills;
    final List<Customer> customers;
    final List<Expense> expenses;
    final List<Complaint> complaints;
    final List<BillPayment>? payments;
    final List<BulkDocument> bulkDocuments;
    final List<BillActivity> billActivities;
    try {
      data = jsonDecode(raw) as Map<String, dynamic>;
      if (!data.containsKey('bills')) {
        throw const FormatException('Not a CourierDesk backup');
      }
      bills = ((data['bills'] as List?) ?? [])
          .map((e) => BackupCodec.billFromJson(e as Map<String, dynamic>))
          .toList();
      customers = ((data['customers'] as List?) ?? [])
          .map((e) => BackupCodec.customerFromJson(e as Map<String, dynamic>))
          .toList();
      expenses = ((data['expenses'] as List?) ?? [])
          .map((e) => BackupCodec.expenseFromJson(e as Map<String, dynamic>))
          .toList();
      complaints = ((data['complaints'] as List?) ?? [])
          .map((e) => BackupCodec.complaintFromJson(e as Map<String, dynamic>))
          .toList();
      payments = data['payments'] is List
          ? ((data['payments'] as List).cast<dynamic>())
                .map(
                  (e) => BackupCodec.paymentFromJson(e as Map<String, dynamic>),
                )
                .toList()
          : null;
      bulkDocuments = ((data['bulkDocuments'] as List?) ?? [])
          .map(
            (e) => BackupCodec.bulkDocumentFromJson(e as Map<String, dynamic>),
          )
          .toList();
      billActivities = ((data['billActivity'] as List?) ?? [])
          .map(
            (e) => BackupCodec.billActivityFromJson(e as Map<String, dynamic>),
          )
          .toList();
    } catch (_) {
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Not a valid backup'),
          content: Text(
            '"$sourceLabel" does not look like a CourierDesk backup file. '
            'Nothing was changed.',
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

    if (!context.mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore backup?'),
        content: Text(
          'This replaces ALL current records with $sourceLabel '
          '(${data['exportedAt'] ?? 'unknown date'}):\n\n'
          '${bills.length} bills, '
          '${payments?.length ?? bills.where((b) => b.paidPaise > 0).length} payments, '
          '${bulkDocuments.length} bulk documents, '
          '${billActivities.length} activity entries, '
          '${customers.length} customers, '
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
    if (payments != null) {
      ref.read(paymentsProvider.notifier).replaceAll(payments);
    }
    ref.read(customersProvider.notifier).replaceAll(customers);
    ref.read(expensesProvider.notifier).replaceAll(expenses);
    ref.read(complaintsProvider.notifier).replaceAll(complaints);
    ref.read(bulkDocumentsProvider.notifier).replaceAll(bulkDocuments);
    final database = ref.read(appDatabaseProvider);
    if (database != null) {
      await database.replaceAllBillActivity(billActivities);
    }
    ref.read(selectedBillIdProvider.notifier).select(null);
    ref.read(selectedCustomerIdProvider.notifier).select(null);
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
                  'Paste CSV or choose a CSV file. Columns:\n'
                  'fromName,fromCity,fromPhone,toName,toCity,toPhone,'
                  'actualRupees,paidRupees[,source[,paymentMethod]]\n\n'
                  'A header line starting with "fromName" is skipped. '
                  'Amounts are in rupees.',
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      try {
                        final picked = await FilePicker.pickFiles(
                          type: FileType.custom,
                          allowedExtensions: const ['csv', 'txt'],
                          dialogTitle: 'Choose CSV file',
                        );
                        if (picked.isNotEmpty && ctx.mounted) {
                          controller.text = utf8.decode(
                            await picked.first.readAsBytes(),
                          );
                          setDialogState(() => preview = '');
                        }
                      } catch (_) {
                        // Picker unavailable — pasting still works.
                      }
                    },
                    icon: const Icon(Icons.folder_open_outlined, size: 18),
                    label: const Text('Choose CSV file'),
                  ),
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
    ref.read(paymentsProvider.notifier).clearAll();
    ref.read(customersProvider.notifier).clearAll();
    ref.read(expensesProvider.notifier).clearAll();
    ref.read(complaintsProvider.notifier).clearAll();
    ref.read(bulkDocumentsProvider.notifier).clearAll();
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
