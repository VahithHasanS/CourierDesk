import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/database/open_app_database.dart';
import 'core/demo/demo_providers.dart';
import 'core/demo/models.dart';
import 'core/notifications/notification_service.dart';
import 'core/notifications/reminder_planner.dart';
import 'core/platform/app_platform.dart';
import 'core/platform/platform_providers.dart';
import 'core/platform/window_service.dart';
import 'core/platform/window_service_factory.dart';
import 'core/preferences/app_preferences.dart';
import 'core/providers/app_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();

  // Open the on-device Drift database and load any saved records before
  // the first frame, so controllers hydrate synchronously. Null on web
  // (in-memory only there, as before).
  final database = await openAppDatabase();
  final initialBills = database == null ? <Bill>[] : await database.loadBills();
  final initialCustomers = database == null
      ? <Customer>[]
      : await database.loadCustomers();
  final initialExpenses = database == null
      ? <Expense>[]
      : await database.loadExpenses();
  final initialComplaints = database == null
      ? <Complaint>[]
      : await database.loadComplaints();
  final initialPayments = database == null
      ? <BillPayment>[]
      : await database.loadPayments();
  final initialBulkDocuments = database == null
      ? <BulkDocument>[]
      : await database.loadBulkDocuments();

  final appPrefs = AppPreferences(preferences);

  // Desktop: restore remembered geometry before the first frame so the window
  // never flashes at the wrong size. Mobile and web get the no-op service, and
  // a failing window plugin must never block startup.
  final windowService = AppPlatform.current.supportsWindowManagement
      ? createPlatformWindowService()
      : const NoopWindowService();
  if (windowService.isSupported) {
    try {
      await windowService.restore(
        saved: appPrefs.loadWindowBounds(),
        title: 'CourierDesk',
      );
      windowService.observeGeometry(
        (bounds) => unawaited(appPrefs.saveWindowBounds(bounds)),
      );
    } on Object {
      // The window keeps its default geometry; the app still starts.
    }
  }

  // Re-plan local reminders from persisted records + saved toggles.
  // Fire-and-forget: reminders must never delay or break startup.
  unawaited(_scheduleReminders(appPrefs, initialBills, initialComplaints));

  runApp(
    ProviderScope(
      overrides: [
        appPreferencesProvider.overrideWithValue(appPrefs),
        appDatabaseProvider.overrideWithValue(database),
        windowServiceProvider.overrideWithValue(windowService),
        initialBillsProvider.overrideWithValue(initialBills),
        initialCustomersProvider.overrideWithValue(initialCustomers),
        initialExpensesProvider.overrideWithValue(initialExpenses),
        initialComplaintsProvider.overrideWithValue(initialComplaints),
        initialPaymentsProvider.overrideWithValue(initialPayments),
        initialBulkDocumentsProvider.overrideWithValue(initialBulkDocuments),
      ],
      child: const CourierDeskApp(),
    ),
  );
}

Future<void> _scheduleReminders(
  AppPreferences prefs,
  List<Bill> bills,
  List<Complaint> complaints,
) async {
  try {
    final planned = ReminderPlanner.plan(
      bills: bills,
      complaints: complaints,
      prefs: prefs.loadReminderPreferences(),
      now: DateTime.now(),
    );
    await NotificationService.reschedule(planned);
  } catch (_) {
    // Best-effort (web has no notification engine).
  }
}
