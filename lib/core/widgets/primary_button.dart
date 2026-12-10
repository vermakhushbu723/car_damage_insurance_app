import 'package:flutter/material.dart';

import 'depth.dart';

/// Compact solid action button. Port of
/// `src/components/common/PrimaryButton.jsx` — now a tactile 3D gradient
/// button (same API) so Camera/Gallery and similar actions share the app's
/// raised button feel.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    this.label = 'Submit',
    required this.onPressed,
    this.disabled = false,
    this.width,
    this.height,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool disabled;
  final double? width;
  final double? height;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Button3D(
      label: label,
      onPressed: onPressed,
      disabled: disabled,
      width: width,
      height: height ?? 40,
      radius: 8,
      icon: icon,
    );
  }
}
