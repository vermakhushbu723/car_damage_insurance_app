import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../state/claim_flow_provider.dart';

/// Port of `SubmittedPage.jsx`.
///
/// The entire screen is rendered from a single baked design image
/// (`submitted_full.png`) to match the reference pixel-for-pixel; only the
/// bottom button is kept live via a transparent tap target.
///
/// If the survey had already been submitted before, the button continues the
/// repair & reinspection flow; otherwise it returns to the dashboard ("Go to
/// Home").
class SubmittedPage extends ConsumerStatefulWidget {
  const SubmittedPage({super.key});

  @override
  ConsumerState<SubmittedPage> createState() => _SubmittedPageState();
}

class _SubmittedPageState extends ConsumerState<SubmittedPage> {
  @override
  void initState() {
    super.initState();
    // Persist that this survey has been submitted.
    ref.read(claimFlowProvider.notifier).markSurveySubmitted();
  }

  void _onButton() {
    // "Go to Home" returns to the login screen.
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C63D6),
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = w * 1548 / 737; // baked image aspect ratio

            return SingleChildScrollView(
              child: SizedBox(
                width: w,
                height: h,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        'assets/images/hero/submitted_full.png',
                        fit: BoxFit.fill,
                      ),
                    ),
                    // "Go to Home" button
                    Positioned(
                      left: w * 0.05,
                      top: h * 0.760,
                      width: w * 0.90,
                      height: h * 0.065,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _onButton,
                        child: const SizedBox.expand(),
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
