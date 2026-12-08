import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../providers/sos_provider.dart';
import '../theme/app_theme.dart';

/// The oversized circular SOS button. It changes colour and label with the
/// emergency state: SOS -> countdown number -> STOP.
class SosButton extends StatefulWidget {
  const SosButton({
    super.key,
    required this.status,
    required this.secondsLeft,
    required this.onTap,
    this.size = 240,
  });

  final SosStatus status;
  final int secondsLeft;
  final VoidCallback onTap;
  final double size;

  @override
  State<SosButton> createState() => _SosButtonState();
}

class _SosButtonState extends State<SosButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void initState() {
    super.initState();
    if (widget.status == SosStatus.active) _pulse.repeat();
  }

  @override
  void didUpdateWidget(covariant SosButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.status == SosStatus.active && !_pulse.isAnimating) {
      _pulse.repeat();
    } else if (widget.status != SosStatus.active && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  bool get _isActive => widget.status == SosStatus.active;
  bool get _isCounting => widget.status == SosStatus.countdown;
  bool get _isBusy =>
      widget.status == SosStatus.activating || widget.status == SosStatus.stopping;

  String get _mainLabel {
    if (_isActive) return 'STOP';
    if (_isCounting) return '${widget.secondsLeft}';
    return 'SOS';
  }

  String get _subLabel {
    if (_isActive) return 'TAP TO STOP';
    if (_isCounting) return 'TAP TO CANCEL';
    if (_isBusy) return 'PLEASE WAIT';
    return 'TAP FOR HELP';
  }

  @override
  Widget build(BuildContext context) {
    final double size = widget.size;
    final List<Color> gradient = _isActive
        ? <Color>[const Color(0xFF7A0718), AppColors.deepRed]
        : <Color>[AppColors.lightRed, AppColors.red, AppColors.deepRed];

    return SizedBox(
      width: size + 56,
      height: size + 56,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          if (_isActive)
            AnimatedBuilder(
              animation: _pulse,
              builder: (BuildContext context, Widget? child) {
                return CustomPaint(
                  size: Size(size + 56, size + 56),
                  painter: _RingsPainter(progress: _pulse.value),
                );
              },
            ),
          GestureDetector(
            onTap: () {
              if (_isBusy) return;
              HapticFeedback.mediumImpact();
              widget.onTap();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOut,
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.25, -0.35),
                  radius: 0.95,
                  colors: gradient,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: (_isActive ? AppColors.deepRed : AppColors.red)
                        .withOpacity(0.42),
                    blurRadius: _isActive ? 26 : 34,
                    spreadRadius: _isActive ? 2 : 0,
                    offset: const Offset(0, 14),
                  ),
                  BoxShadow(
                    color: Colors.white.withOpacity(0.22),
                    blurRadius: 10,
                    offset: const Offset(0, -6),
                  ),
                ],
                border: Border.all(
                  color: Colors.white.withOpacity(0.55),
                  width: 3,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      _mainLabel,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: _isCounting ? 92 : 54,
                        fontWeight: FontWeight.w900,
                        letterSpacing: _isCounting ? 0 : 3,
                        height: 1.0,
                        shadows: const <Shadow>[
                          Shadow(
                            color: Color(0x55000000),
                            blurRadius: 12,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _subLabel,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.92),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  _RingsPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double base = size.width / 2 - 22;

    for (int i = 0; i < 3; i++) {
      final double t = (progress + i / 3) % 1.0;
      final double radius = base * (0.72 + t * 0.55);
      final double opacity = (1 - t) * 0.35;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..color = AppColors.red
              .withOpacity(opacity.clamp(0.0, 1.0).toDouble()),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingsPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
