// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $BillsTableTable extends BillsTable
    with TableInfo<$BillsTableTable, BillRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _billNoMeta = const VerificationMeta('billNo');
  @override
  late final GeneratedColumn<String> billNo = GeneratedColumn<String>(
    'bill_no',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromNameMeta = const VerificationMeta(
    'fromName',
  );
  @override
  late final GeneratedColumn<String> fromName = GeneratedColumn<String>(
    'from_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromCityMeta = const VerificationMeta(
    'fromCity',
  );
  @override
  late final GeneratedColumn<String> fromCity = GeneratedColumn<String>(
    'from_city',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromPhoneMeta = const VerificationMeta(
    'fromPhone',
  );
  @override
  late final GeneratedColumn<String> fromPhone = GeneratedColumn<String>(
    'from_phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toNameMeta = const VerificationMeta('toName');
  @override
  late final GeneratedColumn<String> toName = GeneratedColumn<String>(
    'to_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toCityMeta = const VerificationMeta('toCity');
  @override
  late final GeneratedColumn<String> toCity = GeneratedColumn<String>(
    'to_city',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toPhoneMeta = const VerificationMeta(
    'toPhone',
  );
  @override
  late final GeneratedColumn<String> toPhone = GeneratedColumn<String>(
    'to_phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualPaiseMeta = const VerificationMeta(
    'actualPaise',
  );
  @override
  late final GeneratedColumn<int> actualPaise = GeneratedColumn<int>(
    'actual_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paidPaiseMeta = const VerificationMeta(
    'paidPaise',
  );
  @override
  late final GeneratedColumn<int> paidPaise = GeneratedColumn<int>(
    'paid_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountMeta = const VerificationMeta(
    'account',
  );
  @override
  late final GeneratedColumn<String> account = GeneratedColumn<String>(
    'account',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paymentMethodMeta = const VerificationMeta(
    'paymentMethod',
  );
  @override
  late final GeneratedColumn<String> paymentMethod = GeneratedColumn<String>(
    'payment_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackingStatusMeta = const VerificationMeta(
    'trackingStatus',
  );
  @override
  late final GeneratedColumn<String> trackingStatus = GeneratedColumn<String>(
    'tracking_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _awbMeta = const VerificationMeta('awb');
  @override
  late final GeneratedColumn<String> awb = GeneratedColumn<String>(
    'awb',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weightGramsMeta = const VerificationMeta(
    'weightGrams',
  );
  @override
  late final GeneratedColumn<int> weightGrams = GeneratedColumn<int>(
    'weight_grams',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remarksMeta = const VerificationMeta(
    'remarks',
  );
  @override
  late final GeneratedColumn<String> remarks = GeneratedColumn<String>(
    'remarks',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commissionRateBpMeta = const VerificationMeta(
    'commissionRateBp',
  );
  @override
  late final GeneratedColumn<int> commissionRateBp = GeneratedColumn<int>(
    'commission_rate_bp',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('small'),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _trackingIdMeta = const VerificationMeta(
    'trackingId',
  );
  @override
  late final GeneratedColumn<String> trackingId = GeneratedColumn<String>(
    'tracking_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actualKnownMeta = const VerificationMeta(
    'actualKnown',
  );
  @override
  late final GeneratedColumn<bool> actualKnown = GeneratedColumn<bool>(
    'actual_known',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("actual_known" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _bookingDateMeta = const VerificationMeta(
    'bookingDate',
  );
  @override
  late final GeneratedColumn<DateTime> bookingDate = GeneratedColumn<DateTime>(
    'booking_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _submittedAtMeta = const VerificationMeta(
    'submittedAt',
  );
  @override
  late final GeneratedColumn<DateTime> submittedAt = GeneratedColumn<DateTime>(
    'submitted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    billNo,
    customerId,
    fromName,
    fromCity,
    fromPhone,
    toName,
    toCity,
    toPhone,
    actualPaise,
    paidPaise,
    source,
    account,
    paymentMethod,
    trackingStatus,
    awb,
    weightGrams,
    remarks,
    commissionRateBp,
    kind,
    quantity,
    trackingId,
    actualKnown,
    bookingDate,
    submittedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bills_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<BillRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('bill_no')) {
      context.handle(
        _billNoMeta,
        billNo.isAcceptableOrUnknown(data['bill_no']!, _billNoMeta),
      );
    } else if (isInserting) {
      context.missing(_billNoMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('from_name')) {
      context.handle(
        _fromNameMeta,
        fromName.isAcceptableOrUnknown(data['from_name']!, _fromNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fromNameMeta);
    }
    if (data.containsKey('from_city')) {
      context.handle(
        _fromCityMeta,
        fromCity.isAcceptableOrUnknown(data['from_city']!, _fromCityMeta),
      );
    } else if (isInserting) {
      context.missing(_fromCityMeta);
    }
    if (data.containsKey('from_phone')) {
      context.handle(
        _fromPhoneMeta,
        fromPhone.isAcceptableOrUnknown(data['from_phone']!, _fromPhoneMeta),
      );
    } else if (isInserting) {
      context.missing(_fromPhoneMeta);
    }
    if (data.containsKey('to_name')) {
      context.handle(
        _toNameMeta,
        toName.isAcceptableOrUnknown(data['to_name']!, _toNameMeta),
      );
    } else if (isInserting) {
      context.missing(_toNameMeta);
    }
    if (data.containsKey('to_city')) {
      context.handle(
        _toCityMeta,
        toCity.isAcceptableOrUnknown(data['to_city']!, _toCityMeta),
      );
    } else if (isInserting) {
      context.missing(_toCityMeta);
    }
    if (data.containsKey('to_phone')) {
      context.handle(
        _toPhoneMeta,
        toPhone.isAcceptableOrUnknown(data['to_phone']!, _toPhoneMeta),
      );
    } else if (isInserting) {
      context.missing(_toPhoneMeta);
    }
    if (data.containsKey('actual_paise')) {
      context.handle(
        _actualPaiseMeta,
        actualPaise.isAcceptableOrUnknown(
          data['actual_paise']!,
          _actualPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actualPaiseMeta);
    }
    if (data.containsKey('paid_paise')) {
      context.handle(
        _paidPaiseMeta,
        paidPaise.isAcceptableOrUnknown(data['paid_paise']!, _paidPaiseMeta),
      );
    } else if (isInserting) {
      context.missing(_paidPaiseMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('account')) {
      context.handle(
        _accountMeta,
        account.isAcceptableOrUnknown(data['account']!, _accountMeta),
      );
    } else if (isInserting) {
      context.missing(_accountMeta);
    }
    if (data.containsKey('payment_method')) {
      context.handle(
        _paymentMethodMeta,
        paymentMethod.isAcceptableOrUnknown(
          data['payment_method']!,
          _paymentMethodMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_paymentMethodMeta);
    }
    if (data.containsKey('tracking_status')) {
      context.handle(
        _trackingStatusMeta,
        trackingStatus.isAcceptableOrUnknown(
          data['tracking_status']!,
          _trackingStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_trackingStatusMeta);
    }
    if (data.containsKey('awb')) {
      context.handle(
        _awbMeta,
        awb.isAcceptableOrUnknown(data['awb']!, _awbMeta),
      );
    }
    if (data.containsKey('weight_grams')) {
      context.handle(
        _weightGramsMeta,
        weightGrams.isAcceptableOrUnknown(
          data['weight_grams']!,
          _weightGramsMeta,
        ),
      );
    }
    if (data.containsKey('remarks')) {
      context.handle(
        _remarksMeta,
        remarks.isAcceptableOrUnknown(data['remarks']!, _remarksMeta),
      );
    } else if (isInserting) {
      context.missing(_remarksMeta);
    }
    if (data.containsKey('commission_rate_bp')) {
      context.handle(
        _commissionRateBpMeta,
        commissionRateBp.isAcceptableOrUnknown(
          data['commission_rate_bp']!,
          _commissionRateBpMeta,
        ),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('tracking_id')) {
      context.handle(
        _trackingIdMeta,
        trackingId.isAcceptableOrUnknown(data['tracking_id']!, _trackingIdMeta),
      );
    }
    if (data.containsKey('actual_known')) {
      context.handle(
        _actualKnownMeta,
        actualKnown.isAcceptableOrUnknown(
          data['actual_known']!,
          _actualKnownMeta,
        ),
      );
    }
    if (data.containsKey('booking_date')) {
      context.handle(
        _bookingDateMeta,
        bookingDate.isAcceptableOrUnknown(
          data['booking_date']!,
          _bookingDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bookingDateMeta);
    }
    if (data.containsKey('submitted_at')) {
      context.handle(
        _submittedAtMeta,
        submittedAt.isAcceptableOrUnknown(
          data['submitted_at']!,
          _submittedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_submittedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BillRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BillRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      billNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bill_no'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      fromName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_name'],
      )!,
      fromCity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_city'],
      )!,
      fromPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_phone'],
      )!,
      toName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_name'],
      )!,
      toCity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_city'],
      )!,
      toPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_phone'],
      )!,
      actualPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_paise'],
      )!,
      paidPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paid_paise'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      account: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account'],
      )!,
      paymentMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_method'],
      )!,
      trackingStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tracking_status'],
      )!,
      awb: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}awb'],
      ),
      weightGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weight_grams'],
      ),
      remarks: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remarks'],
      )!,
      commissionRateBp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}commission_rate_bp'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      trackingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tracking_id'],
      ),
      actualKnown: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}actual_known'],
      )!,
      bookingDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}booking_date'],
      )!,
      submittedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}submitted_at'],
      )!,
    );
  }

  @override
  $BillsTableTable createAlias(String alias) {
    return $BillsTableTable(attachedDatabase, alias);
  }
}

class BillRow extends DataClass implements Insertable<BillRow> {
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
  final String source;
  final String account;
  final String paymentMethod;
  final String trackingStatus;
  final String? awb;
  final int? weightGrams;
  final String remarks;
  final int? commissionRateBp;
  final String kind;
  final int quantity;
  final String? trackingId;
  final bool actualKnown;
  final DateTime bookingDate;
  final DateTime submittedAt;
  const BillRow({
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
    required this.source,
    required this.account,
    required this.paymentMethod,
    required this.trackingStatus,
    this.awb,
    this.weightGrams,
    required this.remarks,
    this.commissionRateBp,
    required this.kind,
    required this.quantity,
    this.trackingId,
    required this.actualKnown,
    required this.bookingDate,
    required this.submittedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['bill_no'] = Variable<String>(billNo);
    map['customer_id'] = Variable<String>(customerId);
    map['from_name'] = Variable<String>(fromName);
    map['from_city'] = Variable<String>(fromCity);
    map['from_phone'] = Variable<String>(fromPhone);
    map['to_name'] = Variable<String>(toName);
    map['to_city'] = Variable<String>(toCity);
    map['to_phone'] = Variable<String>(toPhone);
    map['actual_paise'] = Variable<int>(actualPaise);
    map['paid_paise'] = Variable<int>(paidPaise);
    map['source'] = Variable<String>(source);
    map['account'] = Variable<String>(account);
    map['payment_method'] = Variable<String>(paymentMethod);
    map['tracking_status'] = Variable<String>(trackingStatus);
    if (!nullToAbsent || awb != null) {
      map['awb'] = Variable<String>(awb);
    }
    if (!nullToAbsent || weightGrams != null) {
      map['weight_grams'] = Variable<int>(weightGrams);
    }
    map['remarks'] = Variable<String>(remarks);
    if (!nullToAbsent || commissionRateBp != null) {
      map['commission_rate_bp'] = Variable<int>(commissionRateBp);
    }
    map['kind'] = Variable<String>(kind);
    map['quantity'] = Variable<int>(quantity);
    if (!nullToAbsent || trackingId != null) {
      map['tracking_id'] = Variable<String>(trackingId);
    }
    map['actual_known'] = Variable<bool>(actualKnown);
    map['booking_date'] = Variable<DateTime>(bookingDate);
    map['submitted_at'] = Variable<DateTime>(submittedAt);
    return map;
  }

  BillsTableCompanion toCompanion(bool nullToAbsent) {
    return BillsTableCompanion(
      id: Value(id),
      billNo: Value(billNo),
      customerId: Value(customerId),
      fromName: Value(fromName),
      fromCity: Value(fromCity),
      fromPhone: Value(fromPhone),
      toName: Value(toName),
      toCity: Value(toCity),
      toPhone: Value(toPhone),
      actualPaise: Value(actualPaise),
      paidPaise: Value(paidPaise),
      source: Value(source),
      account: Value(account),
      paymentMethod: Value(paymentMethod),
      trackingStatus: Value(trackingStatus),
      awb: awb == null && nullToAbsent ? const Value.absent() : Value(awb),
      weightGrams: weightGrams == null && nullToAbsent
          ? const Value.absent()
          : Value(weightGrams),
      remarks: Value(remarks),
      commissionRateBp: commissionRateBp == null && nullToAbsent
          ? const Value.absent()
          : Value(commissionRateBp),
      kind: Value(kind),
      quantity: Value(quantity),
      trackingId: trackingId == null && nullToAbsent
          ? const Value.absent()
          : Value(trackingId),
      actualKnown: Value(actualKnown),
      bookingDate: Value(bookingDate),
      submittedAt: Value(submittedAt),
    );
  }

  factory BillRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BillRow(
      id: serializer.fromJson<String>(json['id']),
      billNo: serializer.fromJson<String>(json['billNo']),
      customerId: serializer.fromJson<String>(json['customerId']),
      fromName: serializer.fromJson<String>(json['fromName']),
      fromCity: serializer.fromJson<String>(json['fromCity']),
      fromPhone: serializer.fromJson<String>(json['fromPhone']),
      toName: serializer.fromJson<String>(json['toName']),
      toCity: serializer.fromJson<String>(json['toCity']),
      toPhone: serializer.fromJson<String>(json['toPhone']),
      actualPaise: serializer.fromJson<int>(json['actualPaise']),
      paidPaise: serializer.fromJson<int>(json['paidPaise']),
      source: serializer.fromJson<String>(json['source']),
      account: serializer.fromJson<String>(json['account']),
      paymentMethod: serializer.fromJson<String>(json['paymentMethod']),
      trackingStatus: serializer.fromJson<String>(json['trackingStatus']),
      awb: serializer.fromJson<String?>(json['awb']),
      weightGrams: serializer.fromJson<int?>(json['weightGrams']),
      remarks: serializer.fromJson<String>(json['remarks']),
      commissionRateBp: serializer.fromJson<int?>(json['commissionRateBp']),
      kind: serializer.fromJson<String>(json['kind']),
      quantity: serializer.fromJson<int>(json['quantity']),
      trackingId: serializer.fromJson<String?>(json['trackingId']),
      actualKnown: serializer.fromJson<bool>(json['actualKnown']),
      bookingDate: serializer.fromJson<DateTime>(json['bookingDate']),
      submittedAt: serializer.fromJson<DateTime>(json['submittedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'billNo': serializer.toJson<String>(billNo),
      'customerId': serializer.toJson<String>(customerId),
      'fromName': serializer.toJson<String>(fromName),
      'fromCity': serializer.toJson<String>(fromCity),
      'fromPhone': serializer.toJson<String>(fromPhone),
      'toName': serializer.toJson<String>(toName),
      'toCity': serializer.toJson<String>(toCity),
      'toPhone': serializer.toJson<String>(toPhone),
      'actualPaise': serializer.toJson<int>(actualPaise),
      'paidPaise': serializer.toJson<int>(paidPaise),
      'source': serializer.toJson<String>(source),
      'account': serializer.toJson<String>(account),
      'paymentMethod': serializer.toJson<String>(paymentMethod),
      'trackingStatus': serializer.toJson<String>(trackingStatus),
      'awb': serializer.toJson<String?>(awb),
      'weightGrams': serializer.toJson<int?>(weightGrams),
      'remarks': serializer.toJson<String>(remarks),
      'commissionRateBp': serializer.toJson<int?>(commissionRateBp),
      'kind': serializer.toJson<String>(kind),
      'quantity': serializer.toJson<int>(quantity),
      'trackingId': serializer.toJson<String?>(trackingId),
      'actualKnown': serializer.toJson<bool>(actualKnown),
      'bookingDate': serializer.toJson<DateTime>(bookingDate),
      'submittedAt': serializer.toJson<DateTime>(submittedAt),
    };
  }

  BillRow copyWith({
    String? id,
    String? billNo,
    String? customerId,
    String? fromName,
    String? fromCity,
    String? fromPhone,
    String? toName,
    String? toCity,
    String? toPhone,
    int? actualPaise,
    int? paidPaise,
    String? source,
    String? account,
    String? paymentMethod,
    String? trackingStatus,
    Value<String?> awb = const Value.absent(),
    Value<int?> weightGrams = const Value.absent(),
    String? remarks,
    Value<int?> commissionRateBp = const Value.absent(),
    String? kind,
    int? quantity,
    Value<String?> trackingId = const Value.absent(),
    bool? actualKnown,
    DateTime? bookingDate,
    DateTime? submittedAt,
  }) => BillRow(
    id: id ?? this.id,
    billNo: billNo ?? this.billNo,
    customerId: customerId ?? this.customerId,
    fromName: fromName ?? this.fromName,
    fromCity: fromCity ?? this.fromCity,
    fromPhone: fromPhone ?? this.fromPhone,
    toName: toName ?? this.toName,
    toCity: toCity ?? this.toCity,
    toPhone: toPhone ?? this.toPhone,
    actualPaise: actualPaise ?? this.actualPaise,
    paidPaise: paidPaise ?? this.paidPaise,
    source: source ?? this.source,
    account: account ?? this.account,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    trackingStatus: trackingStatus ?? this.trackingStatus,
    awb: awb.present ? awb.value : this.awb,
    weightGrams: weightGrams.present ? weightGrams.value : this.weightGrams,
    remarks: remarks ?? this.remarks,
    commissionRateBp: commissionRateBp.present
        ? commissionRateBp.value
        : this.commissionRateBp,
    kind: kind ?? this.kind,
    quantity: quantity ?? this.quantity,
    trackingId: trackingId.present ? trackingId.value : this.trackingId,
    actualKnown: actualKnown ?? this.actualKnown,
    bookingDate: bookingDate ?? this.bookingDate,
    submittedAt: submittedAt ?? this.submittedAt,
  );
  BillRow copyWithCompanion(BillsTableCompanion data) {
    return BillRow(
      id: data.id.present ? data.id.value : this.id,
      billNo: data.billNo.present ? data.billNo.value : this.billNo,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      fromName: data.fromName.present ? data.fromName.value : this.fromName,
      fromCity: data.fromCity.present ? data.fromCity.value : this.fromCity,
      fromPhone: data.fromPhone.present ? data.fromPhone.value : this.fromPhone,
      toName: data.toName.present ? data.toName.value : this.toName,
      toCity: data.toCity.present ? data.toCity.value : this.toCity,
      toPhone: data.toPhone.present ? data.toPhone.value : this.toPhone,
      actualPaise: data.actualPaise.present
          ? data.actualPaise.value
          : this.actualPaise,
      paidPaise: data.paidPaise.present ? data.paidPaise.value : this.paidPaise,
      source: data.source.present ? data.source.value : this.source,
      account: data.account.present ? data.account.value : this.account,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
      trackingStatus: data.trackingStatus.present
          ? data.trackingStatus.value
          : this.trackingStatus,
      awb: data.awb.present ? data.awb.value : this.awb,
      weightGrams: data.weightGrams.present
          ? data.weightGrams.value
          : this.weightGrams,
      remarks: data.remarks.present ? data.remarks.value : this.remarks,
      commissionRateBp: data.commissionRateBp.present
          ? data.commissionRateBp.value
          : this.commissionRateBp,
      kind: data.kind.present ? data.kind.value : this.kind,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      trackingId: data.trackingId.present
          ? data.trackingId.value
          : this.trackingId,
      actualKnown: data.actualKnown.present
          ? data.actualKnown.value
          : this.actualKnown,
      bookingDate: data.bookingDate.present
          ? data.bookingDate.value
          : this.bookingDate,
      submittedAt: data.submittedAt.present
          ? data.submittedAt.value
          : this.submittedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BillRow(')
          ..write('id: $id, ')
          ..write('billNo: $billNo, ')
          ..write('customerId: $customerId, ')
          ..write('fromName: $fromName, ')
          ..write('fromCity: $fromCity, ')
          ..write('fromPhone: $fromPhone, ')
          ..write('toName: $toName, ')
          ..write('toCity: $toCity, ')
          ..write('toPhone: $toPhone, ')
          ..write('actualPaise: $actualPaise, ')
          ..write('paidPaise: $paidPaise, ')
          ..write('source: $source, ')
          ..write('account: $account, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('trackingStatus: $trackingStatus, ')
          ..write('awb: $awb, ')
          ..write('weightGrams: $weightGrams, ')
          ..write('remarks: $remarks, ')
          ..write('commissionRateBp: $commissionRateBp, ')
          ..write('kind: $kind, ')
          ..write('quantity: $quantity, ')
          ..write('trackingId: $trackingId, ')
          ..write('actualKnown: $actualKnown, ')
          ..write('bookingDate: $bookingDate, ')
          ..write('submittedAt: $submittedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    billNo,
    customerId,
    fromName,
    fromCity,
    fromPhone,
    toName,
    toCity,
    toPhone,
    actualPaise,
    paidPaise,
    source,
    account,
    paymentMethod,
    trackingStatus,
    awb,
    weightGrams,
    remarks,
    commissionRateBp,
    kind,
    quantity,
    trackingId,
    actualKnown,
    bookingDate,
    submittedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BillRow &&
          other.id == this.id &&
          other.billNo == this.billNo &&
          other.customerId == this.customerId &&
          other.fromName == this.fromName &&
          other.fromCity == this.fromCity &&
          other.fromPhone == this.fromPhone &&
          other.toName == this.toName &&
          other.toCity == this.toCity &&
          other.toPhone == this.toPhone &&
          other.actualPaise == this.actualPaise &&
          other.paidPaise == this.paidPaise &&
          other.source == this.source &&
          other.account == this.account &&
          other.paymentMethod == this.paymentMethod &&
          other.trackingStatus == this.trackingStatus &&
          other.awb == this.awb &&
          other.weightGrams == this.weightGrams &&
          other.remarks == this.remarks &&
          other.commissionRateBp == this.commissionRateBp &&
          other.kind == this.kind &&
          other.quantity == this.quantity &&
          other.trackingId == this.trackingId &&
          other.actualKnown == this.actualKnown &&
          other.bookingDate == this.bookingDate &&
          other.submittedAt == this.submittedAt);
}

class BillsTableCompanion extends UpdateCompanion<BillRow> {
  final Value<String> id;
  final Value<String> billNo;
  final Value<String> customerId;
  final Value<String> fromName;
  final Value<String> fromCity;
  final Value<String> fromPhone;
  final Value<String> toName;
  final Value<String> toCity;
  final Value<String> toPhone;
  final Value<int> actualPaise;
  final Value<int> paidPaise;
  final Value<String> source;
  final Value<String> account;
  final Value<String> paymentMethod;
  final Value<String> trackingStatus;
  final Value<String?> awb;
  final Value<int?> weightGrams;
  final Value<String> remarks;
  final Value<int?> commissionRateBp;
  final Value<String> kind;
  final Value<int> quantity;
  final Value<String?> trackingId;
  final Value<bool> actualKnown;
  final Value<DateTime> bookingDate;
  final Value<DateTime> submittedAt;
  final Value<int> rowid;
  const BillsTableCompanion({
    this.id = const Value.absent(),
    this.billNo = const Value.absent(),
    this.customerId = const Value.absent(),
    this.fromName = const Value.absent(),
    this.fromCity = const Value.absent(),
    this.fromPhone = const Value.absent(),
    this.toName = const Value.absent(),
    this.toCity = const Value.absent(),
    this.toPhone = const Value.absent(),
    this.actualPaise = const Value.absent(),
    this.paidPaise = const Value.absent(),
    this.source = const Value.absent(),
    this.account = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.trackingStatus = const Value.absent(),
    this.awb = const Value.absent(),
    this.weightGrams = const Value.absent(),
    this.remarks = const Value.absent(),
    this.commissionRateBp = const Value.absent(),
    this.kind = const Value.absent(),
    this.quantity = const Value.absent(),
    this.trackingId = const Value.absent(),
    this.actualKnown = const Value.absent(),
    this.bookingDate = const Value.absent(),
    this.submittedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BillsTableCompanion.insert({
    required String id,
    required String billNo,
    required String customerId,
    required String fromName,
    required String fromCity,
    required String fromPhone,
    required String toName,
    required String toCity,
    required String toPhone,
    required int actualPaise,
    required int paidPaise,
    required String source,
    required String account,
    required String paymentMethod,
    required String trackingStatus,
    this.awb = const Value.absent(),
    this.weightGrams = const Value.absent(),
    required String remarks,
    this.commissionRateBp = const Value.absent(),
    this.kind = const Value.absent(),
    this.quantity = const Value.absent(),
    this.trackingId = const Value.absent(),
    this.actualKnown = const Value.absent(),
    required DateTime bookingDate,
    required DateTime submittedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       billNo = Value(billNo),
       customerId = Value(customerId),
       fromName = Value(fromName),
       fromCity = Value(fromCity),
       fromPhone = Value(fromPhone),
       toName = Value(toName),
       toCity = Value(toCity),
       toPhone = Value(toPhone),
       actualPaise = Value(actualPaise),
       paidPaise = Value(paidPaise),
       source = Value(source),
       account = Value(account),
       paymentMethod = Value(paymentMethod),
       trackingStatus = Value(trackingStatus),
       remarks = Value(remarks),
       bookingDate = Value(bookingDate),
       submittedAt = Value(submittedAt);
  static Insertable<BillRow> custom({
    Expression<String>? id,
    Expression<String>? billNo,
    Expression<String>? customerId,
    Expression<String>? fromName,
    Expression<String>? fromCity,
    Expression<String>? fromPhone,
    Expression<String>? toName,
    Expression<String>? toCity,
    Expression<String>? toPhone,
    Expression<int>? actualPaise,
    Expression<int>? paidPaise,
    Expression<String>? source,
    Expression<String>? account,
    Expression<String>? paymentMethod,
    Expression<String>? trackingStatus,
    Expression<String>? awb,
    Expression<int>? weightGrams,
    Expression<String>? remarks,
    Expression<int>? commissionRateBp,
    Expression<String>? kind,
    Expression<int>? quantity,
    Expression<String>? trackingId,
    Expression<bool>? actualKnown,
    Expression<DateTime>? bookingDate,
    Expression<DateTime>? submittedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (billNo != null) 'bill_no': billNo,
      if (customerId != null) 'customer_id': customerId,
      if (fromName != null) 'from_name': fromName,
      if (fromCity != null) 'from_city': fromCity,
      if (fromPhone != null) 'from_phone': fromPhone,
      if (toName != null) 'to_name': toName,
      if (toCity != null) 'to_city': toCity,
      if (toPhone != null) 'to_phone': toPhone,
      if (actualPaise != null) 'actual_paise': actualPaise,
      if (paidPaise != null) 'paid_paise': paidPaise,
      if (source != null) 'source': source,
      if (account != null) 'account': account,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (trackingStatus != null) 'tracking_status': trackingStatus,
      if (awb != null) 'awb': awb,
      if (weightGrams != null) 'weight_grams': weightGrams,
      if (remarks != null) 'remarks': remarks,
      if (commissionRateBp != null) 'commission_rate_bp': commissionRateBp,
      if (kind != null) 'kind': kind,
      if (quantity != null) 'quantity': quantity,
      if (trackingId != null) 'tracking_id': trackingId,
      if (actualKnown != null) 'actual_known': actualKnown,
      if (bookingDate != null) 'booking_date': bookingDate,
      if (submittedAt != null) 'submitted_at': submittedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BillsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? billNo,
    Value<String>? customerId,
    Value<String>? fromName,
    Value<String>? fromCity,
    Value<String>? fromPhone,
    Value<String>? toName,
    Value<String>? toCity,
    Value<String>? toPhone,
    Value<int>? actualPaise,
    Value<int>? paidPaise,
    Value<String>? source,
    Value<String>? account,
    Value<String>? paymentMethod,
    Value<String>? trackingStatus,
    Value<String?>? awb,
    Value<int?>? weightGrams,
    Value<String>? remarks,
    Value<int?>? commissionRateBp,
    Value<String>? kind,
    Value<int>? quantity,
    Value<String?>? trackingId,
    Value<bool>? actualKnown,
    Value<DateTime>? bookingDate,
    Value<DateTime>? submittedAt,
    Value<int>? rowid,
  }) {
    return BillsTableCompanion(
      id: id ?? this.id,
      billNo: billNo ?? this.billNo,
      customerId: customerId ?? this.customerId,
      fromName: fromName ?? this.fromName,
      fromCity: fromCity ?? this.fromCity,
      fromPhone: fromPhone ?? this.fromPhone,
      toName: toName ?? this.toName,
      toCity: toCity ?? this.toCity,
      toPhone: toPhone ?? this.toPhone,
      actualPaise: actualPaise ?? this.actualPaise,
      paidPaise: paidPaise ?? this.paidPaise,
      source: source ?? this.source,
      account: account ?? this.account,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      trackingStatus: trackingStatus ?? this.trackingStatus,
      awb: awb ?? this.awb,
      weightGrams: weightGrams ?? this.weightGrams,
      remarks: remarks ?? this.remarks,
      commissionRateBp: commissionRateBp ?? this.commissionRateBp,
      kind: kind ?? this.kind,
      quantity: quantity ?? this.quantity,
      trackingId: trackingId ?? this.trackingId,
      actualKnown: actualKnown ?? this.actualKnown,
      bookingDate: bookingDate ?? this.bookingDate,
      submittedAt: submittedAt ?? this.submittedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (billNo.present) {
      map['bill_no'] = Variable<String>(billNo.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (fromName.present) {
      map['from_name'] = Variable<String>(fromName.value);
    }
    if (fromCity.present) {
      map['from_city'] = Variable<String>(fromCity.value);
    }
    if (fromPhone.present) {
      map['from_phone'] = Variable<String>(fromPhone.value);
    }
    if (toName.present) {
      map['to_name'] = Variable<String>(toName.value);
    }
    if (toCity.present) {
      map['to_city'] = Variable<String>(toCity.value);
    }
    if (toPhone.present) {
      map['to_phone'] = Variable<String>(toPhone.value);
    }
    if (actualPaise.present) {
      map['actual_paise'] = Variable<int>(actualPaise.value);
    }
    if (paidPaise.present) {
      map['paid_paise'] = Variable<int>(paidPaise.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (account.present) {
      map['account'] = Variable<String>(account.value);
    }
    if (paymentMethod.present) {
      map['payment_method'] = Variable<String>(paymentMethod.value);
    }
    if (trackingStatus.present) {
      map['tracking_status'] = Variable<String>(trackingStatus.value);
    }
    if (awb.present) {
      map['awb'] = Variable<String>(awb.value);
    }
    if (weightGrams.present) {
      map['weight_grams'] = Variable<int>(weightGrams.value);
    }
    if (remarks.present) {
      map['remarks'] = Variable<String>(remarks.value);
    }
    if (commissionRateBp.present) {
      map['commission_rate_bp'] = Variable<int>(commissionRateBp.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (trackingId.present) {
      map['tracking_id'] = Variable<String>(trackingId.value);
    }
    if (actualKnown.present) {
      map['actual_known'] = Variable<bool>(actualKnown.value);
    }
    if (bookingDate.present) {
      map['booking_date'] = Variable<DateTime>(bookingDate.value);
    }
    if (submittedAt.present) {
      map['submitted_at'] = Variable<DateTime>(submittedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillsTableCompanion(')
          ..write('id: $id, ')
          ..write('billNo: $billNo, ')
          ..write('customerId: $customerId, ')
          ..write('fromName: $fromName, ')
          ..write('fromCity: $fromCity, ')
          ..write('fromPhone: $fromPhone, ')
          ..write('toName: $toName, ')
          ..write('toCity: $toCity, ')
          ..write('toPhone: $toPhone, ')
          ..write('actualPaise: $actualPaise, ')
          ..write('paidPaise: $paidPaise, ')
          ..write('source: $source, ')
          ..write('account: $account, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('trackingStatus: $trackingStatus, ')
          ..write('awb: $awb, ')
          ..write('weightGrams: $weightGrams, ')
          ..write('remarks: $remarks, ')
          ..write('commissionRateBp: $commissionRateBp, ')
          ..write('kind: $kind, ')
          ..write('quantity: $quantity, ')
          ..write('trackingId: $trackingId, ')
          ..write('actualKnown: $actualKnown, ')
          ..write('bookingDate: $bookingDate, ')
          ..write('submittedAt: $submittedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BillPaymentsTableTable extends BillPaymentsTable
    with TableInfo<$BillPaymentsTableTable, BillPaymentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillPaymentsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _billIdMeta = const VerificationMeta('billId');
  @override
  late final GeneratedColumn<String> billId = GeneratedColumn<String>(
    'bill_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paidAtMeta = const VerificationMeta('paidAt');
  @override
  late final GeneratedColumn<DateTime> paidAt = GeneratedColumn<DateTime>(
    'paid_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    billId,
    amountPaise,
    method,
    paidAt,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bill_payments_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<BillPaymentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('bill_id')) {
      context.handle(
        _billIdMeta,
        billId.isAcceptableOrUnknown(data['bill_id']!, _billIdMeta),
      );
    } else if (isInserting) {
      context.missing(_billIdMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('paid_at')) {
      context.handle(
        _paidAtMeta,
        paidAt.isAcceptableOrUnknown(data['paid_at']!, _paidAtMeta),
      );
    } else if (isInserting) {
      context.missing(_paidAtMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BillPaymentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BillPaymentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      billId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bill_id'],
      )!,
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      paidAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paid_at'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
    );
  }

  @override
  $BillPaymentsTableTable createAlias(String alias) {
    return $BillPaymentsTableTable(attachedDatabase, alias);
  }
}

class BillPaymentRow extends DataClass implements Insertable<BillPaymentRow> {
  final String id;
  final String billId;
  final int amountPaise;
  final String method;
  final DateTime paidAt;
  final String note;
  const BillPaymentRow({
    required this.id,
    required this.billId,
    required this.amountPaise,
    required this.method,
    required this.paidAt,
    required this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['bill_id'] = Variable<String>(billId);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['method'] = Variable<String>(method);
    map['paid_at'] = Variable<DateTime>(paidAt);
    map['note'] = Variable<String>(note);
    return map;
  }

  BillPaymentsTableCompanion toCompanion(bool nullToAbsent) {
    return BillPaymentsTableCompanion(
      id: Value(id),
      billId: Value(billId),
      amountPaise: Value(amountPaise),
      method: Value(method),
      paidAt: Value(paidAt),
      note: Value(note),
    );
  }

  factory BillPaymentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BillPaymentRow(
      id: serializer.fromJson<String>(json['id']),
      billId: serializer.fromJson<String>(json['billId']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      method: serializer.fromJson<String>(json['method']),
      paidAt: serializer.fromJson<DateTime>(json['paidAt']),
      note: serializer.fromJson<String>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'billId': serializer.toJson<String>(billId),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'method': serializer.toJson<String>(method),
      'paidAt': serializer.toJson<DateTime>(paidAt),
      'note': serializer.toJson<String>(note),
    };
  }

  BillPaymentRow copyWith({
    String? id,
    String? billId,
    int? amountPaise,
    String? method,
    DateTime? paidAt,
    String? note,
  }) => BillPaymentRow(
    id: id ?? this.id,
    billId: billId ?? this.billId,
    amountPaise: amountPaise ?? this.amountPaise,
    method: method ?? this.method,
    paidAt: paidAt ?? this.paidAt,
    note: note ?? this.note,
  );
  BillPaymentRow copyWithCompanion(BillPaymentsTableCompanion data) {
    return BillPaymentRow(
      id: data.id.present ? data.id.value : this.id,
      billId: data.billId.present ? data.billId.value : this.billId,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
      method: data.method.present ? data.method.value : this.method,
      paidAt: data.paidAt.present ? data.paidAt.value : this.paidAt,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BillPaymentRow(')
          ..write('id: $id, ')
          ..write('billId: $billId, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('method: $method, ')
          ..write('paidAt: $paidAt, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, billId, amountPaise, method, paidAt, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BillPaymentRow &&
          other.id == this.id &&
          other.billId == this.billId &&
          other.amountPaise == this.amountPaise &&
          other.method == this.method &&
          other.paidAt == this.paidAt &&
          other.note == this.note);
}

class BillPaymentsTableCompanion extends UpdateCompanion<BillPaymentRow> {
  final Value<String> id;
  final Value<String> billId;
  final Value<int> amountPaise;
  final Value<String> method;
  final Value<DateTime> paidAt;
  final Value<String> note;
  final Value<int> rowid;
  const BillPaymentsTableCompanion({
    this.id = const Value.absent(),
    this.billId = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.method = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BillPaymentsTableCompanion.insert({
    required String id,
    required String billId,
    required int amountPaise,
    required String method,
    required DateTime paidAt,
    required String note,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       billId = Value(billId),
       amountPaise = Value(amountPaise),
       method = Value(method),
       paidAt = Value(paidAt),
       note = Value(note);
  static Insertable<BillPaymentRow> custom({
    Expression<String>? id,
    Expression<String>? billId,
    Expression<int>? amountPaise,
    Expression<String>? method,
    Expression<DateTime>? paidAt,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (billId != null) 'bill_id': billId,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (method != null) 'method': method,
      if (paidAt != null) 'paid_at': paidAt,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BillPaymentsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? billId,
    Value<int>? amountPaise,
    Value<String>? method,
    Value<DateTime>? paidAt,
    Value<String>? note,
    Value<int>? rowid,
  }) {
    return BillPaymentsTableCompanion(
      id: id ?? this.id,
      billId: billId ?? this.billId,
      amountPaise: amountPaise ?? this.amountPaise,
      method: method ?? this.method,
      paidAt: paidAt ?? this.paidAt,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (billId.present) {
      map['bill_id'] = Variable<String>(billId.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (paidAt.present) {
      map['paid_at'] = Variable<DateTime>(paidAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillPaymentsTableCompanion(')
          ..write('id: $id, ')
          ..write('billId: $billId, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('method: $method, ')
          ..write('paidAt: $paidAt, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BulkDocumentsTableTable extends BulkDocumentsTable
    with TableInfo<$BulkDocumentsTableTable, BulkDocumentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BulkDocumentsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _billIdMeta = const VerificationMeta('billId');
  @override
  late final GeneratedColumn<String> billId = GeneratedColumn<String>(
    'bill_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toNameMeta = const VerificationMeta('toName');
  @override
  late final GeneratedColumn<String> toName = GeneratedColumn<String>(
    'to_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toCityMeta = const VerificationMeta('toCity');
  @override
  late final GeneratedColumn<String> toCity = GeneratedColumn<String>(
    'to_city',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toPhoneMeta = const VerificationMeta(
    'toPhone',
  );
  @override
  late final GeneratedColumn<String> toPhone = GeneratedColumn<String>(
    'to_phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toPincodeMeta = const VerificationMeta(
    'toPincode',
  );
  @override
  late final GeneratedColumn<String> toPincode = GeneratedColumn<String>(
    'to_pincode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toAddressMeta = const VerificationMeta(
    'toAddress',
  );
  @override
  late final GeneratedColumn<String> toAddress = GeneratedColumn<String>(
    'to_address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackingIdMeta = const VerificationMeta(
    'trackingId',
  );
  @override
  late final GeneratedColumn<String> trackingId = GeneratedColumn<String>(
    'tracking_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    billId,
    toName,
    toCity,
    toPhone,
    toPincode,
    toAddress,
    trackingId,
    status,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bulk_documents_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<BulkDocumentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('bill_id')) {
      context.handle(
        _billIdMeta,
        billId.isAcceptableOrUnknown(data['bill_id']!, _billIdMeta),
      );
    } else if (isInserting) {
      context.missing(_billIdMeta);
    }
    if (data.containsKey('to_name')) {
      context.handle(
        _toNameMeta,
        toName.isAcceptableOrUnknown(data['to_name']!, _toNameMeta),
      );
    } else if (isInserting) {
      context.missing(_toNameMeta);
    }
    if (data.containsKey('to_city')) {
      context.handle(
        _toCityMeta,
        toCity.isAcceptableOrUnknown(data['to_city']!, _toCityMeta),
      );
    } else if (isInserting) {
      context.missing(_toCityMeta);
    }
    if (data.containsKey('to_phone')) {
      context.handle(
        _toPhoneMeta,
        toPhone.isAcceptableOrUnknown(data['to_phone']!, _toPhoneMeta),
      );
    } else if (isInserting) {
      context.missing(_toPhoneMeta);
    }
    if (data.containsKey('to_pincode')) {
      context.handle(
        _toPincodeMeta,
        toPincode.isAcceptableOrUnknown(data['to_pincode']!, _toPincodeMeta),
      );
    } else if (isInserting) {
      context.missing(_toPincodeMeta);
    }
    if (data.containsKey('to_address')) {
      context.handle(
        _toAddressMeta,
        toAddress.isAcceptableOrUnknown(data['to_address']!, _toAddressMeta),
      );
    } else if (isInserting) {
      context.missing(_toAddressMeta);
    }
    if (data.containsKey('tracking_id')) {
      context.handle(
        _trackingIdMeta,
        trackingId.isAcceptableOrUnknown(data['tracking_id']!, _trackingIdMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BulkDocumentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BulkDocumentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      billId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bill_id'],
      )!,
      toName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_name'],
      )!,
      toCity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_city'],
      )!,
      toPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_phone'],
      )!,
      toPincode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_pincode'],
      )!,
      toAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_address'],
      )!,
      trackingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tracking_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $BulkDocumentsTableTable createAlias(String alias) {
    return $BulkDocumentsTableTable(attachedDatabase, alias);
  }
}

class BulkDocumentRow extends DataClass implements Insertable<BulkDocumentRow> {
  final String id;
  final String billId;
  final String toName;
  final String toCity;
  final String toPhone;
  final String toPincode;
  final String toAddress;
  final String? trackingId;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  const BulkDocumentRow({
    required this.id,
    required this.billId,
    required this.toName,
    required this.toCity,
    required this.toPhone,
    required this.toPincode,
    required this.toAddress,
    this.trackingId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['bill_id'] = Variable<String>(billId);
    map['to_name'] = Variable<String>(toName);
    map['to_city'] = Variable<String>(toCity);
    map['to_phone'] = Variable<String>(toPhone);
    map['to_pincode'] = Variable<String>(toPincode);
    map['to_address'] = Variable<String>(toAddress);
    if (!nullToAbsent || trackingId != null) {
      map['tracking_id'] = Variable<String>(trackingId);
    }
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  BulkDocumentsTableCompanion toCompanion(bool nullToAbsent) {
    return BulkDocumentsTableCompanion(
      id: Value(id),
      billId: Value(billId),
      toName: Value(toName),
      toCity: Value(toCity),
      toPhone: Value(toPhone),
      toPincode: Value(toPincode),
      toAddress: Value(toAddress),
      trackingId: trackingId == null && nullToAbsent
          ? const Value.absent()
          : Value(trackingId),
      status: Value(status),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory BulkDocumentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BulkDocumentRow(
      id: serializer.fromJson<String>(json['id']),
      billId: serializer.fromJson<String>(json['billId']),
      toName: serializer.fromJson<String>(json['toName']),
      toCity: serializer.fromJson<String>(json['toCity']),
      toPhone: serializer.fromJson<String>(json['toPhone']),
      toPincode: serializer.fromJson<String>(json['toPincode']),
      toAddress: serializer.fromJson<String>(json['toAddress']),
      trackingId: serializer.fromJson<String?>(json['trackingId']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'billId': serializer.toJson<String>(billId),
      'toName': serializer.toJson<String>(toName),
      'toCity': serializer.toJson<String>(toCity),
      'toPhone': serializer.toJson<String>(toPhone),
      'toPincode': serializer.toJson<String>(toPincode),
      'toAddress': serializer.toJson<String>(toAddress),
      'trackingId': serializer.toJson<String?>(trackingId),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  BulkDocumentRow copyWith({
    String? id,
    String? billId,
    String? toName,
    String? toCity,
    String? toPhone,
    String? toPincode,
    String? toAddress,
    Value<String?> trackingId = const Value.absent(),
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => BulkDocumentRow(
    id: id ?? this.id,
    billId: billId ?? this.billId,
    toName: toName ?? this.toName,
    toCity: toCity ?? this.toCity,
    toPhone: toPhone ?? this.toPhone,
    toPincode: toPincode ?? this.toPincode,
    toAddress: toAddress ?? this.toAddress,
    trackingId: trackingId.present ? trackingId.value : this.trackingId,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BulkDocumentRow copyWithCompanion(BulkDocumentsTableCompanion data) {
    return BulkDocumentRow(
      id: data.id.present ? data.id.value : this.id,
      billId: data.billId.present ? data.billId.value : this.billId,
      toName: data.toName.present ? data.toName.value : this.toName,
      toCity: data.toCity.present ? data.toCity.value : this.toCity,
      toPhone: data.toPhone.present ? data.toPhone.value : this.toPhone,
      toPincode: data.toPincode.present ? data.toPincode.value : this.toPincode,
      toAddress: data.toAddress.present ? data.toAddress.value : this.toAddress,
      trackingId: data.trackingId.present
          ? data.trackingId.value
          : this.trackingId,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BulkDocumentRow(')
          ..write('id: $id, ')
          ..write('billId: $billId, ')
          ..write('toName: $toName, ')
          ..write('toCity: $toCity, ')
          ..write('toPhone: $toPhone, ')
          ..write('toPincode: $toPincode, ')
          ..write('toAddress: $toAddress, ')
          ..write('trackingId: $trackingId, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    billId,
    toName,
    toCity,
    toPhone,
    toPincode,
    toAddress,
    trackingId,
    status,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BulkDocumentRow &&
          other.id == this.id &&
          other.billId == this.billId &&
          other.toName == this.toName &&
          other.toCity == this.toCity &&
          other.toPhone == this.toPhone &&
          other.toPincode == this.toPincode &&
          other.toAddress == this.toAddress &&
          other.trackingId == this.trackingId &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BulkDocumentsTableCompanion extends UpdateCompanion<BulkDocumentRow> {
  final Value<String> id;
  final Value<String> billId;
  final Value<String> toName;
  final Value<String> toCity;
  final Value<String> toPhone;
  final Value<String> toPincode;
  final Value<String> toAddress;
  final Value<String?> trackingId;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const BulkDocumentsTableCompanion({
    this.id = const Value.absent(),
    this.billId = const Value.absent(),
    this.toName = const Value.absent(),
    this.toCity = const Value.absent(),
    this.toPhone = const Value.absent(),
    this.toPincode = const Value.absent(),
    this.toAddress = const Value.absent(),
    this.trackingId = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BulkDocumentsTableCompanion.insert({
    required String id,
    required String billId,
    required String toName,
    required String toCity,
    required String toPhone,
    required String toPincode,
    required String toAddress,
    this.trackingId = const Value.absent(),
    required String status,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       billId = Value(billId),
       toName = Value(toName),
       toCity = Value(toCity),
       toPhone = Value(toPhone),
       toPincode = Value(toPincode),
       toAddress = Value(toAddress),
       status = Value(status),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<BulkDocumentRow> custom({
    Expression<String>? id,
    Expression<String>? billId,
    Expression<String>? toName,
    Expression<String>? toCity,
    Expression<String>? toPhone,
    Expression<String>? toPincode,
    Expression<String>? toAddress,
    Expression<String>? trackingId,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (billId != null) 'bill_id': billId,
      if (toName != null) 'to_name': toName,
      if (toCity != null) 'to_city': toCity,
      if (toPhone != null) 'to_phone': toPhone,
      if (toPincode != null) 'to_pincode': toPincode,
      if (toAddress != null) 'to_address': toAddress,
      if (trackingId != null) 'tracking_id': trackingId,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BulkDocumentsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? billId,
    Value<String>? toName,
    Value<String>? toCity,
    Value<String>? toPhone,
    Value<String>? toPincode,
    Value<String>? toAddress,
    Value<String?>? trackingId,
    Value<String>? status,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return BulkDocumentsTableCompanion(
      id: id ?? this.id,
      billId: billId ?? this.billId,
      toName: toName ?? this.toName,
      toCity: toCity ?? this.toCity,
      toPhone: toPhone ?? this.toPhone,
      toPincode: toPincode ?? this.toPincode,
      toAddress: toAddress ?? this.toAddress,
      trackingId: trackingId ?? this.trackingId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (billId.present) {
      map['bill_id'] = Variable<String>(billId.value);
    }
    if (toName.present) {
      map['to_name'] = Variable<String>(toName.value);
    }
    if (toCity.present) {
      map['to_city'] = Variable<String>(toCity.value);
    }
    if (toPhone.present) {
      map['to_phone'] = Variable<String>(toPhone.value);
    }
    if (toPincode.present) {
      map['to_pincode'] = Variable<String>(toPincode.value);
    }
    if (toAddress.present) {
      map['to_address'] = Variable<String>(toAddress.value);
    }
    if (trackingId.present) {
      map['tracking_id'] = Variable<String>(trackingId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BulkDocumentsTableCompanion(')
          ..write('id: $id, ')
          ..write('billId: $billId, ')
          ..write('toName: $toName, ')
          ..write('toCity: $toCity, ')
          ..write('toPhone: $toPhone, ')
          ..write('toPincode: $toPincode, ')
          ..write('toAddress: $toAddress, ')
          ..write('trackingId: $trackingId, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomersTableTable extends CustomersTable
    with TableInfo<$CustomersTableTable, CustomerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomersTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
    'city',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountMeta = const VerificationMeta(
    'account',
  );
  @override
  late final GeneratedColumn<String> account = GeneratedColumn<String>(
    'account',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outstandingPaiseMeta = const VerificationMeta(
    'outstandingPaise',
  );
  @override
  late final GeneratedColumn<int> outstandingPaise = GeneratedColumn<int>(
    'outstanding_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _billCountMeta = const VerificationMeta(
    'billCount',
  );
  @override
  late final GeneratedColumn<int> billCount = GeneratedColumn<int>(
    'bill_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastBookingMeta = const VerificationMeta(
    'lastBooking',
  );
  @override
  late final GeneratedColumn<DateTime> lastBooking = GeneratedColumn<DateTime>(
    'last_booking',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    phone,
    city,
    account,
    outstandingPaise,
    billCount,
    lastBooking,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customers_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    } else if (isInserting) {
      context.missing(_phoneMeta);
    }
    if (data.containsKey('city')) {
      context.handle(
        _cityMeta,
        city.isAcceptableOrUnknown(data['city']!, _cityMeta),
      );
    } else if (isInserting) {
      context.missing(_cityMeta);
    }
    if (data.containsKey('account')) {
      context.handle(
        _accountMeta,
        account.isAcceptableOrUnknown(data['account']!, _accountMeta),
      );
    } else if (isInserting) {
      context.missing(_accountMeta);
    }
    if (data.containsKey('outstanding_paise')) {
      context.handle(
        _outstandingPaiseMeta,
        outstandingPaise.isAcceptableOrUnknown(
          data['outstanding_paise']!,
          _outstandingPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_outstandingPaiseMeta);
    }
    if (data.containsKey('bill_count')) {
      context.handle(
        _billCountMeta,
        billCount.isAcceptableOrUnknown(data['bill_count']!, _billCountMeta),
      );
    } else if (isInserting) {
      context.missing(_billCountMeta);
    }
    if (data.containsKey('last_booking')) {
      context.handle(
        _lastBookingMeta,
        lastBooking.isAcceptableOrUnknown(
          data['last_booking']!,
          _lastBookingMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastBookingMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    } else if (isInserting) {
      context.missing(_notesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      city: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city'],
      )!,
      account: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account'],
      )!,
      outstandingPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}outstanding_paise'],
      )!,
      billCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bill_count'],
      )!,
      lastBooking: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_booking'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
    );
  }

  @override
  $CustomersTableTable createAlias(String alias) {
    return $CustomersTableTable(attachedDatabase, alias);
  }
}

class CustomerRow extends DataClass implements Insertable<CustomerRow> {
  final String id;
  final String name;
  final String phone;
  final String city;
  final String account;
  final int outstandingPaise;
  final int billCount;
  final DateTime lastBooking;
  final String notes;
  const CustomerRow({
    required this.id,
    required this.name,
    required this.phone,
    required this.city,
    required this.account,
    required this.outstandingPaise,
    required this.billCount,
    required this.lastBooking,
    required this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['phone'] = Variable<String>(phone);
    map['city'] = Variable<String>(city);
    map['account'] = Variable<String>(account);
    map['outstanding_paise'] = Variable<int>(outstandingPaise);
    map['bill_count'] = Variable<int>(billCount);
    map['last_booking'] = Variable<DateTime>(lastBooking);
    map['notes'] = Variable<String>(notes);
    return map;
  }

  CustomersTableCompanion toCompanion(bool nullToAbsent) {
    return CustomersTableCompanion(
      id: Value(id),
      name: Value(name),
      phone: Value(phone),
      city: Value(city),
      account: Value(account),
      outstandingPaise: Value(outstandingPaise),
      billCount: Value(billCount),
      lastBooking: Value(lastBooking),
      notes: Value(notes),
    );
  }

  factory CustomerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomerRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String>(json['phone']),
      city: serializer.fromJson<String>(json['city']),
      account: serializer.fromJson<String>(json['account']),
      outstandingPaise: serializer.fromJson<int>(json['outstandingPaise']),
      billCount: serializer.fromJson<int>(json['billCount']),
      lastBooking: serializer.fromJson<DateTime>(json['lastBooking']),
      notes: serializer.fromJson<String>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String>(phone),
      'city': serializer.toJson<String>(city),
      'account': serializer.toJson<String>(account),
      'outstandingPaise': serializer.toJson<int>(outstandingPaise),
      'billCount': serializer.toJson<int>(billCount),
      'lastBooking': serializer.toJson<DateTime>(lastBooking),
      'notes': serializer.toJson<String>(notes),
    };
  }

  CustomerRow copyWith({
    String? id,
    String? name,
    String? phone,
    String? city,
    String? account,
    int? outstandingPaise,
    int? billCount,
    DateTime? lastBooking,
    String? notes,
  }) => CustomerRow(
    id: id ?? this.id,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    city: city ?? this.city,
    account: account ?? this.account,
    outstandingPaise: outstandingPaise ?? this.outstandingPaise,
    billCount: billCount ?? this.billCount,
    lastBooking: lastBooking ?? this.lastBooking,
    notes: notes ?? this.notes,
  );
  CustomerRow copyWithCompanion(CustomersTableCompanion data) {
    return CustomerRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      city: data.city.present ? data.city.value : this.city,
      account: data.account.present ? data.account.value : this.account,
      outstandingPaise: data.outstandingPaise.present
          ? data.outstandingPaise.value
          : this.outstandingPaise,
      billCount: data.billCount.present ? data.billCount.value : this.billCount,
      lastBooking: data.lastBooking.present
          ? data.lastBooking.value
          : this.lastBooking,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomerRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('city: $city, ')
          ..write('account: $account, ')
          ..write('outstandingPaise: $outstandingPaise, ')
          ..write('billCount: $billCount, ')
          ..write('lastBooking: $lastBooking, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    phone,
    city,
    account,
    outstandingPaise,
    billCount,
    lastBooking,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomerRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.city == this.city &&
          other.account == this.account &&
          other.outstandingPaise == this.outstandingPaise &&
          other.billCount == this.billCount &&
          other.lastBooking == this.lastBooking &&
          other.notes == this.notes);
}

class CustomersTableCompanion extends UpdateCompanion<CustomerRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> phone;
  final Value<String> city;
  final Value<String> account;
  final Value<int> outstandingPaise;
  final Value<int> billCount;
  final Value<DateTime> lastBooking;
  final Value<String> notes;
  final Value<int> rowid;
  const CustomersTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.city = const Value.absent(),
    this.account = const Value.absent(),
    this.outstandingPaise = const Value.absent(),
    this.billCount = const Value.absent(),
    this.lastBooking = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomersTableCompanion.insert({
    required String id,
    required String name,
    required String phone,
    required String city,
    required String account,
    required int outstandingPaise,
    required int billCount,
    required DateTime lastBooking,
    required String notes,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       phone = Value(phone),
       city = Value(city),
       account = Value(account),
       outstandingPaise = Value(outstandingPaise),
       billCount = Value(billCount),
       lastBooking = Value(lastBooking),
       notes = Value(notes);
  static Insertable<CustomerRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? city,
    Expression<String>? account,
    Expression<int>? outstandingPaise,
    Expression<int>? billCount,
    Expression<DateTime>? lastBooking,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (city != null) 'city': city,
      if (account != null) 'account': account,
      if (outstandingPaise != null) 'outstanding_paise': outstandingPaise,
      if (billCount != null) 'bill_count': billCount,
      if (lastBooking != null) 'last_booking': lastBooking,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomersTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? phone,
    Value<String>? city,
    Value<String>? account,
    Value<int>? outstandingPaise,
    Value<int>? billCount,
    Value<DateTime>? lastBooking,
    Value<String>? notes,
    Value<int>? rowid,
  }) {
    return CustomersTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      account: account ?? this.account,
      outstandingPaise: outstandingPaise ?? this.outstandingPaise,
      billCount: billCount ?? this.billCount,
      lastBooking: lastBooking ?? this.lastBooking,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (account.present) {
      map['account'] = Variable<String>(account.value);
    }
    if (outstandingPaise.present) {
      map['outstanding_paise'] = Variable<int>(outstandingPaise.value);
    }
    if (billCount.present) {
      map['bill_count'] = Variable<int>(billCount.value);
    }
    if (lastBooking.present) {
      map['last_booking'] = Variable<DateTime>(lastBooking.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomersTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('city: $city, ')
          ..write('account: $account, ')
          ..write('outstandingPaise: $outstandingPaise, ')
          ..write('billCount: $billCount, ')
          ..write('lastBooking: $lastBooking, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpensesTableTable extends ExpensesTable
    with TableInfo<$ExpensesTableTable, ExpenseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _spentAtMeta = const VerificationMeta(
    'spentAt',
  );
  @override
  late final GeneratedColumn<DateTime> spentAt = GeneratedColumn<DateTime>(
    'spent_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    category,
    amountPaise,
    spentAt,
    method,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expenses_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('spent_at')) {
      context.handle(
        _spentAtMeta,
        spentAt.isAcceptableOrUnknown(data['spent_at']!, _spentAtMeta),
      );
    } else if (isInserting) {
      context.missing(_spentAtMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpenseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
      spentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}spent_at'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
    );
  }

  @override
  $ExpensesTableTable createAlias(String alias) {
    return $ExpensesTableTable(attachedDatabase, alias);
  }
}

class ExpenseRow extends DataClass implements Insertable<ExpenseRow> {
  final String id;
  final String category;
  final int amountPaise;
  final DateTime spentAt;
  final String method;
  final String note;
  const ExpenseRow({
    required this.id,
    required this.category,
    required this.amountPaise,
    required this.spentAt,
    required this.method,
    required this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['category'] = Variable<String>(category);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['spent_at'] = Variable<DateTime>(spentAt);
    map['method'] = Variable<String>(method);
    map['note'] = Variable<String>(note);
    return map;
  }

  ExpensesTableCompanion toCompanion(bool nullToAbsent) {
    return ExpensesTableCompanion(
      id: Value(id),
      category: Value(category),
      amountPaise: Value(amountPaise),
      spentAt: Value(spentAt),
      method: Value(method),
      note: Value(note),
    );
  }

  factory ExpenseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseRow(
      id: serializer.fromJson<String>(json['id']),
      category: serializer.fromJson<String>(json['category']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      spentAt: serializer.fromJson<DateTime>(json['spentAt']),
      method: serializer.fromJson<String>(json['method']),
      note: serializer.fromJson<String>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'category': serializer.toJson<String>(category),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'spentAt': serializer.toJson<DateTime>(spentAt),
      'method': serializer.toJson<String>(method),
      'note': serializer.toJson<String>(note),
    };
  }

  ExpenseRow copyWith({
    String? id,
    String? category,
    int? amountPaise,
    DateTime? spentAt,
    String? method,
    String? note,
  }) => ExpenseRow(
    id: id ?? this.id,
    category: category ?? this.category,
    amountPaise: amountPaise ?? this.amountPaise,
    spentAt: spentAt ?? this.spentAt,
    method: method ?? this.method,
    note: note ?? this.note,
  );
  ExpenseRow copyWithCompanion(ExpensesTableCompanion data) {
    return ExpenseRow(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
      spentAt: data.spentAt.present ? data.spentAt.value : this.spentAt,
      method: data.method.present ? data.method.value : this.method,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseRow(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('spentAt: $spentAt, ')
          ..write('method: $method, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, category, amountPaise, spentAt, method, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseRow &&
          other.id == this.id &&
          other.category == this.category &&
          other.amountPaise == this.amountPaise &&
          other.spentAt == this.spentAt &&
          other.method == this.method &&
          other.note == this.note);
}

class ExpensesTableCompanion extends UpdateCompanion<ExpenseRow> {
  final Value<String> id;
  final Value<String> category;
  final Value<int> amountPaise;
  final Value<DateTime> spentAt;
  final Value<String> method;
  final Value<String> note;
  final Value<int> rowid;
  const ExpensesTableCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.spentAt = const Value.absent(),
    this.method = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpensesTableCompanion.insert({
    required String id,
    required String category,
    required int amountPaise,
    required DateTime spentAt,
    required String method,
    required String note,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       category = Value(category),
       amountPaise = Value(amountPaise),
       spentAt = Value(spentAt),
       method = Value(method),
       note = Value(note);
  static Insertable<ExpenseRow> custom({
    Expression<String>? id,
    Expression<String>? category,
    Expression<int>? amountPaise,
    Expression<DateTime>? spentAt,
    Expression<String>? method,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (spentAt != null) 'spent_at': spentAt,
      if (method != null) 'method': method,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpensesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? category,
    Value<int>? amountPaise,
    Value<DateTime>? spentAt,
    Value<String>? method,
    Value<String>? note,
    Value<int>? rowid,
  }) {
    return ExpensesTableCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      amountPaise: amountPaise ?? this.amountPaise,
      spentAt: spentAt ?? this.spentAt,
      method: method ?? this.method,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (spentAt.present) {
      map['spent_at'] = Variable<DateTime>(spentAt.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensesTableCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('spentAt: $spentAt, ')
          ..write('method: $method, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ComplaintsTableTable extends ComplaintsTable
    with TableInfo<$ComplaintsTableTable, ComplaintRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ComplaintsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerNameMeta = const VerificationMeta(
    'customerName',
  );
  @override
  late final GeneratedColumn<String> customerName = GeneratedColumn<String>(
    'customer_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _billNoMeta = const VerificationMeta('billNo');
  @override
  late final GeneratedColumn<String> billNo = GeneratedColumn<String>(
    'bill_no',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _followUpAtMeta = const VerificationMeta(
    'followUpAt',
  );
  @override
  late final GeneratedColumn<DateTime> followUpAt = GeneratedColumn<DateTime>(
    'follow_up_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    customerName,
    category,
    description,
    priority,
    status,
    createdAt,
    billNo,
    followUpAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'complaints_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ComplaintRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('customer_name')) {
      context.handle(
        _customerNameMeta,
        customerName.isAcceptableOrUnknown(
          data['customer_name']!,
          _customerNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_customerNameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    } else if (isInserting) {
      context.missing(_priorityMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('bill_no')) {
      context.handle(
        _billNoMeta,
        billNo.isAcceptableOrUnknown(data['bill_no']!, _billNoMeta),
      );
    }
    if (data.containsKey('follow_up_at')) {
      context.handle(
        _followUpAtMeta,
        followUpAt.isAcceptableOrUnknown(
          data['follow_up_at']!,
          _followUpAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ComplaintRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ComplaintRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      customerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      billNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bill_no'],
      ),
      followUpAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}follow_up_at'],
      ),
    );
  }

  @override
  $ComplaintsTableTable createAlias(String alias) {
    return $ComplaintsTableTable(attachedDatabase, alias);
  }
}

class ComplaintRow extends DataClass implements Insertable<ComplaintRow> {
  final String id;
  final String customerName;
  final String category;
  final String description;
  final String priority;
  final String status;
  final DateTime createdAt;
  final String? billNo;
  final DateTime? followUpAt;
  const ComplaintRow({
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
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['customer_name'] = Variable<String>(customerName);
    map['category'] = Variable<String>(category);
    map['description'] = Variable<String>(description);
    map['priority'] = Variable<String>(priority);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || billNo != null) {
      map['bill_no'] = Variable<String>(billNo);
    }
    if (!nullToAbsent || followUpAt != null) {
      map['follow_up_at'] = Variable<DateTime>(followUpAt);
    }
    return map;
  }

  ComplaintsTableCompanion toCompanion(bool nullToAbsent) {
    return ComplaintsTableCompanion(
      id: Value(id),
      customerName: Value(customerName),
      category: Value(category),
      description: Value(description),
      priority: Value(priority),
      status: Value(status),
      createdAt: Value(createdAt),
      billNo: billNo == null && nullToAbsent
          ? const Value.absent()
          : Value(billNo),
      followUpAt: followUpAt == null && nullToAbsent
          ? const Value.absent()
          : Value(followUpAt),
    );
  }

  factory ComplaintRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ComplaintRow(
      id: serializer.fromJson<String>(json['id']),
      customerName: serializer.fromJson<String>(json['customerName']),
      category: serializer.fromJson<String>(json['category']),
      description: serializer.fromJson<String>(json['description']),
      priority: serializer.fromJson<String>(json['priority']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      billNo: serializer.fromJson<String?>(json['billNo']),
      followUpAt: serializer.fromJson<DateTime?>(json['followUpAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'customerName': serializer.toJson<String>(customerName),
      'category': serializer.toJson<String>(category),
      'description': serializer.toJson<String>(description),
      'priority': serializer.toJson<String>(priority),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'billNo': serializer.toJson<String?>(billNo),
      'followUpAt': serializer.toJson<DateTime?>(followUpAt),
    };
  }

  ComplaintRow copyWith({
    String? id,
    String? customerName,
    String? category,
    String? description,
    String? priority,
    String? status,
    DateTime? createdAt,
    Value<String?> billNo = const Value.absent(),
    Value<DateTime?> followUpAt = const Value.absent(),
  }) => ComplaintRow(
    id: id ?? this.id,
    customerName: customerName ?? this.customerName,
    category: category ?? this.category,
    description: description ?? this.description,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    billNo: billNo.present ? billNo.value : this.billNo,
    followUpAt: followUpAt.present ? followUpAt.value : this.followUpAt,
  );
  ComplaintRow copyWithCompanion(ComplaintsTableCompanion data) {
    return ComplaintRow(
      id: data.id.present ? data.id.value : this.id,
      customerName: data.customerName.present
          ? data.customerName.value
          : this.customerName,
      category: data.category.present ? data.category.value : this.category,
      description: data.description.present
          ? data.description.value
          : this.description,
      priority: data.priority.present ? data.priority.value : this.priority,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      billNo: data.billNo.present ? data.billNo.value : this.billNo,
      followUpAt: data.followUpAt.present
          ? data.followUpAt.value
          : this.followUpAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ComplaintRow(')
          ..write('id: $id, ')
          ..write('customerName: $customerName, ')
          ..write('category: $category, ')
          ..write('description: $description, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('billNo: $billNo, ')
          ..write('followUpAt: $followUpAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    customerName,
    category,
    description,
    priority,
    status,
    createdAt,
    billNo,
    followUpAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ComplaintRow &&
          other.id == this.id &&
          other.customerName == this.customerName &&
          other.category == this.category &&
          other.description == this.description &&
          other.priority == this.priority &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.billNo == this.billNo &&
          other.followUpAt == this.followUpAt);
}

class ComplaintsTableCompanion extends UpdateCompanion<ComplaintRow> {
  final Value<String> id;
  final Value<String> customerName;
  final Value<String> category;
  final Value<String> description;
  final Value<String> priority;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<String?> billNo;
  final Value<DateTime?> followUpAt;
  final Value<int> rowid;
  const ComplaintsTableCompanion({
    this.id = const Value.absent(),
    this.customerName = const Value.absent(),
    this.category = const Value.absent(),
    this.description = const Value.absent(),
    this.priority = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.billNo = const Value.absent(),
    this.followUpAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ComplaintsTableCompanion.insert({
    required String id,
    required String customerName,
    required String category,
    required String description,
    required String priority,
    required String status,
    required DateTime createdAt,
    this.billNo = const Value.absent(),
    this.followUpAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       customerName = Value(customerName),
       category = Value(category),
       description = Value(description),
       priority = Value(priority),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<ComplaintRow> custom({
    Expression<String>? id,
    Expression<String>? customerName,
    Expression<String>? category,
    Expression<String>? description,
    Expression<String>? priority,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<String>? billNo,
    Expression<DateTime>? followUpAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (customerName != null) 'customer_name': customerName,
      if (category != null) 'category': category,
      if (description != null) 'description': description,
      if (priority != null) 'priority': priority,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (billNo != null) 'bill_no': billNo,
      if (followUpAt != null) 'follow_up_at': followUpAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ComplaintsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? customerName,
    Value<String>? category,
    Value<String>? description,
    Value<String>? priority,
    Value<String>? status,
    Value<DateTime>? createdAt,
    Value<String?>? billNo,
    Value<DateTime?>? followUpAt,
    Value<int>? rowid,
  }) {
    return ComplaintsTableCompanion(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      category: category ?? this.category,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      billNo: billNo ?? this.billNo,
      followUpAt: followUpAt ?? this.followUpAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (customerName.present) {
      map['customer_name'] = Variable<String>(customerName.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (billNo.present) {
      map['bill_no'] = Variable<String>(billNo.value);
    }
    if (followUpAt.present) {
      map['follow_up_at'] = Variable<DateTime>(followUpAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ComplaintsTableCompanion(')
          ..write('id: $id, ')
          ..write('customerName: $customerName, ')
          ..write('category: $category, ')
          ..write('description: $description, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('billNo: $billNo, ')
          ..write('followUpAt: $followUpAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BillsTableTable billsTable = $BillsTableTable(this);
  late final $BillPaymentsTableTable billPaymentsTable =
      $BillPaymentsTableTable(this);
  late final $BulkDocumentsTableTable bulkDocumentsTable =
      $BulkDocumentsTableTable(this);
  late final $CustomersTableTable customersTable = $CustomersTableTable(this);
  late final $ExpensesTableTable expensesTable = $ExpensesTableTable(this);
  late final $ComplaintsTableTable complaintsTable = $ComplaintsTableTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    billsTable,
    billPaymentsTable,
    bulkDocumentsTable,
    customersTable,
    expensesTable,
    complaintsTable,
  ];
}

typedef $$BillsTableTableCreateCompanionBuilder = BillsTableCompanion Function({
  required String id,
  required String billNo,
  required String customerId,
  required String fromName,
  required String fromCity,
  required String fromPhone,
  required String toName,
  required String toCity,
  required String toPhone,
  required int actualPaise,
  required int paidPaise,
  required String source,
  required String account,
  required String paymentMethod,
  required String trackingStatus,
  Value<String?> awb,
  Value<int?> weightGrams,
  required String remarks,
  Value<int?> commissionRateBp,
  Value<String> kind,
  Value<int> quantity,
  Value<String?> trackingId,
  Value<bool> actualKnown,
  required DateTime bookingDate,
  required DateTime submittedAt,
  Value<int> rowid,
});
typedef $$BillsTableTableUpdateCompanionBuilder = BillsTableCompanion Function({
  Value<String> id,
  Value<String> billNo,
  Value<String> customerId,
  Value<String> fromName,
  Value<String> fromCity,
  Value<String> fromPhone,
  Value<String> toName,
  Value<String> toCity,
  Value<String> toPhone,
  Value<int> actualPaise,
  Value<int> paidPaise,
  Value<String> source,
  Value<String> account,
  Value<String> paymentMethod,
  Value<String> trackingStatus,
  Value<String?> awb,
  Value<int?> weightGrams,
  Value<String> remarks,
  Value<int?> commissionRateBp,
  Value<String> kind,
  Value<int> quantity,
  Value<String?> trackingId,
  Value<bool> actualKnown,
  Value<DateTime> bookingDate,
  Value<DateTime> submittedAt,
  Value<int> rowid,
});

class $$BillsTableTableFilterComposer
    extends Composer<_$AppDatabase, $BillsTableTable> {
  $$BillsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billNo => $composableBuilder(
    column: $table.billNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromName => $composableBuilder(
    column: $table.fromName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromCity => $composableBuilder(
    column: $table.fromCity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromPhone => $composableBuilder(
    column: $table.fromPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toName => $composableBuilder(
    column: $table.toName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toCity => $composableBuilder(
    column: $table.toCity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toPhone => $composableBuilder(
    column: $table.toPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualPaise => $composableBuilder(
    column: $table.actualPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get paidPaise => $composableBuilder(
    column: $table.paidPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get account => $composableBuilder(
    column: $table.account,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackingStatus => $composableBuilder(
    column: $table.trackingStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get awb => $composableBuilder(
    column: $table.awb,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weightGrams => $composableBuilder(
    column: $table.weightGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remarks => $composableBuilder(
    column: $table.remarks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get commissionRateBp => $composableBuilder(
    column: $table.commissionRateBp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackingId => $composableBuilder(
    column: $table.trackingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get actualKnown => $composableBuilder(
    column: $table.actualKnown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get bookingDate => $composableBuilder(
    column: $table.bookingDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get submittedAt => $composableBuilder(
    column: $table.submittedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BillsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $BillsTableTable> {
  $$BillsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billNo => $composableBuilder(
    column: $table.billNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromName => $composableBuilder(
    column: $table.fromName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromCity => $composableBuilder(
    column: $table.fromCity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromPhone => $composableBuilder(
    column: $table.fromPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toName => $composableBuilder(
    column: $table.toName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toCity => $composableBuilder(
    column: $table.toCity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toPhone => $composableBuilder(
    column: $table.toPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualPaise => $composableBuilder(
    column: $table.actualPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paidPaise => $composableBuilder(
    column: $table.paidPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get account => $composableBuilder(
    column: $table.account,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackingStatus => $composableBuilder(
    column: $table.trackingStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get awb => $composableBuilder(
    column: $table.awb,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weightGrams => $composableBuilder(
    column: $table.weightGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remarks => $composableBuilder(
    column: $table.remarks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get commissionRateBp => $composableBuilder(
    column: $table.commissionRateBp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackingId => $composableBuilder(
    column: $table.trackingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get actualKnown => $composableBuilder(
    column: $table.actualKnown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get bookingDate => $composableBuilder(
    column: $table.bookingDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get submittedAt => $composableBuilder(
    column: $table.submittedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BillsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $BillsTableTable> {
  $$BillsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get billNo =>
      $composableBuilder(column: $table.billNo, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fromName =>
      $composableBuilder(column: $table.fromName, builder: (column) => column);

  GeneratedColumn<String> get fromCity =>
      $composableBuilder(column: $table.fromCity, builder: (column) => column);

  GeneratedColumn<String> get fromPhone =>
      $composableBuilder(column: $table.fromPhone, builder: (column) => column);

  GeneratedColumn<String> get toName =>
      $composableBuilder(column: $table.toName, builder: (column) => column);

  GeneratedColumn<String> get toCity =>
      $composableBuilder(column: $table.toCity, builder: (column) => column);

  GeneratedColumn<String> get toPhone =>
      $composableBuilder(column: $table.toPhone, builder: (column) => column);

  GeneratedColumn<int> get actualPaise => $composableBuilder(
    column: $table.actualPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get paidPaise =>
      $composableBuilder(column: $table.paidPaise, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get account =>
      $composableBuilder(column: $table.account, builder: (column) => column);

  GeneratedColumn<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trackingStatus => $composableBuilder(
    column: $table.trackingStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get awb =>
      $composableBuilder(column: $table.awb, builder: (column) => column);

  GeneratedColumn<int> get weightGrams => $composableBuilder(
    column: $table.weightGrams,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remarks =>
      $composableBuilder(column: $table.remarks, builder: (column) => column);

  GeneratedColumn<int> get commissionRateBp => $composableBuilder(
    column: $table.commissionRateBp,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get trackingId => $composableBuilder(
    column: $table.trackingId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get actualKnown => $composableBuilder(
    column: $table.actualKnown,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get bookingDate => $composableBuilder(
    column: $table.bookingDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get submittedAt => $composableBuilder(
    column: $table.submittedAt,
    builder: (column) => column,
  );
}

class $$BillsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BillsTableTable,
          BillRow,
          $$BillsTableTableFilterComposer,
          $$BillsTableTableOrderingComposer,
          $$BillsTableTableAnnotationComposer,
          $$BillsTableTableCreateCompanionBuilder,
          $$BillsTableTableUpdateCompanionBuilder,
          (BillRow, BaseReferences<_$AppDatabase, $BillsTableTable, BillRow>),
          BillRow,
          PrefetchHooks Function()
        > {
  $$BillsTableTableTableManager(_$AppDatabase db, $BillsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> billNo = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String> fromName = const Value.absent(),
                Value<String> fromCity = const Value.absent(),
                Value<String> fromPhone = const Value.absent(),
                Value<String> toName = const Value.absent(),
                Value<String> toCity = const Value.absent(),
                Value<String> toPhone = const Value.absent(),
                Value<int> actualPaise = const Value.absent(),
                Value<int> paidPaise = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> account = const Value.absent(),
                Value<String> paymentMethod = const Value.absent(),
                Value<String> trackingStatus = const Value.absent(),
                Value<String?> awb = const Value.absent(),
                Value<int?> weightGrams = const Value.absent(),
                Value<String> remarks = const Value.absent(),
                Value<int?> commissionRateBp = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<String?> trackingId = const Value.absent(),
                Value<bool> actualKnown = const Value.absent(),
                Value<DateTime> bookingDate = const Value.absent(),
                Value<DateTime> submittedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BillsTableCompanion(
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
                paidPaise: paidPaise,
                source: source,
                account: account,
                paymentMethod: paymentMethod,
                trackingStatus: trackingStatus,
                awb: awb,
                weightGrams: weightGrams,
                remarks: remarks,
                commissionRateBp: commissionRateBp,
                kind: kind,
                quantity: quantity,
                trackingId: trackingId,
                actualKnown: actualKnown,
                bookingDate: bookingDate,
                submittedAt: submittedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String billNo,
                required String customerId,
                required String fromName,
                required String fromCity,
                required String fromPhone,
                required String toName,
                required String toCity,
                required String toPhone,
                required int actualPaise,
                required int paidPaise,
                required String source,
                required String account,
                required String paymentMethod,
                required String trackingStatus,
                Value<String?> awb = const Value.absent(),
                Value<int?> weightGrams = const Value.absent(),
                required String remarks,
                Value<int?> commissionRateBp = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<String?> trackingId = const Value.absent(),
                Value<bool> actualKnown = const Value.absent(),
                required DateTime bookingDate,
                required DateTime submittedAt,
                Value<int> rowid = const Value.absent(),
              }) => BillsTableCompanion.insert(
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
                paidPaise: paidPaise,
                source: source,
                account: account,
                paymentMethod: paymentMethod,
                trackingStatus: trackingStatus,
                awb: awb,
                weightGrams: weightGrams,
                remarks: remarks,
                commissionRateBp: commissionRateBp,
                kind: kind,
                quantity: quantity,
                trackingId: trackingId,
                actualKnown: actualKnown,
                bookingDate: bookingDate,
                submittedAt: submittedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BillsTableTable, BillRow>(table),
                  BaseReferences<_$AppDatabase, $BillsTableTable, BillRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BillsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BillsTableTable,
      BillRow,
      $$BillsTableTableFilterComposer,
      $$BillsTableTableOrderingComposer,
      $$BillsTableTableAnnotationComposer,
      $$BillsTableTableCreateCompanionBuilder,
      $$BillsTableTableUpdateCompanionBuilder,
      (BillRow, BaseReferences<_$AppDatabase, $BillsTableTable, BillRow>),
      BillRow,
      PrefetchHooks Function()
    >;
typedef $$BillPaymentsTableTableCreateCompanionBuilder =
    BillPaymentsTableCompanion Function({
      required String id,
      required String billId,
      required int amountPaise,
      required String method,
      required DateTime paidAt,
      required String note,
      Value<int> rowid,
    });
typedef $$BillPaymentsTableTableUpdateCompanionBuilder =
    BillPaymentsTableCompanion Function({
      Value<String> id,
      Value<String> billId,
      Value<int> amountPaise,
      Value<String> method,
      Value<DateTime> paidAt,
      Value<String> note,
      Value<int> rowid,
    });

class $$BillPaymentsTableTableFilterComposer
    extends Composer<_$AppDatabase, $BillPaymentsTableTable> {
  $$BillPaymentsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billId => $composableBuilder(
    column: $table.billId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BillPaymentsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $BillPaymentsTableTable> {
  $$BillPaymentsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billId => $composableBuilder(
    column: $table.billId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BillPaymentsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $BillPaymentsTableTable> {
  $$BillPaymentsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get billId =>
      $composableBuilder(column: $table.billId, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<DateTime> get paidAt =>
      $composableBuilder(column: $table.paidAt, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$BillPaymentsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BillPaymentsTableTable,
          BillPaymentRow,
          $$BillPaymentsTableTableFilterComposer,
          $$BillPaymentsTableTableOrderingComposer,
          $$BillPaymentsTableTableAnnotationComposer,
          $$BillPaymentsTableTableCreateCompanionBuilder,
          $$BillPaymentsTableTableUpdateCompanionBuilder,
          (
            BillPaymentRow,
            BaseReferences<
              _$AppDatabase,
              $BillPaymentsTableTable,
              BillPaymentRow
            >,
          ),
          BillPaymentRow,
          PrefetchHooks Function()
        > {
  $$BillPaymentsTableTableTableManager(
    _$AppDatabase db,
    $BillPaymentsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillPaymentsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillPaymentsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillPaymentsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> billId = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<DateTime> paidAt = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BillPaymentsTableCompanion(
                id: id,
                billId: billId,
                amountPaise: amountPaise,
                method: method,
                paidAt: paidAt,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String billId,
                required int amountPaise,
                required String method,
                required DateTime paidAt,
                required String note,
                Value<int> rowid = const Value.absent(),
              }) => BillPaymentsTableCompanion.insert(
                id: id,
                billId: billId,
                amountPaise: amountPaise,
                method: method,
                paidAt: paidAt,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BillPaymentsTableTable, BillPaymentRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BillPaymentsTableTable,
                    BillPaymentRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BillPaymentsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BillPaymentsTableTable,
      BillPaymentRow,
      $$BillPaymentsTableTableFilterComposer,
      $$BillPaymentsTableTableOrderingComposer,
      $$BillPaymentsTableTableAnnotationComposer,
      $$BillPaymentsTableTableCreateCompanionBuilder,
      $$BillPaymentsTableTableUpdateCompanionBuilder,
      (
        BillPaymentRow,
        BaseReferences<_$AppDatabase, $BillPaymentsTableTable, BillPaymentRow>,
      ),
      BillPaymentRow,
      PrefetchHooks Function()
    >;
typedef $$BulkDocumentsTableTableCreateCompanionBuilder =
    BulkDocumentsTableCompanion Function({
      required String id,
      required String billId,
      required String toName,
      required String toCity,
      required String toPhone,
      required String toPincode,
      required String toAddress,
      Value<String?> trackingId,
      required String status,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$BulkDocumentsTableTableUpdateCompanionBuilder =
    BulkDocumentsTableCompanion Function({
      Value<String> id,
      Value<String> billId,
      Value<String> toName,
      Value<String> toCity,
      Value<String> toPhone,
      Value<String> toPincode,
      Value<String> toAddress,
      Value<String?> trackingId,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$BulkDocumentsTableTableFilterComposer
    extends Composer<_$AppDatabase, $BulkDocumentsTableTable> {
  $$BulkDocumentsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billId => $composableBuilder(
    column: $table.billId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toName => $composableBuilder(
    column: $table.toName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toCity => $composableBuilder(
    column: $table.toCity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toPhone => $composableBuilder(
    column: $table.toPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toPincode => $composableBuilder(
    column: $table.toPincode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toAddress => $composableBuilder(
    column: $table.toAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackingId => $composableBuilder(
    column: $table.trackingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BulkDocumentsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $BulkDocumentsTableTable> {
  $$BulkDocumentsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billId => $composableBuilder(
    column: $table.billId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toName => $composableBuilder(
    column: $table.toName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toCity => $composableBuilder(
    column: $table.toCity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toPhone => $composableBuilder(
    column: $table.toPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toPincode => $composableBuilder(
    column: $table.toPincode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toAddress => $composableBuilder(
    column: $table.toAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackingId => $composableBuilder(
    column: $table.trackingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BulkDocumentsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $BulkDocumentsTableTable> {
  $$BulkDocumentsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get billId =>
      $composableBuilder(column: $table.billId, builder: (column) => column);

  GeneratedColumn<String> get toName =>
      $composableBuilder(column: $table.toName, builder: (column) => column);

  GeneratedColumn<String> get toCity =>
      $composableBuilder(column: $table.toCity, builder: (column) => column);

  GeneratedColumn<String> get toPhone =>
      $composableBuilder(column: $table.toPhone, builder: (column) => column);

  GeneratedColumn<String> get toPincode =>
      $composableBuilder(column: $table.toPincode, builder: (column) => column);

  GeneratedColumn<String> get toAddress =>
      $composableBuilder(column: $table.toAddress, builder: (column) => column);

  GeneratedColumn<String> get trackingId => $composableBuilder(
    column: $table.trackingId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$BulkDocumentsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BulkDocumentsTableTable,
          BulkDocumentRow,
          $$BulkDocumentsTableTableFilterComposer,
          $$BulkDocumentsTableTableOrderingComposer,
          $$BulkDocumentsTableTableAnnotationComposer,
          $$BulkDocumentsTableTableCreateCompanionBuilder,
          $$BulkDocumentsTableTableUpdateCompanionBuilder,
          (
            BulkDocumentRow,
            BaseReferences<
              _$AppDatabase,
              $BulkDocumentsTableTable,
              BulkDocumentRow
            >,
          ),
          BulkDocumentRow,
          PrefetchHooks Function()
        > {
  $$BulkDocumentsTableTableTableManager(
    _$AppDatabase db,
    $BulkDocumentsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BulkDocumentsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BulkDocumentsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BulkDocumentsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> billId = const Value.absent(),
                Value<String> toName = const Value.absent(),
                Value<String> toCity = const Value.absent(),
                Value<String> toPhone = const Value.absent(),
                Value<String> toPincode = const Value.absent(),
                Value<String> toAddress = const Value.absent(),
                Value<String?> trackingId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BulkDocumentsTableCompanion(
                id: id,
                billId: billId,
                toName: toName,
                toCity: toCity,
                toPhone: toPhone,
                toPincode: toPincode,
                toAddress: toAddress,
                trackingId: trackingId,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String billId,
                required String toName,
                required String toCity,
                required String toPhone,
                required String toPincode,
                required String toAddress,
                Value<String?> trackingId = const Value.absent(),
                required String status,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => BulkDocumentsTableCompanion.insert(
                id: id,
                billId: billId,
                toName: toName,
                toCity: toCity,
                toPhone: toPhone,
                toPincode: toPincode,
                toAddress: toAddress,
                trackingId: trackingId,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BulkDocumentsTableTable, BulkDocumentRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BulkDocumentsTableTable,
                    BulkDocumentRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BulkDocumentsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BulkDocumentsTableTable,
      BulkDocumentRow,
      $$BulkDocumentsTableTableFilterComposer,
      $$BulkDocumentsTableTableOrderingComposer,
      $$BulkDocumentsTableTableAnnotationComposer,
      $$BulkDocumentsTableTableCreateCompanionBuilder,
      $$BulkDocumentsTableTableUpdateCompanionBuilder,
      (
        BulkDocumentRow,
        BaseReferences<
          _$AppDatabase,
          $BulkDocumentsTableTable,
          BulkDocumentRow
        >,
      ),
      BulkDocumentRow,
      PrefetchHooks Function()
    >;
typedef $$CustomersTableTableCreateCompanionBuilder =
    CustomersTableCompanion Function({
      required String id,
      required String name,
      required String phone,
      required String city,
      required String account,
      required int outstandingPaise,
      required int billCount,
      required DateTime lastBooking,
      required String notes,
      Value<int> rowid,
    });
typedef $$CustomersTableTableUpdateCompanionBuilder =
    CustomersTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> phone,
      Value<String> city,
      Value<String> account,
      Value<int> outstandingPaise,
      Value<int> billCount,
      Value<DateTime> lastBooking,
      Value<String> notes,
      Value<int> rowid,
    });

class $$CustomersTableTableFilterComposer
    extends Composer<_$AppDatabase, $CustomersTableTable> {
  $$CustomersTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get account => $composableBuilder(
    column: $table.account,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outstandingPaise => $composableBuilder(
    column: $table.outstandingPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get billCount => $composableBuilder(
    column: $table.billCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastBooking => $composableBuilder(
    column: $table.lastBooking,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomersTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomersTableTable> {
  $$CustomersTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get account => $composableBuilder(
    column: $table.account,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outstandingPaise => $composableBuilder(
    column: $table.outstandingPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get billCount => $composableBuilder(
    column: $table.billCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastBooking => $composableBuilder(
    column: $table.lastBooking,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomersTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomersTableTable> {
  $$CustomersTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get account =>
      $composableBuilder(column: $table.account, builder: (column) => column);

  GeneratedColumn<int> get outstandingPaise => $composableBuilder(
    column: $table.outstandingPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get billCount =>
      $composableBuilder(column: $table.billCount, builder: (column) => column);

  GeneratedColumn<DateTime> get lastBooking => $composableBuilder(
    column: $table.lastBooking,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$CustomersTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomersTableTable,
          CustomerRow,
          $$CustomersTableTableFilterComposer,
          $$CustomersTableTableOrderingComposer,
          $$CustomersTableTableAnnotationComposer,
          $$CustomersTableTableCreateCompanionBuilder,
          $$CustomersTableTableUpdateCompanionBuilder,
          (
            CustomerRow,
            BaseReferences<_$AppDatabase, $CustomersTableTable, CustomerRow>,
          ),
          CustomerRow,
          PrefetchHooks Function()
        > {
  $$CustomersTableTableTableManager(
    _$AppDatabase db,
    $CustomersTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomersTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomersTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomersTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String> city = const Value.absent(),
                Value<String> account = const Value.absent(),
                Value<int> outstandingPaise = const Value.absent(),
                Value<int> billCount = const Value.absent(),
                Value<DateTime> lastBooking = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersTableCompanion(
                id: id,
                name: name,
                phone: phone,
                city: city,
                account: account,
                outstandingPaise: outstandingPaise,
                billCount: billCount,
                lastBooking: lastBooking,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String phone,
                required String city,
                required String account,
                required int outstandingPaise,
                required int billCount,
                required DateTime lastBooking,
                required String notes,
                Value<int> rowid = const Value.absent(),
              }) => CustomersTableCompanion.insert(
                id: id,
                name: name,
                phone: phone,
                city: city,
                account: account,
                outstandingPaise: outstandingPaise,
                billCount: billCount,
                lastBooking: lastBooking,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomersTableTable, CustomerRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CustomersTableTable,
                    CustomerRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomersTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomersTableTable,
      CustomerRow,
      $$CustomersTableTableFilterComposer,
      $$CustomersTableTableOrderingComposer,
      $$CustomersTableTableAnnotationComposer,
      $$CustomersTableTableCreateCompanionBuilder,
      $$CustomersTableTableUpdateCompanionBuilder,
      (
        CustomerRow,
        BaseReferences<_$AppDatabase, $CustomersTableTable, CustomerRow>,
      ),
      CustomerRow,
      PrefetchHooks Function()
    >;
typedef $$ExpensesTableTableCreateCompanionBuilder =
    ExpensesTableCompanion Function({
      required String id,
      required String category,
      required int amountPaise,
      required DateTime spentAt,
      required String method,
      required String note,
      Value<int> rowid,
    });
typedef $$ExpensesTableTableUpdateCompanionBuilder =
    ExpensesTableCompanion Function({
      Value<String> id,
      Value<String> category,
      Value<int> amountPaise,
      Value<DateTime> spentAt,
      Value<String> method,
      Value<String> note,
      Value<int> rowid,
    });

class $$ExpensesTableTableFilterComposer
    extends Composer<_$AppDatabase, $ExpensesTableTable> {
  $$ExpensesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get spentAt => $composableBuilder(
    column: $table.spentAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExpensesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpensesTableTable> {
  $$ExpensesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get spentAt => $composableBuilder(
    column: $table.spentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpensesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpensesTableTable> {
  $$ExpensesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get spentAt =>
      $composableBuilder(column: $table.spentAt, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$ExpensesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpensesTableTable,
          ExpenseRow,
          $$ExpensesTableTableFilterComposer,
          $$ExpensesTableTableOrderingComposer,
          $$ExpensesTableTableAnnotationComposer,
          $$ExpensesTableTableCreateCompanionBuilder,
          $$ExpensesTableTableUpdateCompanionBuilder,
          (
            ExpenseRow,
            BaseReferences<_$AppDatabase, $ExpensesTableTable, ExpenseRow>,
          ),
          ExpenseRow,
          PrefetchHooks Function()
        > {
  $$ExpensesTableTableTableManager(_$AppDatabase db, $ExpensesTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpensesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpensesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpensesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<DateTime> spentAt = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensesTableCompanion(
                id: id,
                category: category,
                amountPaise: amountPaise,
                spentAt: spentAt,
                method: method,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String category,
                required int amountPaise,
                required DateTime spentAt,
                required String method,
                required String note,
                Value<int> rowid = const Value.absent(),
              }) => ExpensesTableCompanion.insert(
                id: id,
                category: category,
                amountPaise: amountPaise,
                spentAt: spentAt,
                method: method,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpensesTableTable, ExpenseRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExpensesTableTable,
                    ExpenseRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExpensesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpensesTableTable,
      ExpenseRow,
      $$ExpensesTableTableFilterComposer,
      $$ExpensesTableTableOrderingComposer,
      $$ExpensesTableTableAnnotationComposer,
      $$ExpensesTableTableCreateCompanionBuilder,
      $$ExpensesTableTableUpdateCompanionBuilder,
      (
        ExpenseRow,
        BaseReferences<_$AppDatabase, $ExpensesTableTable, ExpenseRow>,
      ),
      ExpenseRow,
      PrefetchHooks Function()
    >;
typedef $$ComplaintsTableTableCreateCompanionBuilder =
    ComplaintsTableCompanion Function({
      required String id,
      required String customerName,
      required String category,
      required String description,
      required String priority,
      required String status,
      required DateTime createdAt,
      Value<String?> billNo,
      Value<DateTime?> followUpAt,
      Value<int> rowid,
    });
typedef $$ComplaintsTableTableUpdateCompanionBuilder =
    ComplaintsTableCompanion Function({
      Value<String> id,
      Value<String> customerName,
      Value<String> category,
      Value<String> description,
      Value<String> priority,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<String?> billNo,
      Value<DateTime?> followUpAt,
      Value<int> rowid,
    });

class $$ComplaintsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ComplaintsTableTable> {
  $$ComplaintsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billNo => $composableBuilder(
    column: $table.billNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get followUpAt => $composableBuilder(
    column: $table.followUpAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ComplaintsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ComplaintsTableTable> {
  $$ComplaintsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billNo => $composableBuilder(
    column: $table.billNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get followUpAt => $composableBuilder(
    column: $table.followUpAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ComplaintsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ComplaintsTableTable> {
  $$ComplaintsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get billNo =>
      $composableBuilder(column: $table.billNo, builder: (column) => column);

  GeneratedColumn<DateTime> get followUpAt => $composableBuilder(
    column: $table.followUpAt,
    builder: (column) => column,
  );
}

class $$ComplaintsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ComplaintsTableTable,
          ComplaintRow,
          $$ComplaintsTableTableFilterComposer,
          $$ComplaintsTableTableOrderingComposer,
          $$ComplaintsTableTableAnnotationComposer,
          $$ComplaintsTableTableCreateCompanionBuilder,
          $$ComplaintsTableTableUpdateCompanionBuilder,
          (
            ComplaintRow,
            BaseReferences<_$AppDatabase, $ComplaintsTableTable, ComplaintRow>,
          ),
          ComplaintRow,
          PrefetchHooks Function()
        > {
  $$ComplaintsTableTableTableManager(
    _$AppDatabase db,
    $ComplaintsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ComplaintsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ComplaintsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ComplaintsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> customerName = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> billNo = const Value.absent(),
                Value<DateTime?> followUpAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ComplaintsTableCompanion(
                id: id,
                customerName: customerName,
                category: category,
                description: description,
                priority: priority,
                status: status,
                createdAt: createdAt,
                billNo: billNo,
                followUpAt: followUpAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String customerName,
                required String category,
                required String description,
                required String priority,
                required String status,
                required DateTime createdAt,
                Value<String?> billNo = const Value.absent(),
                Value<DateTime?> followUpAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ComplaintsTableCompanion.insert(
                id: id,
                customerName: customerName,
                category: category,
                description: description,
                priority: priority,
                status: status,
                createdAt: createdAt,
                billNo: billNo,
                followUpAt: followUpAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ComplaintsTableTable, ComplaintRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ComplaintsTableTable,
                    ComplaintRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ComplaintsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ComplaintsTableTable,
      ComplaintRow,
      $$ComplaintsTableTableFilterComposer,
      $$ComplaintsTableTableOrderingComposer,
      $$ComplaintsTableTableAnnotationComposer,
      $$ComplaintsTableTableCreateCompanionBuilder,
      $$ComplaintsTableTableUpdateCompanionBuilder,
      (
        ComplaintRow,
        BaseReferences<_$AppDatabase, $ComplaintsTableTable, ComplaintRow>,
      ),
      ComplaintRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BillsTableTableTableManager get billsTable =>
      $$BillsTableTableTableManager(_db, _db.billsTable);
  $$BillPaymentsTableTableTableManager get billPaymentsTable =>
      $$BillPaymentsTableTableTableManager(_db, _db.billPaymentsTable);
  $$BulkDocumentsTableTableTableManager get bulkDocumentsTable =>
      $$BulkDocumentsTableTableTableManager(_db, _db.bulkDocumentsTable);
  $$CustomersTableTableTableManager get customersTable =>
      $$CustomersTableTableTableManager(_db, _db.customersTable);
  $$ExpensesTableTableTableManager get expensesTable =>
      $$ExpensesTableTableTableManager(_db, _db.expensesTable);
  $$ComplaintsTableTableTableManager get complaintsTable =>
      $$ComplaintsTableTableTableManager(_db, _db.complaintsTable);
}
