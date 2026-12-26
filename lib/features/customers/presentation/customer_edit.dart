import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/utils/display_case.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_segmented.dart';

/// Add or edit a customer. Business text is entered in capitals; stored
/// historical records are only changed when the owner saves an edit.
Future<void> showAddCustomerSheet(BuildContext context, WidgetRef ref) =>
    _showCustomerForm(context, ref, null);

Future<void> showEditCustomerSheet(
  BuildContext context,
  WidgetRef ref,
  Customer customer,
) => _showCustomerForm(context, ref, customer);

Future<void> _showCustomerForm(
  BuildContext context,
  WidgetRef ref,
  Customer? existing,
) async {
  final messenger = ScaffoldMessenger.of(context);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => _CustomerFormSheet(
      existing: existing,
      onSaved: (cleanName) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              existing == null ? '$cleanName added.' : '$cleanName updated.',
            ),
          ),
        );
      },
    ),
  );
}

/// Owns its text controllers so they live through the sheet's exit animation.
class _CustomerFormSheet extends ConsumerStatefulWidget {
  const _CustomerFormSheet({required this.existing, required this.onSaved});

  final Customer? existing;
  final ValueChanged<String> onSaved;

  @override
  ConsumerState<_CustomerFormSheet> createState() => _CustomerFormSheetState();
}

class _CustomerFormSheetState extends ConsumerState<_CustomerFormSheet> {
  late final _name = TextEditingController(
    text: displayUpper(widget.existing?.name ?? ''),
  );
  late final _phone = TextEditingController(text: widget.existing?.phone ?? '');
  late final _city = TextEditingController(
    text: displayUpper(widget.existing?.city ?? ''),
  );
  late final _notes = TextEditingController(
    text: displayUpper(widget.existing?.notes ?? ''),
  );
  final _formKey = GlobalKey<FormState>();
  late var _account = widget.existing?.account ?? 'CASH';

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _city.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final cleanName = displayUpper(_name.text.trim());
    final cleanCity = displayUpper(_city.text.trim());
    final cleanNotes = displayUpper(_notes.text.trim());
    final existing = widget.existing;
    if (existing == null) {
      ref
          .read(customersProvider.notifier)
          .add(
            name: cleanName,
            phone: _phone.text.trim(),
            city: cleanCity,
            account: _account,
            notes: cleanNotes,
          );
    } else {
      ref
          .read(customersProvider.notifier)
          .update(
            existing.copyWith(
              name: cleanName,
              phone: _phone.text.trim(),
              city: cleanCity,
              account: _account,
              notes: cleanNotes,
            ),
          );
    }
    Haptics.success();
    widget.onSaved(cleanName);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final existing = widget.existing;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Space.md,
        Space.xs,
        Space.md,
        MediaQuery.viewInsetsOf(context).bottom + Space.md,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                existing == null ? 'New customer' : 'Edit customer',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: Space.md),
              TextFormField(
                controller: _name,
                autofocus: true,
                inputFormatters: kUppercaseInputFormatters,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: 'Name *'),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: Space.sm),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  hintText: 'Optional',
                ),
              ),
              const SizedBox(height: Space.sm),
              TextFormField(
                controller: _city,
                inputFormatters: kUppercaseInputFormatters,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'City',
                  hintText: 'NAMAKKAL',
                ),
              ),
              const SizedBox(height: Space.md),
              Text(
                'Account type',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Space.xs),
              AppSegmented<String>(
                selected: _account,
                onChanged: (value) {
                  Haptics.tap();
                  setState(() => _account = value);
                },
                segments: const [
                  AppSegment(
                    value: 'CASH',
                    label: 'Cash',
                    icon: Icons.payments_outlined,
                  ),
                  AppSegment(
                    value: 'CREDIT',
                    label: 'Credit',
                    icon: Icons.credit_card_outlined,
                  ),
                ],
              ),
              const SizedBox(height: Space.xs),
              Text(
                _account == 'CREDIT'
                    ? 'Credit customers can book before the actual '
                          'amount is agreed; set it later from the bill.'
                    : 'Cash customers pay on booking; every bill needs '
                          'its actual amount up front.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Space.sm),
              TextFormField(
                controller: _notes,
                inputFormatters: kUppercaseInputFormatters,
                textCapitalization: TextCapitalization.characters,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  hintText: 'Optional',
                ),
              ),
              const SizedBox(height: Space.md),
              FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                child: Text(existing == null ? 'Add customer' : 'Save changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum CustomerDeleteMode { customerOnly, withBills }

/// Asks whether to delete just the customer record or the customer together
/// with all their bills (and those bills' payments/documents). Nothing is
/// deleted until the owner chooses one of the two explicit options.
Future<CustomerDeleteMode?> confirmDeleteCustomer(
  BuildContext context,
  WidgetRef ref,
  Customer customer,
) async {
  final bills = ref
      .read(billsProvider)
      .where(
        (bill) =>
            bill.customerId == customer.id ||
            bill.fromName.trim().toLowerCase() ==
                customer.name.trim().toLowerCase(),
      )
      .toList();
  final withBills = bills.length;
  if (!context.mounted) return null;
  return showDialog<CustomerDeleteMode>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete customer?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Delete ${displayUpper(customer.name)} from the customer book?'),
          const SizedBox(height: Space.sm),
          Text(
            withBills == 0
                ? 'No bills are linked to this customer.'
                : '$withBills bill${withBills == 1 ? '' : 's'} '
                      '${withBills == 1 ? 'is' : 'are'} linked by name or '
                      'account. Choose what to delete:',
            style: Theme.of(dialogContext).textTheme.bodySmall,
          ),
          if (withBills > 0) ...[
            const SizedBox(height: Space.xs),
            Text(
              'Deleting only the customer keeps all bills and their payment '
              'history intact.',
              style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(
                color: Theme.of(dialogContext).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Cancel'),
        ),
        if (withBills > 0)
          OutlinedButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(CustomerDeleteMode.withBills),
            child: Text(
              'Delete customer + $withBills bill${withBills == 1 ? '' : 's'}',
            ),
          ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(dialogContext).colorScheme.error,
            foregroundColor: Theme.of(dialogContext).colorScheme.onError,
          ),
          onPressed: () =>
              Navigator.of(dialogContext).pop(CustomerDeleteMode.customerOnly),
          child: const Text('Delete customer only'),
        ),
      ],
    ),
  );
}
