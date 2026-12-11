import 'package:drift_flutter/drift_flutter.dart';

import 'app_database.dart';

/// Opens the on-device SQLite database (app documents directory).
Future<AppDatabase?> openAppDatabase() async {
  return AppDatabase(driftDatabase(name: 'courierdesk'));
}
