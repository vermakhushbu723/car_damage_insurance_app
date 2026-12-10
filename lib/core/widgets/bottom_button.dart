import 'package:flutter/material.dart';

import 'depth.dart';

/// Full-width primary action button pinned at the bottom of a screen.
/// Port of `src/components/common/BottomButton.jsx` — now a tactile 3D
/// gradient button (same API).
class BottomButton extends StatelessWidget {
  const BottomButton({
    super.key,
    this.label = 'Next',
    required this.onPressed,
    this.disabled = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return Button3D(
      label: label,
      onPressed: onPressed,
      disabled: disabled,
      width: double.infinity,
      height: 44,
      radius: 10,
    );
  }
}
