import 'package:courierdesk/app/shell/desktop/desktop_destination.dart';
import 'package:courierdesk/core/command_palette/command_item.dart';
import 'package:courierdesk/core/command_palette/index.dart';
import 'package:courierdesk/core/command_palette/matcher.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:flutter_test/flutter_test.dart';

/// The palette is the fastest way to reach a bill or a customer, so the index
/// is tested with real model objects: a bill number, tracking id or phone
/// number must land on that record first.
void main() {
  Bill bill({
    required String id,
    required String billNo,
    String fromName = 'PC-4 Desk',
    String toName = 'Ravi',
    String toPhone = '9842099887',
    String? trackingId,
    String? awb,
    DateTime? bookedAt,
  }) {
    final now = bookedAt ?? DateTime(2026, 12, 10);
    return Bill(
      id: id,
      billNo: billNo,
      customerId: 'c-$id',
      fromName: fromName,
      fromCity: 'NAMAKKAL',
      fromPhone: '9842011223',
      toName: toName,
      toCity: 'Chennai',
      toPhone: toPhone,
      actualPaise: 185000,
      paidPaise: 100000,
      bookingDate: now,
      submittedAt: now,
      source: 'Branch',
      account: 'CASH',
      paymentMethod: 'Wallet',
      trackingStatus: ShipmentStatus.booked,
      trackingId: trackingId,
      awb: awb,
    );
  }

  Customer customer(String id, String name, String phone) => Customer(
    id: id,
    name: name,
    phone: phone,
    city: 'Namakkal',
    account: 'CASH',
    outstandingPaise: 0,
    billCount: 1,
    lastBooking: DateTime(2026, 12, 9),
  );

  List<CommandItem> index({
    List<Bill> bills = const [],
    List<Customer> customers = const [],
  }) => buildCommandItems(
    destinations: kDesktopDestinations,
    bills: bills,
    customers: customers,
    complaints: const [],
    expenses: const [],
    onOpenLocation: (_) {},
    onSelectDestination: (_) {},
    onNewBill: () {},
    onNewBulkBill: () {},
    onToggleTheme: () {},
    onOpenSync: () {},
  );

  test('navigation covers every destination and the actions exist', () {
    final items = index();
    expect(
      items.where((item) => item.group == CommandGroup.goTo).length,
      kDesktopDestinations.length,
    );
    expect(
      items
          .where((item) => item.group == CommandGroup.actions)
          .map((item) => item.id),
      ['new-bill', 'new-bulk-bill', 'cloud-sync', 'toggle-theme'],
    );
  });

  test('an exact bill number ranks that bill first', () {
    final items = index(
      bills: [
        bill(id: 'old', billNo: 'CD-2612-0002'),
        bill(id: 'target', billNo: 'CD-2612-0001'),
      ],
    );
    final ranked = rankCommands(items, 'CD-2612-0001');
    expect(ranked.first.id, 'bill-target');
  });

  test('a tracking id finds the bill', () {
    final items = index(
      bills: [
        bill(id: 'a', billNo: 'CD-1', trackingId: 'NKL637001'),
        bill(id: 'b', billNo: 'CD-2'),
      ],
    );
    expect(rankCommands(items, 'NKL637001').first.id, 'bill-a');
  });

  test('a phone number finds the bill and the customer', () {
    final items = index(
      bills: [bill(id: 'a', billNo: 'CD-1', toPhone: '9842099887')],
      customers: [customer('c', 'Ravi', '9842099887')],
    );
    final ranked = rankCommands(items, '9842099887');
    expect(ranked.take(2).map((item) => item.id).toSet(), {
      'bill-a',
      'customer-c',
    });
  });

  test('a customer name ranks that customer first', () {
    final items = index(
      customers: [
        customer('c1', 'Ravi Kumar', '9000000001'),
        customer('c2', 'Meena', '9000000002'),
      ],
    );
    expect(rankCommands(items, 'ravi kumar').first.id, 'customer-c1');
  });

  test('data groups are capped so the palette stays fast', () {
    final bills = [
      for (var i = 0; i < 20; i++)
        bill(
          id: '$i',
          billNo: 'CD-$i',
          bookedAt: DateTime(2026, 12, 1 + i % 10),
        ),
    ];
    final items = index(bills: bills);
    expect(items.where((item) => item.group == CommandGroup.bills).length, 6);
  });

  test('the newest records are the ones kept', () {
    final items = index(
      bills: [
        bill(id: 'older', billNo: 'CD-OLD', bookedAt: DateTime(2026, 11, 1)),
        bill(id: 'newer', billNo: 'CD-NEW', bookedAt: DateTime(2026, 12, 1)),
      ],
    );
    final ids = items
        .where((item) => item.group == CommandGroup.bills)
        .map((item) => item.id);
    expect(ids.first, 'bill-newer');
  });
}
