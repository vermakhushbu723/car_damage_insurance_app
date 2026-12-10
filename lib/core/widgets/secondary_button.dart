import 'package:flutter/material.dart';

import 'depth.dart';

/// Outlined compact button. Port of
/// `src/components/common/SecondaryButton.jsx` — now with a tactile press and
/// a soft raised surface (same API).
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    this.label = 'Cancel',
    required this.onPressed,
    this.disabled = false,
    this.width,
    this.height,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool disabled;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final isDisabled = disabled || onPressed == null;
    return Pressable3D(
      onTap: isDisabled ? null : onPressed,
      borderRadius: 8,
      child: Container(
        width: width,
        height: height ?? 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFEAF6FF)],
          ),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF01A0FE), width: 2),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF01A0FE).withValues(alpha: 0.18),
              blurRadius: 10,
              offset: const Offset(0, 5),
              spreadRadius: -3,
            ),
          ],
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF01A0FE),
          ),
        ),
      ),
    );
  }
}
