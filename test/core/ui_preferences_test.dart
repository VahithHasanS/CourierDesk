import 'package:courierdesk/core/preferences/ui_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Layout preferences must survive restarts, ignore corrupt values and stay
/// separate from business data.
void main() {
  Future<UiPreferences> prefs([Map<String, Object> values = const {}]) async {
    SharedPreferences.setMockInitialValues(values);
    return UiPreferences(await SharedPreferences.getInstance());
  }

  test('a never-changed pane width reads as null', () async {
    expect((await prefs()).splitterWidth('bills'), isNull);
  });

  test('widths round-trip per screen', () async {
    final store = await prefs();
    await store.setSplitterWidth('bills', 480.5);
    await store.setSplitterWidth('customers', 400);
    expect(store.splitterWidth('bills'), 480.5);
    expect(store.splitterWidth('customers'), 400);
  });

  test('the newest value wins', () async {
    final store = await prefs();
    await store.setSplitterWidth('bills', 400);
    await store.setSplitterWidth('bills', 520);
    expect(store.splitterWidth('bills'), 520);
  });

  test('corrupt or impossible stored values are ignored', () async {
    final store = await prefs({
      'desktop.split.bills': -20.0,
      'desktop.split.customers': 0.0,
    });
    expect(store.splitterWidth('bills'), isNull);
    expect(store.splitterWidth('customers'), isNull);
  });

  test('non-finite values are never written', () async {
    final store = await prefs();
    await store.setSplitterWidth('bills', double.nan);
    await store.setSplitterWidth('bills', double.infinity);
    expect(store.splitterWidth('bills'), isNull);
  });

  test('clearing one screen leaves the others', () async {
    final store = await prefs();
    await store.setSplitterWidth('bills', 480);
    await store.setSplitterWidth('customers', 420);
    await store.clearSplitterWidth('bills');
    expect(store.splitterWidth('bills'), isNull);
    expect(store.splitterWidth('customers'), 420);
  });

  test('clearAll only removes layout keys', () async {
    final store = await prefs({
      'business_name': 'PC-4 Courier Desk',
      'desktop.split.bills': 480.0,
    });
    await store.clearAll();
    expect(store.splitterWidth('bills'), isNull);
    expect(
      (await SharedPreferences.getInstance()).getString('business_name'),
      'PC-4 Courier Desk',
    );
  });
}
