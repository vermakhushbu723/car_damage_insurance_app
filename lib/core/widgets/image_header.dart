import 'package:flutter/material.dart';

/// Page header rendered from a baked design image (dual logos + title + icon).
/// A transparent tap target sits over the baked back arrow (bottom-left) so
/// navigation keeps working.
class ImageHeader extends StatelessWidget {
  const ImageHeader({super.key, required this.asset, required this.onBack});

  final String asset;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          Image.asset(
            asset,
            width: double.infinity,
            fit: BoxFit.fitWidth,
            alignment: Alignment.topCenter,
          ),
          Positioned(
            left: 0,
            bottom: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onBack,
              child: const SizedBox(width: 100, height: 76),
            ),
          ),
        ],
      ),
    );
  }
}
