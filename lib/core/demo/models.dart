enum PaymentStatus { unpaid, pending, paid }

extension PaymentStatusX on PaymentStatus {
  String get label => switch (this) {
    PaymentStatus.unpaid => 'Unpaid',
    PaymentStatus.pending => 'Pending',
    PaymentStatus.paid => 'Paid',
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
    this.awb,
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
  final int actualPaise;
  final int paidPaise;
  final DateTime bookingDate;
  final DateTime submittedAt;
  final String source;
  final String account;
  final String paymentMethod;
  final ShipmentStatus trackingStatus;
  final String? awb;
  final int? weightGrams;
  final String remarks;

  /// Commission rate (basis points) snapshotted at booking time, so later
  /// settings changes never rewrite this bill's settlement figures.
  /// Null on bills created before the rate was known.
  final int? commissionRateBp;

  int? get commissionPaiseAmount {
    final rate = commissionRateBp;
    if (rate == null || rate <= 0 || actualPaise <= 0) return null;
    return (actualPaise * rate / 10000).round();
  }

  int get balancePaise => paidPaise - actualPaise;

  int get duePaise => balancePaise < 0 ? -balancePaise : 0;

  int get excessPaise => balancePaise > 0 ? balancePaise : 0;

  bool get isCredit => account == 'CREDIT';

  String get routeSummary => '$fromCity → $toCity';

  PaymentStatus get paymentStatus {
    if (actualPaise <= 0) return PaymentStatus.paid;
    if (paidPaise <= 0) return PaymentStatus.unpaid;
    if (paidPaise < actualPaise) return PaymentStatus.pending;
    return PaymentStatus.paid;
  }

  Bill copyWith({
    int? paidPaise,
    ShipmentStatus? trackingStatus,
    String? awb,
    String? remarks,
    String? paymentMethod,
  }) {
    return Bill(
      id: id,
      billNo: billNo,
      customerId: customerId,
      fromName: fromName,
      fromCity: fromCity,
      fromPhone: fromPhone,
      toName: toName,
      toCity: toCity,
      toPhone: toPhone,
      actualPaise: actualPaise,
      paidPaise: paidPaise ?? this.paidPaise,
      bookingDate: bookingDate,
      submittedAt: submittedAt,
      source: source,
      account: account,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      trackingStatus: trackingStatus ?? this.trackingStatus,
      awb: awb ?? this.awb,
      weightGrams: weightGrams,
      remarks: remarks ?? this.remarks,
      commissionRateBp: commissionRateBp,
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
    int? outstandingPaise,
    int? billCount,
    DateTime? lastBooking,
  }) {
    return Customer(
      id: id,
      name: name,
      phone: phone,
      city: city,
      account: account,
      outstandingPaise: outstandingPaise ?? this.outstandingPaise,
      billCount: billCount ?? this.billCount,
      lastBooking: lastBooking ?? this.lastBooking,
      notes: notes,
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
  });

  final String id;
  final ExpenseCategory category;
  final int amountPaise;
  final DateTime spentAt;
  final String method;
  final String note;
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
    this.followUpAt,
  });

  final String id;
  final String customerName;
  final String category;
  final String description;
  final ComplaintPriority priority;
  final ComplaintStatus status;
  final DateTime createdAt;
  final String? billNo;
  final DateTime? followUpAt;

  Complaint copyWith({
    ComplaintStatus? status,
    ComplaintPriority? priority,
    DateTime? followUpAt,
    bool clearFollowUp = false,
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
      followUpAt: clearFollowUp ? null : (followUpAt ?? this.followUpAt),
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
