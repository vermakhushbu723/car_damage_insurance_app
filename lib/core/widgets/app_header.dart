import 'package:flutter/material.dart';

import '../config/insurer_branding.dart';

/// Logo band shown at the top of most screens. Port of
/// `src/components/common/AppHeader.jsx`.
///
/// Renders the tie-up insurer's logo (when [InsurerBranding.current] has one)
/// beside the IBima Assist logo — previously both were baked into a single
/// `logo.png`, which meant the insurer branding could never be swapped out or
/// dropped for an install without a tie-up.
///
/// The web version hides itself on the customer/inspector declaration routes
/// by inspecting the current pathname; here each declaration screen simply
/// omits `AppHeader` from its own layout instead, which is the more idiomatic
/// Flutter equivalent of a route-conditional shared component.
class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({super.key, this.branding = InsurerBranding.current});

  final InsurerBranding branding;

  /// Rendered logo height. Kept compact so the band doesn't eat a third of
  /// the screen before the page content even starts.
  static const double _logoHeight = 44;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF07182E), Color(0xFF0A2543)],
        ),
        border: const Border(
          bottom: BorderSide(color: Color(0x332CB7FF)),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000814).withValues(alpha: 0.4),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (branding.hasLogo) ...[
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white),
                    ),
                    child: Image.asset(
                      branding.logoAsset!,
                      height: _logoHeight,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2CB7FF).withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                        spreadRadius: -3,
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/images/logos/app_logo.png',
                    height: _logoHeight,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Text(
                      'IBima Assist',
                      style: TextStyle(
                        color: Color(0xFF0183FE),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(_logoHeight + 18);
}
