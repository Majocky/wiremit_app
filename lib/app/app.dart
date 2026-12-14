import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../features/dashboard/dashboard_controller.dart';
import '../features/settings/settings_controller.dart';
import '../features/shell/home_shell.dart';
import 'services.dart';

/// Registers the app-wide providers and builds MaterialApp with the light
/// and dark themes. Flow-specific controllers are provided by each flow.
class WiremitApp extends StatelessWidget {
  const WiremitApp({super.key, required this.services, required this.settings, this.home});

  final AppServices services;
  final SettingsController settings;

  /// Lets tests start on a specific screen.
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AppServices>.value(value: services),
        ChangeNotifierProvider.value(value: services.flags),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => DashboardController(services.dashboardRepository)..load()),
      ],
      child: Consumer<SettingsController>(
        builder: (context, settings, _) {
          final reduceMotion = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;
          return MaterialApp(
            title: 'Wiremit',
            debugShowCheckedModeBanner: false,
            theme: buildWmTheme(WmColors.light, Brightness.light),
            darkTheme: buildWmTheme(WmColors.dark, Brightness.dark),
            themeMode: settings.themeMode,
            themeAnimationDuration: reduceMotion ? Duration.zero : WmMotion.normal,
            themeAnimationCurve: WmMotion.curve,
            home: home ?? const HomeShell(),
          );
        },
      ),
    );
  }
}
