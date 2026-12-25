import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'motion.dart';

enum ButtonVariant {
  primary,
  secondary,
  outlined,
  danger,
}

class InstitutionalButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final double? width;

  const InstitutionalButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.width,
  });

  @override
  State<InstitutionalButton> createState() => _InstitutionalButtonState();
}

class _InstitutionalButtonState extends State<InstitutionalButton> {
  bool _pressed = false;

  ButtonStyle _getStyle() {
    switch (widget.variant) {
      case ButtonVariant.primary:
        return ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryNavy,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        );
      case ButtonVariant.secondary:
        return ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondaryNavy,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        );
      case ButtonVariant.outlined:
        return OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryNavy,
          side: const BorderSide(color: AppColors.primaryNavy, width: 1.4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        );
      case ButtonVariant.danger:
        return ElevatedButton.styleFrom(
          backgroundColor: AppColors.failRed,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !widget.isLoading && widget.onPressed != null;

    return AnimatedScale(
      scale: _pressed && enabled ? 0.97 : 1.0,
      duration: Motion.fast,
      curve: Motion.settle,
      child: AnimatedOpacity(
        duration: Motion.normal,
        opacity: enabled ? 1.0 : 0.6,
        // Listener (not GestureDetector) — observes pointers without competing
        // in the gesture arena, so the inner button's onPressed always fires.
        child: Listener(
          onPointerDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onPointerUp: enabled ? (_) => setState(() => _pressed = false) : null,
          onPointerCancel: enabled ? (_) => setState(() => _pressed = false) : null,
          child: widget.variant == ButtonVariant.outlined
              ? OutlinedButton(
                  onPressed: enabled
                      ? widget.onPressed
                      : null,
                  style: _getStyle(),
                  child: _buildChild(),
                )
              : ElevatedButton(
                  onPressed: enabled
                      ? widget.onPressed
                      : null,
                  style: _getStyle(),
                  child: _buildChild(),
                ),
        ),
      ),
    );
  }

  Widget _buildChild() {
    return AnimatedSwitcher(
      duration: Motion.normal,
      switchInCurve: Motion.settle,
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: ScaleTransition(scale: anim, child: child),
      ),
      child: widget.isLoading
          ? const SizedBox(
              key: ValueKey('loading'),
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2.2),
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 16),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
