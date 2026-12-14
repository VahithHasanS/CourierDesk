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
  static const VerificationMeta _syncVersionMeta = const VerificationMeta(
    'syncVersion',
  );
  @override
  late final GeneratedColumn<int> syncVersion = GeneratedColumn<int>(
    'sync_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
    syncVersion,
    deletedAt,
    updatedAt,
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
    if (data.containsKey('sync_version')) {
      context.handle(
        _syncVersionMeta,
        syncVersion.isAcceptableOrUnknown(
          data['sync_version']!,
          _syncVersionMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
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
      syncVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_version'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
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
  final int syncVersion;
  final DateTime? deletedAt;
  final DateTime? updatedAt;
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
    required this.syncVersion,
    this.deletedAt,
    this.updatedAt,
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
    map['sync_version'] = Variable<int>(syncVersion);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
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
      syncVersion: Value(syncVersion),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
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
      syncVersion: serializer.fromJson<int>(json['syncVersion']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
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
      'syncVersion': serializer.toJson<int>(syncVersion),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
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
    int? syncVersion,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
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
    syncVersion: syncVersion ?? this.syncVersion,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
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
      syncVersion: data.syncVersion.present
          ? data.syncVersion.value
          : this.syncVersion,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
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
          ..write('syncVersion: $syncVersion, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('updatedAt: $updatedAt, ')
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
    syncVersion,
    deletedAt,
    updatedAt,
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
          other.syncVersion == this.syncVersion &&
          other.deletedAt == this.deletedAt &&
          other.updatedAt == this.updatedAt &&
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
  final Value<int> syncVersion;
  final Value<DateTime?> deletedAt;
  final Value<DateTime?> updatedAt;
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
    this.syncVersion = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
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
    this.syncVersion = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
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
    Expression<int>? syncVersion,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? updatedAt,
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
      if (syncVersion != null) 'sync_version': syncVersion,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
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
    Value<int>? syncVersion,
    Value<DateTime?>? deletedAt,
    Value<DateTime?>? updatedAt,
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
      syncVersion: syncVersion ?? this.syncVersion,
      deletedAt: deletedAt ?? this.deletedAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (syncVersion.present) {
      map['sync_version'] = Variable<int>(syncVersion.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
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
          ..write('syncVersion: $syncVersion, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('updatedAt: $updatedAt, ')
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
  static const VerificationMeta _syncVersionMeta = const VerificationMeta(
    'syncVersion',
  );
  @override
  late final GeneratedColumn<int> syncVersion = GeneratedColumn<int>(
    'sync_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
    syncVersion,
    deletedAt,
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
    if (data.containsKey('sync_version')) {
      context.handle(
        _syncVersionMeta,
        syncVersion.isAcceptableOrUnknown(
          data['sync_version']!,
          _syncVersionMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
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
      syncVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_version'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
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
  final int syncVersion;
  final DateTime? deletedAt;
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
    required this.syncVersion,
    this.deletedAt,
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
    map['sync_version'] = Variable<int>(syncVersion);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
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
      syncVersion: Value(syncVersion),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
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
      syncVersion: serializer.fromJson<int>(json['syncVersion']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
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
      'syncVersion': serializer.toJson<int>(syncVersion),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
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
    int? syncVersion,
    Value<DateTime?> deletedAt = const Value.absent(),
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
    syncVersion: syncVersion ?? this.syncVersion,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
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
      syncVersion: data.syncVersion.present
          ? data.syncVersion.value
          : this.syncVersion,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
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
          ..write('updatedAt: $updatedAt, ')
          ..write('syncVersion: $syncVersion, ')
          ..write('deletedAt: $deletedAt')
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
    syncVersion,
    deletedAt,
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
          other.updatedAt == this.updatedAt &&
          other.syncVersion == this.syncVersion &&
          other.deletedAt == this.deletedAt);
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
  final Value<int> syncVersion;
  final Value<DateTime?> deletedAt;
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
    this.syncVersion = const Value.absent(),
    this.deletedAt = const Value.absent(),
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
    this.syncVersion = const Value.absent(),
    this.deletedAt = const Value.absent(),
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
    Expression<int>? syncVersion,
    Expression<DateTime>? deletedAt,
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
      if (syncVersion != null) 'sync_version': syncVersion,
      if (deletedAt != null) 'deleted_at': deletedAt,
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
    Value<int>? syncVersion,
    Value<DateTime?>? deletedAt,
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
      syncVersion: syncVersion ?? this.syncVersion,
      deletedAt: deletedAt ?? this.deletedAt,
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
    if (syncVersion.present) {
      map['sync_version'] = Variable<int>(syncVersion.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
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
          ..write('syncVersion: $syncVersion, ')
          ..write('deletedAt: $deletedAt, ')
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
  static const VerificationMeta _syncVersionMeta = const VerificationMeta(
    'syncVersion',
  );
  @override
  late final GeneratedColumn<int> syncVersion = GeneratedColumn<int>(
    'sync_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
    syncVersion,
    deletedAt,
    updatedAt,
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
    if (data.containsKey('sync_version')) {
      context.handle(
        _syncVersionMeta,
        syncVersion.isAcceptableOrUnknown(
          data['sync_version']!,
          _syncVersionMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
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
      syncVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_version'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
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
  final int syncVersion;
  final DateTime? deletedAt;
  final DateTime? updatedAt;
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
    required this.syncVersion,
    this.deletedAt,
    this.updatedAt,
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
    map['sync_version'] = Variable<int>(syncVersion);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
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
      syncVersion: Value(syncVersion),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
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
      syncVersion: serializer.fromJson<int>(json['syncVersion']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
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
      'syncVersion': serializer.toJson<int>(syncVersion),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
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
    int? syncVersion,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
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
    syncVersion: syncVersion ?? this.syncVersion,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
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
      syncVersion: data.syncVersion.present
          ? data.syncVersion.value
          : this.syncVersion,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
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
          ..write('notes: $notes, ')
          ..write('syncVersion: $syncVersion, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('updatedAt: $updatedAt')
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
    syncVersion,
    deletedAt,
    updatedAt,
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
          other.notes == this.notes &&
          other.syncVersion == this.syncVersion &&
          other.deletedAt == this.deletedAt &&
          other.updatedAt == this.updatedAt);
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
  final Value<int> syncVersion;
  final Value<DateTime?> deletedAt;
  final Value<DateTime?> updatedAt;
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
    this.syncVersion = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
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
    this.syncVersion = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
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
    Expression<int>? syncVersion,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? updatedAt,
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
      if (syncVersion != null) 'sync_version': syncVersion,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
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
    Value<int>? syncVersion,
    Value<DateTime?>? deletedAt,
    Value<DateTime?>? updatedAt,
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
      syncVersion: syncVersion ?? this.syncVersion,
      deletedAt: deletedAt ?? this.deletedAt,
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
    if (syncVersion.present) {
      map['sync_version'] = Variable<int>(syncVersion.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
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
          ..write('syncVersion: $syncVersion, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('updatedAt: $updatedAt, ')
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
  static const VerificationMeta _syncVersionMeta = const VerificationMeta(
    'syncVersion',
  );
  @override
  late final GeneratedColumn<int> syncVersion = GeneratedColumn<int>(
    'sync_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    category,
    amountPaise,
    spentAt,
    method,
    note,
    syncVersion,
    deletedAt,
    updatedAt,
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
    if (data.containsKey('sync_version')) {
      context.handle(
        _syncVersionMeta,
        syncVersion.isAcceptableOrUnknown(
          data['sync_version']!,
          _syncVersionMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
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
      syncVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_version'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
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
  final int syncVersion;
  final DateTime? deletedAt;
  final DateTime? updatedAt;
  const ExpenseRow({
    required this.id,
    required this.category,
    required this.amountPaise,
    required this.spentAt,
    required this.method,
    required this.note,
    required this.syncVersion,
    this.deletedAt,
    this.updatedAt,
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
    map['sync_version'] = Variable<int>(syncVersion);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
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
      syncVersion: Value(syncVersion),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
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
      syncVersion: serializer.fromJson<int>(json['syncVersion']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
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
      'syncVersion': serializer.toJson<int>(syncVersion),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  ExpenseRow copyWith({
    String? id,
    String? category,
    int? amountPaise,
    DateTime? spentAt,
    String? method,
    String? note,
    int? syncVersion,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => ExpenseRow(
    id: id ?? this.id,
    category: category ?? this.category,
    amountPaise: amountPaise ?? this.amountPaise,
    spentAt: spentAt ?? this.spentAt,
    method: method ?? this.method,
    note: note ?? this.note,
    syncVersion: syncVersion ?? this.syncVersion,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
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
      syncVersion: data.syncVersion.present
          ? data.syncVersion.value
          : this.syncVersion,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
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
          ..write('note: $note, ')
          ..write('syncVersion: $syncVersion, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    category,
    amountPaise,
    spentAt,
    method,
    note,
    syncVersion,
    deletedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseRow &&
          other.id == this.id &&
          other.category == this.category &&
          other.amountPaise == this.amountPaise &&
          other.spentAt == this.spentAt &&
          other.method == this.method &&
          other.note == this.note &&
          other.syncVersion == this.syncVersion &&
          other.deletedAt == this.deletedAt &&
          other.updatedAt == this.updatedAt);
}

class ExpensesTableCompanion extends UpdateCompanion<ExpenseRow> {
  final Value<String> id;
  final Value<String> category;
  final Value<int> amountPaise;
  final Value<DateTime> spentAt;
  final Value<String> method;
  final Value<String> note;
  final Value<int> syncVersion;
  final Value<DateTime?> deletedAt;
  final Value<DateTime?> updatedAt;
  final Value<int> rowid;
  const ExpensesTableCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.spentAt = const Value.absent(),
    this.method = const Value.absent(),
    this.note = const Value.absent(),
    this.syncVersion = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpensesTableCompanion.insert({
    required String id,
    required String category,
    required int amountPaise,
    required DateTime spentAt,
    required String method,
    required String note,
    this.syncVersion = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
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
    Expression<int>? syncVersion,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (spentAt != null) 'spent_at': spentAt,
      if (method != null) 'method': method,
      if (note != null) 'note': note,
      if (syncVersion != null) 'sync_version': syncVersion,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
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
    Value<int>? syncVersion,
    Value<DateTime?>? deletedAt,
    Value<DateTime?>? updatedAt,
    Value<int>? rowid,
  }) {
    return ExpensesTableCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      amountPaise: amountPaise ?? this.amountPaise,
      spentAt: spentAt ?? this.spentAt,
      method: method ?? this.method,
      note: note ?? this.note,
      syncVersion: syncVersion ?? this.syncVersion,
      deletedAt: deletedAt ?? this.deletedAt,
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
    if (syncVersion.present) {
      map['sync_version'] = Variable<int>(syncVersion.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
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
    return (StringBuffer('ExpensesTableCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('spentAt: $spentAt, ')
          ..write('method: $method, ')
          ..write('note: $note, ')
          ..write('syncVersion: $syncVersion, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('updatedAt: $updatedAt, ')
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
  static const VerificationMeta _syncVersionMeta = const VerificationMeta(
    'syncVersion',
  );
  @override
  late final GeneratedColumn<int> syncVersion = GeneratedColumn<int>(
    'sync_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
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
    trackingId,
    followUpAt,
    syncVersion,
    deletedAt,
    updatedAt,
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
    if (data.containsKey('tracking_id')) {
      context.handle(
        _trackingIdMeta,
        trackingId.isAcceptableOrUnknown(data['tracking_id']!, _trackingIdMeta),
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
    if (data.containsKey('sync_version')) {
      context.handle(
        _syncVersionMeta,
        syncVersion.isAcceptableOrUnknown(
          data['sync_version']!,
          _syncVersionMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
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
      trackingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tracking_id'],
      ),
      followUpAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}follow_up_at'],
      ),
      syncVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_version'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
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
  final String? trackingId;
  final DateTime? followUpAt;
  final int syncVersion;
  final DateTime? deletedAt;
  final DateTime? updatedAt;
  const ComplaintRow({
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
    required this.syncVersion,
    this.deletedAt,
    this.updatedAt,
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
    if (!nullToAbsent || trackingId != null) {
      map['tracking_id'] = Variable<String>(trackingId);
    }
    if (!nullToAbsent || followUpAt != null) {
      map['follow_up_at'] = Variable<DateTime>(followUpAt);
    }
    map['sync_version'] = Variable<int>(syncVersion);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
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
      trackingId: trackingId == null && nullToAbsent
          ? const Value.absent()
          : Value(trackingId),
      followUpAt: followUpAt == null && nullToAbsent
          ? const Value.absent()
          : Value(followUpAt),
      syncVersion: Value(syncVersion),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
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
      trackingId: serializer.fromJson<String?>(json['trackingId']),
      followUpAt: serializer.fromJson<DateTime?>(json['followUpAt']),
      syncVersion: serializer.fromJson<int>(json['syncVersion']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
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
      'trackingId': serializer.toJson<String?>(trackingId),
      'followUpAt': serializer.toJson<DateTime?>(followUpAt),
      'syncVersion': serializer.toJson<int>(syncVersion),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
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
    Value<String?> trackingId = const Value.absent(),
    Value<DateTime?> followUpAt = const Value.absent(),
    int? syncVersion,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => ComplaintRow(
    id: id ?? this.id,
    customerName: customerName ?? this.customerName,
    category: category ?? this.category,
    description: description ?? this.description,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    billNo: billNo.present ? billNo.value : this.billNo,
    trackingId: trackingId.present ? trackingId.value : this.trackingId,
    followUpAt: followUpAt.present ? followUpAt.value : this.followUpAt,
    syncVersion: syncVersion ?? this.syncVersion,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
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
      trackingId: data.trackingId.present
          ? data.trackingId.value
          : this.trackingId,
      followUpAt: data.followUpAt.present
          ? data.followUpAt.value
          : this.followUpAt,
      syncVersion: data.syncVersion.present
          ? data.syncVersion.value
          : this.syncVersion,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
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
          ..write('trackingId: $trackingId, ')
          ..write('followUpAt: $followUpAt, ')
          ..write('syncVersion: $syncVersion, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('updatedAt: $updatedAt')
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
    trackingId,
    followUpAt,
    syncVersion,
    deletedAt,
    updatedAt,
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
          other.trackingId == this.trackingId &&
          other.followUpAt == this.followUpAt &&
          other.syncVersion == this.syncVersion &&
          other.deletedAt == this.deletedAt &&
          other.updatedAt == this.updatedAt);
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
  final Value<String?> trackingId;
  final Value<DateTime?> followUpAt;
  final Value<int> syncVersion;
  final Value<DateTime?> deletedAt;
  final Value<DateTime?> updatedAt;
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
    this.trackingId = const Value.absent(),
    this.followUpAt = const Value.absent(),
    this.syncVersion = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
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
    this.trackingId = const Value.absent(),
    this.followUpAt = const Value.absent(),
    this.syncVersion = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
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
    Expression<String>? trackingId,
    Expression<DateTime>? followUpAt,
    Expression<int>? syncVersion,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? updatedAt,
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
      if (trackingId != null) 'tracking_id': trackingId,
      if (followUpAt != null) 'follow_up_at': followUpAt,
      if (syncVersion != null) 'sync_version': syncVersion,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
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
    Value<String?>? trackingId,
    Value<DateTime?>? followUpAt,
    Value<int>? syncVersion,
    Value<DateTime?>? deletedAt,
    Value<DateTime?>? updatedAt,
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
      trackingId: trackingId ?? this.trackingId,
      followUpAt: followUpAt ?? this.followUpAt,
      syncVersion: syncVersion ?? this.syncVersion,
      deletedAt: deletedAt ?? this.deletedAt,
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
    if (trackingId.present) {
      map['tracking_id'] = Variable<String>(trackingId.value);
    }
    if (followUpAt.present) {
      map['follow_up_at'] = Variable<DateTime>(followUpAt.value);
    }
    if (syncVersion.present) {
      map['sync_version'] = Variable<int>(syncVersion.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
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
    return (StringBuffer('ComplaintsTableCompanion(')
          ..write('id: $id, ')
          ..write('customerName: $customerName, ')
          ..write('category: $category, ')
          ..write('description: $description, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('billNo: $billNo, ')
          ..write('trackingId: $trackingId, ')
          ..write('followUpAt: $followUpAt, ')
          ..write('syncVersion: $syncVersion, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxTableTable extends SyncOutboxTable
    with TableInfo<$SyncOutboxTableTable, SyncOutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _mutationIdMeta = const VerificationMeta(
    'mutationId',
  );
  @override
  late final GeneratedColumn<String> mutationId = GeneratedColumn<String>(
    'mutation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opMeta = const VerificationMeta('op');
  @override
  late final GeneratedColumn<String> op = GeneratedColumn<String>(
    'op',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseSeqMeta = const VerificationMeta(
    'baseSeq',
  );
  @override
  late final GeneratedColumn<int> baseSeq = GeneratedColumn<int>(
    'base_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mutationId,
    entity,
    entityId,
    op,
    baseSeq,
    payloadJson,
    createdAt,
    attempts,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('mutation_id')) {
      context.handle(
        _mutationIdMeta,
        mutationId.isAcceptableOrUnknown(data['mutation_id']!, _mutationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mutationIdMeta);
    }
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('base_seq')) {
      context.handle(
        _baseSeqMeta,
        baseSeq.isAcceptableOrUnknown(data['base_seq']!, _baseSeqMeta),
      );
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncOutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      mutationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mutation_id'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      op: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op'],
      )!,
      baseSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_seq'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $SyncOutboxTableTable createAlias(String alias) {
    return $SyncOutboxTableTable(attachedDatabase, alias);
  }
}

class SyncOutboxRow extends DataClass implements Insertable<SyncOutboxRow> {
  final int id;
  final String mutationId;
  final String entity;
  final String entityId;
  final String op;
  final int baseSeq;
  final String? payloadJson;
  final DateTime createdAt;
  final int attempts;
  final String? lastError;
  const SyncOutboxRow({
    required this.id,
    required this.mutationId,
    required this.entity,
    required this.entityId,
    required this.op,
    required this.baseSeq,
    this.payloadJson,
    required this.createdAt,
    required this.attempts,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['mutation_id'] = Variable<String>(mutationId);
    map['entity'] = Variable<String>(entity);
    map['entity_id'] = Variable<String>(entityId);
    map['op'] = Variable<String>(op);
    map['base_seq'] = Variable<int>(baseSeq);
    if (!nullToAbsent || payloadJson != null) {
      map['payload_json'] = Variable<String>(payloadJson);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  SyncOutboxTableCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxTableCompanion(
      id: Value(id),
      mutationId: Value(mutationId),
      entity: Value(entity),
      entityId: Value(entityId),
      op: Value(op),
      baseSeq: Value(baseSeq),
      payloadJson: payloadJson == null && nullToAbsent
          ? const Value.absent()
          : Value(payloadJson),
      createdAt: Value(createdAt),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory SyncOutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxRow(
      id: serializer.fromJson<int>(json['id']),
      mutationId: serializer.fromJson<String>(json['mutationId']),
      entity: serializer.fromJson<String>(json['entity']),
      entityId: serializer.fromJson<String>(json['entityId']),
      op: serializer.fromJson<String>(json['op']),
      baseSeq: serializer.fromJson<int>(json['baseSeq']),
      payloadJson: serializer.fromJson<String?>(json['payloadJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'mutationId': serializer.toJson<String>(mutationId),
      'entity': serializer.toJson<String>(entity),
      'entityId': serializer.toJson<String>(entityId),
      'op': serializer.toJson<String>(op),
      'baseSeq': serializer.toJson<int>(baseSeq),
      'payloadJson': serializer.toJson<String?>(payloadJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  SyncOutboxRow copyWith({
    int? id,
    String? mutationId,
    String? entity,
    String? entityId,
    String? op,
    int? baseSeq,
    Value<String?> payloadJson = const Value.absent(),
    DateTime? createdAt,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
  }) => SyncOutboxRow(
    id: id ?? this.id,
    mutationId: mutationId ?? this.mutationId,
    entity: entity ?? this.entity,
    entityId: entityId ?? this.entityId,
    op: op ?? this.op,
    baseSeq: baseSeq ?? this.baseSeq,
    payloadJson: payloadJson.present ? payloadJson.value : this.payloadJson,
    createdAt: createdAt ?? this.createdAt,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  SyncOutboxRow copyWithCompanion(SyncOutboxTableCompanion data) {
    return SyncOutboxRow(
      id: data.id.present ? data.id.value : this.id,
      mutationId: data.mutationId.present
          ? data.mutationId.value
          : this.mutationId,
      entity: data.entity.present ? data.entity.value : this.entity,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      op: data.op.present ? data.op.value : this.op,
      baseSeq: data.baseSeq.present ? data.baseSeq.value : this.baseSeq,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxRow(')
          ..write('id: $id, ')
          ..write('mutationId: $mutationId, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('op: $op, ')
          ..write('baseSeq: $baseSeq, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    mutationId,
    entity,
    entityId,
    op,
    baseSeq,
    payloadJson,
    createdAt,
    attempts,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxRow &&
          other.id == this.id &&
          other.mutationId == this.mutationId &&
          other.entity == this.entity &&
          other.entityId == this.entityId &&
          other.op == this.op &&
          other.baseSeq == this.baseSeq &&
          other.payloadJson == this.payloadJson &&
          other.createdAt == this.createdAt &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError);
}

class SyncOutboxTableCompanion extends UpdateCompanion<SyncOutboxRow> {
  final Value<int> id;
  final Value<String> mutationId;
  final Value<String> entity;
  final Value<String> entityId;
  final Value<String> op;
  final Value<int> baseSeq;
  final Value<String?> payloadJson;
  final Value<DateTime> createdAt;
  final Value<int> attempts;
  final Value<String?> lastError;
  const SyncOutboxTableCompanion({
    this.id = const Value.absent(),
    this.mutationId = const Value.absent(),
    this.entity = const Value.absent(),
    this.entityId = const Value.absent(),
    this.op = const Value.absent(),
    this.baseSeq = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
  });
  SyncOutboxTableCompanion.insert({
    this.id = const Value.absent(),
    required String mutationId,
    required String entity,
    required String entityId,
    required String op,
    this.baseSeq = const Value.absent(),
    this.payloadJson = const Value.absent(),
    required DateTime createdAt,
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
  }) : mutationId = Value(mutationId),
       entity = Value(entity),
       entityId = Value(entityId),
       op = Value(op),
       createdAt = Value(createdAt);
  static Insertable<SyncOutboxRow> custom({
    Expression<int>? id,
    Expression<String>? mutationId,
    Expression<String>? entity,
    Expression<String>? entityId,
    Expression<String>? op,
    Expression<int>? baseSeq,
    Expression<String>? payloadJson,
    Expression<DateTime>? createdAt,
    Expression<int>? attempts,
    Expression<String>? lastError,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mutationId != null) 'mutation_id': mutationId,
      if (entity != null) 'entity': entity,
      if (entityId != null) 'entity_id': entityId,
      if (op != null) 'op': op,
      if (baseSeq != null) 'base_seq': baseSeq,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (createdAt != null) 'created_at': createdAt,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
    });
  }

  SyncOutboxTableCompanion copyWith({
    Value<int>? id,
    Value<String>? mutationId,
    Value<String>? entity,
    Value<String>? entityId,
    Value<String>? op,
    Value<int>? baseSeq,
    Value<String?>? payloadJson,
    Value<DateTime>? createdAt,
    Value<int>? attempts,
    Value<String?>? lastError,
  }) {
    return SyncOutboxTableCompanion(
      id: id ?? this.id,
      mutationId: mutationId ?? this.mutationId,
      entity: entity ?? this.entity,
      entityId: entityId ?? this.entityId,
      op: op ?? this.op,
      baseSeq: baseSeq ?? this.baseSeq,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (mutationId.present) {
      map['mutation_id'] = Variable<String>(mutationId.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (baseSeq.present) {
      map['base_seq'] = Variable<int>(baseSeq.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxTableCompanion(')
          ..write('id: $id, ')
          ..write('mutationId: $mutationId, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('op: $op, ')
          ..write('baseSeq: $baseSeq, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }
}

class $SyncMetaTableTable extends SyncMetaTable
    with TableInfo<$SyncMetaTableTable, SyncMetaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetaTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSeqMeta = const VerificationMeta(
    'lastSeq',
  );
  @override
  late final GeneratedColumn<int> lastSeq = GeneratedColumn<int>(
    'last_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _epochMeta = const VerificationMeta('epoch');
  @override
  late final GeneratedColumn<int> epoch = GeneratedColumn<int>(
    'epoch',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _lastSyncAtMeta = const VerificationMeta(
    'lastSyncAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncAt = GeneratedColumn<DateTime>(
    'last_sync_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deviceId,
    accountId,
    email,
    lastSeq,
    epoch,
    lastSyncAt,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_meta_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncMetaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('last_seq')) {
      context.handle(
        _lastSeqMeta,
        lastSeq.isAcceptableOrUnknown(data['last_seq']!, _lastSeqMeta),
      );
    }
    if (data.containsKey('epoch')) {
      context.handle(
        _epochMeta,
        epoch.isAcceptableOrUnknown(data['epoch']!, _epochMeta),
      );
    }
    if (data.containsKey('last_sync_at')) {
      context.handle(
        _lastSyncAtMeta,
        lastSyncAt.isAcceptableOrUnknown(
          data['last_sync_at']!,
          _lastSyncAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncMetaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetaRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      ),
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      lastSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_seq'],
      )!,
      epoch: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}epoch'],
      )!,
      lastSyncAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_sync_at'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $SyncMetaTableTable createAlias(String alias) {
    return $SyncMetaTableTable(attachedDatabase, alias);
  }
}

class SyncMetaRow extends DataClass implements Insertable<SyncMetaRow> {
  final int id;
  final String? deviceId;
  final String? accountId;
  final String? email;
  final int lastSeq;
  final int epoch;
  final DateTime? lastSyncAt;
  final String? lastError;
  const SyncMetaRow({
    required this.id,
    this.deviceId,
    this.accountId,
    this.email,
    required this.lastSeq,
    required this.epoch,
    this.lastSyncAt,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || deviceId != null) {
      map['device_id'] = Variable<String>(deviceId);
    }
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<String>(accountId);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    map['last_seq'] = Variable<int>(lastSeq);
    map['epoch'] = Variable<int>(epoch);
    if (!nullToAbsent || lastSyncAt != null) {
      map['last_sync_at'] = Variable<DateTime>(lastSyncAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  SyncMetaTableCompanion toCompanion(bool nullToAbsent) {
    return SyncMetaTableCompanion(
      id: Value(id),
      deviceId: deviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceId),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      lastSeq: Value(lastSeq),
      epoch: Value(epoch),
      lastSyncAt: lastSyncAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory SyncMetaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetaRow(
      id: serializer.fromJson<int>(json['id']),
      deviceId: serializer.fromJson<String?>(json['deviceId']),
      accountId: serializer.fromJson<String?>(json['accountId']),
      email: serializer.fromJson<String?>(json['email']),
      lastSeq: serializer.fromJson<int>(json['lastSeq']),
      epoch: serializer.fromJson<int>(json['epoch']),
      lastSyncAt: serializer.fromJson<DateTime?>(json['lastSyncAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'deviceId': serializer.toJson<String?>(deviceId),
      'accountId': serializer.toJson<String?>(accountId),
      'email': serializer.toJson<String?>(email),
      'lastSeq': serializer.toJson<int>(lastSeq),
      'epoch': serializer.toJson<int>(epoch),
      'lastSyncAt': serializer.toJson<DateTime?>(lastSyncAt),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  SyncMetaRow copyWith({
    int? id,
    Value<String?> deviceId = const Value.absent(),
    Value<String?> accountId = const Value.absent(),
    Value<String?> email = const Value.absent(),
    int? lastSeq,
    int? epoch,
    Value<DateTime?> lastSyncAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
  }) => SyncMetaRow(
    id: id ?? this.id,
    deviceId: deviceId.present ? deviceId.value : this.deviceId,
    accountId: accountId.present ? accountId.value : this.accountId,
    email: email.present ? email.value : this.email,
    lastSeq: lastSeq ?? this.lastSeq,
    epoch: epoch ?? this.epoch,
    lastSyncAt: lastSyncAt.present ? lastSyncAt.value : this.lastSyncAt,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  SyncMetaRow copyWithCompanion(SyncMetaTableCompanion data) {
    return SyncMetaRow(
      id: data.id.present ? data.id.value : this.id,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      email: data.email.present ? data.email.value : this.email,
      lastSeq: data.lastSeq.present ? data.lastSeq.value : this.lastSeq,
      epoch: data.epoch.present ? data.epoch.value : this.epoch,
      lastSyncAt: data.lastSyncAt.present
          ? data.lastSyncAt.value
          : this.lastSyncAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetaRow(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('accountId: $accountId, ')
          ..write('email: $email, ')
          ..write('lastSeq: $lastSeq, ')
          ..write('epoch: $epoch, ')
          ..write('lastSyncAt: $lastSyncAt, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deviceId,
    accountId,
    email,
    lastSeq,
    epoch,
    lastSyncAt,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetaRow &&
          other.id == this.id &&
          other.deviceId == this.deviceId &&
          other.accountId == this.accountId &&
          other.email == this.email &&
          other.lastSeq == this.lastSeq &&
          other.epoch == this.epoch &&
          other.lastSyncAt == this.lastSyncAt &&
          other.lastError == this.lastError);
}

class SyncMetaTableCompanion extends UpdateCompanion<SyncMetaRow> {
  final Value<int> id;
  final Value<String?> deviceId;
  final Value<String?> accountId;
  final Value<String?> email;
  final Value<int> lastSeq;
  final Value<int> epoch;
  final Value<DateTime?> lastSyncAt;
  final Value<String?> lastError;
  const SyncMetaTableCompanion({
    this.id = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.email = const Value.absent(),
    this.lastSeq = const Value.absent(),
    this.epoch = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
    this.lastError = const Value.absent(),
  });
  SyncMetaTableCompanion.insert({
    this.id = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.email = const Value.absent(),
    this.lastSeq = const Value.absent(),
    this.epoch = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
    this.lastError = const Value.absent(),
  });
  static Insertable<SyncMetaRow> custom({
    Expression<int>? id,
    Expression<String>? deviceId,
    Expression<String>? accountId,
    Expression<String>? email,
    Expression<int>? lastSeq,
    Expression<int>? epoch,
    Expression<DateTime>? lastSyncAt,
    Expression<String>? lastError,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deviceId != null) 'device_id': deviceId,
      if (accountId != null) 'account_id': accountId,
      if (email != null) 'email': email,
      if (lastSeq != null) 'last_seq': lastSeq,
      if (epoch != null) 'epoch': epoch,
      if (lastSyncAt != null) 'last_sync_at': lastSyncAt,
      if (lastError != null) 'last_error': lastError,
    });
  }

  SyncMetaTableCompanion copyWith({
    Value<int>? id,
    Value<String?>? deviceId,
    Value<String?>? accountId,
    Value<String?>? email,
    Value<int>? lastSeq,
    Value<int>? epoch,
    Value<DateTime?>? lastSyncAt,
    Value<String?>? lastError,
  }) {
    return SyncMetaTableCompanion(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      accountId: accountId ?? this.accountId,
      email: email ?? this.email,
      lastSeq: lastSeq ?? this.lastSeq,
      epoch: epoch ?? this.epoch,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      lastError: lastError ?? this.lastError,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (lastSeq.present) {
      map['last_seq'] = Variable<int>(lastSeq.value);
    }
    if (epoch.present) {
      map['epoch'] = Variable<int>(epoch.value);
    }
    if (lastSyncAt.present) {
      map['last_sync_at'] = Variable<DateTime>(lastSyncAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetaTableCompanion(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('accountId: $accountId, ')
          ..write('email: $email, ')
          ..write('lastSeq: $lastSeq, ')
          ..write('epoch: $epoch, ')
          ..write('lastSyncAt: $lastSyncAt, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }
}

class $SyncConflictsTableTable extends SyncConflictsTable
    with TableInfo<$SyncConflictsTableTable, SyncConflictRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncConflictsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _mutationIdMeta = const VerificationMeta(
    'mutationId',
  );
  @override
  late final GeneratedColumn<String> mutationId = GeneratedColumn<String>(
    'mutation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localPayloadJsonMeta = const VerificationMeta(
    'localPayloadJson',
  );
  @override
  late final GeneratedColumn<String> localPayloadJson = GeneratedColumn<String>(
    'local_payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverPayloadJsonMeta = const VerificationMeta(
    'serverPayloadJson',
  );
  @override
  late final GeneratedColumn<String> serverPayloadJson =
      GeneratedColumn<String>(
        'server_payload_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<int> serverVersion = GeneratedColumn<int>(
    'server_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mutationId,
    entity,
    entityId,
    localPayloadJson,
    serverPayloadJson,
    serverVersion,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_conflicts_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncConflictRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('mutation_id')) {
      context.handle(
        _mutationIdMeta,
        mutationId.isAcceptableOrUnknown(data['mutation_id']!, _mutationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mutationIdMeta);
    }
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('local_payload_json')) {
      context.handle(
        _localPayloadJsonMeta,
        localPayloadJson.isAcceptableOrUnknown(
          data['local_payload_json']!,
          _localPayloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localPayloadJsonMeta);
    }
    if (data.containsKey('server_payload_json')) {
      context.handle(
        _serverPayloadJsonMeta,
        serverPayloadJson.isAcceptableOrUnknown(
          data['server_payload_json']!,
          _serverPayloadJsonMeta,
        ),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncConflictRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncConflictRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      mutationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mutation_id'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      localPayloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_payload_json'],
      )!,
      serverPayloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_payload_json'],
      ),
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SyncConflictsTableTable createAlias(String alias) {
    return $SyncConflictsTableTable(attachedDatabase, alias);
  }
}

class SyncConflictRow extends DataClass implements Insertable<SyncConflictRow> {
  final int id;
  final String mutationId;
  final String entity;
  final String entityId;
  final String localPayloadJson;
  final String? serverPayloadJson;
  final int serverVersion;
  final DateTime createdAt;
  const SyncConflictRow({
    required this.id,
    required this.mutationId,
    required this.entity,
    required this.entityId,
    required this.localPayloadJson,
    this.serverPayloadJson,
    required this.serverVersion,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['mutation_id'] = Variable<String>(mutationId);
    map['entity'] = Variable<String>(entity);
    map['entity_id'] = Variable<String>(entityId);
    map['local_payload_json'] = Variable<String>(localPayloadJson);
    if (!nullToAbsent || serverPayloadJson != null) {
      map['server_payload_json'] = Variable<String>(serverPayloadJson);
    }
    map['server_version'] = Variable<int>(serverVersion);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SyncConflictsTableCompanion toCompanion(bool nullToAbsent) {
    return SyncConflictsTableCompanion(
      id: Value(id),
      mutationId: Value(mutationId),
      entity: Value(entity),
      entityId: Value(entityId),
      localPayloadJson: Value(localPayloadJson),
      serverPayloadJson: serverPayloadJson == null && nullToAbsent
          ? const Value.absent()
          : Value(serverPayloadJson),
      serverVersion: Value(serverVersion),
      createdAt: Value(createdAt),
    );
  }

  factory SyncConflictRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncConflictRow(
      id: serializer.fromJson<int>(json['id']),
      mutationId: serializer.fromJson<String>(json['mutationId']),
      entity: serializer.fromJson<String>(json['entity']),
      entityId: serializer.fromJson<String>(json['entityId']),
      localPayloadJson: serializer.fromJson<String>(json['localPayloadJson']),
      serverPayloadJson: serializer.fromJson<String?>(
        json['serverPayloadJson'],
      ),
      serverVersion: serializer.fromJson<int>(json['serverVersion']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'mutationId': serializer.toJson<String>(mutationId),
      'entity': serializer.toJson<String>(entity),
      'entityId': serializer.toJson<String>(entityId),
      'localPayloadJson': serializer.toJson<String>(localPayloadJson),
      'serverPayloadJson': serializer.toJson<String?>(serverPayloadJson),
      'serverVersion': serializer.toJson<int>(serverVersion),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SyncConflictRow copyWith({
    int? id,
    String? mutationId,
    String? entity,
    String? entityId,
    String? localPayloadJson,
    Value<String?> serverPayloadJson = const Value.absent(),
    int? serverVersion,
    DateTime? createdAt,
  }) => SyncConflictRow(
    id: id ?? this.id,
    mutationId: mutationId ?? this.mutationId,
    entity: entity ?? this.entity,
    entityId: entityId ?? this.entityId,
    localPayloadJson: localPayloadJson ?? this.localPayloadJson,
    serverPayloadJson: serverPayloadJson.present
        ? serverPayloadJson.value
        : this.serverPayloadJson,
    serverVersion: serverVersion ?? this.serverVersion,
    createdAt: createdAt ?? this.createdAt,
  );
  SyncConflictRow copyWithCompanion(SyncConflictsTableCompanion data) {
    return SyncConflictRow(
      id: data.id.present ? data.id.value : this.id,
      mutationId: data.mutationId.present
          ? data.mutationId.value
          : this.mutationId,
      entity: data.entity.present ? data.entity.value : this.entity,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      localPayloadJson: data.localPayloadJson.present
          ? data.localPayloadJson.value
          : this.localPayloadJson,
      serverPayloadJson: data.serverPayloadJson.present
          ? data.serverPayloadJson.value
          : this.serverPayloadJson,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncConflictRow(')
          ..write('id: $id, ')
          ..write('mutationId: $mutationId, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('localPayloadJson: $localPayloadJson, ')
          ..write('serverPayloadJson: $serverPayloadJson, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    mutationId,
    entity,
    entityId,
    localPayloadJson,
    serverPayloadJson,
    serverVersion,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncConflictRow &&
          other.id == this.id &&
          other.mutationId == this.mutationId &&
          other.entity == this.entity &&
          other.entityId == this.entityId &&
          other.localPayloadJson == this.localPayloadJson &&
          other.serverPayloadJson == this.serverPayloadJson &&
          other.serverVersion == this.serverVersion &&
          other.createdAt == this.createdAt);
}

class SyncConflictsTableCompanion extends UpdateCompanion<SyncConflictRow> {
  final Value<int> id;
  final Value<String> mutationId;
  final Value<String> entity;
  final Value<String> entityId;
  final Value<String> localPayloadJson;
  final Value<String?> serverPayloadJson;
  final Value<int> serverVersion;
  final Value<DateTime> createdAt;
  const SyncConflictsTableCompanion({
    this.id = const Value.absent(),
    this.mutationId = const Value.absent(),
    this.entity = const Value.absent(),
    this.entityId = const Value.absent(),
    this.localPayloadJson = const Value.absent(),
    this.serverPayloadJson = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SyncConflictsTableCompanion.insert({
    this.id = const Value.absent(),
    required String mutationId,
    required String entity,
    required String entityId,
    required String localPayloadJson,
    this.serverPayloadJson = const Value.absent(),
    this.serverVersion = const Value.absent(),
    required DateTime createdAt,
  }) : mutationId = Value(mutationId),
       entity = Value(entity),
       entityId = Value(entityId),
       localPayloadJson = Value(localPayloadJson),
       createdAt = Value(createdAt);
  static Insertable<SyncConflictRow> custom({
    Expression<int>? id,
    Expression<String>? mutationId,
    Expression<String>? entity,
    Expression<String>? entityId,
    Expression<String>? localPayloadJson,
    Expression<String>? serverPayloadJson,
    Expression<int>? serverVersion,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mutationId != null) 'mutation_id': mutationId,
      if (entity != null) 'entity': entity,
      if (entityId != null) 'entity_id': entityId,
      if (localPayloadJson != null) 'local_payload_json': localPayloadJson,
      if (serverPayloadJson != null) 'server_payload_json': serverPayloadJson,
      if (serverVersion != null) 'server_version': serverVersion,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SyncConflictsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? mutationId,
    Value<String>? entity,
    Value<String>? entityId,
    Value<String>? localPayloadJson,
    Value<String?>? serverPayloadJson,
    Value<int>? serverVersion,
    Value<DateTime>? createdAt,
  }) {
    return SyncConflictsTableCompanion(
      id: id ?? this.id,
      mutationId: mutationId ?? this.mutationId,
      entity: entity ?? this.entity,
      entityId: entityId ?? this.entityId,
      localPayloadJson: localPayloadJson ?? this.localPayloadJson,
      serverPayloadJson: serverPayloadJson ?? this.serverPayloadJson,
      serverVersion: serverVersion ?? this.serverVersion,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (mutationId.present) {
      map['mutation_id'] = Variable<String>(mutationId.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (localPayloadJson.present) {
      map['local_payload_json'] = Variable<String>(localPayloadJson.value);
    }
    if (serverPayloadJson.present) {
      map['server_payload_json'] = Variable<String>(serverPayloadJson.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<int>(serverVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncConflictsTableCompanion(')
          ..write('id: $id, ')
          ..write('mutationId: $mutationId, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('localPayloadJson: $localPayloadJson, ')
          ..write('serverPayloadJson: $serverPayloadJson, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SyncEventsTableTable extends SyncEventsTable
    with TableInfo<$SyncEventsTableTable, SyncEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncEventsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pushedMeta = const VerificationMeta('pushed');
  @override
  late final GeneratedColumn<int> pushed = GeneratedColumn<int>(
    'pushed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pulledMeta = const VerificationMeta('pulled');
  @override
  late final GeneratedColumn<int> pulled = GeneratedColumn<int>(
    'pulled',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _okMeta = const VerificationMeta('ok');
  @override
  late final GeneratedColumn<bool> ok = GeneratedColumn<bool>(
    'ok',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ok" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    at,
    kind,
    summary,
    pushed,
    pulled,
    durationMs,
    ok,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_events_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('pushed')) {
      context.handle(
        _pushedMeta,
        pushed.isAcceptableOrUnknown(data['pushed']!, _pushedMeta),
      );
    }
    if (data.containsKey('pulled')) {
      context.handle(
        _pulledMeta,
        pulled.isAcceptableOrUnknown(data['pulled']!, _pulledMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('ok')) {
      context.handle(_okMeta, ok.isAcceptableOrUnknown(data['ok']!, _okMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      pushed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pushed'],
      )!,
      pulled: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pulled'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      ok: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ok'],
      )!,
    );
  }

  @override
  $SyncEventsTableTable createAlias(String alias) {
    return $SyncEventsTableTable(attachedDatabase, alias);
  }
}

class SyncEventRow extends DataClass implements Insertable<SyncEventRow> {
  final int id;
  final DateTime at;
  final String kind;
  final String summary;
  final int pushed;
  final int pulled;
  final int durationMs;
  final bool ok;
  const SyncEventRow({
    required this.id,
    required this.at,
    required this.kind,
    required this.summary,
    required this.pushed,
    required this.pulled,
    required this.durationMs,
    required this.ok,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['at'] = Variable<DateTime>(at);
    map['kind'] = Variable<String>(kind);
    map['summary'] = Variable<String>(summary);
    map['pushed'] = Variable<int>(pushed);
    map['pulled'] = Variable<int>(pulled);
    map['duration_ms'] = Variable<int>(durationMs);
    map['ok'] = Variable<bool>(ok);
    return map;
  }

  SyncEventsTableCompanion toCompanion(bool nullToAbsent) {
    return SyncEventsTableCompanion(
      id: Value(id),
      at: Value(at),
      kind: Value(kind),
      summary: Value(summary),
      pushed: Value(pushed),
      pulled: Value(pulled),
      durationMs: Value(durationMs),
      ok: Value(ok),
    );
  }

  factory SyncEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncEventRow(
      id: serializer.fromJson<int>(json['id']),
      at: serializer.fromJson<DateTime>(json['at']),
      kind: serializer.fromJson<String>(json['kind']),
      summary: serializer.fromJson<String>(json['summary']),
      pushed: serializer.fromJson<int>(json['pushed']),
      pulled: serializer.fromJson<int>(json['pulled']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      ok: serializer.fromJson<bool>(json['ok']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'at': serializer.toJson<DateTime>(at),
      'kind': serializer.toJson<String>(kind),
      'summary': serializer.toJson<String>(summary),
      'pushed': serializer.toJson<int>(pushed),
      'pulled': serializer.toJson<int>(pulled),
      'durationMs': serializer.toJson<int>(durationMs),
      'ok': serializer.toJson<bool>(ok),
    };
  }

  SyncEventRow copyWith({
    int? id,
    DateTime? at,
    String? kind,
    String? summary,
    int? pushed,
    int? pulled,
    int? durationMs,
    bool? ok,
  }) => SyncEventRow(
    id: id ?? this.id,
    at: at ?? this.at,
    kind: kind ?? this.kind,
    summary: summary ?? this.summary,
    pushed: pushed ?? this.pushed,
    pulled: pulled ?? this.pulled,
    durationMs: durationMs ?? this.durationMs,
    ok: ok ?? this.ok,
  );
  SyncEventRow copyWithCompanion(SyncEventsTableCompanion data) {
    return SyncEventRow(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      kind: data.kind.present ? data.kind.value : this.kind,
      summary: data.summary.present ? data.summary.value : this.summary,
      pushed: data.pushed.present ? data.pushed.value : this.pushed,
      pulled: data.pulled.present ? data.pulled.value : this.pulled,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      ok: data.ok.present ? data.ok.value : this.ok,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncEventRow(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('kind: $kind, ')
          ..write('summary: $summary, ')
          ..write('pushed: $pushed, ')
          ..write('pulled: $pulled, ')
          ..write('durationMs: $durationMs, ')
          ..write('ok: $ok')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, at, kind, summary, pushed, pulled, durationMs, ok);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncEventRow &&
          other.id == this.id &&
          other.at == this.at &&
          other.kind == this.kind &&
          other.summary == this.summary &&
          other.pushed == this.pushed &&
          other.pulled == this.pulled &&
          other.durationMs == this.durationMs &&
          other.ok == this.ok);
}

class SyncEventsTableCompanion extends UpdateCompanion<SyncEventRow> {
  final Value<int> id;
  final Value<DateTime> at;
  final Value<String> kind;
  final Value<String> summary;
  final Value<int> pushed;
  final Value<int> pulled;
  final Value<int> durationMs;
  final Value<bool> ok;
  const SyncEventsTableCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.kind = const Value.absent(),
    this.summary = const Value.absent(),
    this.pushed = const Value.absent(),
    this.pulled = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.ok = const Value.absent(),
  });
  SyncEventsTableCompanion.insert({
    this.id = const Value.absent(),
    required DateTime at,
    required String kind,
    required String summary,
    this.pushed = const Value.absent(),
    this.pulled = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.ok = const Value.absent(),
  }) : at = Value(at),
       kind = Value(kind),
       summary = Value(summary);
  static Insertable<SyncEventRow> custom({
    Expression<int>? id,
    Expression<DateTime>? at,
    Expression<String>? kind,
    Expression<String>? summary,
    Expression<int>? pushed,
    Expression<int>? pulled,
    Expression<int>? durationMs,
    Expression<bool>? ok,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (kind != null) 'kind': kind,
      if (summary != null) 'summary': summary,
      if (pushed != null) 'pushed': pushed,
      if (pulled != null) 'pulled': pulled,
      if (durationMs != null) 'duration_ms': durationMs,
      if (ok != null) 'ok': ok,
    });
  }

  SyncEventsTableCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? at,
    Value<String>? kind,
    Value<String>? summary,
    Value<int>? pushed,
    Value<int>? pulled,
    Value<int>? durationMs,
    Value<bool>? ok,
  }) {
    return SyncEventsTableCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      kind: kind ?? this.kind,
      summary: summary ?? this.summary,
      pushed: pushed ?? this.pushed,
      pulled: pulled ?? this.pulled,
      durationMs: durationMs ?? this.durationMs,
      ok: ok ?? this.ok,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (pushed.present) {
      map['pushed'] = Variable<int>(pushed.value);
    }
    if (pulled.present) {
      map['pulled'] = Variable<int>(pulled.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (ok.present) {
      map['ok'] = Variable<bool>(ok.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncEventsTableCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('kind: $kind, ')
          ..write('summary: $summary, ')
          ..write('pushed: $pushed, ')
          ..write('pulled: $pulled, ')
          ..write('durationMs: $durationMs, ')
          ..write('ok: $ok')
          ..write(')'))
        .toString();
  }
}

class $BillActivityTableTable extends BillActivityTable
    with TableInfo<$BillActivityTableTable, BillActivityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillActivityTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailJsonMeta = const VerificationMeta(
    'detailJson',
  );
  @override
  late final GeneratedColumn<String> detailJson = GeneratedColumn<String>(
    'detail_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _actorMeta = const VerificationMeta('actor');
  @override
  late final GeneratedColumn<String> actor = GeneratedColumn<String>(
    'actor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('This device'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    billId,
    kind,
    summary,
    detailJson,
    createdAt,
    actor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bill_activity_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<BillActivityRow> instance, {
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
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('detail_json')) {
      context.handle(
        _detailJsonMeta,
        detailJson.isAcceptableOrUnknown(data['detail_json']!, _detailJsonMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('actor')) {
      context.handle(
        _actorMeta,
        actor.isAcceptableOrUnknown(data['actor']!, _actorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BillActivityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BillActivityRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      billId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bill_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      detailJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail_json'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      actor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor'],
      )!,
    );
  }

  @override
  $BillActivityTableTable createAlias(String alias) {
    return $BillActivityTableTable(attachedDatabase, alias);
  }
}

class BillActivityRow extends DataClass implements Insertable<BillActivityRow> {
  final String id;
  final String billId;
  final String kind;
  final String summary;
  final String? detailJson;
  final DateTime createdAt;
  final String actor;
  const BillActivityRow({
    required this.id,
    required this.billId,
    required this.kind,
    required this.summary,
    this.detailJson,
    required this.createdAt,
    required this.actor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['bill_id'] = Variable<String>(billId);
    map['kind'] = Variable<String>(kind);
    map['summary'] = Variable<String>(summary);
    if (!nullToAbsent || detailJson != null) {
      map['detail_json'] = Variable<String>(detailJson);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['actor'] = Variable<String>(actor);
    return map;
  }

  BillActivityTableCompanion toCompanion(bool nullToAbsent) {
    return BillActivityTableCompanion(
      id: Value(id),
      billId: Value(billId),
      kind: Value(kind),
      summary: Value(summary),
      detailJson: detailJson == null && nullToAbsent
          ? const Value.absent()
          : Value(detailJson),
      createdAt: Value(createdAt),
      actor: Value(actor),
    );
  }

  factory BillActivityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BillActivityRow(
      id: serializer.fromJson<String>(json['id']),
      billId: serializer.fromJson<String>(json['billId']),
      kind: serializer.fromJson<String>(json['kind']),
      summary: serializer.fromJson<String>(json['summary']),
      detailJson: serializer.fromJson<String?>(json['detailJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      actor: serializer.fromJson<String>(json['actor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'billId': serializer.toJson<String>(billId),
      'kind': serializer.toJson<String>(kind),
      'summary': serializer.toJson<String>(summary),
      'detailJson': serializer.toJson<String?>(detailJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'actor': serializer.toJson<String>(actor),
    };
  }

  BillActivityRow copyWith({
    String? id,
    String? billId,
    String? kind,
    String? summary,
    Value<String?> detailJson = const Value.absent(),
    DateTime? createdAt,
    String? actor,
  }) => BillActivityRow(
    id: id ?? this.id,
    billId: billId ?? this.billId,
    kind: kind ?? this.kind,
    summary: summary ?? this.summary,
    detailJson: detailJson.present ? detailJson.value : this.detailJson,
    createdAt: createdAt ?? this.createdAt,
    actor: actor ?? this.actor,
  );
  BillActivityRow copyWithCompanion(BillActivityTableCompanion data) {
    return BillActivityRow(
      id: data.id.present ? data.id.value : this.id,
      billId: data.billId.present ? data.billId.value : this.billId,
      kind: data.kind.present ? data.kind.value : this.kind,
      summary: data.summary.present ? data.summary.value : this.summary,
      detailJson: data.detailJson.present
          ? data.detailJson.value
          : this.detailJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      actor: data.actor.present ? data.actor.value : this.actor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BillActivityRow(')
          ..write('id: $id, ')
          ..write('billId: $billId, ')
          ..write('kind: $kind, ')
          ..write('summary: $summary, ')
          ..write('detailJson: $detailJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('actor: $actor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, billId, kind, summary, detailJson, createdAt, actor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BillActivityRow &&
          other.id == this.id &&
          other.billId == this.billId &&
          other.kind == this.kind &&
          other.summary == this.summary &&
          other.detailJson == this.detailJson &&
          other.createdAt == this.createdAt &&
          other.actor == this.actor);
}

class BillActivityTableCompanion extends UpdateCompanion<BillActivityRow> {
  final Value<String> id;
  final Value<String> billId;
  final Value<String> kind;
  final Value<String> summary;
  final Value<String?> detailJson;
  final Value<DateTime> createdAt;
  final Value<String> actor;
  final Value<int> rowid;
  const BillActivityTableCompanion({
    this.id = const Value.absent(),
    this.billId = const Value.absent(),
    this.kind = const Value.absent(),
    this.summary = const Value.absent(),
    this.detailJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.actor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BillActivityTableCompanion.insert({
    required String id,
    required String billId,
    required String kind,
    required String summary,
    this.detailJson = const Value.absent(),
    required DateTime createdAt,
    this.actor = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       billId = Value(billId),
       kind = Value(kind),
       summary = Value(summary),
       createdAt = Value(createdAt);
  static Insertable<BillActivityRow> custom({
    Expression<String>? id,
    Expression<String>? billId,
    Expression<String>? kind,
    Expression<String>? summary,
    Expression<String>? detailJson,
    Expression<DateTime>? createdAt,
    Expression<String>? actor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (billId != null) 'bill_id': billId,
      if (kind != null) 'kind': kind,
      if (summary != null) 'summary': summary,
      if (detailJson != null) 'detail_json': detailJson,
      if (createdAt != null) 'created_at': createdAt,
      if (actor != null) 'actor': actor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BillActivityTableCompanion copyWith({
    Value<String>? id,
    Value<String>? billId,
    Value<String>? kind,
    Value<String>? summary,
    Value<String?>? detailJson,
    Value<DateTime>? createdAt,
    Value<String>? actor,
    Value<int>? rowid,
  }) {
    return BillActivityTableCompanion(
      id: id ?? this.id,
      billId: billId ?? this.billId,
      kind: kind ?? this.kind,
      summary: summary ?? this.summary,
      detailJson: detailJson ?? this.detailJson,
      createdAt: createdAt ?? this.createdAt,
      actor: actor ?? this.actor,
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
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (detailJson.present) {
      map['detail_json'] = Variable<String>(detailJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (actor.present) {
      map['actor'] = Variable<String>(actor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillActivityTableCompanion(')
          ..write('id: $id, ')
          ..write('billId: $billId, ')
          ..write('kind: $kind, ')
          ..write('summary: $summary, ')
          ..write('detailJson: $detailJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('actor: $actor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RemittancesTableTable extends RemittancesTable
    with TableInfo<$RemittancesTableTable, RemittanceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemittancesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<DateTime> periodStart = GeneratedColumn<DateTime>(
    'period_start',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodEndMeta = const VerificationMeta(
    'periodEnd',
  );
  @override
  late final GeneratedColumn<DateTime> periodEnd = GeneratedColumn<DateTime>(
    'period_end',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _grossPaiseMeta = const VerificationMeta(
    'grossPaise',
  );
  @override
  late final GeneratedColumn<int> grossPaise = GeneratedColumn<int>(
    'gross_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commissionPaiseMeta = const VerificationMeta(
    'commissionPaise',
  );
  @override
  late final GeneratedColumn<int> commissionPaise = GeneratedColumn<int>(
    'commission_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payablePaiseMeta = const VerificationMeta(
    'payablePaise',
  );
  @override
  late final GeneratedColumn<int> payablePaise = GeneratedColumn<int>(
    'payable_paise',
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
  static const VerificationMeta _bookingCountMeta = const VerificationMeta(
    'bookingCount',
  );
  @override
  late final GeneratedColumn<int> bookingCount = GeneratedColumn<int>(
    'booking_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _excludedPendingCountMeta =
      const VerificationMeta('excludedPendingCount');
  @override
  late final GeneratedColumn<int> excludedPendingCount = GeneratedColumn<int>(
    'excluded_pending_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _syncVersionMeta = const VerificationMeta(
    'syncVersion',
  );
  @override
  late final GeneratedColumn<int> syncVersion = GeneratedColumn<int>(
    'sync_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    periodStart,
    periodEnd,
    grossPaise,
    commissionPaise,
    payablePaise,
    billCount,
    bookingCount,
    excludedPendingCount,
    note,
    createdAt,
    syncVersion,
    deletedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'remittances_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<RemittanceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_periodStartMeta);
    }
    if (data.containsKey('period_end')) {
      context.handle(
        _periodEndMeta,
        periodEnd.isAcceptableOrUnknown(data['period_end']!, _periodEndMeta),
      );
    } else if (isInserting) {
      context.missing(_periodEndMeta);
    }
    if (data.containsKey('gross_paise')) {
      context.handle(
        _grossPaiseMeta,
        grossPaise.isAcceptableOrUnknown(data['gross_paise']!, _grossPaiseMeta),
      );
    } else if (isInserting) {
      context.missing(_grossPaiseMeta);
    }
    if (data.containsKey('commission_paise')) {
      context.handle(
        _commissionPaiseMeta,
        commissionPaise.isAcceptableOrUnknown(
          data['commission_paise']!,
          _commissionPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_commissionPaiseMeta);
    }
    if (data.containsKey('payable_paise')) {
      context.handle(
        _payablePaiseMeta,
        payablePaise.isAcceptableOrUnknown(
          data['payable_paise']!,
          _payablePaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payablePaiseMeta);
    }
    if (data.containsKey('bill_count')) {
      context.handle(
        _billCountMeta,
        billCount.isAcceptableOrUnknown(data['bill_count']!, _billCountMeta),
      );
    } else if (isInserting) {
      context.missing(_billCountMeta);
    }
    if (data.containsKey('booking_count')) {
      context.handle(
        _bookingCountMeta,
        bookingCount.isAcceptableOrUnknown(
          data['booking_count']!,
          _bookingCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bookingCountMeta);
    }
    if (data.containsKey('excluded_pending_count')) {
      context.handle(
        _excludedPendingCountMeta,
        excludedPendingCount.isAcceptableOrUnknown(
          data['excluded_pending_count']!,
          _excludedPendingCountMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('sync_version')) {
      context.handle(
        _syncVersionMeta,
        syncVersion.isAcceptableOrUnknown(
          data['sync_version']!,
          _syncVersionMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RemittanceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RemittanceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}period_start'],
      )!,
      periodEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}period_end'],
      )!,
      grossPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gross_paise'],
      )!,
      commissionPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}commission_paise'],
      )!,
      payablePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}payable_paise'],
      )!,
      billCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bill_count'],
      )!,
      bookingCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}booking_count'],
      )!,
      excludedPendingCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}excluded_pending_count'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      syncVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_version'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $RemittancesTableTable createAlias(String alias) {
    return $RemittancesTableTable(attachedDatabase, alias);
  }
}

class RemittanceRow extends DataClass implements Insertable<RemittanceRow> {
  final String id;
  final DateTime periodStart;
  final DateTime periodEnd;
  final int grossPaise;
  final int commissionPaise;
  final int payablePaise;
  final int billCount;
  final int bookingCount;
  final int excludedPendingCount;
  final String note;
  final DateTime createdAt;
  final int syncVersion;
  final DateTime? deletedAt;
  final DateTime? updatedAt;
  const RemittanceRow({
    required this.id,
    required this.periodStart,
    required this.periodEnd,
    required this.grossPaise,
    required this.commissionPaise,
    required this.payablePaise,
    required this.billCount,
    required this.bookingCount,
    required this.excludedPendingCount,
    required this.note,
    required this.createdAt,
    required this.syncVersion,
    this.deletedAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['period_start'] = Variable<DateTime>(periodStart);
    map['period_end'] = Variable<DateTime>(periodEnd);
    map['gross_paise'] = Variable<int>(grossPaise);
    map['commission_paise'] = Variable<int>(commissionPaise);
    map['payable_paise'] = Variable<int>(payablePaise);
    map['bill_count'] = Variable<int>(billCount);
    map['booking_count'] = Variable<int>(bookingCount);
    map['excluded_pending_count'] = Variable<int>(excludedPendingCount);
    map['note'] = Variable<String>(note);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['sync_version'] = Variable<int>(syncVersion);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  RemittancesTableCompanion toCompanion(bool nullToAbsent) {
    return RemittancesTableCompanion(
      id: Value(id),
      periodStart: Value(periodStart),
      periodEnd: Value(periodEnd),
      grossPaise: Value(grossPaise),
      commissionPaise: Value(commissionPaise),
      payablePaise: Value(payablePaise),
      billCount: Value(billCount),
      bookingCount: Value(bookingCount),
      excludedPendingCount: Value(excludedPendingCount),
      note: Value(note),
      createdAt: Value(createdAt),
      syncVersion: Value(syncVersion),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory RemittanceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RemittanceRow(
      id: serializer.fromJson<String>(json['id']),
      periodStart: serializer.fromJson<DateTime>(json['periodStart']),
      periodEnd: serializer.fromJson<DateTime>(json['periodEnd']),
      grossPaise: serializer.fromJson<int>(json['grossPaise']),
      commissionPaise: serializer.fromJson<int>(json['commissionPaise']),
      payablePaise: serializer.fromJson<int>(json['payablePaise']),
      billCount: serializer.fromJson<int>(json['billCount']),
      bookingCount: serializer.fromJson<int>(json['bookingCount']),
      excludedPendingCount: serializer.fromJson<int>(
        json['excludedPendingCount'],
      ),
      note: serializer.fromJson<String>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      syncVersion: serializer.fromJson<int>(json['syncVersion']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'periodStart': serializer.toJson<DateTime>(periodStart),
      'periodEnd': serializer.toJson<DateTime>(periodEnd),
      'grossPaise': serializer.toJson<int>(grossPaise),
      'commissionPaise': serializer.toJson<int>(commissionPaise),
      'payablePaise': serializer.toJson<int>(payablePaise),
      'billCount': serializer.toJson<int>(billCount),
      'bookingCount': serializer.toJson<int>(bookingCount),
      'excludedPendingCount': serializer.toJson<int>(excludedPendingCount),
      'note': serializer.toJson<String>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'syncVersion': serializer.toJson<int>(syncVersion),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  RemittanceRow copyWith({
    String? id,
    DateTime? periodStart,
    DateTime? periodEnd,
    int? grossPaise,
    int? commissionPaise,
    int? payablePaise,
    int? billCount,
    int? bookingCount,
    int? excludedPendingCount,
    String? note,
    DateTime? createdAt,
    int? syncVersion,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => RemittanceRow(
    id: id ?? this.id,
    periodStart: periodStart ?? this.periodStart,
    periodEnd: periodEnd ?? this.periodEnd,
    grossPaise: grossPaise ?? this.grossPaise,
    commissionPaise: commissionPaise ?? this.commissionPaise,
    payablePaise: payablePaise ?? this.payablePaise,
    billCount: billCount ?? this.billCount,
    bookingCount: bookingCount ?? this.bookingCount,
    excludedPendingCount: excludedPendingCount ?? this.excludedPendingCount,
    note: note ?? this.note,
    createdAt: createdAt ?? this.createdAt,
    syncVersion: syncVersion ?? this.syncVersion,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  RemittanceRow copyWithCompanion(RemittancesTableCompanion data) {
    return RemittanceRow(
      id: data.id.present ? data.id.value : this.id,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      periodEnd: data.periodEnd.present ? data.periodEnd.value : this.periodEnd,
      grossPaise: data.grossPaise.present
          ? data.grossPaise.value
          : this.grossPaise,
      commissionPaise: data.commissionPaise.present
          ? data.commissionPaise.value
          : this.commissionPaise,
      payablePaise: data.payablePaise.present
          ? data.payablePaise.value
          : this.payablePaise,
      billCount: data.billCount.present ? data.billCount.value : this.billCount,
      bookingCount: data.bookingCount.present
          ? data.bookingCount.value
          : this.bookingCount,
      excludedPendingCount: data.excludedPendingCount.present
          ? data.excludedPendingCount.value
          : this.excludedPendingCount,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      syncVersion: data.syncVersion.present
          ? data.syncVersion.value
          : this.syncVersion,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RemittanceRow(')
          ..write('id: $id, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('grossPaise: $grossPaise, ')
          ..write('commissionPaise: $commissionPaise, ')
          ..write('payablePaise: $payablePaise, ')
          ..write('billCount: $billCount, ')
          ..write('bookingCount: $bookingCount, ')
          ..write('excludedPendingCount: $excludedPendingCount, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncVersion: $syncVersion, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    periodStart,
    periodEnd,
    grossPaise,
    commissionPaise,
    payablePaise,
    billCount,
    bookingCount,
    excludedPendingCount,
    note,
    createdAt,
    syncVersion,
    deletedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RemittanceRow &&
          other.id == this.id &&
          other.periodStart == this.periodStart &&
          other.periodEnd == this.periodEnd &&
          other.grossPaise == this.grossPaise &&
          other.commissionPaise == this.commissionPaise &&
          other.payablePaise == this.payablePaise &&
          other.billCount == this.billCount &&
          other.bookingCount == this.bookingCount &&
          other.excludedPendingCount == this.excludedPendingCount &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.syncVersion == this.syncVersion &&
          other.deletedAt == this.deletedAt &&
          other.updatedAt == this.updatedAt);
}

class RemittancesTableCompanion extends UpdateCompanion<RemittanceRow> {
  final Value<String> id;
  final Value<DateTime> periodStart;
  final Value<DateTime> periodEnd;
  final Value<int> grossPaise;
  final Value<int> commissionPaise;
  final Value<int> payablePaise;
  final Value<int> billCount;
  final Value<int> bookingCount;
  final Value<int> excludedPendingCount;
  final Value<String> note;
  final Value<DateTime> createdAt;
  final Value<int> syncVersion;
  final Value<DateTime?> deletedAt;
  final Value<DateTime?> updatedAt;
  final Value<int> rowid;
  const RemittancesTableCompanion({
    this.id = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.periodEnd = const Value.absent(),
    this.grossPaise = const Value.absent(),
    this.commissionPaise = const Value.absent(),
    this.payablePaise = const Value.absent(),
    this.billCount = const Value.absent(),
    this.bookingCount = const Value.absent(),
    this.excludedPendingCount = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.syncVersion = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RemittancesTableCompanion.insert({
    required String id,
    required DateTime periodStart,
    required DateTime periodEnd,
    required int grossPaise,
    required int commissionPaise,
    required int payablePaise,
    required int billCount,
    required int bookingCount,
    this.excludedPendingCount = const Value.absent(),
    required String note,
    required DateTime createdAt,
    this.syncVersion = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       periodStart = Value(periodStart),
       periodEnd = Value(periodEnd),
       grossPaise = Value(grossPaise),
       commissionPaise = Value(commissionPaise),
       payablePaise = Value(payablePaise),
       billCount = Value(billCount),
       bookingCount = Value(bookingCount),
       note = Value(note),
       createdAt = Value(createdAt);
  static Insertable<RemittanceRow> custom({
    Expression<String>? id,
    Expression<DateTime>? periodStart,
    Expression<DateTime>? periodEnd,
    Expression<int>? grossPaise,
    Expression<int>? commissionPaise,
    Expression<int>? payablePaise,
    Expression<int>? billCount,
    Expression<int>? bookingCount,
    Expression<int>? excludedPendingCount,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<int>? syncVersion,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (periodStart != null) 'period_start': periodStart,
      if (periodEnd != null) 'period_end': periodEnd,
      if (grossPaise != null) 'gross_paise': grossPaise,
      if (commissionPaise != null) 'commission_paise': commissionPaise,
      if (payablePaise != null) 'payable_paise': payablePaise,
      if (billCount != null) 'bill_count': billCount,
      if (bookingCount != null) 'booking_count': bookingCount,
      if (excludedPendingCount != null)
        'excluded_pending_count': excludedPendingCount,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (syncVersion != null) 'sync_version': syncVersion,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RemittancesTableCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? periodStart,
    Value<DateTime>? periodEnd,
    Value<int>? grossPaise,
    Value<int>? commissionPaise,
    Value<int>? payablePaise,
    Value<int>? billCount,
    Value<int>? bookingCount,
    Value<int>? excludedPendingCount,
    Value<String>? note,
    Value<DateTime>? createdAt,
    Value<int>? syncVersion,
    Value<DateTime?>? deletedAt,
    Value<DateTime?>? updatedAt,
    Value<int>? rowid,
  }) {
    return RemittancesTableCompanion(
      id: id ?? this.id,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      grossPaise: grossPaise ?? this.grossPaise,
      commissionPaise: commissionPaise ?? this.commissionPaise,
      payablePaise: payablePaise ?? this.payablePaise,
      billCount: billCount ?? this.billCount,
      bookingCount: bookingCount ?? this.bookingCount,
      excludedPendingCount: excludedPendingCount ?? this.excludedPendingCount,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      syncVersion: syncVersion ?? this.syncVersion,
      deletedAt: deletedAt ?? this.deletedAt,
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
    if (periodStart.present) {
      map['period_start'] = Variable<DateTime>(periodStart.value);
    }
    if (periodEnd.present) {
      map['period_end'] = Variable<DateTime>(periodEnd.value);
    }
    if (grossPaise.present) {
      map['gross_paise'] = Variable<int>(grossPaise.value);
    }
    if (commissionPaise.present) {
      map['commission_paise'] = Variable<int>(commissionPaise.value);
    }
    if (payablePaise.present) {
      map['payable_paise'] = Variable<int>(payablePaise.value);
    }
    if (billCount.present) {
      map['bill_count'] = Variable<int>(billCount.value);
    }
    if (bookingCount.present) {
      map['booking_count'] = Variable<int>(bookingCount.value);
    }
    if (excludedPendingCount.present) {
      map['excluded_pending_count'] = Variable<int>(excludedPendingCount.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (syncVersion.present) {
      map['sync_version'] = Variable<int>(syncVersion.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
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
    return (StringBuffer('RemittancesTableCompanion(')
          ..write('id: $id, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('grossPaise: $grossPaise, ')
          ..write('commissionPaise: $commissionPaise, ')
          ..write('payablePaise: $payablePaise, ')
          ..write('billCount: $billCount, ')
          ..write('bookingCount: $bookingCount, ')
          ..write('excludedPendingCount: $excludedPendingCount, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncVersion: $syncVersion, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvoicesTableTable extends InvoicesTable
    with TableInfo<$InvoicesTableTable, InvoiceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvoicesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<String> number = GeneratedColumn<String>(
    'number',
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
  static const VerificationMeta _customerPhoneMeta = const VerificationMeta(
    'customerPhone',
  );
  @override
  late final GeneratedColumn<String> customerPhone = GeneratedColumn<String>(
    'customer_phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromDateMeta = const VerificationMeta(
    'fromDate',
  );
  @override
  late final GeneratedColumn<DateTime> fromDate = GeneratedColumn<DateTime>(
    'from_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toDateMeta = const VerificationMeta('toDate');
  @override
  late final GeneratedColumn<DateTime> toDate = GeneratedColumn<DateTime>(
    'to_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subtotalPaiseMeta = const VerificationMeta(
    'subtotalPaise',
  );
  @override
  late final GeneratedColumn<int> subtotalPaise = GeneratedColumn<int>(
    'subtotal_paise',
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
  static const VerificationMeta _excludedPendingCountMeta =
      const VerificationMeta('excludedPendingCount');
  @override
  late final GeneratedColumn<int> excludedPendingCount = GeneratedColumn<int>(
    'excluded_pending_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _linesJsonMeta = const VerificationMeta(
    'linesJson',
  );
  @override
  late final GeneratedColumn<String> linesJson = GeneratedColumn<String>(
    'lines_json',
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
  static const VerificationMeta _syncVersionMeta = const VerificationMeta(
    'syncVersion',
  );
  @override
  late final GeneratedColumn<int> syncVersion = GeneratedColumn<int>(
    'sync_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    number,
    customerId,
    customerName,
    customerPhone,
    fromDate,
    toDate,
    subtotalPaise,
    billCount,
    excludedPendingCount,
    linesJson,
    createdAt,
    syncVersion,
    deletedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invoices_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<InvoiceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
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
    if (data.containsKey('customer_phone')) {
      context.handle(
        _customerPhoneMeta,
        customerPhone.isAcceptableOrUnknown(
          data['customer_phone']!,
          _customerPhoneMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_customerPhoneMeta);
    }
    if (data.containsKey('from_date')) {
      context.handle(
        _fromDateMeta,
        fromDate.isAcceptableOrUnknown(data['from_date']!, _fromDateMeta),
      );
    } else if (isInserting) {
      context.missing(_fromDateMeta);
    }
    if (data.containsKey('to_date')) {
      context.handle(
        _toDateMeta,
        toDate.isAcceptableOrUnknown(data['to_date']!, _toDateMeta),
      );
    } else if (isInserting) {
      context.missing(_toDateMeta);
    }
    if (data.containsKey('subtotal_paise')) {
      context.handle(
        _subtotalPaiseMeta,
        subtotalPaise.isAcceptableOrUnknown(
          data['subtotal_paise']!,
          _subtotalPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subtotalPaiseMeta);
    }
    if (data.containsKey('bill_count')) {
      context.handle(
        _billCountMeta,
        billCount.isAcceptableOrUnknown(data['bill_count']!, _billCountMeta),
      );
    } else if (isInserting) {
      context.missing(_billCountMeta);
    }
    if (data.containsKey('excluded_pending_count')) {
      context.handle(
        _excludedPendingCountMeta,
        excludedPendingCount.isAcceptableOrUnknown(
          data['excluded_pending_count']!,
          _excludedPendingCountMeta,
        ),
      );
    }
    if (data.containsKey('lines_json')) {
      context.handle(
        _linesJsonMeta,
        linesJson.isAcceptableOrUnknown(data['lines_json']!, _linesJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_linesJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('sync_version')) {
      context.handle(
        _syncVersionMeta,
        syncVersion.isAcceptableOrUnknown(
          data['sync_version']!,
          _syncVersionMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InvoiceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvoiceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}number'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      customerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_name'],
      )!,
      customerPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_phone'],
      )!,
      fromDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}from_date'],
      )!,
      toDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}to_date'],
      )!,
      subtotalPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subtotal_paise'],
      )!,
      billCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bill_count'],
      )!,
      excludedPendingCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}excluded_pending_count'],
      )!,
      linesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lines_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      syncVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_version'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $InvoicesTableTable createAlias(String alias) {
    return $InvoicesTableTable(attachedDatabase, alias);
  }
}

class InvoiceRow extends DataClass implements Insertable<InvoiceRow> {
  final String id;
  final String number;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final DateTime fromDate;
  final DateTime toDate;
  final int subtotalPaise;
  final int billCount;
  final int excludedPendingCount;
  final String linesJson;
  final DateTime createdAt;
  final int syncVersion;
  final DateTime? deletedAt;
  final DateTime? updatedAt;
  const InvoiceRow({
    required this.id,
    required this.number,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.fromDate,
    required this.toDate,
    required this.subtotalPaise,
    required this.billCount,
    required this.excludedPendingCount,
    required this.linesJson,
    required this.createdAt,
    required this.syncVersion,
    this.deletedAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['number'] = Variable<String>(number);
    map['customer_id'] = Variable<String>(customerId);
    map['customer_name'] = Variable<String>(customerName);
    map['customer_phone'] = Variable<String>(customerPhone);
    map['from_date'] = Variable<DateTime>(fromDate);
    map['to_date'] = Variable<DateTime>(toDate);
    map['subtotal_paise'] = Variable<int>(subtotalPaise);
    map['bill_count'] = Variable<int>(billCount);
    map['excluded_pending_count'] = Variable<int>(excludedPendingCount);
    map['lines_json'] = Variable<String>(linesJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['sync_version'] = Variable<int>(syncVersion);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  InvoicesTableCompanion toCompanion(bool nullToAbsent) {
    return InvoicesTableCompanion(
      id: Value(id),
      number: Value(number),
      customerId: Value(customerId),
      customerName: Value(customerName),
      customerPhone: Value(customerPhone),
      fromDate: Value(fromDate),
      toDate: Value(toDate),
      subtotalPaise: Value(subtotalPaise),
      billCount: Value(billCount),
      excludedPendingCount: Value(excludedPendingCount),
      linesJson: Value(linesJson),
      createdAt: Value(createdAt),
      syncVersion: Value(syncVersion),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory InvoiceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvoiceRow(
      id: serializer.fromJson<String>(json['id']),
      number: serializer.fromJson<String>(json['number']),
      customerId: serializer.fromJson<String>(json['customerId']),
      customerName: serializer.fromJson<String>(json['customerName']),
      customerPhone: serializer.fromJson<String>(json['customerPhone']),
      fromDate: serializer.fromJson<DateTime>(json['fromDate']),
      toDate: serializer.fromJson<DateTime>(json['toDate']),
      subtotalPaise: serializer.fromJson<int>(json['subtotalPaise']),
      billCount: serializer.fromJson<int>(json['billCount']),
      excludedPendingCount: serializer.fromJson<int>(
        json['excludedPendingCount'],
      ),
      linesJson: serializer.fromJson<String>(json['linesJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      syncVersion: serializer.fromJson<int>(json['syncVersion']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'number': serializer.toJson<String>(number),
      'customerId': serializer.toJson<String>(customerId),
      'customerName': serializer.toJson<String>(customerName),
      'customerPhone': serializer.toJson<String>(customerPhone),
      'fromDate': serializer.toJson<DateTime>(fromDate),
      'toDate': serializer.toJson<DateTime>(toDate),
      'subtotalPaise': serializer.toJson<int>(subtotalPaise),
      'billCount': serializer.toJson<int>(billCount),
      'excludedPendingCount': serializer.toJson<int>(excludedPendingCount),
      'linesJson': serializer.toJson<String>(linesJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'syncVersion': serializer.toJson<int>(syncVersion),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  InvoiceRow copyWith({
    String? id,
    String? number,
    String? customerId,
    String? customerName,
    String? customerPhone,
    DateTime? fromDate,
    DateTime? toDate,
    int? subtotalPaise,
    int? billCount,
    int? excludedPendingCount,
    String? linesJson,
    DateTime? createdAt,
    int? syncVersion,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => InvoiceRow(
    id: id ?? this.id,
    number: number ?? this.number,
    customerId: customerId ?? this.customerId,
    customerName: customerName ?? this.customerName,
    customerPhone: customerPhone ?? this.customerPhone,
    fromDate: fromDate ?? this.fromDate,
    toDate: toDate ?? this.toDate,
    subtotalPaise: subtotalPaise ?? this.subtotalPaise,
    billCount: billCount ?? this.billCount,
    excludedPendingCount: excludedPendingCount ?? this.excludedPendingCount,
    linesJson: linesJson ?? this.linesJson,
    createdAt: createdAt ?? this.createdAt,
    syncVersion: syncVersion ?? this.syncVersion,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  InvoiceRow copyWithCompanion(InvoicesTableCompanion data) {
    return InvoiceRow(
      id: data.id.present ? data.id.value : this.id,
      number: data.number.present ? data.number.value : this.number,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      customerName: data.customerName.present
          ? data.customerName.value
          : this.customerName,
      customerPhone: data.customerPhone.present
          ? data.customerPhone.value
          : this.customerPhone,
      fromDate: data.fromDate.present ? data.fromDate.value : this.fromDate,
      toDate: data.toDate.present ? data.toDate.value : this.toDate,
      subtotalPaise: data.subtotalPaise.present
          ? data.subtotalPaise.value
          : this.subtotalPaise,
      billCount: data.billCount.present ? data.billCount.value : this.billCount,
      excludedPendingCount: data.excludedPendingCount.present
          ? data.excludedPendingCount.value
          : this.excludedPendingCount,
      linesJson: data.linesJson.present ? data.linesJson.value : this.linesJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      syncVersion: data.syncVersion.present
          ? data.syncVersion.value
          : this.syncVersion,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceRow(')
          ..write('id: $id, ')
          ..write('number: $number, ')
          ..write('customerId: $customerId, ')
          ..write('customerName: $customerName, ')
          ..write('customerPhone: $customerPhone, ')
          ..write('fromDate: $fromDate, ')
          ..write('toDate: $toDate, ')
          ..write('subtotalPaise: $subtotalPaise, ')
          ..write('billCount: $billCount, ')
          ..write('excludedPendingCount: $excludedPendingCount, ')
          ..write('linesJson: $linesJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncVersion: $syncVersion, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    number,
    customerId,
    customerName,
    customerPhone,
    fromDate,
    toDate,
    subtotalPaise,
    billCount,
    excludedPendingCount,
    linesJson,
    createdAt,
    syncVersion,
    deletedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvoiceRow &&
          other.id == this.id &&
          other.number == this.number &&
          other.customerId == this.customerId &&
          other.customerName == this.customerName &&
          other.customerPhone == this.customerPhone &&
          other.fromDate == this.fromDate &&
          other.toDate == this.toDate &&
          other.subtotalPaise == this.subtotalPaise &&
          other.billCount == this.billCount &&
          other.excludedPendingCount == this.excludedPendingCount &&
          other.linesJson == this.linesJson &&
          other.createdAt == this.createdAt &&
          other.syncVersion == this.syncVersion &&
          other.deletedAt == this.deletedAt &&
          other.updatedAt == this.updatedAt);
}

class InvoicesTableCompanion extends UpdateCompanion<InvoiceRow> {
  final Value<String> id;
  final Value<String> number;
  final Value<String> customerId;
  final Value<String> customerName;
  final Value<String> customerPhone;
  final Value<DateTime> fromDate;
  final Value<DateTime> toDate;
  final Value<int> subtotalPaise;
  final Value<int> billCount;
  final Value<int> excludedPendingCount;
  final Value<String> linesJson;
  final Value<DateTime> createdAt;
  final Value<int> syncVersion;
  final Value<DateTime?> deletedAt;
  final Value<DateTime?> updatedAt;
  final Value<int> rowid;
  const InvoicesTableCompanion({
    this.id = const Value.absent(),
    this.number = const Value.absent(),
    this.customerId = const Value.absent(),
    this.customerName = const Value.absent(),
    this.customerPhone = const Value.absent(),
    this.fromDate = const Value.absent(),
    this.toDate = const Value.absent(),
    this.subtotalPaise = const Value.absent(),
    this.billCount = const Value.absent(),
    this.excludedPendingCount = const Value.absent(),
    this.linesJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.syncVersion = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvoicesTableCompanion.insert({
    required String id,
    required String number,
    required String customerId,
    required String customerName,
    required String customerPhone,
    required DateTime fromDate,
    required DateTime toDate,
    required int subtotalPaise,
    required int billCount,
    this.excludedPendingCount = const Value.absent(),
    required String linesJson,
    required DateTime createdAt,
    this.syncVersion = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       number = Value(number),
       customerId = Value(customerId),
       customerName = Value(customerName),
       customerPhone = Value(customerPhone),
       fromDate = Value(fromDate),
       toDate = Value(toDate),
       subtotalPaise = Value(subtotalPaise),
       billCount = Value(billCount),
       linesJson = Value(linesJson),
       createdAt = Value(createdAt);
  static Insertable<InvoiceRow> custom({
    Expression<String>? id,
    Expression<String>? number,
    Expression<String>? customerId,
    Expression<String>? customerName,
    Expression<String>? customerPhone,
    Expression<DateTime>? fromDate,
    Expression<DateTime>? toDate,
    Expression<int>? subtotalPaise,
    Expression<int>? billCount,
    Expression<int>? excludedPendingCount,
    Expression<String>? linesJson,
    Expression<DateTime>? createdAt,
    Expression<int>? syncVersion,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (number != null) 'number': number,
      if (customerId != null) 'customer_id': customerId,
      if (customerName != null) 'customer_name': customerName,
      if (customerPhone != null) 'customer_phone': customerPhone,
      if (fromDate != null) 'from_date': fromDate,
      if (toDate != null) 'to_date': toDate,
      if (subtotalPaise != null) 'subtotal_paise': subtotalPaise,
      if (billCount != null) 'bill_count': billCount,
      if (excludedPendingCount != null)
        'excluded_pending_count': excludedPendingCount,
      if (linesJson != null) 'lines_json': linesJson,
      if (createdAt != null) 'created_at': createdAt,
      if (syncVersion != null) 'sync_version': syncVersion,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvoicesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? number,
    Value<String>? customerId,
    Value<String>? customerName,
    Value<String>? customerPhone,
    Value<DateTime>? fromDate,
    Value<DateTime>? toDate,
    Value<int>? subtotalPaise,
    Value<int>? billCount,
    Value<int>? excludedPendingCount,
    Value<String>? linesJson,
    Value<DateTime>? createdAt,
    Value<int>? syncVersion,
    Value<DateTime?>? deletedAt,
    Value<DateTime?>? updatedAt,
    Value<int>? rowid,
  }) {
    return InvoicesTableCompanion(
      id: id ?? this.id,
      number: number ?? this.number,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      fromDate: fromDate ?? this.fromDate,
      toDate: toDate ?? this.toDate,
      subtotalPaise: subtotalPaise ?? this.subtotalPaise,
      billCount: billCount ?? this.billCount,
      excludedPendingCount: excludedPendingCount ?? this.excludedPendingCount,
      linesJson: linesJson ?? this.linesJson,
      createdAt: createdAt ?? this.createdAt,
      syncVersion: syncVersion ?? this.syncVersion,
      deletedAt: deletedAt ?? this.deletedAt,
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
    if (number.present) {
      map['number'] = Variable<String>(number.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (customerName.present) {
      map['customer_name'] = Variable<String>(customerName.value);
    }
    if (customerPhone.present) {
      map['customer_phone'] = Variable<String>(customerPhone.value);
    }
    if (fromDate.present) {
      map['from_date'] = Variable<DateTime>(fromDate.value);
    }
    if (toDate.present) {
      map['to_date'] = Variable<DateTime>(toDate.value);
    }
    if (subtotalPaise.present) {
      map['subtotal_paise'] = Variable<int>(subtotalPaise.value);
    }
    if (billCount.present) {
      map['bill_count'] = Variable<int>(billCount.value);
    }
    if (excludedPendingCount.present) {
      map['excluded_pending_count'] = Variable<int>(excludedPendingCount.value);
    }
    if (linesJson.present) {
      map['lines_json'] = Variable<String>(linesJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (syncVersion.present) {
      map['sync_version'] = Variable<int>(syncVersion.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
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
    return (StringBuffer('InvoicesTableCompanion(')
          ..write('id: $id, ')
          ..write('number: $number, ')
          ..write('customerId: $customerId, ')
          ..write('customerName: $customerName, ')
          ..write('customerPhone: $customerPhone, ')
          ..write('fromDate: $fromDate, ')
          ..write('toDate: $toDate, ')
          ..write('subtotalPaise: $subtotalPaise, ')
          ..write('billCount: $billCount, ')
          ..write('excludedPendingCount: $excludedPendingCount, ')
          ..write('linesJson: $linesJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncVersion: $syncVersion, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('updatedAt: $updatedAt, ')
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
  late final $SyncOutboxTableTable syncOutboxTable = $SyncOutboxTableTable(
    this,
  );
  late final $SyncMetaTableTable syncMetaTable = $SyncMetaTableTable(this);
  late final $SyncConflictsTableTable syncConflictsTable =
      $SyncConflictsTableTable(this);
  late final $SyncEventsTableTable syncEventsTable = $SyncEventsTableTable(
    this,
  );
  late final $BillActivityTableTable billActivityTable =
      $BillActivityTableTable(this);
  late final $RemittancesTableTable remittancesTable = $RemittancesTableTable(
    this,
  );
  late final $InvoicesTableTable invoicesTable = $InvoicesTableTable(this);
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
    syncOutboxTable,
    syncMetaTable,
    syncConflictsTable,
    syncEventsTable,
    billActivityTable,
    remittancesTable,
    invoicesTable,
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
  Value<int> syncVersion,
  Value<DateTime?> deletedAt,
  Value<DateTime?> updatedAt,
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
  Value<int> syncVersion,
  Value<DateTime?> deletedAt,
  Value<DateTime?> updatedAt,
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

  ColumnFilters<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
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

  ColumnOrderings<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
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

  GeneratedColumn<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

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
                Value<int> syncVersion = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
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
                syncVersion: syncVersion,
                deletedAt: deletedAt,
                updatedAt: updatedAt,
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
                Value<int> syncVersion = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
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
                syncVersion: syncVersion,
                deletedAt: deletedAt,
                updatedAt: updatedAt,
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
      Value<int> syncVersion,
      Value<DateTime?> deletedAt,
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
      Value<int> syncVersion,
      Value<DateTime?> deletedAt,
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

  ColumnFilters<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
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

  ColumnOrderings<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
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

  GeneratedColumn<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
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
                Value<int> syncVersion = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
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
                syncVersion: syncVersion,
                deletedAt: deletedAt,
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
                Value<int> syncVersion = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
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
                syncVersion: syncVersion,
                deletedAt: deletedAt,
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
      Value<int> syncVersion,
      Value<DateTime?> deletedAt,
      Value<DateTime?> updatedAt,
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
      Value<int> syncVersion,
      Value<DateTime?> deletedAt,
      Value<DateTime?> updatedAt,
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

  ColumnFilters<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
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

  ColumnOrderings<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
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

  GeneratedColumn<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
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
                Value<int> syncVersion = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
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
                syncVersion: syncVersion,
                deletedAt: deletedAt,
                updatedAt: updatedAt,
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
                Value<int> syncVersion = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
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
                syncVersion: syncVersion,
                deletedAt: deletedAt,
                updatedAt: updatedAt,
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
      Value<int> syncVersion,
      Value<DateTime?> deletedAt,
      Value<DateTime?> updatedAt,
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
      Value<int> syncVersion,
      Value<DateTime?> deletedAt,
      Value<DateTime?> updatedAt,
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

  ColumnFilters<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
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

  ColumnOrderings<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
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

  GeneratedColumn<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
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
                Value<int> syncVersion = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensesTableCompanion(
                id: id,
                category: category,
                amountPaise: amountPaise,
                spentAt: spentAt,
                method: method,
                note: note,
                syncVersion: syncVersion,
                deletedAt: deletedAt,
                updatedAt: updatedAt,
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
                Value<int> syncVersion = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensesTableCompanion.insert(
                id: id,
                category: category,
                amountPaise: amountPaise,
                spentAt: spentAt,
                method: method,
                note: note,
                syncVersion: syncVersion,
                deletedAt: deletedAt,
                updatedAt: updatedAt,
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
      Value<String?> trackingId,
      Value<DateTime?> followUpAt,
      Value<int> syncVersion,
      Value<DateTime?> deletedAt,
      Value<DateTime?> updatedAt,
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
      Value<String?> trackingId,
      Value<DateTime?> followUpAt,
      Value<int> syncVersion,
      Value<DateTime?> deletedAt,
      Value<DateTime?> updatedAt,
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

  ColumnFilters<String> get trackingId => $composableBuilder(
    column: $table.trackingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get followUpAt => $composableBuilder(
    column: $table.followUpAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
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

  ColumnOrderings<String> get trackingId => $composableBuilder(
    column: $table.trackingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get followUpAt => $composableBuilder(
    column: $table.followUpAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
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

  GeneratedColumn<String> get trackingId => $composableBuilder(
    column: $table.trackingId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get followUpAt => $composableBuilder(
    column: $table.followUpAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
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
                Value<String?> trackingId = const Value.absent(),
                Value<DateTime?> followUpAt = const Value.absent(),
                Value<int> syncVersion = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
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
                trackingId: trackingId,
                followUpAt: followUpAt,
                syncVersion: syncVersion,
                deletedAt: deletedAt,
                updatedAt: updatedAt,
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
                Value<String?> trackingId = const Value.absent(),
                Value<DateTime?> followUpAt = const Value.absent(),
                Value<int> syncVersion = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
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
                trackingId: trackingId,
                followUpAt: followUpAt,
                syncVersion: syncVersion,
                deletedAt: deletedAt,
                updatedAt: updatedAt,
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
typedef $$SyncOutboxTableTableCreateCompanionBuilder =
    SyncOutboxTableCompanion Function({
      Value<int> id,
      required String mutationId,
      required String entity,
      required String entityId,
      required String op,
      Value<int> baseSeq,
      Value<String?> payloadJson,
      required DateTime createdAt,
      Value<int> attempts,
      Value<String?> lastError,
    });
typedef $$SyncOutboxTableTableUpdateCompanionBuilder =
    SyncOutboxTableCompanion Function({
      Value<int> id,
      Value<String> mutationId,
      Value<String> entity,
      Value<String> entityId,
      Value<String> op,
      Value<int> baseSeq,
      Value<String?> payloadJson,
      Value<DateTime> createdAt,
      Value<int> attempts,
      Value<String?> lastError,
    });

class $$SyncOutboxTableTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOutboxTableTable> {
  $$SyncOutboxTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get baseSeq => $composableBuilder(
    column: $table.baseSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncOutboxTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOutboxTableTable> {
  $$SyncOutboxTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get baseSeq => $composableBuilder(
    column: $table.baseSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncOutboxTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOutboxTableTable> {
  $$SyncOutboxTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get op =>
      $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<int> get baseSeq =>
      $composableBuilder(column: $table.baseSeq, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$SyncOutboxTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncOutboxTableTable,
          SyncOutboxRow,
          $$SyncOutboxTableTableFilterComposer,
          $$SyncOutboxTableTableOrderingComposer,
          $$SyncOutboxTableTableAnnotationComposer,
          $$SyncOutboxTableTableCreateCompanionBuilder,
          $$SyncOutboxTableTableUpdateCompanionBuilder,
          (
            SyncOutboxRow,
            BaseReferences<_$AppDatabase, $SyncOutboxTableTable, SyncOutboxRow>,
          ),
          SyncOutboxRow,
          PrefetchHooks Function()
        > {
  $$SyncOutboxTableTableTableManager(
    _$AppDatabase db,
    $SyncOutboxTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> mutationId = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> op = const Value.absent(),
                Value<int> baseSeq = const Value.absent(),
                Value<String?> payloadJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => SyncOutboxTableCompanion(
                id: id,
                mutationId: mutationId,
                entity: entity,
                entityId: entityId,
                op: op,
                baseSeq: baseSeq,
                payloadJson: payloadJson,
                createdAt: createdAt,
                attempts: attempts,
                lastError: lastError,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String mutationId,
                required String entity,
                required String entityId,
                required String op,
                Value<int> baseSeq = const Value.absent(),
                Value<String?> payloadJson = const Value.absent(),
                required DateTime createdAt,
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => SyncOutboxTableCompanion.insert(
                id: id,
                mutationId: mutationId,
                entity: entity,
                entityId: entityId,
                op: op,
                baseSeq: baseSeq,
                payloadJson: payloadJson,
                createdAt: createdAt,
                attempts: attempts,
                lastError: lastError,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncOutboxTableTable, SyncOutboxRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncOutboxTableTable,
                    SyncOutboxRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncOutboxTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncOutboxTableTable,
      SyncOutboxRow,
      $$SyncOutboxTableTableFilterComposer,
      $$SyncOutboxTableTableOrderingComposer,
      $$SyncOutboxTableTableAnnotationComposer,
      $$SyncOutboxTableTableCreateCompanionBuilder,
      $$SyncOutboxTableTableUpdateCompanionBuilder,
      (
        SyncOutboxRow,
        BaseReferences<_$AppDatabase, $SyncOutboxTableTable, SyncOutboxRow>,
      ),
      SyncOutboxRow,
      PrefetchHooks Function()
    >;
typedef $$SyncMetaTableTableCreateCompanionBuilder =
    SyncMetaTableCompanion Function({
      Value<int> id,
      Value<String?> deviceId,
      Value<String?> accountId,
      Value<String?> email,
      Value<int> lastSeq,
      Value<int> epoch,
      Value<DateTime?> lastSyncAt,
      Value<String?> lastError,
    });
typedef $$SyncMetaTableTableUpdateCompanionBuilder =
    SyncMetaTableCompanion Function({
      Value<int> id,
      Value<String?> deviceId,
      Value<String?> accountId,
      Value<String?> email,
      Value<int> lastSeq,
      Value<int> epoch,
      Value<DateTime?> lastSyncAt,
      Value<String?> lastError,
    });

class $$SyncMetaTableTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetaTableTable> {
  $$SyncMetaTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSeq => $composableBuilder(
    column: $table.lastSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get epoch => $composableBuilder(
    column: $table.epoch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncMetaTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetaTableTable> {
  $$SyncMetaTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSeq => $composableBuilder(
    column: $table.lastSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get epoch => $composableBuilder(
    column: $table.epoch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncMetaTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetaTableTable> {
  $$SyncMetaTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<int> get lastSeq =>
      $composableBuilder(column: $table.lastSeq, builder: (column) => column);

  GeneratedColumn<int> get epoch =>
      $composableBuilder(column: $table.epoch, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$SyncMetaTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncMetaTableTable,
          SyncMetaRow,
          $$SyncMetaTableTableFilterComposer,
          $$SyncMetaTableTableOrderingComposer,
          $$SyncMetaTableTableAnnotationComposer,
          $$SyncMetaTableTableCreateCompanionBuilder,
          $$SyncMetaTableTableUpdateCompanionBuilder,
          (
            SyncMetaRow,
            BaseReferences<_$AppDatabase, $SyncMetaTableTable, SyncMetaRow>,
          ),
          SyncMetaRow,
          PrefetchHooks Function()
        > {
  $$SyncMetaTableTableTableManager(_$AppDatabase db, $SyncMetaTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetaTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetaTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetaTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> deviceId = const Value.absent(),
                Value<String?> accountId = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<int> lastSeq = const Value.absent(),
                Value<int> epoch = const Value.absent(),
                Value<DateTime?> lastSyncAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => SyncMetaTableCompanion(
                id: id,
                deviceId: deviceId,
                accountId: accountId,
                email: email,
                lastSeq: lastSeq,
                epoch: epoch,
                lastSyncAt: lastSyncAt,
                lastError: lastError,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> deviceId = const Value.absent(),
                Value<String?> accountId = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<int> lastSeq = const Value.absent(),
                Value<int> epoch = const Value.absent(),
                Value<DateTime?> lastSyncAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => SyncMetaTableCompanion.insert(
                id: id,
                deviceId: deviceId,
                accountId: accountId,
                email: email,
                lastSeq: lastSeq,
                epoch: epoch,
                lastSyncAt: lastSyncAt,
                lastError: lastError,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncMetaTableTable, SyncMetaRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncMetaTableTable,
                    SyncMetaRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncMetaTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncMetaTableTable,
      SyncMetaRow,
      $$SyncMetaTableTableFilterComposer,
      $$SyncMetaTableTableOrderingComposer,
      $$SyncMetaTableTableAnnotationComposer,
      $$SyncMetaTableTableCreateCompanionBuilder,
      $$SyncMetaTableTableUpdateCompanionBuilder,
      (
        SyncMetaRow,
        BaseReferences<_$AppDatabase, $SyncMetaTableTable, SyncMetaRow>,
      ),
      SyncMetaRow,
      PrefetchHooks Function()
    >;
typedef $$SyncConflictsTableTableCreateCompanionBuilder =
    SyncConflictsTableCompanion Function({
      Value<int> id,
      required String mutationId,
      required String entity,
      required String entityId,
      required String localPayloadJson,
      Value<String?> serverPayloadJson,
      Value<int> serverVersion,
      required DateTime createdAt,
    });
typedef $$SyncConflictsTableTableUpdateCompanionBuilder =
    SyncConflictsTableCompanion Function({
      Value<int> id,
      Value<String> mutationId,
      Value<String> entity,
      Value<String> entityId,
      Value<String> localPayloadJson,
      Value<String?> serverPayloadJson,
      Value<int> serverVersion,
      Value<DateTime> createdAt,
    });

class $$SyncConflictsTableTableFilterComposer
    extends Composer<_$AppDatabase, $SyncConflictsTableTable> {
  $$SyncConflictsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPayloadJson => $composableBuilder(
    column: $table.localPayloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverPayloadJson => $composableBuilder(
    column: $table.serverPayloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncConflictsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncConflictsTableTable> {
  $$SyncConflictsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPayloadJson => $composableBuilder(
    column: $table.localPayloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverPayloadJson => $composableBuilder(
    column: $table.serverPayloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncConflictsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncConflictsTableTable> {
  $$SyncConflictsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get localPayloadJson => $composableBuilder(
    column: $table.localPayloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverPayloadJson => $composableBuilder(
    column: $table.serverPayloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SyncConflictsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncConflictsTableTable,
          SyncConflictRow,
          $$SyncConflictsTableTableFilterComposer,
          $$SyncConflictsTableTableOrderingComposer,
          $$SyncConflictsTableTableAnnotationComposer,
          $$SyncConflictsTableTableCreateCompanionBuilder,
          $$SyncConflictsTableTableUpdateCompanionBuilder,
          (
            SyncConflictRow,
            BaseReferences<
              _$AppDatabase,
              $SyncConflictsTableTable,
              SyncConflictRow
            >,
          ),
          SyncConflictRow,
          PrefetchHooks Function()
        > {
  $$SyncConflictsTableTableTableManager(
    _$AppDatabase db,
    $SyncConflictsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncConflictsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncConflictsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncConflictsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> mutationId = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> localPayloadJson = const Value.absent(),
                Value<String?> serverPayloadJson = const Value.absent(),
                Value<int> serverVersion = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SyncConflictsTableCompanion(
                id: id,
                mutationId: mutationId,
                entity: entity,
                entityId: entityId,
                localPayloadJson: localPayloadJson,
                serverPayloadJson: serverPayloadJson,
                serverVersion: serverVersion,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String mutationId,
                required String entity,
                required String entityId,
                required String localPayloadJson,
                Value<String?> serverPayloadJson = const Value.absent(),
                Value<int> serverVersion = const Value.absent(),
                required DateTime createdAt,
              }) => SyncConflictsTableCompanion.insert(
                id: id,
                mutationId: mutationId,
                entity: entity,
                entityId: entityId,
                localPayloadJson: localPayloadJson,
                serverPayloadJson: serverPayloadJson,
                serverVersion: serverVersion,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncConflictsTableTable, SyncConflictRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncConflictsTableTable,
                    SyncConflictRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncConflictsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncConflictsTableTable,
      SyncConflictRow,
      $$SyncConflictsTableTableFilterComposer,
      $$SyncConflictsTableTableOrderingComposer,
      $$SyncConflictsTableTableAnnotationComposer,
      $$SyncConflictsTableTableCreateCompanionBuilder,
      $$SyncConflictsTableTableUpdateCompanionBuilder,
      (
        SyncConflictRow,
        BaseReferences<
          _$AppDatabase,
          $SyncConflictsTableTable,
          SyncConflictRow
        >,
      ),
      SyncConflictRow,
      PrefetchHooks Function()
    >;
typedef $$SyncEventsTableTableCreateCompanionBuilder =
    SyncEventsTableCompanion Function({
      Value<int> id,
      required DateTime at,
      required String kind,
      required String summary,
      Value<int> pushed,
      Value<int> pulled,
      Value<int> durationMs,
      Value<bool> ok,
    });
typedef $$SyncEventsTableTableUpdateCompanionBuilder =
    SyncEventsTableCompanion Function({
      Value<int> id,
      Value<DateTime> at,
      Value<String> kind,
      Value<String> summary,
      Value<int> pushed,
      Value<int> pulled,
      Value<int> durationMs,
      Value<bool> ok,
    });

class $$SyncEventsTableTableFilterComposer
    extends Composer<_$AppDatabase, $SyncEventsTableTable> {
  $$SyncEventsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pushed => $composableBuilder(
    column: $table.pushed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pulled => $composableBuilder(
    column: $table.pulled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ok => $composableBuilder(
    column: $table.ok,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncEventsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncEventsTableTable> {
  $$SyncEventsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pushed => $composableBuilder(
    column: $table.pushed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pulled => $composableBuilder(
    column: $table.pulled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ok => $composableBuilder(
    column: $table.ok,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncEventsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncEventsTableTable> {
  $$SyncEventsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<int> get pushed =>
      $composableBuilder(column: $table.pushed, builder: (column) => column);

  GeneratedColumn<int> get pulled =>
      $composableBuilder(column: $table.pulled, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get ok =>
      $composableBuilder(column: $table.ok, builder: (column) => column);
}

class $$SyncEventsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncEventsTableTable,
          SyncEventRow,
          $$SyncEventsTableTableFilterComposer,
          $$SyncEventsTableTableOrderingComposer,
          $$SyncEventsTableTableAnnotationComposer,
          $$SyncEventsTableTableCreateCompanionBuilder,
          $$SyncEventsTableTableUpdateCompanionBuilder,
          (
            SyncEventRow,
            BaseReferences<_$AppDatabase, $SyncEventsTableTable, SyncEventRow>,
          ),
          SyncEventRow,
          PrefetchHooks Function()
        > {
  $$SyncEventsTableTableTableManager(
    _$AppDatabase db,
    $SyncEventsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncEventsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncEventsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncEventsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<int> pushed = const Value.absent(),
                Value<int> pulled = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<bool> ok = const Value.absent(),
              }) => SyncEventsTableCompanion(
                id: id,
                at: at,
                kind: kind,
                summary: summary,
                pushed: pushed,
                pulled: pulled,
                durationMs: durationMs,
                ok: ok,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime at,
                required String kind,
                required String summary,
                Value<int> pushed = const Value.absent(),
                Value<int> pulled = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<bool> ok = const Value.absent(),
              }) => SyncEventsTableCompanion.insert(
                id: id,
                at: at,
                kind: kind,
                summary: summary,
                pushed: pushed,
                pulled: pulled,
                durationMs: durationMs,
                ok: ok,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncEventsTableTable, SyncEventRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncEventsTableTable,
                    SyncEventRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncEventsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncEventsTableTable,
      SyncEventRow,
      $$SyncEventsTableTableFilterComposer,
      $$SyncEventsTableTableOrderingComposer,
      $$SyncEventsTableTableAnnotationComposer,
      $$SyncEventsTableTableCreateCompanionBuilder,
      $$SyncEventsTableTableUpdateCompanionBuilder,
      (
        SyncEventRow,
        BaseReferences<_$AppDatabase, $SyncEventsTableTable, SyncEventRow>,
      ),
      SyncEventRow,
      PrefetchHooks Function()
    >;
typedef $$BillActivityTableTableCreateCompanionBuilder =
    BillActivityTableCompanion Function({
      required String id,
      required String billId,
      required String kind,
      required String summary,
      Value<String?> detailJson,
      required DateTime createdAt,
      Value<String> actor,
      Value<int> rowid,
    });
typedef $$BillActivityTableTableUpdateCompanionBuilder =
    BillActivityTableCompanion Function({
      Value<String> id,
      Value<String> billId,
      Value<String> kind,
      Value<String> summary,
      Value<String?> detailJson,
      Value<DateTime> createdAt,
      Value<String> actor,
      Value<int> rowid,
    });

class $$BillActivityTableTableFilterComposer
    extends Composer<_$AppDatabase, $BillActivityTableTable> {
  $$BillActivityTableTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detailJson => $composableBuilder(
    column: $table.detailJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actor => $composableBuilder(
    column: $table.actor,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BillActivityTableTableOrderingComposer
    extends Composer<_$AppDatabase, $BillActivityTableTable> {
  $$BillActivityTableTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detailJson => $composableBuilder(
    column: $table.detailJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actor => $composableBuilder(
    column: $table.actor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BillActivityTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $BillActivityTableTable> {
  $$BillActivityTableTableAnnotationComposer({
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

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get detailJson => $composableBuilder(
    column: $table.detailJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get actor =>
      $composableBuilder(column: $table.actor, builder: (column) => column);
}

class $$BillActivityTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BillActivityTableTable,
          BillActivityRow,
          $$BillActivityTableTableFilterComposer,
          $$BillActivityTableTableOrderingComposer,
          $$BillActivityTableTableAnnotationComposer,
          $$BillActivityTableTableCreateCompanionBuilder,
          $$BillActivityTableTableUpdateCompanionBuilder,
          (
            BillActivityRow,
            BaseReferences<
              _$AppDatabase,
              $BillActivityTableTable,
              BillActivityRow
            >,
          ),
          BillActivityRow,
          PrefetchHooks Function()
        > {
  $$BillActivityTableTableTableManager(
    _$AppDatabase db,
    $BillActivityTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillActivityTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillActivityTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillActivityTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> billId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String?> detailJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> actor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BillActivityTableCompanion(
                id: id,
                billId: billId,
                kind: kind,
                summary: summary,
                detailJson: detailJson,
                createdAt: createdAt,
                actor: actor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String billId,
                required String kind,
                required String summary,
                Value<String?> detailJson = const Value.absent(),
                required DateTime createdAt,
                Value<String> actor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BillActivityTableCompanion.insert(
                id: id,
                billId: billId,
                kind: kind,
                summary: summary,
                detailJson: detailJson,
                createdAt: createdAt,
                actor: actor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BillActivityTableTable, BillActivityRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BillActivityTableTable,
                    BillActivityRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BillActivityTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BillActivityTableTable,
      BillActivityRow,
      $$BillActivityTableTableFilterComposer,
      $$BillActivityTableTableOrderingComposer,
      $$BillActivityTableTableAnnotationComposer,
      $$BillActivityTableTableCreateCompanionBuilder,
      $$BillActivityTableTableUpdateCompanionBuilder,
      (
        BillActivityRow,
        BaseReferences<_$AppDatabase, $BillActivityTableTable, BillActivityRow>,
      ),
      BillActivityRow,
      PrefetchHooks Function()
    >;
typedef $$RemittancesTableTableCreateCompanionBuilder =
    RemittancesTableCompanion Function({
      required String id,
      required DateTime periodStart,
      required DateTime periodEnd,
      required int grossPaise,
      required int commissionPaise,
      required int payablePaise,
      required int billCount,
      required int bookingCount,
      Value<int> excludedPendingCount,
      required String note,
      required DateTime createdAt,
      Value<int> syncVersion,
      Value<DateTime?> deletedAt,
      Value<DateTime?> updatedAt,
      Value<int> rowid,
    });
typedef $$RemittancesTableTableUpdateCompanionBuilder =
    RemittancesTableCompanion Function({
      Value<String> id,
      Value<DateTime> periodStart,
      Value<DateTime> periodEnd,
      Value<int> grossPaise,
      Value<int> commissionPaise,
      Value<int> payablePaise,
      Value<int> billCount,
      Value<int> bookingCount,
      Value<int> excludedPendingCount,
      Value<String> note,
      Value<DateTime> createdAt,
      Value<int> syncVersion,
      Value<DateTime?> deletedAt,
      Value<DateTime?> updatedAt,
      Value<int> rowid,
    });

class $$RemittancesTableTableFilterComposer
    extends Composer<_$AppDatabase, $RemittancesTableTable> {
  $$RemittancesTableTableFilterComposer({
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

  ColumnFilters<DateTime> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get grossPaise => $composableBuilder(
    column: $table.grossPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get commissionPaise => $composableBuilder(
    column: $table.commissionPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get payablePaise => $composableBuilder(
    column: $table.payablePaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get billCount => $composableBuilder(
    column: $table.billCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bookingCount => $composableBuilder(
    column: $table.bookingCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get excludedPendingCount => $composableBuilder(
    column: $table.excludedPendingCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RemittancesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $RemittancesTableTable> {
  $$RemittancesTableTableOrderingComposer({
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

  ColumnOrderings<DateTime> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get grossPaise => $composableBuilder(
    column: $table.grossPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get commissionPaise => $composableBuilder(
    column: $table.commissionPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get payablePaise => $composableBuilder(
    column: $table.payablePaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get billCount => $composableBuilder(
    column: $table.billCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bookingCount => $composableBuilder(
    column: $table.bookingCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get excludedPendingCount => $composableBuilder(
    column: $table.excludedPendingCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RemittancesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $RemittancesTableTable> {
  $$RemittancesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get periodEnd =>
      $composableBuilder(column: $table.periodEnd, builder: (column) => column);

  GeneratedColumn<int> get grossPaise => $composableBuilder(
    column: $table.grossPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get commissionPaise => $composableBuilder(
    column: $table.commissionPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get payablePaise => $composableBuilder(
    column: $table.payablePaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get billCount =>
      $composableBuilder(column: $table.billCount, builder: (column) => column);

  GeneratedColumn<int> get bookingCount => $composableBuilder(
    column: $table.bookingCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get excludedPendingCount => $composableBuilder(
    column: $table.excludedPendingCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RemittancesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RemittancesTableTable,
          RemittanceRow,
          $$RemittancesTableTableFilterComposer,
          $$RemittancesTableTableOrderingComposer,
          $$RemittancesTableTableAnnotationComposer,
          $$RemittancesTableTableCreateCompanionBuilder,
          $$RemittancesTableTableUpdateCompanionBuilder,
          (
            RemittanceRow,
            BaseReferences<
              _$AppDatabase,
              $RemittancesTableTable,
              RemittanceRow
            >,
          ),
          RemittanceRow,
          PrefetchHooks Function()
        > {
  $$RemittancesTableTableTableManager(
    _$AppDatabase db,
    $RemittancesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemittancesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemittancesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemittancesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> periodStart = const Value.absent(),
                Value<DateTime> periodEnd = const Value.absent(),
                Value<int> grossPaise = const Value.absent(),
                Value<int> commissionPaise = const Value.absent(),
                Value<int> payablePaise = const Value.absent(),
                Value<int> billCount = const Value.absent(),
                Value<int> bookingCount = const Value.absent(),
                Value<int> excludedPendingCount = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> syncVersion = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemittancesTableCompanion(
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
                syncVersion: syncVersion,
                deletedAt: deletedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime periodStart,
                required DateTime periodEnd,
                required int grossPaise,
                required int commissionPaise,
                required int payablePaise,
                required int billCount,
                required int bookingCount,
                Value<int> excludedPendingCount = const Value.absent(),
                required String note,
                required DateTime createdAt,
                Value<int> syncVersion = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemittancesTableCompanion.insert(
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
                syncVersion: syncVersion,
                deletedAt: deletedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RemittancesTableTable, RemittanceRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $RemittancesTableTable,
                    RemittanceRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RemittancesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RemittancesTableTable,
      RemittanceRow,
      $$RemittancesTableTableFilterComposer,
      $$RemittancesTableTableOrderingComposer,
      $$RemittancesTableTableAnnotationComposer,
      $$RemittancesTableTableCreateCompanionBuilder,
      $$RemittancesTableTableUpdateCompanionBuilder,
      (
        RemittanceRow,
        BaseReferences<_$AppDatabase, $RemittancesTableTable, RemittanceRow>,
      ),
      RemittanceRow,
      PrefetchHooks Function()
    >;
typedef $$InvoicesTableTableCreateCompanionBuilder =
    InvoicesTableCompanion Function({
      required String id,
      required String number,
      required String customerId,
      required String customerName,
      required String customerPhone,
      required DateTime fromDate,
      required DateTime toDate,
      required int subtotalPaise,
      required int billCount,
      Value<int> excludedPendingCount,
      required String linesJson,
      required DateTime createdAt,
      Value<int> syncVersion,
      Value<DateTime?> deletedAt,
      Value<DateTime?> updatedAt,
      Value<int> rowid,
    });
typedef $$InvoicesTableTableUpdateCompanionBuilder =
    InvoicesTableCompanion Function({
      Value<String> id,
      Value<String> number,
      Value<String> customerId,
      Value<String> customerName,
      Value<String> customerPhone,
      Value<DateTime> fromDate,
      Value<DateTime> toDate,
      Value<int> subtotalPaise,
      Value<int> billCount,
      Value<int> excludedPendingCount,
      Value<String> linesJson,
      Value<DateTime> createdAt,
      Value<int> syncVersion,
      Value<DateTime?> deletedAt,
      Value<DateTime?> updatedAt,
      Value<int> rowid,
    });

class $$InvoicesTableTableFilterComposer
    extends Composer<_$AppDatabase, $InvoicesTableTable> {
  $$InvoicesTableTableFilterComposer({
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

  ColumnFilters<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerPhone => $composableBuilder(
    column: $table.customerPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fromDate => $composableBuilder(
    column: $table.fromDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get toDate => $composableBuilder(
    column: $table.toDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get subtotalPaise => $composableBuilder(
    column: $table.subtotalPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get billCount => $composableBuilder(
    column: $table.billCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get excludedPendingCount => $composableBuilder(
    column: $table.excludedPendingCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linesJson => $composableBuilder(
    column: $table.linesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InvoicesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $InvoicesTableTable> {
  $$InvoicesTableTableOrderingComposer({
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

  ColumnOrderings<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerPhone => $composableBuilder(
    column: $table.customerPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fromDate => $composableBuilder(
    column: $table.fromDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get toDate => $composableBuilder(
    column: $table.toDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get subtotalPaise => $composableBuilder(
    column: $table.subtotalPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get billCount => $composableBuilder(
    column: $table.billCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get excludedPendingCount => $composableBuilder(
    column: $table.excludedPendingCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linesJson => $composableBuilder(
    column: $table.linesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InvoicesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvoicesTableTable> {
  $$InvoicesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerPhone => $composableBuilder(
    column: $table.customerPhone,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fromDate =>
      $composableBuilder(column: $table.fromDate, builder: (column) => column);

  GeneratedColumn<DateTime> get toDate =>
      $composableBuilder(column: $table.toDate, builder: (column) => column);

  GeneratedColumn<int> get subtotalPaise => $composableBuilder(
    column: $table.subtotalPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get billCount =>
      $composableBuilder(column: $table.billCount, builder: (column) => column);

  GeneratedColumn<int> get excludedPendingCount => $composableBuilder(
    column: $table.excludedPendingCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get linesJson =>
      $composableBuilder(column: $table.linesJson, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get syncVersion => $composableBuilder(
    column: $table.syncVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$InvoicesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InvoicesTableTable,
          InvoiceRow,
          $$InvoicesTableTableFilterComposer,
          $$InvoicesTableTableOrderingComposer,
          $$InvoicesTableTableAnnotationComposer,
          $$InvoicesTableTableCreateCompanionBuilder,
          $$InvoicesTableTableUpdateCompanionBuilder,
          (
            InvoiceRow,
            BaseReferences<_$AppDatabase, $InvoicesTableTable, InvoiceRow>,
          ),
          InvoiceRow,
          PrefetchHooks Function()
        > {
  $$InvoicesTableTableTableManager(_$AppDatabase db, $InvoicesTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvoicesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvoicesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvoicesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> number = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String> customerName = const Value.absent(),
                Value<String> customerPhone = const Value.absent(),
                Value<DateTime> fromDate = const Value.absent(),
                Value<DateTime> toDate = const Value.absent(),
                Value<int> subtotalPaise = const Value.absent(),
                Value<int> billCount = const Value.absent(),
                Value<int> excludedPendingCount = const Value.absent(),
                Value<String> linesJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> syncVersion = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InvoicesTableCompanion(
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
                linesJson: linesJson,
                createdAt: createdAt,
                syncVersion: syncVersion,
                deletedAt: deletedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String number,
                required String customerId,
                required String customerName,
                required String customerPhone,
                required DateTime fromDate,
                required DateTime toDate,
                required int subtotalPaise,
                required int billCount,
                Value<int> excludedPendingCount = const Value.absent(),
                required String linesJson,
                required DateTime createdAt,
                Value<int> syncVersion = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InvoicesTableCompanion.insert(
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
                linesJson: linesJson,
                createdAt: createdAt,
                syncVersion: syncVersion,
                deletedAt: deletedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InvoicesTableTable, InvoiceRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $InvoicesTableTable,
                    InvoiceRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InvoicesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InvoicesTableTable,
      InvoiceRow,
      $$InvoicesTableTableFilterComposer,
      $$InvoicesTableTableOrderingComposer,
      $$InvoicesTableTableAnnotationComposer,
      $$InvoicesTableTableCreateCompanionBuilder,
      $$InvoicesTableTableUpdateCompanionBuilder,
      (
        InvoiceRow,
        BaseReferences<_$AppDatabase, $InvoicesTableTable, InvoiceRow>,
      ),
      InvoiceRow,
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
  $$SyncOutboxTableTableTableManager get syncOutboxTable =>
      $$SyncOutboxTableTableTableManager(_db, _db.syncOutboxTable);
  $$SyncMetaTableTableTableManager get syncMetaTable =>
      $$SyncMetaTableTableTableManager(_db, _db.syncMetaTable);
  $$SyncConflictsTableTableTableManager get syncConflictsTable =>
      $$SyncConflictsTableTableTableManager(_db, _db.syncConflictsTable);
  $$SyncEventsTableTableTableManager get syncEventsTable =>
      $$SyncEventsTableTableTableManager(_db, _db.syncEventsTable);
  $$BillActivityTableTableTableManager get billActivityTable =>
      $$BillActivityTableTableTableManager(_db, _db.billActivityTable);
  $$RemittancesTableTableTableManager get remittancesTable =>
      $$RemittancesTableTableTableManager(_db, _db.remittancesTable);
  $$InvoicesTableTableTableManager get invoicesTable =>
      $$InvoicesTableTableTableManager(_db, _db.invoicesTable);
}
