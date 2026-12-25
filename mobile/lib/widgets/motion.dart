import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Motion primitives for the SEVA polish sprint.
/// Government-professional identity: smooth, restrained, physical.
class Motion {
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration normal = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 420);
  static const Curve settle = Curves.easeOutCubic;
  static const Curve springIn = Cubic(0.2, 0.9, 0.25, 1.0);
}

/// Slide+fade entrance with per-index stagger (lists, forms).
class StaggeredEntrance extends StatefulWidget {
  final int index;
  final Widget child;
  final Duration delayStep;
  final Offset offset;

  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
    this.delayStep = const Duration(milliseconds: 45),
    this.offset = const Offset(0, 14),
  });

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _position;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: Motion.slow);
    _position = Tween(begin: widget.offset, end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Motion.settle));
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    Future.delayed(Duration(milliseconds: 60 * widget.index), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _position,
      child: FadeTransition(opacity: _opacity, child: widget.child),
    );
  }
}

/// Wraps any tappable: scales down 3% while pressed + light haptic.
class PressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool haptic;

  const PressScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.97,
    this.haptic = true,
  });

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) {
      setState(() => _down = down);
      if (down && widget.haptic) HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? widget.pressedScale : 1.0,
        duration: Motion.fast,
        curve: Motion.settle,
        child: widget.child,
      ),
    );
  }
}

/// Animated number count-up (stats, counts, mm values).
class CountUpText extends StatelessWidget {
  final double value;
  final String suffix;
  final int decimals;
  final TextStyle? style;

  const CountUpText({
    super.key,
    required this.value,
    this.suffix = '',
    this.decimals = 0,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: Motion.slow,
      curve: Motion.settle,
      builder: (context, v, child) => Text(
        v.toStringAsFixed(decimals) + suffix,
        style: style,
      ),
    );
  }
}

/// Skeleton shimmer placeholder (scanning states).
class ShimmerBox extends StatefulWidget {
  final double height;
  final double? width;
  final BorderRadius borderRadius;

  const ShimmerBox({
    super.key,
    required this.height,
    this.width,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
  });

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return Container(
          height: widget.height,
          width: widget.width,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            gradient: LinearGradient(
              begin: Alignment(-1 + 2 * t, 0),
              end: Alignment(0 + 2 * t, 0),
              colors: const [
                Color(0xFFE2E8F0),
                Color(0xFFF1F5F9),
                Color(0xFFE2E8F0),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Status verdict pop: checkmark / cross with spring pop + haptic.
class VerdictPop extends StatefulWidget {
  final bool pass;
  final double size;

  const VerdictPop({super.key, required this.pass, this.size = 64});

  @override
  State<VerdictPop> createState() => _VerdictPopState();
}

class _VerdictPopState extends State<VerdictPop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _scale = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    HapticFeedback.mediumImpact();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.pass ? const Color(0xFF15803D) : const Color(0xFFB91C1C);
    return ScaleTransition(
      scale: _scale,
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Icon(
          widget.pass ? Icons.check_rounded : Icons.close_rounded,
          color: Colors.white,
          size: widget.size * 0.6,
        ),
      ),
    );
  }
}

/// Error shake for form validation feedback.
class ShakeOnError extends StatefulWidget {
  final String? error;
  final Widget child;

  const ShakeOnError({super.key, required this.error, required this.child});

  @override
  State<ShakeOnError> createState() => _ShakeOnErrorState();
}

class _ShakeOnErrorState extends State<ShakeOnError>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  String? _lastError;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  }

  @override
  void didUpdateWidget(covariant ShakeOnError old) {
    super.didUpdateWidget(old);
    if (widget.error != null && widget.error != _lastError) {
      _lastError = widget.error;
      _controller.forward(from: 0);
      HapticFeedback.heavyImpact();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shake = Tween(begin: Offset.zero, end: const Offset(0.012, 0))
        .chain(CurveTween(curve: Curves.elasticIn))
        .animate(_controller);
    return SlideTransition(position: shake, child: widget.child);
  }
}
