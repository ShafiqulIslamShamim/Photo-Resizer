import 'dart:async';

import 'package:dynamic_color/dynamic_color.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'controllers/theme_controller.dart';
import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'services/analytics_service.dart';

bool get _isCrashlyticsSupported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS);

void main() {
  // Keep WidgetsFlutterBinding.ensureInitialized() and runApp() in the same
  // zone to avoid Flutter zone-mismatch errors.
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      try {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      } catch (_) {
        // Unsupported desktop platforms or unconfigured test environments
        // should still launch the app cleanly.
      }

      if (_isCrashlyticsSupported && Firebase.apps.isNotEmpty) {
        FlutterError.onError = (details) {
          FirebaseCrashlytics.instance.recordFlutterFatalError(details);
        };
      }

      runApp(const PhotoResizerApp());
    },
    (error, stack) {
      if (_isCrashlyticsSupported && Firebase.apps.isNotEmpty) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      }
    },
  );
}

class PhotoResizerApp extends StatefulWidget {
  const PhotoResizerApp({super.key});

  @override
  State<PhotoResizerApp> createState() => _PhotoResizerAppState();
}

class _PhotoResizerAppState extends State<PhotoResizerApp> {
  static const MethodChannel _shortcutChannel = MethodChannel(
    'com.shamim.photoresizer/shortcuts',
  );

  final ThemeController themeController = ThemeController();
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final _AppRouteTracker _routeTracker = _AppRouteTracker();

  @override
  void initState() {
    super.initState();
    themeController.loadSettings();
    _initShortcuts();
  }

  void _initShortcuts() {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    _shortcutChannel.setMethodCallHandler((call) async {
      if (call.method == 'onShortcut' && call.arguments is String) {
        _navigateToShortcut(call.arguments as String);
      }
    });
    _checkInitialShortcut();
  }

  Future<void> _checkInitialShortcut() async {
    try {
      final route = await _shortcutChannel.invokeMethod<String>(
        'getInitialShortcut',
      );
      if (route == null || !mounted) return;
      if (_navigatorKey.currentState != null) {
        _navigateToShortcut(route);
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _navigateToShortcut(route);
        });
      }
    } catch (_) {}
  }

  void _navigateToShortcut(String route) {
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return;

    if (route == HomeScreen.routeName) {
      navigator.popUntil((r) => r.isFirst);
    } else if (route == SettingsScreen.routeName) {
      if (_routeTracker.topRouteName == SettingsScreen.routeName) {
        return;
      }
      if (_routeTracker.containsRoute(SettingsScreen.routeName)) {
        navigator.popUntil((r) => r.settings.name == SettingsScreen.routeName);
        return;
      }
      navigator.push(SettingsScreen.route(themeController: themeController));
    }
  }

  @override
  void dispose() {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      _shortcutChannel.setMethodCallHandler(null);
    }
    themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final analyticsObserver = AppAnalytics.observerOrNull;

    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        final hasDynamic = lightDynamic != null || darkDynamic != null;
        if (themeController.isDynamicSupported.value != hasDynamic) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              themeController.isDynamicSupported.value = hasDynamic;
            }
          });
        }

        return ListenableBuilder(
          listenable: Listenable.merge([
            themeController.mode,
            themeController.color,
            themeController.isAmoled,
            themeController.isDynamicSupported,
          ]),
          builder: (context, _) {
            final selectedMode = themeController.mode.value;
            final selectedColor = themeController.color.value;
            final isAmoled = themeController.isAmoled.value;
            final dynamicSeed = lightDynamic?.primary ?? darkDynamic?.primary;

            final lightScheme = createColorScheme(
              brightness: Brightness.light,
              selectedColor: selectedColor,
              dynamicSeed: dynamicSeed,
            );

            final darkScheme = createColorScheme(
              brightness: Brightness.dark,
              selectedColor: selectedColor,
              dynamicSeed: dynamicSeed,
            );

            final effectiveDarkScheme = isAmoled
                ? darkScheme.copyWith(
                    surface: Colors.black,
                    surfaceDim: Colors.black,
                    surfaceBright: Colors.black,
                    surfaceContainerLowest: Colors.black,
                    surfaceContainerLow: Colors.black,
                    surfaceContainer: Colors.black,
                    surfaceContainerHigh: Colors.black,
                    surfaceContainerHighest: Colors.black,
                  )
                : darkScheme;

            return MaterialApp(
              title: 'Photo Resizer',
              navigatorKey: _navigatorKey,
              navigatorObservers: [
                _routeTracker,
                if (analyticsObserver != null) analyticsObserver,
              ],
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                colorScheme: lightScheme,
                useMaterial3: true,
                scaffoldBackgroundColor: lightScheme.surface,
                appBarTheme: AppBarTheme(backgroundColor: lightScheme.surface),
                navigationBarTheme: NavigationBarThemeData(
                  backgroundColor: lightScheme.surface,
                  indicatorColor: lightScheme.secondaryContainer,
                ),
              ),
              darkTheme: ThemeData(
                colorScheme: effectiveDarkScheme,
                useMaterial3: true,
                scaffoldBackgroundColor: isAmoled
                    ? Colors.black
                    : effectiveDarkScheme.surface,
                appBarTheme: AppBarTheme(
                  backgroundColor: isAmoled
                      ? Colors.black
                      : effectiveDarkScheme.surface,
                ),
                navigationBarTheme: NavigationBarThemeData(
                  backgroundColor: isAmoled
                      ? Colors.black
                      : effectiveDarkScheme.surface,
                  indicatorColor: effectiveDarkScheme.secondaryContainer,
                ),
              ),
              themeMode: switch (selectedMode) {
                AppThemeMode.system => ThemeMode.system,
                AppThemeMode.light => ThemeMode.light,
                AppThemeMode.dark => ThemeMode.dark,
              },
              home: HomeScreen(themeController: themeController),
              builder: (context, child) {
                final brightness = MediaQuery.platformBrightnessOf(context);

                final bool isDark = switch (selectedMode) {
                  AppThemeMode.system => brightness == Brightness.dark,
                  AppThemeMode.light => false,
                  AppThemeMode.dark => true,
                };

                final surfaceColor = isDark
                    ? (isAmoled ? Colors.black : effectiveDarkScheme.surface)
                    : lightScheme.surface;

                final systemUiStyle = SystemUiOverlayStyle(
                  systemNavigationBarColor: surfaceColor,
                  systemNavigationBarIconBrightness: isDark
                      ? Brightness.light
                      : Brightness.dark,
                  systemNavigationBarContrastEnforced: false,
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: isDark
                      ? Brightness.light
                      : Brightness.dark,
                  statusBarBrightness: isDark
                      ? Brightness.dark
                      : Brightness.light,
                );

                return AnnotatedRegion<SystemUiOverlayStyle>(
                  value: systemUiStyle,
                  child: child ?? const SizedBox.shrink(),
                );
              },
            );
          },
        );
      },
    );
  }

  ColorScheme createColorScheme({
    required Brightness brightness,
    required AppThemeColor selectedColor,
    required Color? dynamicSeed,
  }) {
    final seedColor = switch (selectedColor) {
      AppThemeColor.emerald => Colors.green,
      AppThemeColor.blossom => Colors.pink,
      AppThemeColor.ocean => Colors.blue,
      AppThemeColor.amber => Colors.amber,
      AppThemeColor.coral => Colors.deepOrange,
      AppThemeColor.dynamic => dynamicSeed ?? const Color(0xFFE11E34),
    };

    return ColorScheme.fromSeed(seedColor: seedColor, brightness: brightness);
  }
}

/// Tracks the active Navigator route stack so shortcut navigation can avoid
/// pushing duplicate routes.
class _AppRouteTracker extends NavigatorObserver {
  final List<Route<dynamic>> _routes = [];

  String? get topRouteName =>
      _routes.isEmpty ? null : _routes.last.settings.name;

  bool containsRoute(String routeName) =>
      _routes.any((route) => route.settings.name == routeName);

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.add(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.remove(route);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.remove(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final index = oldRoute == null ? -1 : _routes.indexOf(oldRoute);
    if (index != -1 && newRoute != null) {
      _routes[index] = newRoute;
    } else {
      if (oldRoute != null) _routes.remove(oldRoute);
      if (newRoute != null) _routes.add(newRoute);
    }
  }
}
