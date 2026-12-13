import '../demo/models.dart';

/// JSON serialization for plain local backup files (ADR-016, no encryption).
/// Version 3 adds bill kind/quantity/tracking IDs, the amount-pending flag and
/// bulk documents. Version 1 and 2 files still restore — missing fields take
/// small-bill defaults.
abstract final class BackupCodec {
  static Map<String, dynamic> billToJson(Bill b) => {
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
    'kind': b.kind.name,
    'quantity': b.quantity,
    'trackingId': b.trackingId,
    'actualKnown': b.actualKnown,
  };

  static Bill billFromJson(Map<String, dynamic> j) => Bill(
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
    kind: BillKind.values.firstWhere(
      (k) => k.name == j['kind'],
      orElse: () => BillKind.small,
    ),
    quantity: (j['quantity'] as num?)?.toInt() ?? 1,
    trackingId: j['trackingId'] as String?,
    actualKnown: (j['actualKnown'] as bool?) ?? true,
  );

  static Map<String, dynamic> bulkDocumentToJson(BulkDocument d) => {
    'id': d.id,
    'billId': d.billId,
    'toName': d.toName,
    'toCity': d.toCity,
    'toPhone': d.toPhone,
    'toPincode': d.toPincode,
    'toAddress': d.toAddress,
    'trackingId': d.trackingId,
    'status': d.status.name,
    'createdAt': d.createdAt.toIso8601String(),
    'updatedAt': d.updatedAt.toIso8601String(),
  };

  static BulkDocument bulkDocumentFromJson(Map<String, dynamic> j) =>
      BulkDocument(
        id: j['id'] as String,
        billId: j['billId'] as String,
        toName: (j['toName'] as String?) ?? '',
        toCity: (j['toCity'] as String?) ?? '',
        toPhone: (j['toPhone'] as String?) ?? '',
        toPincode: (j['toPincode'] as String?) ?? '',
        toAddress: (j['toAddress'] as String?) ?? '',
        trackingId: j['trackingId'] as String?,
        status: ShipmentStatus.values.firstWhere(
          (s) => s.name == j['status'],
          orElse: () => ShipmentStatus.booked,
        ),
        createdAt: DateTime.parse(j['createdAt'] as String),
        updatedAt: DateTime.parse(j['updatedAt'] as String),
      );

  static Map<String, dynamic> customerToJson(Customer c) => {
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

  static Customer customerFromJson(Map<String, dynamic> j) => Customer(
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

  static Map<String, dynamic> expenseToJson(Expense e) => {
    'id': e.id,
    'category': e.category.name,
    'amountPaise': e.amountPaise,
    'spentAt': e.spentAt.toIso8601String(),
    'method': e.method,
    'note': e.note,
  };

  static Expense expenseFromJson(Map<String, dynamic> j) => Expense(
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

  static Map<String, dynamic> complaintToJson(Complaint c) => {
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

  static Complaint complaintFromJson(Map<String, dynamic> j) => Complaint(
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
  static Map<String, dynamic> billActivityToJson(BillActivity a) => {
    'id': a.id,
    'billId': a.billId,
    'kind': a.kind,
    'summary': a.summary,
    'detailJson': a.detailJson,
    'createdAt': a.createdAt.toIso8601String(),
    'actor': a.actor,
  };

  static BillActivity billActivityFromJson(Map<String, dynamic> j) =>
      BillActivity(
        id: j['id'] as String,
        billId: j['billId'] as String,
        kind: j['kind'] as String,
        summary: j['summary'] as String,
        detailJson: j['detailJson'] as String?,
        createdAt: DateTime.parse(j['createdAt'] as String),
        actor: (j['actor'] as String?) ?? 'This device',
      );

  static Map<String, dynamic> paymentToJson(BillPayment p) => {
    'id': p.id,
    'billId': p.billId,
    'amountPaise': p.amountPaise,
    'method': p.method,
    'paidAt': p.paidAt.toIso8601String(),
    'note': p.note,
  };

  static BillPayment paymentFromJson(Map<String, dynamic> j) => BillPayment(
    id: j['id'] as String,
    billId: j['billId'] as String,
    amountPaise: (j['amountPaise'] as num).toInt(),
    method: (j['method'] as String?) ?? 'Wallet',
    paidAt: DateTime.parse(j['paidAt'] as String),
    note: (j['note'] as String?) ?? '',
  );
}
