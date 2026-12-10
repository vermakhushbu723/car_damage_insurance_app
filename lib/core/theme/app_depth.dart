import 'package:flutter/material.dart';

/// Depth / 3D presets for the ClaimWorkshop UI. Layered, brand-blue-tinted
/// shadows give cards and buttons a raised, tactile look without changing the
/// existing colour theme.
class AppDepth {
  AppDepth._();

  /// Soft resting shadow for list cards and tiles.
  static List<BoxShadow> get soft => [
        BoxShadow(
          color: const Color(0xFF1E66C7).withValues(alpha: 0.18),
          blurRadius: 16,
          offset: const Offset(0, 8),
          spreadRadius: -4,
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.65),
          blurRadius: 1,
          offset: const Offset(0, -1),
          spreadRadius: 0,
        ),
      ];

  /// Stronger shadow for hero cards / primary surfaces.
  static List<BoxShadow> get raised => [
        BoxShadow(
          color: const Color(0xFF0C4FA6).withValues(alpha: 0.28),
          blurRadius: 26,
          offset: const Offset(0, 14),
          spreadRadius: -6,
        ),
        BoxShadow(
          color: const Color(0xFF00A0FE).withValues(alpha: 0.14),
          blurRadius: 10,
          offset: const Offset(0, 4),
          spreadRadius: -2,
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.8),
          blurRadius: 1,
          offset: const Offset(0, -1),
        ),
      ];

  /// Shadow for a coloured / gradient button at rest.
  static List<BoxShadow> buttonGlow(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.45),
          blurRadius: 18,
          offset: const Offset(0, 9),
          spreadRadius: -4,
        ),
      ];

  /// Minimal shadow used while a surface is pressed down.
  static List<BoxShadow> get pressed => [
        BoxShadow(
          color: const Color(0xFF0C4FA6).withValues(alpha: 0.2),
          blurRadius: 6,
          offset: const Offset(0, 2),
          spreadRadius: -2,
        ),
      ];

  /// Glossy top-light surface gradient for a light "glass" card.
  static const LinearGradient glassSurface = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFEAF6FF)],
  );

  /// Soft blue card surface (used over the gradient background).
  static const LinearGradient cardSurface = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF2FaFF), Color(0xFFDAF0FE)],
  );

  /// Brand blue gradient for primary buttons (the app's own UI colour).
  static const LinearGradient primaryButton = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF2CB7FF), Color(0xFF0183FE)],
  );

  /// Dark navy input/field box with a cyan edge, for the dark theme.
  static BoxDecoration darkInputBox({bool error = false, double radius = 14}) {
    return BoxDecoration(
      color: const Color(0xFF0C1F38).withValues(alpha: 0.75),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: error ? const Color(0xFFFF6B6B) : const Color(0x552CB7FF),
        width: 1.3,
      ),
    );
  }

  /// Dark translucent card with a cyan edge and glow, for the dark theme.
  static BoxDecoration darkCard({double radius = 18}) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.07),
          Colors.white.withValues(alpha: 0.02),
        ],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: const Color(0x452CB7FF)),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF2CB7FF).withValues(alpha: 0.12),
          blurRadius: 18,
          offset: const Offset(0, 8),
          spreadRadius: -6,
        ),
      ],
    );
  }

  /// Hairline top highlight border for the glass look.
  static Border get glassBorder => Border.all(
        color: Colors.white.withValues(alpha: 0.6),
        width: 1,
      );

  /// A raised, glossy input/select box decoration (brand theme preserved).
  /// [error] shows the red border; [radius] defaults to 10.
  static BoxDecoration inputBox({bool error = false, double radius = 10}) {
    return BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.white, Color(0xFFEFF8FF)],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: error ? const Color(0xFFEF4444) : const Color(0xFFC5C5C5),
        width: error ? 1.4 : 1,
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF1E66C7).withValues(alpha: 0.12),
          blurRadius: 10,
          offset: const Offset(0, 4),
          spreadRadius: -4,
        ),
      ],
    );
  }
}
