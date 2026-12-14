import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/app/theme/desktop_theme.dart';
import 'package:courierdesk/core/platform/file_save_service.dart';
import 'package:courierdesk/core/platform/platform_providers.dart';
import 'package:courierdesk/core/platform/window_service.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/features/desktop/settings/settings_desktop_workspace.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The settings shell must keep every existing setting reachable and make the
/// desktop-only support actions (window/layout reset, data folder,
/// diagnostics) actually work.
void main() {
  setUp(() {
    PathProviderPlatform.instance = _FakePathProvider();
  });

  Future<
    ({
      SharedPreferences store,
      _RecordingWindowService window,
      _FakeFileSaveService save,
    })
  >
  pump(WidgetTester tester, {Size size = const Size(1400, 900)}) async {
    SharedPreferences.setMockInitialValues({
      'desktop.window_bounds': '{"width":1600,"height":900,"left":10,"top":10}',
      'desktop.split.bills': 480.0,
      'desktop.dashboard.hidden': <String>['trend'],
    });
    final store = await SharedPreferences.getInstance();
    final appPrefs = AppPreferences(store);
    final window = _RecordingWindowService();
    final save = _FakeFileSaveService();

    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWithValue(appPrefs),
          windowServiceProvider.overrideWithValue(window),
          fileSaveServiceProvider.overrideWithValue(save),
        ],
        child: MaterialApp(
          theme: withDesktopTheme(
            buildAppTheme(
              const ThemeSettings(density: AppDensity.compact),
              Brightness.light,
            ),
            density: AppDensity.compact,
          ),
          home: const Scaffold(body: SettingsDesktopWorkspace()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    return (store: store, window: window, save: save);
  }

  testWidgets('every settings category is listed', (tester) async {
    await pump(tester);
    // Signed out: every category except admin-only Users & access.
    for (final category in SettingsCategory.visibleFor(isAdmin: false)) {
      expect(find.text(category.label), findsWidgets, reason: category.label);
    }
    expect(find.text('Users & access'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reset layout clears desktop layout memory', (tester) async {
    final env = await pump(tester);
    expect(env.store.getDouble('desktop.split.bills'), 480);
    expect(env.store.getString('desktop.window_bounds'), isNotNull);

    await tester.tap(find.text('Window & layout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset layout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    expect(env.store.getDouble('desktop.split.bills'), isNull);
    expect(env.store.getString('desktop.window_bounds'), isNull);
    expect(env.store.getStringList('desktop.dashboard.hidden'), isNull);
    expect(env.window.resetCalls, 1);
  });

  testWidgets('reset window clears bounds only', (tester) async {
    final env = await pump(tester);
    await tester.tap(find.text('Window & layout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset window'));
    await tester.pumpAndSettle();

    expect(env.store.getString('desktop.window_bounds'), isNull);
    expect(env.store.getDouble('desktop.split.bills'), 480);
    expect(env.window.resetCalls, 1);
  });

  testWidgets('open data folder reveals the documents folder', (tester) async {
    final env = await pump(tester);
    await tester.tap(find.text('Window & layout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open data folder'));
    await tester.pumpAndSettle();
    expect(env.save.revealed, '/home/user/Documents');
  });

  testWidgets('diagnostics are shown and copyable', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Diagnostics'));
    await tester.pumpAndSettle();
    expect(find.textContaining('CourierDesk diagnostics'), findsOneWidget);
    expect(find.textContaining('Platform:'), findsOneWidget);
    expect(find.textContaining('Sync:'), findsOneWidget);

    await tester.tap(find.text('Copy'));
    await tester.pump();
    expect(find.text('Diagnostics copied.'), findsOneWidget);
  });

  testWidgets('sync activity shows the local state and asks to sign in', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Sync activity'));
    await tester.pumpAndSettle();

    expect(find.text('Local only'), findsOneWidget);
    expect(find.textContaining('No conflicts'), findsOneWidget);
    expect(find.textContaining('Nothing yet'), findsOneWidget);

    await tester.tap(find.text('Sync now'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in from Cloud sync first.'), findsOneWidget);
  });

  testWidgets('sync activity does not overflow at 900 px, 2.0 text', (
    tester,
  ) async {
    await pump(tester, size: const Size(900, 700));
    await tester.tap(find.text('Sync activity'));
    await tester.pumpAndSettle();
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(
      () => tester.platformDispatcher.clearTextScaleFactorTestValue(),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('no overflow at 900 px with text scale 2.0', (tester) async {
    await pump(tester, size: const Size(900, 700));
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(
      () => tester.platformDispatcher.clearTextScaleFactorTestValue(),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}

class _FakePathProvider extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  @override
  Future<String?> getApplicationDocumentsPath() async => '/home/user/Documents';
}

class _RecordingWindowService implements WindowService {
  int resetCalls = 0;

  @override
  bool get isSupported => true;

  @override
  Future<WindowBounds> restore({
    WindowBounds? saved,
    Size? screen,
    String? title,
  }) async => saved ?? WindowBounds.initial;

  @override
  Future<WindowBounds?> capture() async => null;

  @override
  Future<void> apply(WindowBounds bounds) async {}

  @override
  Future<WindowBounds> reset({Size? screen}) async {
    resetCalls++;
    return WindowBounds.initial;
  }

  @override
  Future<void> setTitle(String title) async {}

  @override
  Future<void> show() async {}

  @override
  void observeGeometry(void Function(WindowBounds bounds) onChanged) {}
}

class _FakeFileSaveService implements FileSaveService {
  String? revealed;

  @override
  bool get canSaveFile => true;

  @override
  bool get canRevealInFolder => true;

  @override
  Future<SaveFileResult> saveBytes({
    required String suggestedFileName,
    required List<int> bytes,
    String mimeType = 'application/octet-stream',
    String? dialogTitle,
  }) async => SaveFileResult.saved('/home/user/Documents/$suggestedFileName');

  @override
  Future<bool> revealInFolder(String path) async {
    revealed = path;
    return true;
  }
}
