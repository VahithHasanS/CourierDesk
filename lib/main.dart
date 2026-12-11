import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/database/open_app_database.dart';
import 'core/demo/demo_providers.dart';
import 'core/demo/models.dart';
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

  runApp(
    ProviderScope(
      overrides: [
        appPreferencesProvider.overrideWithValue(AppPreferences(preferences)),
        appDatabaseProvider.overrideWithValue(database),
        initialBillsProvider.overrideWithValue(initialBills),
        initialCustomersProvider.overrideWithValue(initialCustomers),
        initialExpensesProvider.overrideWithValue(initialExpenses),
        initialComplaintsProvider.overrideWithValue(initialComplaints),
        initialPaymentsProvider.overrideWithValue(initialPayments),
      ],
      child: const CourierDeskApp(),
    ),
  );
}
