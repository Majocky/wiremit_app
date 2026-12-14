import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/services.dart';
import 'core/debug_flags.dart';
import 'data/key_value_store.dart';
import 'features/settings/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final keys = SecureKeyValueStore();
  final services = AppServices.mock(flags: DebugFlags(), keys: keys);
  final settings = SettingsController(keys);

  // Restore the theme before the first frame (no light-to-dark flash), and
  // remove any identity captures left behind if the app was killed mid-flow.
  await Future.wait([
    settings.restore(),
    services.imageStore.deleteAll().catchError((Object _) {}),
  ]);

  runApp(WiremitApp(services: services, settings: settings));
}
