import 'package:collection/collection.dart';

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/display_case.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_segmented.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';

class BillComposerScreen extends ConsumerStatefulWidget {
  const BillComposerScreen({
    super.key,
    this.kind = BillKind.small,
    this.bill,
    this.minQuantity = 1,
    this.embedded = false,
  });

  final BillKind kind;

  /// When set, the composer edits this bill instead of creating one.
  final Bill? bill;

  /// Bulk edit guard: quantity may not drop below completed documents.
  final int minQuantity;

  /// Hosted in the desktop side sheet: adds a compact header, keyboard save
  /// shortcuts, a dirty-close confirmation and per-kind draft autosave.
  /// Mobile keeps the full-screen composer exactly as shipped.
  final bool embedded;

  @override
  ConsumerState<BillComposerScreen> createState() => _BillComposerScreenState();
}

class _BillComposerScreenState extends ConsumerState<BillComposerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fromName = TextEditingController();
  final _fromPhone = TextEditingController();
  final _fromAddress = TextEditingController();
  final _fromCity = TextEditingController();
  final _fromPin = TextEditingController();
  final _toName = TextEditingController();
  final _toPhone = TextEditingController();
  final _toAddress = TextEditingController();
  final _toCity = TextEditingController();
  final _toPin = TextEditingController();
  final _actual = TextEditingController();
  final _paid = TextEditingController();
  final _weight = TextEditingController();
  final _quantity = TextEditingController();
  final _trackingId = TextEditingController();
  final _remarks = TextEditingController();
  final _toNameFocus = FocusNode();

  DateTime _bookingDate = DateTime.now();
  String _source = 'Branch';
  String _account = 'CASH';
  String _method = 'Wallet';
  bool _saving = false;
  bool _dirty = false;

  /// Snapshot of the form when it was opened/restored, for the dirty check.
  Map<String, String> _initialSnapshot = const {};

  Timer? _draftTimer;

  /// A draft found on open, offered as a restore banner.
  Map<String, Object?>? _restorableDraft;

  static const _sources = ['Branch', 'Route', 'CCC', 'PC-4', 'Other'];
  static const _methods = ['Wallet', 'UPI', 'Bank Transfer', 'Cash', 'Cheque'];

  bool get _isEdit => widget.bill != null;

  static String _inputAmount(int paise) {
    final rupees = paise / 100;
    return paise % 100 == 0
        ? rupees.toStringAsFixed(0)
        : rupees.toStringAsFixed(2);
  }

  @override
  void initState() {
    super.initState();
    final editing = widget.bill;
    if (editing != null) {
      _fromName.text = displayUpper(editing.fromName);
      _fromPhone.text = editing.fromPhone;
      _fromCity.text = displayUpper(editing.fromCity);
      _toName.text = displayUpper(editing.toName);
      _toPhone.text = editing.toPhone;
      _toCity.text = displayUpper(editing.toCity);
      _actual.text = editing.actualKnown
          ? _inputAmount(editing.actualPaise)
          : '';
      _paid.text = _inputAmount(editing.paidPaise);
      _weight.text = editing.weightGrams == null
          ? ''
          : (editing.weightGrams! / 1000).toString();
      _quantity.text = '${editing.quantity}';
      _trackingId.text = displayUpper(editing.trackingId ?? '');
      _remarks.text = displayUpper(editing.remarks);
      _bookingDate = editing.bookingDate;
      _source = displayUpper(editing.source);
      _account = editing.account;
      _method = editing.paymentMethod;
    }
    _actual.addListener(_recalculate);
    _paid.addListener(_recalculate);
    _quantity.addListener(_recalculate);
    _initialSnapshot = _snapshot();
    if (widget.embedded) {
      for (final controller in _allControllers) {
        controller.addListener(_onFieldChanged);
      }
      if (editing == null) {
        final draft = ref
            .read(appPreferencesProvider)
            .sharedPreferences
            .getString('desktop.draft.$_draftKey');
        if (draft != null) {
          try {
            final decoded = jsonDecode(draft);
            if (decoded is Map && decoded.isNotEmpty) {
              _restorableDraft = decoded.cast<String, Object?>();
            }
          } on FormatException {
            // A corrupt draft is simply not offered.
          }
        }
      }
    }
  }

  String get _draftKey => 'composer.${_isBulk ? 'bulk' : 'small'}';

  List<TextEditingController> get _allControllers => [
    _fromName,
    _fromPhone,
    _fromAddress,
    _fromCity,
    _fromPin,
    _toName,
    _toPhone,
    _toAddress,
    _toCity,
    _toPin,
    _actual,
    _paid,
    _weight,
    _quantity,
    _trackingId,
    _remarks,
  ];

  Map<String, String> _snapshot() => {
    for (final (index, controller) in _allControllers.indexed)
      '$index': controller.text,
    'date': _bookingDate.toIso8601String(),
    'source': _source,
    'account': _account,
    'method': _method,
  };

  void _onFieldChanged() {
    final dirty = _snapshot().toString() != _initialSnapshot.toString();
    if (dirty != _dirty) setState(() => _dirty = dirty);
    if (_isEdit) return;
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 600), _saveDraft);
  }

  void _saveDraft() {
    if (!widget.embedded || !_dirty) return;
    final draft = {..._snapshot(), 'savedAt': DateTime.now().toIso8601String()};
    ref
        .read(appPreferencesProvider)
        .sharedPreferences
        .setString('desktop.draft.$_draftKey', jsonEncode(draft));
  }

  void _clearDraft() {
    _draftTimer?.cancel();
    ref
        .read(appPreferencesProvider)
        .sharedPreferences
        .remove('desktop.draft.$_draftKey');
  }

  void _restoreDraft() {
    final draft = _restorableDraft;
    if (draft == null) return;
    for (final (index, controller) in _allControllers.indexed) {
      final value = draft['$index'];
      if (value is String) controller.text = value;
    }
    final date = DateTime.tryParse(draft['date'] as String? ?? '');
    setState(() {
      _bookingDate = date ?? _bookingDate;
      _source = draft['source'] as String? ?? _source;
      _account = draft['account'] as String? ?? _account;
      _method = draft['method'] as String? ?? _method;
      _restorableDraft = null;
    });
    _initialSnapshot = _snapshot();
    setState(() => _dirty = false);
  }

  Future<bool> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard this bill?'),
        content: const Text('The form has unsaved changes.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return discard == true;
  }

  @override
  void dispose() {
    _draftTimer?.cancel();
    for (final controller in [
      _fromName,
      _fromPhone,
      _fromAddress,
      _fromCity,
      _fromPin,
      _toName,
      _toPhone,
      _toAddress,
      _toCity,
      _toPin,
      _actual,
      _paid,
      _weight,
      _quantity,
      _trackingId,
      _remarks,
    ]) {
      controller.dispose();
    }
    _toNameFocus.dispose();
    super.dispose();
  }

  void _recalculate() => setState(() {});

  int get _actualPaise => Money.tryParseToPaise(_actual.text) ?? 0;

  int get _paidPaise => Money.tryParseToPaise(_paid.text) ?? 0;

  bool get _isBulk => (widget.bill?.kind ?? widget.kind) == BillKind.bulk;

  /// CREDIT customers may book before the amount is agreed (ADR-018); CASH
  /// customers always need the amount up front.
  bool get _canBePending => _account == 'CREDIT';

  bool get _amountPending => _canBePending && _actual.text.trim().isEmpty;

  PaymentStatus get _previewStatus {
    if (_amountPending) return PaymentStatus.amountPending;
    if (_actualPaise <= 0) return PaymentStatus.unpaid;
    if (_paidPaise <= 0) return PaymentStatus.unpaid;
    if (_paidPaise < _actualPaise) return PaymentStatus.pending;
    return PaymentStatus.paid;
  }

  void _applyCustomer(Customer customer) {
    if (customer.name.isNotEmpty) {
      _fromName.text = displayUpper(customer.name);
    }
    if (customer.phone.isNotEmpty) _fromPhone.text = customer.phone;
    if (customer.city.isNotEmpty) {
      _fromCity.text = displayUpper(customer.city);
    }
    _account = customer.account;
    Haptics.light();
    setState(() {});
    _toNameFocus.requestFocus();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _bookingDate,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null && mounted) {
      setState(() => _bookingDate = picked);
    }
  }

  Future<void> _save({bool saveAndNew = false}) async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      Haptics.warning();
      return;
    }

    final actual = Money.tryParseToPaise(_actual.text) ?? 0;
    final paid = _paid.text.trim().isEmpty
        ? 0
        : (Money.tryParseToPaise(_paid.text) ?? 0);
    // Business text entry is always capitals, including when editing a
    // legacy lower/mixed-case record. Stored rows are only changed when the
    // owner actually saves an edit.
    _fromName.text = displayUpper(_fromName.text);
    _toName.text = displayUpper(_toName.text);
    _remarks.text = displayUpper(_remarks.text);
    _trackingId.text = displayUpper(_trackingId.text);
    var fromCity = displayUpper(_fromCity.text.trim());
    _toCity.text = displayUpper(_toCity.text);
    var fromPin = _fromPin.text.trim();

    // Documented default: blank city becomes NAMAKKAL; a blank pin becomes
    // 637001 only when the city was blank and was auto-filled.
    if (fromCity.isEmpty) {
      fromCity = 'NAMAKKAL';
      _fromCity.text = fromCity;
      if (fromPin.isEmpty) {
        fromPin = '637001';
        _fromPin.text = fromPin;
      }
    }

    final duplicate = _isBulk
        ? null
        : ref
              .read(billsProvider)
              .where(
                (bill) =>
                    bill.isSmall &&
                    bill.toName.toLowerCase() ==
                        _toName.text.trim().toLowerCase() &&
                    bill.toCity.toLowerCase() ==
                        _toCity.text.trim().toLowerCase() &&
                    bill.actualPaise == actual &&
                    bill.id != widget.bill?.id &&
                    DateTime.now().difference(bill.bookingDate).inHours < 24,
              )
              .firstOrNull;

    if (duplicate != null) {
      final proceed = await _confirmDuplicate(duplicate);
      if (!proceed || !mounted) return;
    }

    setState(() => _saving = true);
    final weightKg = double.tryParse(_weight.text.trim());
    final quantity = int.tryParse(_quantity.text.trim()) ?? 1;

    if (_isEdit) {
      final original = widget.bill!;
      var customerId = original.customerId;
      final existingCustomer = ref
          .read(customersProvider)
          .where(
            (customer) =>
                customer.name.toLowerCase() ==
                _fromName.text.trim().toLowerCase(),
          )
          .firstOrNull;
      if (existingCustomer != null) {
        customerId = existingCustomer.id;
      } else if (_fromName.text.trim().toLowerCase() !=
          original.fromName.toLowerCase()) {
        final created = ref
            .read(customersProvider.notifier)
            .add(
              name: _fromName.text,
              phone: _fromPhone.text,
              city: fromCity,
              account: _account,
            );
        customerId = created.id;
      }
      ref
          .read(billsProvider.notifier)
          .updateBill(
            original.id,
            fromName: _fromName.text,
            fromCity: fromCity,
            fromPhone: _fromPhone.text,
            toName: _isBulk ? '' : _toName.text,
            toCity: _isBulk ? '' : _toCity.text,
            toPhone: _isBulk ? '' : _toPhone.text,
            actualPaise: actual,
            actualKnown: !_amountPending,
            source: _source,
            account: _account,
            paymentMethod: _method,
            weightGrams: weightKg == null ? null : (weightKg * 1000).round(),
            remarks: _remarks.text,
            bookingDate: _bookingDate,
            quantity: quantity,
            trackingId: _isBulk ? null : _trackingId.text,
            customerId: customerId,
            minQuantity: widget.minQuantity,
          );
      Haptics.success();
      if (!mounted) return;
      context.pop();
      return;
    }

    final bill = ref
        .read(billsProvider.notifier)
        .register(
          fromName: _fromName.text,
          fromCity: fromCity.isEmpty ? 'Namakkal' : fromCity,
          fromPhone: _fromPhone.text,
          toName: _isBulk ? '' : _toName.text,
          toCity: _isBulk ? '' : _toCity.text,
          toPhone: _isBulk ? '' : _toPhone.text,
          actualPaise: actual,
          paidPaise: paid,
          source: _source,
          account: _account,
          paymentMethod: _method,
          weightGrams: weightKg == null ? null : (weightKg * 1000).round(),
          remarks: _remarks.text,
          bookingDate: _bookingDate,
          kind: widget.kind,
          quantity: quantity,
          trackingId: _isBulk ? null : _trackingId.text,
          actualKnown: !_amountPending,
        );

    final customers = ref.read(customersProvider);
    final existing = customers
        .where(
          (customer) =>
              customer.name.toLowerCase() ==
              _fromName.text.trim().toLowerCase(),
        )
        .firstOrNull;

    if (existing == null) {
      final created = ref
          .read(customersProvider.notifier)
          .add(
            name: _fromName.text,
            phone: _fromPhone.text,
            city: fromCity.isEmpty ? 'Namakkal' : fromCity,
            account: _account,
          );
      ref
          .read(customersProvider.notifier)
          .applyBooking(
            name: created.name,
            duePaise: bill.duePaise,
            at: _bookingDate,
          );
    } else {
      ref
          .read(customersProvider.notifier)
          .applyBooking(
            name: existing.name,
            duePaise: bill.duePaise,
            at: _bookingDate,
          );
    }

    if (!mounted) return;
    Haptics.success();
    _clearDraft();
    _initialSnapshot = _snapshot();
    if (saveAndNew && !_isEdit) {
      _reset();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Saved. Ready for the next bill.')),
        );
      return;
    }
    final action = await _showSaved(bill);
    if (!mounted) return;
    switch (action) {
      case _SavedAction.viewBill:
        context.pushReplacement('/bills/${bill.id}');
      case _SavedAction.addAnother:
        _reset();
      case _SavedAction.done:
        context.pop();
      case null:
        setState(() => _saving = false);
    }
  }

  Future<bool> _confirmDuplicate(Bill bill) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Possible duplicate'),
          content: Text(
            'A bill for ${displayUpper(bill.toName)}, ${displayUpper(bill.toCity)} for '
            '${Money.format(bill.actualPaise)} was saved '
            '${Dates.date(bill.bookingDate)}. Continue anyway?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Go back'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Save anyway'),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  Future<_SavedAction?> _showSaved(Bill bill) {
    return showModalBottomSheet<_SavedAction>(
      context: context,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.md,
            Space.xs,
            Space.md,
            Space.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: sheetContext.palette.successSurface,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_rounded,
                  color: sheetContext.palette.success,
                  size: 30,
                ),
              ),
              const SizedBox(height: Space.sm),
              Text('Bill saved', style: theme.textTheme.titleLarge),
              const SizedBox(height: 2),
              Text(
                '${bill.billNo} · ${bill.routeSummary}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Space.xxs),
              if (bill.actualKnown)
                MoneyText(
                  bill.actualPaise,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                )
              else
                Text(
                  'Amount pending',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: sheetContext.palette.warning,
                  ),
                ),
              const SizedBox(height: Space.lg),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () =>
                          Navigator.of(sheetContext).pop(_SavedAction.viewBill),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      child: const Text('View bill'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Space.xs),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          Navigator.of(sheetContext)
                              .pop(_SavedAction.addAnother),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      child: const Text('Add another'),
                    ),
                  ),
                  const SizedBox(width: Space.xs),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          Navigator.of(sheetContext).pop(_SavedAction.done),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      child: const Text('Done'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _reset() {
    _formKey.currentState?.reset();
    for (final controller in [
      _fromName,
      _fromPhone,
      _fromAddress,
      _fromCity,
      _fromPin,
      _toName,
      _toPhone,
      _toAddress,
      _toCity,
      _toPin,
      _actual,
      _paid,
      _weight,
      _quantity,
      _trackingId,
      _remarks,
    ]) {
      controller.clear();
    }
    _clearDraft();
    setState(() {
      _bookingDate = DateTime.now();
      _source = 'Branch';
      _account = 'CASH';
      _method = 'Wallet';
      _saving = false;
      _dirty = false;
      _restorableDraft = null;
    });
    _initialSnapshot = _snapshot();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customers = ref.watch(customersProvider);
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width >= Sizes.mediumBreakpoint
        ? Space.xxl
        : width >= Sizes.compactBreakpoint
        ? Space.xl
        : Space.md;

    final scaffold = Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.embedded,
        title: Text(
          _isEdit
              ? (_isBulk ? 'Edit bulk bill' : 'Edit bill')
              : (_isBulk ? 'New bulk bill' : 'New bill'),
        ),
        actions: [
          TextButton(onPressed: _reset, child: const Text('Clear')),
          if (widget.embedded)
            IconButton(
              tooltip: 'Close',
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.close_rounded, size: 20),
            ),
          const SizedBox(width: Space.xxs),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              horizontal,
              Space.xs,
              horizontal,
              Space.xl,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_restorableDraft != null) ...[
                      _DraftBanner(
                        savedAt: _restorableDraft!['savedAt'] as String?,
                        onRestore: _restoreDraft,
                        onDiscard: () {
                          _clearDraft();
                          setState(() => _restorableDraft = null);
                        },
                      ),
                      const SizedBox(height: Space.md),
                    ],
                    _BalancePreview(
                      actualPaise: _actualPaise,
                      paidPaise: _paidPaise,
                      status: _previewStatus,
                      pending: _amountPending,
                    ),
                    if (_isBulk) ...[
                      const SizedBox(height: Space.md),
                      Container(
                        padding: const EdgeInsets.all(Space.sm),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(Radii.md),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primary
                                .withValues(alpha: 0.45),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.stacked_line_chart,
                              size: 18,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: Space.xs),
                            Expanded(
                              child: Text(
                                'Bulk entry — one bill covers many '
                                'documents. No destinations or tracking '
                                'now: each document is completed later '
                                'with its consignee and tracking ID.',
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: Space.md),
                    _FormSection(
                      title: 'From',
                      subtitle: _isBulk
                          ? 'Who is sending these documents'
                          : 'Who is sending the parcel',
                      child: Column(
                        children: [
                          _CustomerAutocomplete(
                            controller: _fromName,
                            customers: customers,
                            onSelected: _applyCustomer,
                            validator: (value) => (value ?? '').trim().isEmpty
                                ? 'From customer is required'
                                : null,
                          ),
                          const SizedBox(height: Space.sm),
                          _ResponsivePair(
                            first: _Field(
                              controller: _fromPhone,
                              label: 'Phone',
                              hint: 'Optional',
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9+\s]'),
                                ),
                              ],
                            ),
                            second: _Field(
                              controller: _fromPin,
                              label: 'Pincode',
                              hint: '637001 if city is blank',
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                            ),
                          ),
                          const SizedBox(height: Space.sm),
                          _Field(
                            controller: _fromAddress,
                            label: 'Address',
                            hint: 'Optional',
                            maxLines: 2,
                            uppercase: true,
                          ),
                          const SizedBox(height: Space.sm),
                          _Field(
                            controller: _fromCity,
                            label: 'City',
                            hint: 'Defaults to Namakkal',
                            uppercase: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.md),
                    if (_isBulk)
                      _FormSection(
                        title: 'Bulk details',
                        subtitle: 'How many bookings this entry covers',
                        highlight: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Field(
                              controller: _quantity,
                              label: 'No of documents',
                              hint: 'Each document is one booking',
                              required: true,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(4),
                              ],
                              validator: (value) {
                                final count = int.tryParse(
                                  (value ?? '').trim(),
                                );
                                if (count == null) {
                                  return 'Enter how many documents';
                                }
                                if (count < widget.minQuantity ||
                                    count > 5000) {
                                  return widget.minQuantity > 1
                                      ? 'At least ${widget.minQuantity} '
                                            'documents are already completed'
                                      : 'Enter a number between 1 and 5000';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: Space.xs),
                            Text(
                              'Destinations are not needed now. Complete each '
                              'document with its consignee, city and tracking '
                              'ID as it arrives.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      )
                    else ...[
                      _FormSection(
                        title: 'To',
                        subtitle: 'Where it is going',
                        child: Column(
                          children: [
                            _Field(
                              controller: _toName,
                              label: 'Customer name',
                              focusNode: _toNameFocus,
                              textCapitalization: TextCapitalization.words,
                              validator: (value) => (value ?? '').trim().isEmpty
                                  ? 'To customer is required'
                                  : null,
                              uppercase: true,
                            ),
                            const SizedBox(height: Space.sm),
                            _ResponsivePair(
                              first: _Field(
                                controller: _toCity,
                                label: 'City',
                                required: true,
                                validator: (value) =>
                                    (value ?? '').trim().isEmpty
                                    ? 'Destination city is required'
                                    : null,
                                uppercase: true,
                              ),
                              second: _Field(
                                controller: _toPin,
                                label: 'Pincode',
                                hint: 'Optional',
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(6),
                                ],
                              ),
                            ),
                            const SizedBox(height: Space.sm),
                            _ResponsivePair(
                              first: _Field(
                                controller: _toPhone,
                                label: 'Phone',
                                hint: 'Optional',
                                keyboardType: TextInputType.phone,
                              ),
                              second: _Field(
                                controller: _toAddress,
                                label: 'Address',
                                hint: 'Optional',
                                uppercase: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Space.md),
                      _FormSection(
                        title: 'Tracking',
                        subtitle: 'Branch tracking number for this parcel',
                        child: _Field(
                          controller: _trackingId,
                          label: 'Tracking ID',
                          hint: 'For example NKL637001',
                          textCapitalization: TextCapitalization.characters,
                          uppercase: true,
                        ),
                      ),
                    ],
                    const SizedBox(height: Space.md),
                    _FormSection(
                      title: 'Parcel and money',
                      subtitle: _isBulk
                          ? 'One total for every document, weight and source'
                          : 'Actual freight, weight and source',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _ResponsivePair(
                            first: _Field(
                              controller: _actual,
                              label: 'Actual amount',
                              prefix: '₹ ',
                              hint: _canBePending
                                  ? 'Optional for credit — may be set later'
                                  : null,
                              required: !_canBePending,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.,]'),
                                ),
                              ],
                              validator: (value) {
                                if ((value ?? '').trim().isEmpty) {
                                  return _canBePending
                                      ? null
                                      : 'Enter the actual amount';
                                }
                                final paise = Money.tryParseToPaise(
                                  value ?? '',
                                );
                                if (paise == null) {
                                  return 'Enter a valid amount';
                                }
                                if (paise <= 0) {
                                  return 'Amount must be above zero';
                                }
                                if (paise > 100000000) {
                                  return 'That looks too high — check the amount';
                                }
                                return null;
                              },
                            ),
                            second: _isEdit
                                ? _PaidInfoBox(
                                    paidPaise: widget.bill!.paidPaise,
                                  )
                                : _Field(
                                    controller: _paid,
                                    label: 'Paid now',
                                    prefix: '₹ ',
                                    hint: 'Optional',
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                        RegExp(r'[0-9.,]'),
                                      ),
                                    ],
                                    validator: (value) {
                                      if ((value ?? '').trim().isEmpty) {
                                        return null;
                                      }
                                      final paise = Money.tryParseToPaise(
                                        value!,
                                      );
                                      if (paise == null) {
                                        return 'Enter a valid amount';
                                      }
                                      return null;
                                    },
                                  ),
                          ),
                          if (_isBulk &&
                              _actualPaise > 0 &&
                              (int.tryParse(_quantity.text.trim()) ?? 1) >
                                  1) ...[
                            const SizedBox(height: Space.xs),
                            Text(
                              'One total for all '
                              '${int.tryParse(_quantity.text.trim())} documents '
                              '— about '
                              '${Money.format(_actualPaise ~/ (int.tryParse(_quantity.text.trim()) ?? 1))} '
                              'per document.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: Space.sm),
                          _ResponsivePair(
                            first: _Field(
                              controller: _weight,
                              label: 'Weight',
                              hint: 'Optional',
                              suffix: 'kg',
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.]'),
                                ),
                              ],
                            ),
                            second: _DateField(
                              date: _bookingDate,
                              onTap: _pickDate,
                            ),
                          ),
                          const SizedBox(height: Space.md),
                          Text(
                            'Booked by',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: Space.xs),
                          Wrap(
                            spacing: Space.xs,
                            runSpacing: Space.xs,
                            children: [
                              for (final source in _sources)
                                ChoiceChip(
                                  label: Text(source),
                                  selected: _source == source,
                                  onSelected: (_) {
                                    Haptics.tap();
                                    setState(() => _source = source);
                                  },
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.md),
                    _FormSection(
                      title: 'Payment',
                      subtitle: 'How the money arrived',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppSegmented<String>(
                            selected: _account,
                            onChanged: (value) =>
                                setState(() => _account = value),
                            segments: const [
                              AppSegment(
                                value: 'CASH',
                                label: 'Cash account',
                                icon: Icons.payments_outlined,
                              ),
                              AppSegment(
                                value: 'CREDIT',
                                label: 'Credit account',
                                icon: Icons.credit_card_outlined,
                              ),
                            ],
                          ),
                          const SizedBox(height: Space.md),
                          Text(
                            'Method',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: Space.xs),
                          Wrap(
                            spacing: Space.xs,
                            runSpacing: Space.xs,
                            children: [
                              for (final method in _methods)
                                ChoiceChip(
                                  label: Text(method),
                                  selected: _method == method,
                                  onSelected: (_) {
                                    Haptics.tap();
                                    setState(() => _method = method);
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: Space.md),
                          _Field(
                            controller: _remarks,
                            label: 'Remarks',
                            hint: 'Fragile, call before delivery…',
                            maxLines: 3,
                            maxLength: 500,
                            uppercase: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    Text(
                      _canBePending
                          ? 'Payment status is calculated from the paid '
                                'amount. Credit accounts may save now and set '
                                'the actual amount later.'
                          : 'Payment status is calculated from the paid '
                                'amount. It is never typed by hand.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: _SaveBar(
        actualPaise: _actualPaise,
        paidPaise: _paidPaise,
        saving: _saving,
        onSave: () => _save(),
      ),
    );

    if (!widget.embedded) return scaffold;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter, control: true): () =>
            _save(),
        const SingleActivator(
          LogicalKeyboardKey.enter,
          control: true,
          shift: true,
        ): () =>
            _save(saveAndNew: true),
      },
      // A dialog route focuses its own scope, which sits above this
      // CallbackShortcuts: autofocus inside the sheet so key events start
      // here.
      child: Focus(
        autofocus: true,
        child: PopScope(
          canPop: !_dirty,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            final navigator = Navigator.of(context);
            final discard = await _confirmDiscard();
            if (!discard || !mounted) return;
            _clearDraft();
            navigator.pop();
          },
          child: scaffold,
        ),
      ),
    );
  }
}

/// Offer to restore an autosaved draft.
class _DraftBanner extends StatelessWidget {
  const _DraftBanner({
    required this.savedAt,
    required this.onRestore,
    required this.onDiscard,
  });

  final String? savedAt;
  final VoidCallback onRestore;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final at = DateTime.tryParse(savedAt ?? '');
    return Container(
      padding: const EdgeInsets.fromLTRB(
        Space.sm,
        Space.xs,
        Space.xs,
        Space.xs,
      ),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(Icons.history_rounded, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: Space.xs),
          Expanded(
            child: Text(
              at == null
                  ? 'An unsaved draft is available.'
                  : 'Unsaved draft from ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(at))}.',
              style: theme.textTheme.bodySmall,
            ),
          ),
          TextButton(onPressed: onDiscard, child: const Text('Discard')),
          FilledButton.tonal(
            onPressed: onRestore,
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }
}

/// Edit-mode stand-in for the Paid-now field: payments come only from
/// the ledger (Record payment), never from editing the bill form.
class _PaidInfoBox extends StatelessWidget {
  const _PaidInfoBox({required this.paidPaise});

  final int paidPaise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(Space.sm),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: context.palette.outlineSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'PAID SO FAR',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            Money.format(paidPaise),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            'Recorded payments stay as they are — use Record payment '
            'on the bill to add more.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _FormSection extends StatelessWidget {
  const _FormSection({
    required this.title,
    required this.subtitle,
    required this.child,
    this.highlight = false,
  });

  final String title;
  final String subtitle;
  final Widget child;

  /// Accent border for the one section that defines this entry mode
  /// (Bulk details), so bulk entry never looks like a small bill.
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(Space.md),
      borderColor: highlight
          ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.55)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: title, subtitle: subtitle),
          child,
        ],
      ),
    );
  }
}

class _ResponsivePair extends StatelessWidget {
  const _ResponsivePair({required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 520) {
          return Column(
            children: [
              first,
              const SizedBox(height: Space.sm),
              second,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            const SizedBox(width: Space.sm),
            Expanded(child: second),
          ],
        );
      },
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    this.hint,
    this.prefix,
    this.suffix,
    this.required = false,
    this.validator,
    this.keyboardType,
    this.inputFormatters,
    this.maxLines = 1,
    this.maxLength,
    this.textCapitalization = TextCapitalization.sentences,
    this.uppercase = false,
    this.focusNode,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? prefix;
  final String? suffix;
  final bool required;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final int? maxLength;
  final TextCapitalization textCapitalization;
  final bool uppercase;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.xxs),
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: keyboardType,
        inputFormatters: [
          ...?inputFormatters,
          if (uppercase) const UpperCaseTextFormatter(),
        ],
        maxLines: maxLines,
        maxLength: maxLength,
        textCapitalization: uppercase
            ? TextCapitalization.characters
            : textCapitalization,
        validator: validator,
        style: Theme.of(context).textTheme.bodyMedium,
        decoration: InputDecoration(
          labelText: required ? '$label *' : label,
          hintText: hint,
          prefixText: prefix,
          suffixText: suffix,
          counterText: '',
          isDense: true,
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.date, required this.onTap});

  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.xxs),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.md),
        child: InputDecorator(
          decoration: const InputDecoration(
            labelText: 'Booking date',
            isDense: true,
          ),
          child: Row(
            children: [
              Icon(
                Icons.event_rounded,
                size: 17,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: Space.xs),
              Flexible(
                child: Text(
                  Dates.date(date),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomerAutocomplete extends StatefulWidget {
  const _CustomerAutocomplete({
    required this.controller,
    required this.customers,
    required this.onSelected,
    required this.validator,
  });

  final TextEditingController controller;
  final List<Customer> customers;
  final ValueChanged<Customer> onSelected;
  final FormFieldValidator<String> validator;

  @override
  State<_CustomerAutocomplete> createState() => _CustomerAutocompleteState();
}

class _CustomerAutocompleteState extends State<_CustomerAutocomplete> {
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RawAutocomplete<Customer>(
      textEditingController: widget.controller,
      focusNode: _focusNode,
      displayStringForOption: (customer) => displayUpper(customer.name),
      optionsBuilder: (value) {
        final term = value.text.trim().toLowerCase();
        if (term.isEmpty) return const Iterable<Customer>.empty();
        return widget.customers.where(
          (customer) =>
              customer.name.toLowerCase().contains(term) ||
              customer.phone.replaceAll(' ', '').contains(term),
        );
      },
      onSelected: widget.onSelected,
      fieldViewBuilder: (context, textController, focusNode, onFieldSubmitted) {
        return TextFormField(
          controller: textController,
          focusNode: focusNode,
          validator: widget.validator,
          inputFormatters: kUppercaseInputFormatters,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) => onFieldSubmitted(),
          style: theme.textTheme.bodyMedium,
          decoration: const InputDecoration(
            labelText: 'Customer name *',
            hintText: 'Search a saved customer',
            prefixIcon: Icon(Icons.person_search_rounded, size: 20),
            isDense: true,
          ),
        );
      },
      optionsViewBuilder: (context, onOptionSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 8,
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(Radii.md),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 260, maxWidth: 420),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final customer = options.elementAt(index);
                  return InkWell(
                    onTap: () => onOptionSelected(customer),
                    child: Padding(
                      padding: const EdgeInsets.all(Space.sm),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  displayUpper(customer.name),
                                  style: theme.textTheme.titleSmall,
                                ),
                                Text(
                                  '${customer.phone} · ${displayUpper(customer.city)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StatusPill(
                            label: customer.account,
                            tone: customer.account == 'CREDIT'
                                ? PillTone.warning
                                : PillTone.neutral,
                            dense: true,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BalancePreview extends StatelessWidget {
  const _BalancePreview({
    required this.actualPaise,
    required this.paidPaise,
    required this.status,
    this.pending = false,
  });

  final int actualPaise;
  final int paidPaise;
  final PaymentStatus status;
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final balance = paidPaise - actualPaise;
    final tone = switch (status) {
      PaymentStatus.amountPending => colors.warning,
      PaymentStatus.unpaid => colors.danger,
      PaymentStatus.pending => colors.warning,
      PaymentStatus.paid => colors.success,
    };

    return AppCard(
      borderColor: pending || actualPaise > 0
          ? tone.withValues(alpha: 0.3)
          : colors.outlineSoft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: tone.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(Radii.md),
            ),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              color: tone,
              size: 22,
            ),
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pending
                      ? status.label
                      : actualPaise <= 0
                      ? 'Balance preview'
                      : status.label,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  pending
                      ? 'No amount agreed yet. Advances can still be '
                            'collected.'
                      : actualPaise <= 0
                      ? 'Enter the actual amount to see the balance.'
                      : balance < 0
                      ? '${Money.format(-balance)} due from customer'
                      : balance == 0
                      ? 'Settled in full'
                      : '${Money.format(balance)} excess collected',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: Space.xs),
          StatusPill.payment(status, dense: true),
        ],
      ),
    );
  }
}

class _SaveBar extends StatelessWidget {
  const _SaveBar({
    required this.actualPaise,
    required this.paidPaise,
    required this.saving,
    required this.onSave,
  });

  final int actualPaise;
  final int paidPaise;
  final bool saving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        border: Border(top: BorderSide(color: context.palette.outlineSoft)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.md,
            Space.xs + 2,
            Space.md,
            Space.xs + 2,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      actualPaise <= 0 ? 'No amount yet' : 'Bill total',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    MoneyText(
                      actualPaise,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (paidPaise > 0)
                      Text(
                        '${Money.format(paidPaise)} collected now',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: context.palette.success,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: Space.sm),
              FilledButton(
                onPressed: saving ? null : onSave,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(132, 50),
                  padding: const EdgeInsets.symmetric(horizontal: Space.md),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (saving)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        const Icon(Icons.check_rounded, size: 19),
                      const SizedBox(width: 6),
                      const Text('Save bill'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _SavedAction { viewBill, addAnother, done }
