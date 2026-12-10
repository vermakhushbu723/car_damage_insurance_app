import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';

/// Reporting / "Thank You For Reporting Motor Claim" page.
///
/// The whole screen is a single baked design image (header with blue car,
/// document checklist cards, help line and footer wave) to match the
/// reference pixel-for-pixel. The only interactive element is the "Start"
/// button, exposed as a transparent tap target over the baked button.
class ClaimStartPage extends StatelessWidget {
  const ClaimStartPage({super.key});

  // Aspect ratio of assets/images/hero/claim_start_full.png (587 x 1224).
  static const double _imgAspect = 1224 / 587;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050F1E),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = w * _imgAspect;
            return SingleChildScrollView(
              child: SizedBox(
                width: w,
                height: h,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        'assets/images/hero/claim_start_full.png',
                        fit: BoxFit.fill,
                      ),
                    ),
                    // Start button tap target (baked blue button near bottom).
                    Positioned(
                      left: w * 0.05,
                      top: h * 0.845,
                      width: w * 0.90,
                      height: h * 0.058,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => context.go(AppRoutes.ownerVehicleDetails),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
