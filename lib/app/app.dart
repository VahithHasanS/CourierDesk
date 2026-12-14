import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform/platform_providers.dart';
import '../core/security/app_lock.dart';
import '../core/settings/theme_controller.dart';
import '../core/settings/theme_settings.dart';
import 'router.dart';
import 'theme/app_theme.dart';
import 'theme/app_tokens.dart';
import 'theme/desktop_theme.dart';

/// Root widget. Every visual decision comes from [ThemeSettings] so the theme
/// studio can change the whole app live without a restart.
class CourierDeskApp extends ConsumerWidget {
  const CourierDeskApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(themeControllerProvider);
    final router = ref.watch(routerProvider);
    final desktop = ref.watch(appPlatformProvider).isDesktop;

    // Desktop refines the shared palette with its own component chrome and
    // dense type scale; mobile keeps exactly the shipped theme.
    ThemeData themed(Brightness brightness, Color? dynamicSeed) {
      final base = buildAppTheme(
        settings,
        brightness,
        dynamicSeed: dynamicSeed,
      );
      return desktop ? withDesktopTheme(base, density: settings.density) : base;
    }

    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        return MaterialApp.router(
          title: 'CourierDesk',
          debugShowCheckedModeBanner: false,
          routerConfig: router,
          themeMode: switch (settings.mode) {
            AppThemeMode.system => ThemeMode.system,
            AppThemeMode.light => ThemeMode.light,
            AppThemeMode.dark => ThemeMode.dark,
          },
          theme: themed(Brightness.light, lightDynamic?.primary),
          darkTheme: themed(Brightness.dark, darkDynamic?.primary),
          locale: const Locale('en', 'IN'),
          supportedLocales: const [Locale('en', 'IN'), Locale('ta', 'IN')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) {
            final media = MediaQuery.of(context);
            final systemScale = media.textScaler.scale(1);
            final scale = (systemScale * settings.textScale).clamp(0.85, 2.0);
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(scale),
                disableAnimations:
                    settings.reduceMotion || media.disableAnimations,
              ),
              child: AppLockGate(child: child ?? const SizedBox.shrink()),
            );
          },
        );
      },
    );
  }
}

/// Kept for tests and the adaptive shell preview.
ThemeData previewTheme(ThemeSettings settings) =>
    buildAppTheme(settings, Brightness.light);

/// Shared page padding helper used by pushed full-screen routes.
EdgeInsets pagePadding(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  final horizontal = width >= Sizes.mediumBreakpoint
      ? Space.xxl
      : width >= Sizes.compactBreakpoint
      ? Space.xl
      : Space.md;
  return EdgeInsets.fromLTRB(horizontal, Space.md, horizontal, Space.xxl);
}
