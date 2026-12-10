import 'package:flutter/material.dart';

/// Premium app background: a deep → brand-blue gradient with soft glowing
/// blobs, giving every screen the rich, glowing look of the reference design
/// while staying in the brand's blue palette. Painted behind all routes
/// (see `app.dart`), so pages only need a transparent/translucent surface.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child, this.dark = false});

  final Widget child;

  /// A darker, more dramatic variant (used for hero screens like login).
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final colors = dark
        ? const [Color(0xFF040D1A), Color(0xFF061C33), Color(0xFF0A2E52)]
        : const [Color(0xFF0A4F91), Color(0xFF0C78CE), Color(0xFF00A0FE)];
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // Glow blobs
          Positioned(
            top: -120,
            right: -80,
            child: _Glow(size: 320, color: const Color(0x552CB7FF)),
          ),
          Positioned(
            top: 180,
            left: -110,
            child: _Glow(size: 300, color: const Color(0x3300C2FF)),
          ),
          Positioned(
            bottom: -140,
            right: -60,
            child: _Glow(size: 340, color: const Color(0x3341E0FF)),
          ),
          // Flowing blue wave decorations (top corners + bottom) -- the motif
          // from the design mockups, on every screen.
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _WavePainter()),
            ),
          ),
          // Real car photo, faint at the bottom -- gives the premium "car /
          // insurance app" identity behind the content.
          Positioned(
            bottom: 0,
            right: 0,
            left: 0,
            child: IgnorePointer(
              child: ShaderMask(
                shaderCallback: (rect) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.white, Colors.white],
                  stops: [0.0, 0.5, 1.0],
                ).createShader(rect),
                blendMode: BlendMode.dstIn,
                child: Opacity(
                  opacity: dark ? 0.22 : 0.16,
                  child: Image.asset(
                    'assets/images/hero/car_hero.jpg',
                    fit: BoxFit.cover,
                    height: 260,
                    width: double.infinity,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

/// A frosted translucent panel that content sits on, so the glowing
/// background shows through while text stays readable.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.radius = 20,
    this.opacity = 0.92,
    this.width,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final double opacity;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.08),
            Colors.white.withValues(alpha: 0.03),
          ],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: const Color(0x452CB7FF)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2CB7FF).withValues(alpha: 0.14),
            blurRadius: 24,
            offset: const Offset(0, 10),
            spreadRadius: -6,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// A translucent dark "glass" card for hero/dark screens (login), matching
/// the reference's cyan-edged cards over a dark background.
class GlassCardDark extends StatelessWidget {
  const GlassCardDark({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.radius = 18,
    this.width,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.10),
            Colors.white.withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: const Color(0x662CB7FF)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2CB7FF).withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: -6,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Draws the flowing blue wave motif from the design mockups: bright swooshes
/// in the top corners and layered waves along the bottom.
class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // --- top corner swooshes ---
    final topStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    // top-left
    for (int i = 0; i < 3; i++) {
      final o = i * 14.0;
      topStroke.color = const Color(0xFF2CB7FF).withValues(alpha: 0.5 - i * 0.12);
      final p = Path()
        ..moveTo(-20, 40 + o)
        ..quadraticBezierTo(w * 0.22, 2 + o, w * 0.5, 54 + o);
      canvas.drawPath(p, topStroke);
    }
    // top-right
    for (int i = 0; i < 3; i++) {
      final o = i * 14.0;
      topStroke.color = const Color(0xFF2CB7FF).withValues(alpha: 0.5 - i * 0.12);
      final p = Path()
        ..moveTo(w + 20, 30 + o)
        ..quadraticBezierTo(w * 0.78, -6 + o, w * 0.5, 46 + o);
      canvas.drawPath(p, topStroke);
    }

    // --- right-side glossy swoosh (behind the hero, like the mockup) ---
    final rightShader = const LinearGradient(
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
      colors: [Color(0x552CB7FF), Color(0x001E9BF0)],
    );
    final rp = Path()
      ..moveTo(w, h * 0.16)
      ..cubicTo(w * 0.72, h * 0.20, w * 0.82, h * 0.34, w, h * 0.42)
      ..close();
    canvas.drawPath(
      rp,
      Paint()..shader = rightShader.createShader(Rect.fromLTWH(w * 0.6, h * 0.1, w * 0.4, h * 0.35)),
    );
    final rEdge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0x44BDEBFF);
    final re = Path()
      ..moveTo(w, h * 0.16)
      ..cubicTo(w * 0.72, h * 0.20, w * 0.82, h * 0.34, w, h * 0.42);
    canvas.drawPath(re, rEdge);

    // --- bottom layered waves ---
    final waves = [
      [0.93, const Color(0x222CB7FF)],
      [0.96, const Color(0x442CB7FF)],
      [0.985, const Color(0x991E9BF0)],
    ];
    for (final wv in waves) {
      final baseY = h * (wv[0] as double);
      final paint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF1E9BF0), Color(0xFF2CB7FF)],
        ).createShader(Rect.fromLTWH(0, baseY - 50, w, 120));
      paint.color = wv[1] as Color;
      final p = Path()
        ..moveTo(0, baseY)
        ..cubicTo(w * 0.22, baseY - 48, w * 0.6, baseY + 40, w, baseY - 22)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      if ((wv[0] as double) > 0.95) {
        canvas.drawPath(p, paint);
        // glossy highlight edge
        final edge = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = const Color(0x99BDEBFF);
        final e = Path()
          ..moveTo(0, baseY)
          ..cubicTo(w * 0.22, baseY - 48, w * 0.6, baseY + 40, w, baseY - 22);
        canvas.drawPath(e, edge);
      } else {
        canvas.drawPath(p, Paint()..color = wv[1] as Color);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) => false;
}
