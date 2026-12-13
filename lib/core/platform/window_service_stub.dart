import 'window_service.dart';

/// Web (and any build without `dart:io`) has no window to manage.
WindowService createPlatformWindowService() => const NoopWindowService();
