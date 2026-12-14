import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../demo/demo_providers.dart';
import '../demo/models.dart';
import '../documents/backup_codec.dart';
import '../providers/app_providers.dart';

/// Local backup files: building the payload, writing and pruning files, and
/// parsing a backup for a preview before it is applied.
///
/// The pure pieces take plain data so they can be tested with a temporary
/// directory; the thin `...From(ref)` wrappers are what the screens use.

const _backupPrefix = 'courierdesk_backup_';
const _autoMarker = '_auto_';

/// One backup file on disk.
class BackupFileInfo {
  const BackupFileInfo({
    required this.file,
    required this.modified,
    required this.size,
  });

  final File file;
  final DateTime modified;
  final int size;

  bool get automatic => file.path.contains(_autoMarker);

  String get name => file.uri.pathSegments.last;
}

/// A parsed and validated backup, ready to preview and apply.
class BackupPreview {
  const BackupPreview({
    required this.data,
    required this.bills,
    required this.customers,
    required this.expenses,
    required this.complaints,
    required this.payments,
    required this.bulkDocuments,
    required this.billActivities,
    this.remittances = const [],
    this.invoices = const [],
  });

  final Map<String, dynamic> data;
  final List<Bill> bills;
  final List<Customer> customers;
  final List<Expense> expenses;
  final List<Complaint> complaints;
  final List<BillPayment>? payments;
  final List<BulkDocument> bulkDocuments;
  final List<BillActivity> billActivities;
  final List<Remittance> remittances;
  final List<Invoice> invoices;

  String get exportedAt => data['exportedAt'] as String? ?? 'unknown date';

  int get paymentCount =>
      payments?.length ?? bills.where((bill) => bill.paidPaise > 0).length;

  String get summary =>
      '${bills.length} bills, $paymentCount payments, '
      '${bulkDocuments.length} bulk documents, '
      '${billActivities.length} activity entries, '
      '${customers.length} customers, '
      '${expenses.length} expenses, ${complaints.length} complaints.';
}

/// Serialises everything that a backup carries (ADR-016: plain local JSON).
Map<String, dynamic> backupPayload({
  required List<Bill> bills,
  required List<BillPayment> payments,
  required List<BulkDocument> bulkDocuments,
  required List<BillActivity> activities,
  required List<Customer> customers,
  required List<Expense> expenses,
  required List<Complaint> complaints,
  List<Remittance> remittances = const [],
  List<Invoice> invoices = const [],
  DateTime? exportedAt,
}) {
  return {
    'app': 'courierdesk',
    'version': 5,
    'exportedAt': (exportedAt ?? DateTime.now()).toIso8601String(),
    'bills': bills.map(BackupCodec.billToJson).toList(),
    'payments': payments.map(BackupCodec.paymentToJson).toList(),
    'bulkDocuments': bulkDocuments.map(BackupCodec.bulkDocumentToJson).toList(),
    'billActivity': activities.map(BackupCodec.billActivityToJson).toList(),
    'customers': customers.map(BackupCodec.customerToJson).toList(),
    'expenses': expenses.map(BackupCodec.expenseToJson).toList(),
    'complaints': complaints.map(BackupCodec.complaintToJson).toList(),
    'remittances': remittances.map(BackupCodec.remittanceToJson).toList(),
    'invoices': invoices.map(BackupCodec.invoiceToJson).toList(),
  };
}

/// The payload for the app's current records.
Future<Map<String, dynamic>> backupPayloadFrom(WidgetRef ref) async {
  final database = ref.read(appDatabaseProvider);
  return backupPayload(
    bills: ref.read(billsProvider),
    payments: ref.read(paymentsProvider),
    bulkDocuments: ref.read(bulkDocumentsProvider),
    activities: database == null
        ? const <BillActivity>[]
        : await database.loadAllBillActivity(),
    customers: ref.read(customersProvider),
    expenses: ref.read(expensesProvider),
    complaints: ref.read(complaintsProvider),
    remittances: ref.read(remittancesProvider),
    invoices: ref.read(invoicesProvider),
  );
}

/// Folder backups are written to: `<documents>/backups`.
Future<Directory> backupsDirectory() async {
  final documents = await getApplicationDocumentsDirectory();
  final directory = Directory('${documents.path}/backups');
  if (!directory.existsSync()) directory.createSync(recursive: true);
  return directory;
}

/// Writes a dated backup file and returns it.
///
/// Automatic backups carry an `_auto_` marker so retention can prune them
/// without ever touching a backup the user exported by hand.
Future<File> writeBackupFile(
  Map<String, dynamic> payload, {
  required bool automatic,
  Directory? directory,
  DateTime? at,
}) async {
  final dir = directory ?? await backupsDirectory();
  return writeBackupFileSync(
    payload,
    automatic: automatic,
    directory: dir,
    at: at,
  );
}

/// Synchronous variant for UI actions (small JSON files, desktop only).
File writeBackupFileSync(
  Map<String, dynamic> payload, {
  required bool automatic,
  required Directory directory,
  DateTime? at,
}) {
  if (!directory.existsSync()) directory.createSync(recursive: true);
  final stamp = DateFormat('yyyyMMdd_HHmmss').format(at ?? DateTime.now());
  final name = automatic
      ? '${_backupPrefix}auto_$stamp.json'
      : '$_backupPrefix$stamp.json';
  final file = File('${directory.path}/$name');
  file.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert(payload),
    flush: true,
  );
  return file;
}

/// Backup files in the backups folder, newest first.
List<BackupFileInfo> listBackupFilesIn(Directory directory) {
  if (!directory.existsSync()) return const [];
  final files =
      directory
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('.json'))
          .map(
            (file) => BackupFileInfo(
              file: file,
              modified: file.statSync().modified,
              size: file.statSync().size,
            ),
          )
          .toList()
        ..sort((a, b) => b.modified.compareTo(a.modified));
  return files;
}

/// Deletes the oldest automatic backups beyond [keep]; manual backups stay.
///
/// Returns how many files were removed.
int pruneAutoBackups(Directory directory, {required int keep}) {
  final automatic = listBackupFilesIn(directory)
      .where((info) => info.automatic)
      .toList();
  var removed = 0;
  for (final info in automatic.skip(keep < 0 ? 0 : keep)) {
    try {
      info.file.deleteSync();
      removed++;
    } on FileSystemException {
      // Keep going: one locked file must not stop the rest.
    }
  }
  return removed;
}

/// Parses and validates a backup file's contents.
///
/// Throws [FormatException] when it is not a CourierDesk backup.
BackupPreview parseBackup(String raw) {
  final data = jsonDecode(raw) as Map<String, dynamic>;
  if (!data.containsKey('bills')) {
    throw const FormatException('Not a CourierDesk backup');
  }
  List<T> parsed<T>(Object? list, T Function(Map<String, dynamic>) fromJson) {
    return ((list as List?) ?? [])
        .map((entry) => fromJson(entry as Map<String, dynamic>))
        .toList();
  }

  try {
    return BackupPreview(
      data: data,
      bills: parsed(data['bills'], BackupCodec.billFromJson),
      customers: parsed(data['customers'], BackupCodec.customerFromJson),
      expenses: parsed(data['expenses'], BackupCodec.expenseFromJson),
      complaints: parsed(data['complaints'], BackupCodec.complaintFromJson),
      payments: data.containsKey('payments')
          ? parsed(data['payments'], BackupCodec.paymentFromJson)
          : null,
      bulkDocuments: parsed(
        data['bulkDocuments'],
        BackupCodec.bulkDocumentFromJson,
      ),
      billActivities: parsed(
        data['billActivity'],
        BackupCodec.billActivityFromJson,
      ),
      remittances: parsed(data['remittances'], BackupCodec.remittanceFromJson),
      invoices: parsed(data['invoices'], BackupCodec.invoiceFromJson),
    );
  } on Object catch (error) {
    throw FormatException('Not a CourierDesk backup: $error');
  }
}

/// Replaces every record with the backup's contents.
Future<void> applyBackup(WidgetRef ref, BackupPreview preview) async {
  ref.read(billsProvider.notifier).replaceAll(preview.bills);
  final payments = preview.payments;
  if (payments != null) {
    ref.read(paymentsProvider.notifier).replaceAll(payments);
  }
  ref.read(customersProvider.notifier).replaceAll(preview.customers);
  ref.read(expensesProvider.notifier).replaceAll(preview.expenses);
  ref.read(complaintsProvider.notifier).replaceAll(preview.complaints);
  ref.read(bulkDocumentsProvider.notifier).replaceAll(preview.bulkDocuments);
  ref.read(remittancesProvider.notifier).replaceAll(preview.remittances);
  ref.read(invoicesProvider.notifier).replaceAll(preview.invoices);
  final database = ref.read(appDatabaseProvider);
  if (database != null) {
    await database.replaceAllBillActivity(preview.billActivities);
  }
  ref.read(selectedBillIdProvider.notifier).select(null);
  ref.read(selectedCustomerIdProvider.notifier).select(null);
}
