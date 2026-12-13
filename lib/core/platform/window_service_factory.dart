/// Resolves the window service for the current build.
///
/// `window_manager` imports `dart:io`, so it is only compiled when `dart:io`
/// exists. Web gets the no-op stub; every other target compiles the real class
/// but only constructs it when `AppPlatform.supportsWindowManagement` is true
/// (Android/iOS stay on [NoopWindowService]).
///
/// Import this file, never `window_service_io.dart`, from shared code.
library;

export 'window_service_stub.dart' if (dart.library.io) 'window_service_io.dart';
