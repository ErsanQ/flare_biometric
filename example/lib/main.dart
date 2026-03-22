import 'package:flutter/material.dart';
import 'package:flare_biometric/flare_biometric.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FlareBiometric Example',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const ExampleScreen(),
    );
  }
}

class ExampleScreen extends StatelessWidget {
  const ExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A15),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              const Text('FlareBiometric',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 6),
              Text('Elegant biometric auth for Flutter',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
              ),

              const SizedBox(height: 48),

              // Default button
              const Text('Default — Face ID / Fingerprint',
                style: TextStyle(color: Colors.white54, fontSize: 13),
              ),
              const SizedBox(height: 20),
              Center(
                child: FlareBiometricButton(
                  reason: 'Login to MyApp',
                  onSuccess: () => _showSnack(context, '✅ Authenticated!', Colors.green),
                  onFailure: (r) => _showSnack(context, r.message, Colors.red),
                ),
              ),

              const SizedBox(height: 48),

              // Ocean theme
              const Text('Ocean Theme',
                style: TextStyle(color: Colors.white54, fontSize: 13),
              ),
              const SizedBox(height: 20),
              Center(
                child: FlareBiometricButton(
                  colors: const [Color(0xFF06B6D4), Color(0xFF0891B2)],
                  reason: 'Verify your identity',
                  label: 'Sign in with Face ID',
                  onSuccess: () => _showSnack(context, '✅ Success!', const Color(0xFF06B6D4)),
                  onFailure: (r) => _showSnack(context, r.message, Colors.red),
                ),
              ),

              const SizedBox(height: 48),

              // Bottom Sheet
              const Text('Bottom Sheet Style',
                style: TextStyle(color: Colors.white54, fontSize: 13),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  final result = await showFlareBiometricSheet(
                    context: context,
                    title: 'Confirm Payment',
                    subtitle: 'Authenticate to complete your purchase',
                    colors: const [Color(0xFF10B981), Color(0xFF059669)],
                  );
                  if (context.mounted && result != null) {
                    _showSnack(context, result.message,
                      result.isSuccess ? Colors.green : Colors.red);
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Show Auth Sheet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),

              const SizedBox(height: 32),

              // Check availability
              FilledButton.tonal(
                onPressed: () async {
                  final type = await FlareBiometric.instance.biometricType;
                  final available = await FlareBiometric.instance.isAvailable;
                  if (context.mounted) {
                    _showSnack(context,
                      '${type.displayName} — ${available ? "Available" : "Not available"}',
                      Colors.blue);
                  }
                },
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Check Biometric Type', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSnack(BuildContext context, String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ));
  }
}
