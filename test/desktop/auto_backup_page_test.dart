import 'dart:convert';
import 'dart:io';

import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/core/backup/backup_service.dart';
import 'package:courierdesk/core/demo/demo_providers.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/features/desktop/settings/auto_backup_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Backup UI: the list comes from the real folder, "back up now" writes a file,
/// and restoring a file previews it before replacing the records.
void main() {
  late Directory documents;

  setUp(() {
    documents = Directory.systemTemp.createTempSync('courierdesk_docs_');
    PathProviderPlatform.instance = _FakePathProvider(documents.path);
  });

  tearDown(() => documents.deleteSync(recursive: true));

  Bill bill(String id) => Bill(
    id: id,
    billNo: 'CD-$id',
    customerId: 'c$id',
    fromName: 'PC-4 Desk',
    fromCity: 'NAMAKKAL',
    fromPhone: '9842011223',
    toName: 'Ravi',
    toCity: 'Chennai',
    toPhone: '9842099887',
    actualPaise: 100000,
    paidPaise: 0,
    bookingDate: DateTime(2026, 12, 10),
    submittedAt: DateTime(2026, 12, 10),
    source: 'Branch',
    account: 'CASH',
    paymentMethod: 'UPI',
    trackingStatus: ShipmentStatus.booked,
  );

  /// Lets real file IO (not faked by the widget test zone) complete.
  Future<void> settleIo(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  Future<ProviderContainer> pump(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final appPrefs = AppPreferences(await SharedPreferences.getInstance());
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [appPreferencesProvider.overrideWithValue(appPrefs)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(
            const ThemeSettings(density: AppDensity.compact),
            Brightness.light,
          ),
          home: const Scaffold(body: AutoBackupPage()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    return container;
  }

  testWidgets('an empty folder says how backups happen', (tester) async {
    await pump(tester);
    expect(find.textContaining('No backup files yet'), findsOneWidget);
    expect(find.text('Automatic backups'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('back up now writes a file and lists it', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Back up now'));
    await settleIo(tester);

    final backups = Directory('${documents.path}/backups');
    expect(backups.listSync().whereType<File>(), hasLength(1));
    // ignore: avoid_print
    print(
      'TEXTS=${tester.widgetList<Text>(find.byType(Text)).map((t) => t.data).where((d) => d != null && (d.contains('Backup') || d.contains('courierdesk'))).toList()}',
    );
    // The row and the confirmation snackbar both carry the name.
    expect(find.textContaining('courierdesk_backup_'), findsWidgets);
  });

  testWidgets('restoring a listed file previews and applies it', (
    tester,
  ) async {
    var container = await pump(tester);
    final dir = Directory('${documents.path}/backups')..createSync();
    final payload = backupPayload(
      bills: [bill('9')],
      payments: const [],
      bulkDocuments: const [],
      activities: const [],
      customers: const [],
      expenses: const [],
      complaints: const [],
    );
    File('${dir.path}/courierdesk_backup_20261214_1200.json')
        .writeAsStringSync(_json(payload));

    await tester.pumpWidget(const SizedBox());
    container = await pump(tester);

    await tester.tap(find.text('Restore'));
    await settleIo(tester);
    expect(find.text('Restore backup?'), findsOneWidget);
    expect(find.textContaining('1 bills'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Restore'),
      ),
    );
    await settleIo(tester);
    expect(container.read(billsProvider).single.id, '9');
    expect(find.text('Backup restored.'), findsOneWidget);
  });

  testWidgets('an invalid file is rejected without changing anything', (
    tester,
  ) async {
    var container = await pump(tester);
    final dir = Directory('${documents.path}/backups')..createSync();
    File('${dir.path}/not_a_backup.json').writeAsStringSync('{"nope": 1}');

    await tester.pumpWidget(const SizedBox());
    container = await pump(tester);
    await tester.tap(find.text('Restore'));
    await settleIo(tester);

    expect(find.textContaining('is not a CourierDesk backup'), findsOneWidget);
    expect(container.read(billsProvider), isEmpty);
  });

  testWidgets('the automatic toggle persists', (tester) async {
    final container = await pump(tester);
    expect(container.read(appPreferencesProvider).autoBackupEnabled, isTrue);
    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(container.read(appPreferencesProvider).autoBackupEnabled, isFalse);
  });
}

String _json(Object? value) => const JsonEncoder().convert(value);

class _FakePathProvider extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _FakePathProvider(this.documents);

  final String documents;

  @override
  Future<String?> getApplicationDocumentsPath() async => documents;
}
