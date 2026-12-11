import 'app_database.dart';

/// Web fallback: drift on web needs local WASM assets we do not ship yet,
/// so the app runs on in-memory state there (as it always has).
Future<AppDatabase?> openAppDatabase() async => null;
