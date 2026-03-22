import 'package:local_auth/local_auth.dart';
import 'biometric_types.dart';

/// Core biometric authentication service
class FlareBiometric {
  FlareBiometric._();
  static final FlareBiometric instance = FlareBiometric._();

  final _auth = LocalAuthentication();

  /// Check if biometric authentication is available
  Future<bool> get isAvailable async {
    try {
      return await _auth.canCheckBiometrics && await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  /// Get the type of biometric available on device
  Future<FlareBiometricType> get biometricType async {
    try {
      final biometrics = await _auth.getAvailableBiometrics();
      if (biometrics.contains(BiometricType.face)) {
        return FlareBiometricType.faceID;
      } else if (biometrics.contains(BiometricType.fingerprint)) {
        return FlareBiometricType.fingerprint;
      } else if (biometrics.contains(BiometricType.iris)) {
        return FlareBiometricType.iris;
      }
      return FlareBiometricType.none;
    } catch (_) {
      return FlareBiometricType.none;
    }
  }

  /// Authenticate using biometrics
  /// Returns [BiometricResult] indicating the outcome
  Future<BiometricResult> authenticate({
    String reason = 'Please authenticate to continue',
    bool useErrorDialogs = true,
    bool stickyAuth = true,
  }) async {
    try {
      final available = await isAvailable;
      if (!available) return BiometricResult.notAvailable;

      final result = await _auth.authenticate(
        localizedReason: reason,
        options: AuthenticationOptions(
          useErrorDialogs: useErrorDialogs,
          stickyAuth: stickyAuth,
          biometricOnly: true,
        ),
      );

      return result ? BiometricResult.success : BiometricResult.failed;
    } on Exception catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('cancel') || msg.contains('user_cancel')) {
        return BiometricResult.cancelled;
      } else if (msg.contains('lockout')) {
        return BiometricResult.lockedOut;
      } else if (msg.contains('not_enrolled') || msg.contains('no_biometrics')) {
        return BiometricResult.notEnrolled;
      }
      return BiometricResult.error;
    }
  }

  /// Stop any ongoing authentication
  Future<void> stopAuthentication() async {
    await _auth.stopAuthentication();
  }
}
