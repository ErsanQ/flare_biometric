/// Biometric authentication type available on device
enum FlareBiometricType {
  faceID,
  fingerprint,
  iris,
  none;

  String get displayName {
    switch (this) {
      case FlareBiometricType.faceID:
        return 'Face ID';
      case FlareBiometricType.fingerprint:
        return 'Fingerprint';
      case FlareBiometricType.iris:
        return 'Iris';
      case FlareBiometricType.none:
        return 'None';
    }
  }

  String get iconAsset {
    switch (this) {
      case FlareBiometricType.faceID:
        return 'face_id';
      case FlareBiometricType.fingerprint:
        return 'fingerprint';
      default:
        return 'lock';
    }
  }
}

/// Result of a biometric authentication attempt
enum BiometricResult {
  success,
  failed,
  cancelled,
  notAvailable,
  notEnrolled,
  lockedOut,
  error;

  bool get isSuccess => this == BiometricResult.success;

  String get message {
    switch (this) {
      case BiometricResult.success:
        return 'Authentication successful.';
      case BiometricResult.failed:
        return 'Authentication failed. Please try again.';
      case BiometricResult.cancelled:
        return 'Authentication cancelled.';
      case BiometricResult.notAvailable:
        return 'Biometric authentication is not available on this device.';
      case BiometricResult.notEnrolled:
        return 'No biometrics enrolled. Please set up in device settings.';
      case BiometricResult.lockedOut:
        return 'Too many attempts. Please use your PIN or password.';
      case BiometricResult.error:
        return 'An error occurred. Please try again.';
    }
  }
}
