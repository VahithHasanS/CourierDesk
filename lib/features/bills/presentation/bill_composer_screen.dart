import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_segmented.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';

class BillComposerScreen extends ConsumerStatefulWidget {
  const BillComposerScreen({super.key});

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
  final _remarks = TextEditingController();
  final _toNameFocus = FocusNode();

  DateTime _bookingDate = DateTime.now();
  String _source = 'Branch';
  String _account = 'CASH';
  String _method = 'Wallet';
  bool _saving = false;

  static const _sources = ['Branch', 'Route', 'CCC', 'PC-4', 'Other'];
  static const _methods = ['Wallet', 'UPI', 'Bank Transfer', 'Cash', 'Cheque'];

  @override
  void initState() {
    super.initState();
    _actual.addListener(_recalculate);
    _paid.addListener(_recalculate);
  }

  @override
  void dispose() {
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

  PaymentStatus get _previewStatus {
    if (_actualPaise <= 0) return PaymentStatus.unpaid;
    if (_paidPaise <= 0) return PaymentStatus.unpaid;
    if (_paidPaise < _actualPaise) return PaymentStatus.pending;
    return PaymentStatus.paid;
  }

  void _applyCustomer(Customer customer) {
    if (customer.name.isNotEmpty) _fromName.text = customer.name;
    if (customer.phone.isNotEmpty) _fromPhone.text = customer.phone;
    if (customer.city.isNotEmpty) _fromCity.text = customer.city;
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

  Future<void> _save() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      Haptics.warning();
      return;
    }

    final actual = Money.tryParseToPaise(_actual.text) ?? 0;
    final paid = _paid.text.trim().isEmpty
        ? 0
        : (Money.tryParseToPaise(_paid.text) ?? 0);
    var fromCity = _fromCity.text.trim();
    var fromPin = _fromPin.text.trim();

    // Documented default: blank city becomes NAMAKKAL; a blank pin becomes
    // 637001 only when the city was blank and was auto-filled.
    if (fromCity.isEmpty) {
      fromCity = 'Namakkal';
      _fromCity.text = fromCity;
      if (fromPin.isEmpty) {
        fromPin = '637001';
        _fromPin.text = fromPin;
      }
    }

    final duplicate = ref
        .read(billsProvider)
        .where(
          (bill) =>
              bill.toName.toLowerCase() == _toName.text.trim().toLowerCase() &&
              bill.toCity.toLowerCase() == _toCity.text.trim().toLowerCase() &&
              bill.actualPaise == actual &&
              DateTime.now().difference(bill.bookingDate).inHours < 24,
        )
        .firstOrNull;

    if (duplicate != null) {
      final proceed = await _confirmDuplicate(duplicate);
      if (!proceed || !mounted) return;
    }

    setState(() => _saving = true);
    final weightKg = double.tryParse(_weight.text.trim());
    final bill = ref
        .read(billsProvider.notifier)
        .register(
          fromName: _fromName.text,
          fromCity: fromCity.isEmpty ? 'Namakkal' : fromCity,
          fromPhone: _fromPhone.text,
          toName: _toName.text,
          toCity: _toCity.text,
          toPhone: _toPhone.text,
          actualPaise: actual,
          paidPaise: paid,
          source: _source,
          account: _account,
          paymentMethod: _method,
          weightGrams: weightKg == null ? null : (weightKg * 1000).round(),
          remarks: _remarks.text,
          bookingDate: _bookingDate,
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
            'A bill for ${bill.toName}, ${bill.toCity} for '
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
                '${bill.billNo} · ${bill.fromCity} → ${bill.toCity}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Space.xxs),
              MoneyText(
                bill.actualPaise,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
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
      _remarks,
    ]) {
      controller.clear();
    }
    setState(() {
      _bookingDate = DateTime.now();
      _source = 'Branch';
      _account = 'CASH';
      _method = 'Wallet';
      _saving = false;
    });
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('New bill'),
        actions: [
          TextButton(onPressed: _reset, child: const Text('Clear')),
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
                    _BalancePreview(
                      actualPaise: _actualPaise,
                      paidPaise: _paidPaise,
                      status: _previewStatus,
                    ),
                    const SizedBox(height: Space.md),
                    _FormSection(
                      title: 'From',
                      subtitle: 'Who is sending the parcel',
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
                          ),
                          const SizedBox(height: Space.sm),
                          _Field(
                            controller: _fromCity,
                            label: 'City',
                            hint: 'Defaults to Namakkal',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.md),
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
                          ),
                          const SizedBox(height: Space.sm),
                          _ResponsivePair(
                            first: _Field(
                              controller: _toCity,
                              label: 'City',
                              required: true,
                              validator: (value) => (value ?? '').trim().isEmpty
                                  ? 'Destination city is required'
                                  : null,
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
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.md),
                    _FormSection(
                      title: 'Parcel and money',
                      subtitle: 'Actual freight, weight and source',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _ResponsivePair(
                            first: _Field(
                              controller: _actual,
                              label: 'Actual amount',
                              prefix: '₹ ',
                              required: true,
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
                            second: _Field(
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
                                if ((value ?? '').trim().isEmpty) return null;
                                final paise = Money.tryParseToPaise(value!);
                                if (paise == null) {
                                  return 'Enter a valid amount';
                                }
                                return null;
                              },
                            ),
                          ),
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
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    Text(
                      'Payment status is calculated from the paid amount. '
                      'It is never typed by hand.',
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
        onSave: _save,
      ),
    );
  }
}

class _FormSection extends StatelessWidget {
  const _FormSection({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(Space.md),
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
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.xxs),
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        maxLines: maxLines,
        maxLength: maxLength,
        textCapitalization: textCapitalization,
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
      displayStringForOption: (customer) => customer.name,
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
          textCapitalization: TextCapitalization.words,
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
                                  customer.name,
                                  style: theme.textTheme.titleSmall,
                                ),
                                Text(
                                  '${customer.phone} · ${customer.city}',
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
  });

  final int actualPaise;
  final int paidPaise;
  final PaymentStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final balance = paidPaise - actualPaise;
    final tone = switch (status) {
      PaymentStatus.unpaid => colors.danger,
      PaymentStatus.pending => colors.warning,
      PaymentStatus.paid => colors.success,
    };

    return AppCard(
      borderColor: actualPaise > 0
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
                  actualPaise <= 0 ? 'Balance preview' : status.label,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  actualPaise <= 0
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
