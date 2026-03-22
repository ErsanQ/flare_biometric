# 🔐 flare_biometric

Elegant Face ID & Fingerprint authentication for Flutter with beautiful animated UI.

## Preview

![flare_biometric demo](https://github.com/ErsanQ/flare_biometric/raw/main/preview.gif)

## Features

- 🔐 **Face ID & Fingerprint** support (iOS & Android)
- ✨ **Pulse animation** — glowing ring when idle
- 🌀 **Spinning ring** — while authenticating
- ✅ **Success / Error states** — animated feedback
- 🎨 **Fully customizable** colors and size
- 📋 **Bottom sheet** — `showFlareBiometricSheet()`
- ⚡️ **Async/await** API
- 🛡 **Detailed error handling** — 7 result types

## Installation

```yaml
dependencies:
  flare_biometric: ^1.0.0
```

### iOS Setup

Add to `Info.plist`:
```xml
<key>NSFaceIDUsageDescription</key>
<string>We use Face ID to securely authenticate you.</string>
```

### Android Setup

Add to `AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.USE_BIOMETRIC"/>
```

## Usage

### Button

```dart
import 'package:flare_biometric/flare_biometric.dart';

FlareBiometricButton(
  reason: 'Login to MyApp',
  onSuccess: () => print('Authenticated!'),
  onFailure: (result) => print(result.message),
)
```

### Custom Colors

```dart
FlareBiometricButton(
  colors: [Color(0xFF06B6D4), Color(0xFF0891B2)],
  size: 90,
  label: 'Sign in with Face ID',
  onSuccess: () {},
)
```

### Bottom Sheet

```dart
final result = await showFlareBiometricSheet(
  context: context,
  title: 'Confirm Payment',
  subtitle: 'Authenticate to complete your purchase',
  colors: [Color(0xFF10B981), Color(0xFF059669)],
);

if (result?.isSuccess == true) {
  // proceed
}
```

### Direct Service

```dart
// Check availability
final available = await FlareBiometric.instance.isAvailable;

// Get type
final type = await FlareBiometric.instance.biometricType;
print(type.displayName); // "Face ID" or "Fingerprint"

// Authenticate
final result = await FlareBiometric.instance.authenticate(
  reason: 'Please verify your identity',
);

if (result.isSuccess) {
  // proceed
}
```

## BiometricResult

| Value | Description |
|-------|-------------|
| `success` | Authentication passed |
| `failed` | Authentication failed |
| `cancelled` | User cancelled |
| `notAvailable` | No biometrics on device |
| `notEnrolled` | No biometrics set up |
| `lockedOut` | Too many attempts |
| `error` | Unknown error |

## License

MIT
