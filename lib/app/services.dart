import '../core/debug_flags.dart';
import '../data/camera_access.dart';
import '../data/card_security.dart';
import '../data/dashboard_repository.dart';
import '../data/encrypted_image_store.dart';
import '../data/key_value_store.dart';
import '../data/wallet_service.dart';
import '../features/identity/liveness_sequence.dart';

/// Every dependency in one place (a tiny service locator handed down with
/// Provider). Tests build it with fakes; the app uses [AppServices.mock],
/// which wires the mocked backend described in the brief.
class AppServices {
  AppServices({
    required this.flags,
    required this.keys,
    required this.dashboardRepository,
    required this.walletService,
    required this.authenticator,
    required this.cardSecrets,
    required this.privacy,
    required this.imageStore,
    required this.cameraAccess,
    required this.faceDetector,
    required this.livenessHoldTime,
    this.livenessTimeout = const Duration(seconds: 8),
  });

  factory AppServices.mock({required DebugFlags flags, required KeyValueStore keys}) {
    const hold = Duration(milliseconds: 2200);
    return AppServices(
      flags: flags,
      keys: keys,
      dashboardRepository: MockDashboardRepository(flags: flags),
      walletService: MockWalletService(flags: flags),
      authenticator: LocalAuthenticator(flags: flags),
      cardSecrets: MockCardSecretsService(),
      privacy: PrivacyGuard(),
      imageStore: EncryptedImageStore(keys: keys),
      cameraAccess: PluginCameraAccess(),
      faceDetector: MockFaceCheckDetector(flags: flags, holdTime: hold),
      livenessHoldTime: hold,
    );
  }

  final DebugFlags flags;
  final KeyValueStore keys;
  final DashboardRepository dashboardRepository;
  final WalletService walletService;
  final Authenticator authenticator;
  final CardSecretsService cardSecrets;
  final PrivacyGuard privacy;
  final EncryptedImageStore imageStore;
  final CameraAccess cameraAccess;
  final FaceCheckDetector faceDetector;
  final Duration livenessHoldTime;
  final Duration livenessTimeout;
}
