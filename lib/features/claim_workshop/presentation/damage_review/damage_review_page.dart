import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_back.dart';
import '../../../../core/routing/app_routes.dart';
import '../../state/claim_flow_provider.dart';

/// Port of `DamageReviewPage.jsx`.
///
/// The entire screen is rendered from a single baked design image
/// (`damage_review_full.png`) to match the reference pixel-for-pixel; only the
/// interactive controls (back, Restart Survey, Submit Survey) are kept live via
/// transparent tap targets overlaid on the image.
class DamageReviewPage extends ConsumerWidget {
  const DamageReviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void restart() {
      ref.read(claimFlowProvider.notifier).clearPhotos();
      context.go(AppRoutes.inspectionDetails);
    }

    void submit() => context.go(AppRoutes.submitted);

    return Scaffold(
      backgroundColor: const Color(0xFF071A3C),
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = w * 1548 / 736; // baked image aspect ratio

            return SingleChildScrollView(
              child: SizedBox(
                width: w,
                height: h,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        'assets/images/hero/damage_review_full.png',
                        fit: BoxFit.fill,
                      ),
                    ),
                    // Back arrow (top-left)
                    _tap(
                      left: w * 0.01,
                      top: h * 0.106,
                      width: w * 0.17,
                      height: h * 0.055,
                      onTap: () => appBack(context, AppRoutes.addDamagePhotos),
                    ),
                    // Restart Survey (bottom-left)
                    _tap(
                      left: w * 0.03,
                      top: h * 0.888,
                      width: w * 0.45,
                      height: h * 0.055,
                      onTap: restart,
                    ),
                    // Submit Survey (bottom-right)
                    _tap(
                      left: w * 0.52,
                      top: h * 0.888,
                      width: w * 0.45,
                      height: h * 0.055,
                      onTap: submit,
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

  Widget _tap({
    required double left,
    required double top,
    required double width,
    required double height,
    required VoidCallback onTap,
  }) {
    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: const SizedBox.expand(),
      ),
    );
  }
}
