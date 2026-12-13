import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/app/theme/desktop_theme.dart';
import 'package:courierdesk/core/demo/demo_providers.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/core/utils/money.dart';
import 'package:courierdesk/features/desktop/money/money_desktop_workspace.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Money is where a desktop mistake costs real rupees: dues must come from the
/// derived bill status, and an amount-pending bill must never inflate a total.
void main() {
  Bill bill({
    required String id,
    required String billNo,
    int actual = 100000,
    int paid = 0,
    bool actualKnown = true,
    String toName = 'Ravi',
    DateTime? date,
  }) {
    final booked = date ?? DateTime.now().subtract(const Duration(days: 1));
    return Bill(
      id: id,
      billNo: billNo,
      customerId: 'c$id',
      fromName: 'PC-4 Desk',
      fromCity: 'NAMAKKAL',
      fromPhone: '9842011223',
      toName: toName,
      toCity: 'Chennai',
      toPhone: '9842099887',
      actualPaise: actual,
      paidPaise: paid,
      bookingDate: booked,
      submittedAt: booked,
      source: 'Branch',
      account: 'CASH',
      paymentMethod: 'UPI',
      trackingStatus: ShipmentStatus.booked,
      actualKnown: actualKnown,
      commissionRateBp: 2500,
    );
  }

  Future<void> pump(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'commission_rate_bp': 2500});
    final appPrefs = AppPreferences(await SharedPreferences.getInstance());
    tester.view.physicalSize = const Size(1500, 950);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWithValue(appPrefs),
          initialBillsProvider.overrideWithValue([
            bill(id: 'b1', billNo: 'CD-1', actual: 100000, paid: 40000),
            bill(id: 'b2', billNo: 'CD-2', actual: 50000, paid: 50000),
            bill(id: 'b3', billNo: 'CD-3', actual: 9000, actualKnown: false),
          ]),
          initialPaymentsProvider.overrideWithValue([
            BillPayment(
              id: 'p1',
              billId: 'b1',
              amountPaise: 40000,
              method: 'UPI',
              paidAt: DateTime.now(),
              note: 'First instalment',
            ),
            BillPayment(
              id: 'p2',
              billId: 'b2',
              amountPaise: 50000,
              method: 'Wallet',
              paidAt: DateTime.now(),
              note: '',
            ),
          ]),
          initialExpensesProvider.overrideWithValue([
            Expense(
              id: 'e1',
              category: ExpenseCategory.fuel,
              amountPaise: 25000,
              spentAt: DateTime.now(),
              method: 'Cash',
              note: 'Diesel',
            ),
          ]),
        ],
        child: MaterialApp(
          theme: withDesktopTheme(
            buildAppTheme(
              const ThemeSettings(density: AppDensity.compact),
              Brightness.light,
            ),
            density: AppDensity.compact,
          ),
          home: const Scaffold(body: MoneyDesktopWorkspace()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('dues come from the derived bill status', (tester) async {
    await pump(tester);
    expect(find.text('CD-1'), findsOneWidget);
    // Settled and amount-pending bills are not dues.
    expect(find.text('CD-2'), findsNothing);
    expect(find.text('CD-3'), findsNothing);
    expect(
      find.textContaining('1 bills · ${Money.format(60000)} due'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('payments list joins the bill and totals by method', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Payments'));
    await tester.pumpAndSettle();
    expect(find.text('CD-1'), findsOneWidget);
    expect(find.text('First instalment'), findsOneWidget);
    expect(
      find.textContaining('2 payments · ${Money.format(90000)} collected'),
      findsOneWidget,
    );
    expect(find.textContaining('UPI ${Money.format(40000)}'), findsOneWidget);
    expect(
      find.textContaining('Wallet ${Money.format(50000)}'),
      findsOneWidget,
    );
  });

  testWidgets('expenses list with the category total', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Expenses'));
    await tester.pumpAndSettle();
    expect(find.text('Diesel'), findsOneWidget);
    expect(find.text('Fuel'), findsWidgets);
    expect(
      find.textContaining('1 expenses · ${Money.format(25000)}'),
      findsOneWidget,
    );
  });

  testWidgets('settlement excludes amount-pending bills', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Settlement'));
    await tester.pumpAndSettle();
    // 100000 + 50000 priced; 25% commission.
    expect(find.text(Money.format(150000)), findsWidgets);
    expect(find.text(Money.format(37500)), findsWidgets);
    expect(find.text(Money.format(112500)), findsWidgets);
    expect(
      find.textContaining('1 bill with an unknown amount'),
      findsOneWidget,
    );
    expect(find.text(Money.format(159000)), findsNothing);
  });

  testWidgets('no overflow at 900 px with text scale 2.0', (tester) async {
    await pump(tester);
    tester.view.physicalSize = const Size(900, 700);
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(
      () => tester.platformDispatcher.clearTextScaleFactorTestValue(),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
