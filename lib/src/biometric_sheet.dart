import 'package:flutter/material.dart';
import 'biometric_types.dart';
import 'biometric_service.dart';
import 'biometric_button.dart';

/// Shows a beautiful biometric authentication bottom sheet
Future<BiometricResult?> showFlareBiometricSheet({
  required BuildContext context,
  String title = 'Authentication Required',
  String subtitle = 'Use biometrics to verify your identity',
  String reason = 'Please authenticate to continue',
  List<Color> colors = const [Color(0xFF6366F1), Color(0xFF8B5CF6)],
  bool isDismissible = true,
}) async {
  return showModalBottomSheet<BiometricResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    isDismissible: isDismissible,
    builder: (_) => _BiometricSheet(
      title: title,
      subtitle: subtitle,
      reason: reason,
      colors: colors,
    ),
  );
}

class _BiometricSheet extends StatelessWidget {
  final String title;
  final String subtitle;
  final String reason;
  final List<Color> colors;

  const _BiometricSheet({
    required this.title,
    required this.subtitle,
    required this.reason,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F0F1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 40,
        top: 16,
        left: 24,
        right: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 32),

          // Title
          Text(title,
            style: const TextStyle(
              color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14),
          ),
          const SizedBox(height: 40),

          // Biometric button
          FlareBiometricButton(
            reason: reason,
            colors: colors,
            size: 90,
            onSuccess: () => Navigator.pop(context, BiometricResult.success),
            onFailure: (result) {
              if (result == BiometricResult.cancelled) {
                Navigator.pop(context, result);
              }
            },
          ),

          const SizedBox(height: 32),

          // Cancel
          TextButton(
            onPressed: () => Navigator.pop(context, BiometricResult.cancelled),
            child: Text('Cancel',
              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
