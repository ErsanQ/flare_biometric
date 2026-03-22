import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'biometric_types.dart';
import 'biometric_service.dart';

/// State of the biometric button
enum _ButtonState { idle, authenticating, success, error }

/// A beautiful animated biometric authentication button
class FlareBiometricButton extends StatefulWidget {
  /// Reason shown to user during authentication
  final String reason;

  /// Called when authentication succeeds
  final VoidCallback? onSuccess;

  /// Called when authentication fails or is cancelled
  final void Function(BiometricResult result)? onFailure;

  /// Primary gradient colors
  final List<Color> colors;

  /// Button size
  final double size;

  /// Show label text below button
  final bool showLabel;

  /// Custom label text (defaults to biometric type name)
  final String? label;

  const FlareBiometricButton({
    super.key,
    this.reason = 'Please authenticate to continue',
    this.onSuccess,
    this.onFailure,
    this.colors = const [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    this.size = 80,
    this.showLabel = true,
    this.label,
  });

  @override
  State<FlareBiometricButton> createState() => _FlareBiometricButtonState();
}

class _FlareBiometricButtonState extends State<FlareBiometricButton>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _scaleController;
  late AnimationController _ringController;
  late AnimationController _resultController;

  late Animation<double> _pulseAnim;
  late Animation<double> _scaleAnim;
  late Animation<double> _ringAnim;
  late Animation<double> _resultAnim;

  _ButtonState _state = _ButtonState.idle;
  FlareBiometricType _biometricType = FlareBiometricType.fingerprint;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _checkBiometrics();
  }

  void _setupAnimations() {
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
    );

    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _resultController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _pulseAnim = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _scaleAnim = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );

    _ringAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ringController, curve: Curves.easeOut),
    );

    _resultAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _resultController, curve: Curves.elasticOut),
    );
  }

  Future<void> _checkBiometrics() async {
    final type = await FlareBiometric.instance.biometricType;
    if (mounted) {
      setState(() {
        _biometricType = type;
      });
    }
  }

  Future<void> _authenticate() async {
    if (_state == _ButtonState.authenticating) return;

    setState(() => _state = _ButtonState.authenticating);
    _pulseController.stop();
    _scaleController.forward();
    _ringController.repeat();

    final result = await FlareBiometric.instance.authenticate(
      reason: widget.reason,
    );

    _ringController.stop();
    _scaleController.reverse();

    if (!mounted) return;

    if (result.isSuccess) {
      setState(() => _state = _ButtonState.success);
      _resultController.forward(from: 0);
      widget.onSuccess?.call();
      await Future.delayed(const Duration(milliseconds: 1500));
      if (mounted) {
        setState(() => _state = _ButtonState.idle);
        _resultController.reset();
        _pulseController.repeat(reverse: true);
      }
    } else {
      setState(() => _state = _ButtonState.error);
      _resultController.forward(from: 0);
      widget.onFailure?.call(result);
      await Future.delayed(const Duration(milliseconds: 1200));
      if (mounted) {
        setState(() => _state = _ButtonState.idle);
        _resultController.reset();
        _pulseController.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scaleController.dispose();
    _ringController.dispose();
    _resultController.dispose();
    super.dispose();
  }

  Color get _stateColor {
    switch (_state) {
      case _ButtonState.success:
        return const Color(0xFF10B981);
      case _ButtonState.error:
        return const Color(0xFFEF4444);
      default:
        return widget.colors.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: Listenable.merge([
            _pulseAnim,
            _scaleAnim,
            _ringAnim,
            _resultAnim,
          ]),
          builder: (context, child) {
            return GestureDetector(
              onTapDown: (_) => _scaleController.forward(),
              onTapUp: (_) {
                _scaleController.reverse();
                _authenticate();
              },
              onTapCancel: () => _scaleController.reverse(),
              child: SizedBox(
                width: widget.size * 2.2,
                height: widget.size * 2.2,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer pulse ring
                    if (_state == _ButtonState.idle)
                      Transform.scale(
                        scale: _pulseAnim.value,
                        child: Container(
                          width: widget.size * 1.6,
                          height: widget.size * 1.6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                widget.colors.first.withValues(alpha: 0.2),
                                widget.colors.first.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                      ),

                    // Spinning ring when authenticating
                    if (_state == _ButtonState.authenticating)
                      SizedBox(
                        width: widget.size * 1.4,
                        height: widget.size * 1.4,
                        child: CustomPaint(
                          painter: _SpinningRingPainter(
                            progress: _ringAnim.value,
                            color: widget.colors.first,
                          ),
                        ),
                      ),

                    // Main button
                    Transform.scale(
                      scale: _scaleAnim.value,
                      child: Container(
                        width: widget.size,
                        height: widget.size,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: _state == _ButtonState.idle ||
                                    _state == _ButtonState.authenticating
                                ? widget.colors
                                : [
                                    _stateColor,
                                    _stateColor.withValues(alpha: 0.8)
                                  ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _stateColor.withValues(alpha: 0.5),
                              blurRadius: 24,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: _buildIcon(),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        if (widget.showLabel) ...[
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(
              _state == _ButtonState.authenticating
                  ? 'Verifying...'
                  : _state == _ButtonState.success
                      ? 'Verified!'
                      : _state == _ButtonState.error
                          ? 'Try again'
                          : widget.label ??
                              'Sign in with ${_biometricType.displayName}',
              key: ValueKey(_state),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _stateColor,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildIcon() {
    if (_state == _ButtonState.success) {
      return ScaleTransition(
        scale: _resultAnim,
        child: const Icon(Icons.check_rounded, color: Colors.white, size: 38),
      );
    }
    if (_state == _ButtonState.error) {
      return ScaleTransition(
        scale: _resultAnim,
        child: const Icon(Icons.close_rounded, color: Colors.white, size: 38),
      );
    }
    return Icon(
      _biometricType == FlareBiometricType.faceID
          ? Icons.face_retouching_natural_rounded
          : Icons.fingerprint_rounded,
      color: Colors.white,
      size: widget.size * 0.5,
    );
  }
}

class _SpinningRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  _SpinningRingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 3;

    final bgPaint = Paint()
      ..color = color.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawCircle(center, radius, bgPaint);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final startAngle = -math.pi / 2 + (progress * math.pi * 4);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      math.pi * 0.75,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_SpinningRingPainter old) => old.progress != progress;
}
