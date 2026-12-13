import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/features/bills/presentation/bills_screen.dart'
    show BookingFilter, BulkFilter;
import 'package:courierdesk/features/desktop/bills/bills_saved_views.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saved views are local, must restore exactly what was saved, and a corrupt
/// entry must never break the workspace.
void main() {
  test('a view round-trips every field', () {
    final view = BillsSavedView(
      id: 'v1',
      name: 'Unpaid this month',
      query: 'ravi',
      datePreset: BillsDatePreset.month,
      rangeStart: DateTime(2026, 12, 1),
      rangeEnd: DateTime(2026, 12, 31),
      source: 'Branch',
      paymentFilter: BookingFilter.unpaid,
      bulkFilter: BulkFilter.completed,
      kind: BillKind.bulk,
      gridLayout: {
        'widths': {'billNo': 160.0},
        'order': ['billNo', 'amount'],
        'hidden': ['awb'],
        'sort': {'column': 'amount', 'asc': false},
      },
    );
    final restored = BillsSavedView.fromJson(view.toJson())!;
    expect(restored.id, 'v1');
    expect(restored.name, 'Unpaid this month');
    expect(restored.query, 'ravi');
    expect(restored.datePreset, BillsDatePreset.month);
    expect(restored.rangeStart, DateTime(2026, 12, 1));
    expect(restored.rangeEnd, DateTime(2026, 12, 31));
    expect(restored.source, 'Branch');
    expect(restored.paymentFilter, BookingFilter.unpaid);
    expect(restored.bulkFilter, BulkFilter.completed);
    expect(restored.kind, BillKind.bulk);
    expect(restored.gridLayout?['order'], ['billNo', 'amount']);
  });

  test('missing and unknown values fall back to defaults', () {
    final view = BillsSavedView.fromJson({
      'id': 'v2',
      'name': 'Fallback',
      'date': 'nonsense',
      'payment': 'nope',
      'kind': 'nope',
    })!;
    expect(view.datePreset, BillsDatePreset.all);
    expect(view.paymentFilter, BookingFilter.all);
    expect(view.bulkFilter, BulkFilter.all);
    expect(view.kind, BillKind.small);
    expect(view.query, '');
    expect(view.gridLayout, isNull);
  });

  test('entries without an id or name are rejected', () {
    expect(BillsSavedView.fromJson(null), isNull);
    expect(BillsSavedView.fromJson('x'), isNull);
    expect(BillsSavedView.fromJson({'id': '', 'name': 'x'}), isNull);
    expect(BillsSavedView.fromJson({'id': 'v', 'name': ''}), isNull);
  });

  group('controller', () {
    Future<ProviderContainer> container() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = AppPreferences(await SharedPreferences.getInstance());
      return ProviderContainer(
        overrides: [appPreferencesProvider.overrideWithValue(prefs)],
      );
    }

    BillsSavedView view(String id, String name) =>
        BillsSavedView(id: id, name: name);

    test('save, rename and delete persist', () async {
      final c = await container();
      addTearDown(c.dispose);
      final notifier = c.read(billsSavedViewsProvider.notifier);

      await notifier.save(view('v1', 'First'));
      await notifier.save(view('v2', 'Second'));
      expect(c.read(billsSavedViewsProvider).map((v) => v.name), [
        'First',
        'Second',
      ]);

      await notifier.rename('v1', 'Renamed');
      expect(c.read(billsSavedViewsProvider).first.name, 'Renamed');

      await notifier.delete('v2');
      expect(c.read(billsSavedViewsProvider).single.id, 'v1');

      // A fresh container reads the same store: survives a restart.
      final c2 = ProviderContainer(
        overrides: [
          appPreferencesProvider.overrideWithValue(
            AppPreferences(await SharedPreferences.getInstance()),
          ),
        ],
      );
      addTearDown(c2.dispose);
      expect(c2.read(billsSavedViewsProvider).single.name, 'Renamed');
    });

    test('saving with an existing name replaces it', () async {
      final c = await container();
      addTearDown(c.dispose);
      final notifier = c.read(billsSavedViewsProvider.notifier);
      await notifier.save(view('v1', 'Same'));
      await notifier.save(view('v2', 'Same'));
      expect(c.read(billsSavedViewsProvider).single.id, 'v2');
    });

    test('corrupt stored data is ignored', () async {
      SharedPreferences.setMockInitialValues({
        'desktop.views.views.bills': 'not json',
      });
      final prefs = AppPreferences(await SharedPreferences.getInstance());
      final c = ProviderContainer(
        overrides: [appPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c.dispose);
      expect(c.read(billsSavedViewsProvider), isEmpty);
    });
  });
}
