import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/app/theme/desktop_theme.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/core/widgets/app_card.dart';
import 'package:courierdesk/core/sync/sync_api.dart';
import 'package:courierdesk/core/sync/sync_engine.dart';
import 'package:courierdesk/features/settings/presentation/business_screen.dart';
import 'package:courierdesk/features/settings/presentation/cloud_sync_screen.dart';
import 'package:courierdesk/features/settings/presentation/users_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Phase 4 client behaviour: role state drives the staff lock on Business
/// profile, the admin-only Users screen, and the forgot-password flow.
class _FakeEngine extends SyncEngine {
  _FakeEngine(this._state);

  final SyncUiState _state;
  final resetRequestedFor = <String>[];
  final resetsWithCode = <String>[];

  @override
  SyncUiState build() => _state;

  @override
  Future<List<ServerUser>> fetchUsers() async => const [
    ServerUser(id: 'u1', email: 'owner@pc4.test', role: 'owner'),
    ServerUser(id: 'u2', email: 'staff@pc4.test', role: 'staff'),
    ServerUser(id: 'u3', email: 'old@pc4.test', role: 'staff', disabled: true),
  ];

  @override
  Future<List<ResetRequestInfo>> fetchResetRequests() async => [
    ResetRequestInfo(
      id: 'r1',
      email: 'staff@pc4.test',
      requestedAt: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
  ];

  @override
  Future<String> approveResetRequest(String requestId) async => '424242';

  @override
  Future<void> requestPasswordReset(String email) async {
    resetRequestedFor.add(email);
  }

  @override
  Future<void> resetPasswordWithCode({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    resetsWithCode.add('$email:$code');
  }
}

void main() {
  Future<_FakeEngine> pumpScreen(
    WidgetTester tester,
    Widget screen,
    SyncUiState state, {
    bool desktopTheme = false,
    Size size = const Size(1100, 900),
    double textScale = 1,
  }) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_completed': true,
      'commission_rate_bp': 2500,
    });
    final preferences = await SharedPreferences.getInstance();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final engine = _FakeEngine(state);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWithValue(AppPreferences(preferences)),
          syncEngineProvider.overrideWith(() => engine),
        ],
        child: MaterialApp(
          theme: desktopTheme
              ? withDesktopTheme(
                  buildAppTheme(
                    const ThemeSettings(density: AppDensity.compact),
                    Brightness.light,
                  ),
                  density: AppDensity.compact,
                )
              : buildAppTheme(
                  const ThemeSettings(density: AppDensity.comfortable),
                  Brightness.light,
                ),
          home: screen,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    return engine;
  }

  const staffState = SyncUiState(
    phase: SyncPhase.idle,
    email: 'staff@pc4.test',
    role: 'staff',
  );
  const adminState = SyncUiState(
    phase: SyncPhase.idle,
    email: 'owner@pc4.test',
    role: 'owner',
  );

  group('business profile staff lock', () {
    testWidgets('staff sees the lock banner and disabled fields', (
      tester,
    ) async {
      await pumpScreen(tester, const BusinessProfileScreen(), staffState);
      expect(find.textContaining('Only the branch admin'), findsOneWidget);
      final nameField = tester.widget<TextFormField>(
        find.byType(TextFormField).first,
      );
      expect(nameField.enabled, isFalse);
      final save = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Save profile'),
      );
      expect(save.onPressed, isNull);
    });

    testWidgets('admin edits freely; lock banner absent', (tester) async {
      await pumpScreen(tester, const BusinessProfileScreen(), adminState);
      expect(find.textContaining('Only the branch admin'), findsNothing);
      final nameField = tester.widget<TextFormField>(
        find.byType(TextFormField).first,
      );
      expect(nameField.enabled, isTrue);
    });

    testWidgets('signed-out (local) use is not locked', (tester) async {
      await pumpScreen(
        tester,
        const BusinessProfileScreen(),
        const SyncUiState(),
      );
      expect(find.textContaining('Only the branch admin'), findsNothing);
      final nameField = tester.widget<TextFormField>(
        find.byType(TextFormField).first,
      );
      expect(nameField.enabled, isTrue);
    });
  });

  group('users screen', () {
    testWidgets('admin sees users and can approve a reset code', (
      tester,
    ) async {
      await pumpScreen(tester, const UsersScreen(), adminState);
      await tester.pumpAndSettle();
      expect(find.text('owner@pc4.test'), findsOneWidget);
      expect(find.text('Admin'), findsWidgets);
      expect(find.text('Disabled'), findsOneWidget);

      await tester.tap(find.text('Approve'));
      await tester.pumpAndSettle();
      expect(find.text('424242'), findsOneWidget);
      expect(find.textContaining('staff@pc4.test'), findsWidgets);
    });

    testWidgets('staff sees the lock message instead of users', (tester) async {
      await pumpScreen(tester, const UsersScreen(), staffState);
      expect(
        find.text('Only the branch admin can manage users.'),
        findsOneWidget,
      );
      expect(find.text('owner@pc4.test'), findsNothing);
    });
  });

  group('overflow at small sizes', () {
    testWidgets('Users screen clean at 320px/2.0 and desktop 900px/2.0', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const UsersScreen(),
        adminState,
        size: const Size(320, 568),
        textScale: 2,
      );
      expect(find.text('owner@pc4.test'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('users at desktop 900x700 text 2.0', (tester) async {
      SharedPreferences.setMockInitialValues({
        'onboarding_completed': true,
        'commission_rate_bp': 2500,
      });
      final preferences = await SharedPreferences.getInstance();
      tester.view.physicalSize = const Size(900, 700);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final engine = _FakeEngine(adminState);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appPreferencesProvider.overrideWithValue(
              AppPreferences(preferences),
            ),
            syncEngineProvider.overrideWith(() => engine),
          ],
          child: MaterialApp(
            theme: withDesktopTheme(
              buildAppTheme(
                const ThemeSettings(density: AppDensity.compact),
                Brightness.light,
              ),
              density: AppDensity.compact,
            ),
            home: const Scaffold(body: UsersScreen()),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('owner@pc4.test'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('cloud sync forgot card clean at 320px/2.0', (tester) async {
      await pumpScreen(tester, const CloudSyncScreen(), const SyncUiState());
      await tester.ensureVisible(find.text('Forgot your password?'));
      await tester.pumpAndSettle();
      expect(find.text('Request reset code'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('forgot password', () {
    testWidgets('request then reset with the admin code', (tester) async {
      final engine = await pumpScreen(
        tester,
        const CloudSyncScreen(),
        const SyncUiState(),
      );
      expect(find.text('Forgot your password?'), findsOneWidget);
      await tester.ensureVisible(find.text('Forgot your password?'));
      await tester.pumpAndSettle();
      // Scope every entry to the forgot-password card (the sign-in form
      // above it has lookalike fields).
      final card = find.ancestor(
        of: find.text('Forgot your password?'),
        matching: find.byType(AppCard),
      );
      Finder cardField(int index) =>
          find.descendant(of: card, matching: find.byType(TextField)).at(index);

      await tester.enterText(cardField(0), 'staff@pc4.test');
      await tester.tap(find.text('Request reset code'));
      await tester.pumpAndSettle();
      expect(engine.resetRequestedFor, ['staff@pc4.test']);
      expect(find.textContaining('Ask the branch admin'), findsOneWidget);

      await tester.ensureVisible(cardField(1));
      await tester.enterText(cardField(1), '424242');
      await tester.enterText(cardField(2), 'brand-new-password');
      await tester.tap(find.text('Reset password'));
      await tester.pumpAndSettle();
      expect(engine.resetsWithCode, ['staff@pc4.test:424242']);
      // Snackbars queue: let the first one expire so the second shows.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.textContaining('Password changed'), findsOneWidget);
    });
  });
}
