import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/app/app.dart';
import 'package:wiremit_app/app/services.dart';
import 'package:wiremit_app/core/debug_flags.dart';
import 'package:wiremit_app/data/camera_access.dart';
import 'package:wiremit_app/data/card_security.dart';
import 'package:wiremit_app/data/dashboard_repository.dart';
import 'package:wiremit_app/data/encrypted_image_store.dart';
import 'package:wiremit_app/data/key_value_store.dart';
import 'package:wiremit_app/data/wallet_service.dart';
import 'package:wiremit_app/features/identity/liveness_sequence.dart';
import 'package:wiremit_app/features/settings/settings_controller.dart';

class FakeAuthenticator implements Authenticator {
  FakeAuthenticator([this.result = AuthResult.success]);
  AuthResult result;

  @override
  Future<AuthResult> authenticate(String reason) async => result;
}

/// A device with no camera, like a simulator.
class NoCameraAccess implements CameraAccess {
  @override
  Future<List<CameraDescription>> cameras() async => const [];
  @override
  Future<CameraPermission> status() async => CameraPermission.granted;
  @override
  Future<CameraPermission> request() async => CameraPermission.granted;
  @override
  Future<void> openSettings() async {}
}

/// Services wired with zero delays and fakes for platform plugins.
AppServices testServices({DebugFlags? flags}) {
  final f = flags ?? DebugFlags();
  final keys = InMemoryKeyValueStore();
  return AppServices(
    flags: f,
    keys: keys,
    dashboardRepository: MockDashboardRepository(flags: f, delay: const Duration(milliseconds: 10)),
    walletService: MockWalletService(
      flags: f,
      verifyDelay: const Duration(milliseconds: 10),
      provisionDelay: const Duration(milliseconds: 10),
    ),
    authenticator: FakeAuthenticator(),
    cardSecrets: MockCardSecretsService(),
    privacy: PrivacyGuard(),
    imageStore: EncryptedImageStore(keys: keys, directory: () async => Directory.systemTemp),
    cameraAccess: NoCameraAccess(),
    faceDetector: MockFaceCheckDetector(flags: f, holdTime: Duration.zero),
    livenessHoldTime: Duration.zero,
  );
}

/// Pumps the whole app on a phone-sized screen.
Future<AppServices> pumpApp(
  WidgetTester tester, {
  DebugFlags? flags,
  Size size = const Size(390, 844),
  double textScale = 1,
  ThemeMode themeMode = ThemeMode.light,
  Widget? home,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final services = testServices(flags: flags);
  final settings = SettingsController(services.keys);
  await settings.setThemeMode(themeMode);
  await tester.pumpWidget(WiremitApp(services: services, settings: settings, home: home));
  return services;
}
