import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../database/app_database.dart';
import '../demo/models.dart';
import '../documents/backup_codec.dart';

/// One pending outbound change, written to the outbox in the same
/// transaction as the entity change itself (see [persistWithOutbox]).
class OutboxDraft {
  const OutboxDraft({
    required this.entity,
    required this.entityId,
    required this.op,
    required this.baseSeq,
    this.payload,
  });

  final String entity;
  final String entityId;
  final String op; // upsert | delete | reset
  final int baseSeq;
  final Map<String, dynamic>? payload;
}

String newMutationId() => const Uuid().v7();

/// Applies [apply] and inserts every draft into the outbox atomically.
/// This is the write path for all synced mutations: entity change and its
/// sync op commit together or not at all, so offline work cannot be lost.
Future<void> persistWithOutbox(
  AppDatabase db,
  Future<void> Function(AppDatabase) apply,
  List<OutboxDraft> drafts,
) {
  return db.transaction(() async {
    await apply(db);
    for (final draft in drafts) {
      await db.enqueueOutbox(
        mutationId: newMutationId(),
        entity: draft.entity,
        entityId: draft.entityId,
        op: draft.op,
        baseSeq: draft.baseSeq,
        payloadJson: draft.payload == null ? null : jsonEncode(draft.payload),
      );
    }
  });
}

/// Sync payloads carry UTC ISO-8601 so every device/server interprets the
/// same instant. (Dart's local `toIso8601String()` omits the offset, which
/// strict validators reject.)
Map<String, dynamic> _utcPayload(Map<String, dynamic> payload) {
  const dateKeys = {
    'bookingDate',
    'submittedAt',
    'paidAt',
    'createdAt',
    'updatedAt',
    'lastBooking',
    'spentAt',
    'followUpAt',
    'periodStart',
    'periodEnd',
    'fromDate',
    'toDate',
  };
  return payload.map((key, value) {
    if (value is String && dateKeys.contains(key)) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) {
        return MapEntry(key, parsed.toUtc().toIso8601String());
      }
    }
    return MapEntry(key, value);
  });
}

OutboxDraft billDraft(Bill bill, {required int baseSeq}) => OutboxDraft(
  entity: 'bills',
  entityId: bill.id,
  op: 'upsert',
  baseSeq: baseSeq,
  payload: _utcPayload(BackupCodec.billToJson(bill)),
);

OutboxDraft paymentDraft(BillPayment payment) => OutboxDraft(
  entity: 'bill_payments',
  entityId: payment.id,
  op: 'upsert',
  baseSeq: 0,
  payload: _utcPayload(BackupCodec.paymentToJson(payment)),
);

OutboxDraft customerDraft(Customer customer, {required int baseSeq}) =>
    OutboxDraft(
      entity: 'customers',
      entityId: customer.id,
      op: 'upsert',
      baseSeq: baseSeq,
      payload: _utcPayload(BackupCodec.customerToJson(customer)),
    );

OutboxDraft expenseDraft(Expense expense, {required int baseSeq}) =>
    OutboxDraft(
      entity: 'expenses',
      entityId: expense.id,
      op: 'upsert',
      baseSeq: baseSeq,
      payload: _utcPayload(BackupCodec.expenseToJson(expense)),
    );

OutboxDraft complaintDraft(Complaint complaint, {required int baseSeq}) =>
    OutboxDraft(
      entity: 'complaints',
      entityId: complaint.id,
      op: 'upsert',
      baseSeq: baseSeq,
      payload: _utcPayload(BackupCodec.complaintToJson(complaint)),
    );

OutboxDraft bulkDocumentDraft(BulkDocument document, {required int baseSeq}) =>
    OutboxDraft(
      entity: 'bulk_documents',
      entityId: document.id,
      op: 'upsert',
      baseSeq: baseSeq,
      payload: _utcPayload(BackupCodec.bulkDocumentToJson(document)),
    );

OutboxDraft deleteDraft(String entity, String entityId, int baseSeq) =>
    OutboxDraft(
      entity: entity,
      entityId: entityId,
      op: 'delete',
      baseSeq: baseSeq,
    );

/// Account reset (typed RESET): bumps the sync epoch so every device
/// wipes and re-pulls instead of resurrecting cleared rows.
OutboxDraft resetDraft(int newEpoch) => OutboxDraft(
  entity: '_account',
  entityId: '_account',
  op: 'reset',
  baseSeq: 0,
  payload: {'epoch': newEpoch},
);

OutboxDraft remittanceDraft(Remittance remittance, {required int baseSeq}) =>
    OutboxDraft(
      entity: 'remittances',
      entityId: remittance.id,
      op: 'upsert',
      baseSeq: baseSeq,
      payload: _utcPayload(BackupCodec.remittanceToJson(remittance)),
    );

/// Invoice lines travel as one JSON string (the server column is TEXT);
/// backup files embed them as a list instead — see BackupCodec.
OutboxDraft invoiceDraft(Invoice invoice, {required int baseSeq}) {
  final payload = BackupCodec.invoiceToJson(invoice);
  final lines = payload.remove('lines');
  payload['linesJson'] = jsonEncode(lines);
  return OutboxDraft(
    entity: 'invoices',
    entityId: invoice.id,
    op: 'upsert',
    baseSeq: baseSeq,
    payload: _utcPayload(payload),
  );
}

OutboxDraft billActivityDraft(BillActivity activity) => OutboxDraft(
  entity: 'bill_activity',
  entityId: activity.id,
  op: 'upsert',
  baseSeq: 0,
  payload: _utcPayload(BackupCodec.billActivityToJson(activity)),
);
