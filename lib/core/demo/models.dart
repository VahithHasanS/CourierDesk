enum PaymentStatus { amountPending, unpaid, pending, paid }

extension PaymentStatusX on PaymentStatus {
  String get label => switch (this) {
    PaymentStatus.amountPending => 'Amount pending',
    PaymentStatus.unpaid => 'Unpaid',
    PaymentStatus.pending => 'Pending',
    PaymentStatus.paid => 'Paid',
  };
}

/// Small = one parcel with a destination; bulk = one record covering many
/// documents (bookings) that have no destination at entry time.
enum BillKind { small, bulk }

extension BillKindX on BillKind {
  String get label => switch (this) {
    BillKind.small => 'Small bill',
    BillKind.bulk => 'Bulk bill',
  };
}

enum ShipmentStatus {
  booked,
  pickedUp,
  inTransit,
  outForDelivery,
  delivered,
  rto,
  cancelled,
}

extension ShipmentStatusX on ShipmentStatus {
  String get label => switch (this) {
    ShipmentStatus.booked => 'Booked',
    ShipmentStatus.pickedUp => 'Picked up',
    ShipmentStatus.inTransit => 'In transit',
    ShipmentStatus.outForDelivery => 'Out for delivery',
    ShipmentStatus.delivered => 'Delivered',
    ShipmentStatus.rto => 'RTO',
    ShipmentStatus.cancelled => 'Cancelled',
  };

  bool get isTerminal =>
      this == ShipmentStatus.delivered ||
      this == ShipmentStatus.rto ||
      this == ShipmentStatus.cancelled;
}

enum ActivityKind { bill, payment, shipment, complaint, expense }

enum ExpenseCategory { rent, salary, fuel, packaging, internet, other }

extension ExpenseCategoryX on ExpenseCategory {
  String get label => switch (this) {
    ExpenseCategory.rent => 'Rent',
    ExpenseCategory.salary => 'Salary',
    ExpenseCategory.fuel => 'Fuel',
    ExpenseCategory.packaging => 'Packaging',
    ExpenseCategory.internet => 'Internet',
    ExpenseCategory.other => 'Other',
  };
}

class Bill {
  const Bill({
    required this.id,
    required this.billNo,
    required this.customerId,
    required this.fromName,
    required this.fromCity,
    required this.fromPhone,
    required this.toName,
    required this.toCity,
    required this.toPhone,
    required this.actualPaise,
    required this.paidPaise,
    required this.bookingDate,
    required this.submittedAt,
    required this.source,
    required this.account,
    required this.paymentMethod,
    required this.trackingStatus,
    this.kind = BillKind.small,
    this.quantity = 1,
    this.trackingId,
    this.actualKnown = true,
    this.awb,
    this.syncVersion = 0,
    this.deletedAt,
    this.updatedAt,
    this.weightGrams,
    this.remarks = '',
    this.commissionRateBp,
  });

  final String id;
  final String billNo;
  final String customerId;
  final String fromName;
  final String fromCity;
  final String fromPhone;
  final String toName;
  final String toCity;
  final String toPhone;

  /// Total for the whole bill. While [actualKnown] is false this is 0 and the
  /// real figure has not been entered yet (CREDIT bills only).
  final int actualPaise;
  final int paidPaise;
  final DateTime bookingDate;
  final DateTime submittedAt;
  final String source;
  final String account;
  final String paymentMethod;
  final ShipmentStatus trackingStatus;

  /// Small or bulk record. Bulk bills cover [quantity] documents.
  final BillKind kind;

  /// Documents covered by a bulk bill. Always 1 for a small bill.
  final int quantity;

  /// Branch-generated tracking number for small bills (separate from the
  /// courier's AWB). Rendered as a Code 128 barcode when present.
  final String? trackingId;

  /// False only for a CREDIT bill saved before its actual amount was agreed.
  /// Dues, commission and reports exclude it until the amount is set.
  final bool actualKnown;

  final String? awb;
  final int? weightGrams;
  final String remarks;

  /// Cloud-sync bookkeeping (schema v4): last server change sequence for
  /// this row (0 = never synced), tombstone time, last local edit time.
  final int syncVersion;
  final DateTime? deletedAt;
  final DateTime? updatedAt;

  /// Commission rate (basis points) snapshotted at booking time, so later
  /// settings changes never rewrite this bill's settlement figures.
  /// Null on bills created before the rate was known.
  final int? commissionRateBp;

  bool get isBulk => kind == BillKind.bulk;

  bool get isSmall => kind == BillKind.small;

  /// Every document inside a bulk bill counts as one booking.
  int get bookingCount => isBulk ? quantity : 1;

  int? get commissionPaiseAmount {
    if (!actualKnown) return null;
    final rate = commissionRateBp;
    if (rate == null || rate <= 0 || actualPaise <= 0) return null;
    return (actualPaise * rate / 10000).round();
  }

  int get balancePaise => actualKnown ? paidPaise - actualPaise : 0;

  int get duePaise => balancePaise < 0 ? -balancePaise : 0;

  int get excessPaise => balancePaise > 0 ? balancePaise : 0;

  bool get isCredit => account == 'CREDIT';

  String get routeSummary => isBulk
      ? '$fromCity · $quantity document${quantity == 1 ? '' : 's'}'
      : '$fromCity → $toCity';

  PaymentStatus get paymentStatus {
    if (!actualKnown) return PaymentStatus.amountPending;
    if (actualPaise <= 0) return PaymentStatus.paid;
    if (paidPaise <= 0) return PaymentStatus.unpaid;
    if (paidPaise < actualPaise) return PaymentStatus.pending;
    return PaymentStatus.paid;
  }

  Bill copyWith({
    String? customerId,
    String? fromName,
    String? fromCity,
    String? fromPhone,
    String? toName,
    String? toCity,
    String? toPhone,
    int? actualPaise,
    bool? actualKnown,
    int? paidPaise,
    int? quantity,
    ShipmentStatus? trackingStatus,
    String? trackingId,
    bool clearTrackingId = false,
    String? awb,
    String? remarks,
    String? paymentMethod,
    String? account,
    String? source,
    int? commissionRateBp,
    int? syncVersion,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    DateTime? updatedAt,
    int? weightGrams,
    bool clearWeightGrams = false,
    DateTime? bookingDate,
  }) {
    return Bill(
      id: id,
      billNo: billNo,
      customerId: customerId ?? this.customerId,
      fromName: fromName ?? this.fromName,
      fromCity: fromCity ?? this.fromCity,
      fromPhone: fromPhone ?? this.fromPhone,
      toName: toName ?? this.toName,
      toCity: toCity ?? this.toCity,
      toPhone: toPhone ?? this.toPhone,
      actualPaise: actualPaise ?? this.actualPaise,
      paidPaise: paidPaise ?? this.paidPaise,
      bookingDate: bookingDate ?? this.bookingDate,
      submittedAt: submittedAt,
      source: source ?? this.source,
      account: account ?? this.account,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      trackingStatus: trackingStatus ?? this.trackingStatus,
      kind: kind,
      quantity: quantity ?? this.quantity,
      trackingId: clearTrackingId ? null : (trackingId ?? this.trackingId),
      actualKnown: actualKnown ?? this.actualKnown,
      awb: awb ?? this.awb,
      weightGrams: clearWeightGrams ? null : (weightGrams ?? this.weightGrams),
      remarks: remarks ?? this.remarks,
      commissionRateBp: commissionRateBp ?? this.commissionRateBp,
      syncVersion: syncVersion ?? this.syncVersion,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// One completed document inside a bulk bill. Rows exist only once the user
/// fills in a document's destination/tracking, so a 150-doc bulk bill does not
/// create 150 blank rows up front.
class BulkDocument {
  const BulkDocument({
    required this.id,
    required this.billId,
    required this.toName,
    required this.toCity,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.toPhone = '',
    this.toPincode = '',
    this.toAddress = '',
    this.trackingId,
    this.syncVersion = 0,
    this.deletedAt,
  });

  final String id;
  final String billId;
  final String toName;
  final String toCity;
  final String toPhone;
  final String toPincode;
  final String toAddress;
  final String? trackingId;
  final ShipmentStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Cloud-sync bookkeeping (schema v4), see [Bill.syncVersion].
  final int syncVersion;
  final DateTime? deletedAt;

  BulkDocument copyWith({
    String? toName,
    String? toCity,
    String? toPhone,
    String? toPincode,
    String? toAddress,
    String? trackingId,
    bool clearTrackingId = false,
    ShipmentStatus? status,
    DateTime? updatedAt,
    int? syncVersion,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return BulkDocument(
      id: id,
      billId: billId,
      toName: toName ?? this.toName,
      toCity: toCity ?? this.toCity,
      toPhone: toPhone ?? this.toPhone,
      toPincode: toPincode ?? this.toPincode,
      toAddress: toAddress ?? this.toAddress,
      trackingId: clearTrackingId ? null : (trackingId ?? this.trackingId),
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncVersion: syncVersion ?? this.syncVersion,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }
}

class Customer {
  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.city,
    required this.account,
    required this.outstandingPaise,
    required this.billCount,
    required this.lastBooking,
    this.notes = '',
    this.syncVersion = 0,
    this.deletedAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String phone;
  final String city;
  final String account;
  final int outstandingPaise;
  final int billCount;
  final DateTime lastBooking;
  final String notes;

  /// Cloud-sync bookkeeping (schema v4), see [Bill.syncVersion].
  final int syncVersion;
  final DateTime? deletedAt;
  final DateTime? updatedAt;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = parts.first.substring(0, 1);
    if (parts.length == 1) return first.toUpperCase();
    final last = parts.last.substring(0, 1);
    return '$first$last'.toUpperCase();
  }

  Customer copyWith({
    String? name,
    String? phone,
    String? city,
    String? account,
    int? outstandingPaise,
    int? billCount,
    DateTime? lastBooking,
    String? notes,
    int? syncVersion,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    DateTime? updatedAt,
  }) {
    return Customer(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      account: account ?? this.account,
      outstandingPaise: outstandingPaise ?? this.outstandingPaise,
      billCount: billCount ?? this.billCount,
      lastBooking: lastBooking ?? this.lastBooking,
      notes: notes ?? this.notes,
      syncVersion: syncVersion ?? this.syncVersion,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class Expense {
  const Expense({
    required this.id,
    required this.category,
    required this.amountPaise,
    required this.spentAt,
    required this.method,
    this.note = '',
    this.syncVersion = 0,
    this.deletedAt,
    this.updatedAt,
  });

  final String id;
  final ExpenseCategory category;
  final int amountPaise;
  final DateTime spentAt;
  final String method;
  final String note;

  /// Cloud-sync bookkeeping (schema v4), see [Bill.syncVersion].
  final int syncVersion;
  final DateTime? deletedAt;
  final DateTime? updatedAt;

  Expense copyWith({
    ExpenseCategory? category,
    int? amountPaise,
    DateTime? spentAt,
    String? method,
    String? note,
    int? syncVersion,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    DateTime? updatedAt,
  }) {
    return Expense(
      id: id,
      category: category ?? this.category,
      amountPaise: amountPaise ?? this.amountPaise,
      spentAt: spentAt ?? this.spentAt,
      method: method ?? this.method,
      note: note ?? this.note,
      syncVersion: syncVersion ?? this.syncVersion,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum ComplaintPriority { low, medium, high }

extension ComplaintPriorityX on ComplaintPriority {
  String get label => switch (this) {
    ComplaintPriority.low => 'Low',
    ComplaintPriority.medium => 'Medium',
    ComplaintPriority.high => 'High',
  };
}

enum ComplaintStatus { open, inProgress, resolved }

extension ComplaintStatusX on ComplaintStatus {
  String get label => switch (this) {
    ComplaintStatus.open => 'Open',
    ComplaintStatus.inProgress => 'In progress',
    ComplaintStatus.resolved => 'Resolved',
  };
}

class Complaint {
  const Complaint({
    required this.id,
    required this.customerName,
    required this.category,
    required this.description,
    required this.priority,
    required this.status,
    required this.createdAt,
    this.billNo,
    this.trackingId,
    this.followUpAt,
    this.syncVersion = 0,
    this.deletedAt,
    this.updatedAt,
  });

  final String id;
  final String customerName;
  final String category;
  final String description;
  final ComplaintPriority priority;
  final ComplaintStatus status;
  final DateTime createdAt;
  final String? billNo;

  /// Small-bill Tracking ID (schema v8) when the complaint is about a
  /// tracked parcel; shown in the grid and carried by raise-from-bill.
  final String? trackingId;
  final DateTime? followUpAt;

  /// Cloud-sync bookkeeping (schema v4), see [Bill.syncVersion].
  final int syncVersion;
  final DateTime? deletedAt;
  final DateTime? updatedAt;

  Complaint copyWith({
    ComplaintStatus? status,
    ComplaintPriority? priority,
    String? trackingId,
    DateTime? followUpAt,
    bool clearFollowUp = false,
    int? syncVersion,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    DateTime? updatedAt,
  }) {
    return Complaint(
      id: id,
      customerName: customerName,
      category: category,
      description: description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt,
      billNo: billNo,
      trackingId: trackingId ?? this.trackingId,
      followUpAt: clearFollowUp ? null : (followUpAt ?? this.followUpAt),
      syncVersion: syncVersion ?? this.syncVersion,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class ActivityItem {
  const ActivityItem({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.occurredAt,
    this.amountPaise,
  });

  final ActivityKind kind;
  final String title;
  final String subtitle;
  final DateTime occurredAt;
  final int? amountPaise;
}

class TrendPoint {
  const TrendPoint({required this.label, required this.valuePaise});

  final String label;
  final int valuePaise;
}

/// A report breakdown slice carrying both a booking count and its money value.
class BreakdownSlice {
  const BreakdownSlice({
    required this.label,
    required this.count,
    required this.amountPaise,
  });

  final String label;
  final int count;
  final int amountPaise;
}

class AgingBucket {
  const AgingBucket({
    required this.label,
    required this.amountPaise,
    required this.count,
  });

  final String label;
  final int amountPaise;
  final int count;
}

/// One entry in a bill's activity history: created, edited, payment
/// recorded, tracking changed, document completed, and so on. Append-only
/// (like payments) and synced; shown as a timeline on the bill detail.
class BillActivity {
  const BillActivity({
    required this.id,
    required this.billId,
    required this.kind,
    required this.summary,
    required this.createdAt,
    this.detailJson,
    this.actor = 'This device',
  });

  final String id;
  final String billId;

  /// created | edited | amount_set | payment_recorded | tracking_updated
  /// tracking_id_changed | quantity_changed | document_completed
  /// document_updated | document_deleted | deleted
  final String kind;
  final String summary;
  final String? detailJson;
  final DateTime createdAt;
  final String actor;
}

/// One auditable payment against a bill (schema v2 ledger).
/// A bill's paid total and payment status are always derived by summing
/// these rows — never edited directly.
class BillPayment {
  const BillPayment({
    required this.id,
    required this.billId,
    required this.amountPaise,
    required this.method,
    required this.paidAt,
    this.note = '',
  });

  final String id;
  final String billId;
  final int amountPaise;
  final String method;
  final DateTime paidAt;
  final String note;
}

/// Remittance statement to the courier company (schema v7): an immutable
/// snapshot for one period — booked value, the branch's kept commission and
/// the payable remainder. Amount-pending bills are excluded (and counted)
/// until priced; later bill edits never rewrite a saved statement.
class Remittance {
  const Remittance({
    required this.id,
    required this.periodStart,
    required this.periodEnd,
    required this.grossPaise,
    required this.commissionPaise,
    required this.payablePaise,
    required this.billCount,
    required this.bookingCount,
    this.excludedPendingCount = 0,
    this.note = '',
    required this.createdAt,
    this.updatedAt,
    this.syncVersion = 0,
    this.deletedAt,
  });

  final String id;
  final DateTime periodStart;
  final DateTime periodEnd;
  final int grossPaise;
  final int commissionPaise;
  final int payablePaise;

  /// Bill records in the period (bulk counts once).
  final int billCount;

  /// Documents booked (bulk counts its quantity).
  final int bookingCount;

  /// Amount-pending bills in the period, excluded until priced.
  final int excludedPendingCount;
  final String note;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int syncVersion;
  final DateTime? deletedAt;

  Remittance copyWith({
    int? syncVersion,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    DateTime? updatedAt,
  }) => Remittance(
    id: id,
    periodStart: periodStart,
    periodEnd: periodEnd,
    grossPaise: grossPaise,
    commissionPaise: commissionPaise,
    payablePaise: payablePaise,
    billCount: billCount,
    bookingCount: bookingCount,
    excludedPendingCount: excludedPendingCount,
    note: note,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    syncVersion: syncVersion ?? this.syncVersion,
    deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
  );
}

/// One priced bill frozen into an [Invoice] at issue time.
class InvoiceLine {
  const InvoiceLine({
    required this.billId,
    required this.billNo,
    required this.date,
    required this.toName,
    required this.toCity,
    required this.actualPaise,
    required this.paidPaise,
  });

  final String billId;
  final String billNo;
  final DateTime date;
  final String toName;
  final String toCity;
  final int actualPaise;
  final int paidPaise;
}

/// Customer invoice (schema v7): an auto-numbered, stored statement of one
/// customer's priced bills inside a date range, with line snapshots so the
/// document never changes after issue. Unpriced (amount-pending) bills are
/// excluded and counted.
class Invoice {
  const Invoice({
    required this.id,
    required this.number,
    required this.customerId,
    required this.customerName,
    this.customerPhone = '',
    required this.fromDate,
    required this.toDate,
    required this.subtotalPaise,
    required this.billCount,
    this.excludedPendingCount = 0,
    this.lines = const [],
    required this.createdAt,
    this.updatedAt,
    this.syncVersion = 0,
    this.deletedAt,
  });

  final String id;

  /// Auto-numbered, e.g. `INV-2026-0001` (per calendar year).
  final String number;
  final String customerId;

  /// Snapshotted at issue time.
  final String customerName;
  final String customerPhone;
  final DateTime fromDate;
  final DateTime toDate;
  final int subtotalPaise;
  final int billCount;
  final int excludedPendingCount;
  final List<InvoiceLine> lines;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int syncVersion;
  final DateTime? deletedAt;

  Invoice copyWith({
    int? syncVersion,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    DateTime? updatedAt,
  }) => Invoice(
    id: id,
    number: number,
    customerId: customerId,
    customerName: customerName,
    customerPhone: customerPhone,
    fromDate: fromDate,
    toDate: toDate,
    subtotalPaise: subtotalPaise,
    billCount: billCount,
    excludedPendingCount: excludedPendingCount,
    lines: lines,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    syncVersion: syncVersion ?? this.syncVersion,
    deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
  );
}
