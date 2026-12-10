import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_depth.dart';

/// Reusable 3D + animation building blocks for the ClaimWorkshop UI.
///
/// Nothing here changes the colour theme — these widgets only add depth
/// (layered shadows, glossy surfaces) and motion (entrance, tactile press).

/// A raised, glossy "3D" card. Optionally tappable with a tactile press.
class Card3D extends StatelessWidget {
  const Card3D({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin,
    this.radius = 16,
    this.gradient,
    this.color,
    this.shadows,
    this.border,
    this.onTap,
    this.width,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final Gradient? gradient;
  final Color? color;
  final List<BoxShadow>? shadows;
  final Border? border;
  final VoidCallback? onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: width,
      padding: padding,
      decoration: BoxDecoration(
        gradient: color == null
            ? (gradient ??
                LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.08),
                    Colors.white.withValues(alpha: 0.03),
                  ],
                ))
            : null,
        color: color,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadows ??
            [
              BoxShadow(
                color: const Color(0xFF2CB7FF).withValues(alpha: 0.12),
                blurRadius: 18,
                offset: const Offset(0, 8),
                spreadRadius: -6,
              ),
            ],
        border: border ?? Border.all(color: const Color(0x452CB7FF)),
      ),
      child: child,
    );
    final wrapped = Container(margin: margin, child: card);
    if (onTap == null) return wrapped;
    return Pressable3D(onTap: onTap, borderRadius: radius, child: wrapped);
  }
}

/// Wraps a child so it scales/dips slightly while pressed — a tactile 3D feel.
class Pressable3D extends StatefulWidget {
  const Pressable3D({
    super.key,
    required this.child,
    required this.onTap,
    this.borderRadius = 12,
    this.pressedScale = 0.96,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double borderRadius;
  final double pressedScale;

  @override
  State<Pressable3D> createState() => _Pressable3DState();
}

class _Pressable3DState extends State<Pressable3D> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onTap == null) return;
    setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Fades + slides + scales its child in once, after an optional [delay].
/// Used to stagger a screen's content so pages animate in on open.
class Entrance extends StatefulWidget {
  const Entrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 420),
    this.offsetY = 18,
    this.beginScale = 0.97,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;
  final double beginScale;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  bool _started = false;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _c.forward();
      _started = true;
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) {
          _c.forward();
          _started = true;
        }
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) {
        final t = _started ? curved.value : 0.0;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, widget.offsetY * (1 - t)),
            child: Transform.scale(
              scale: widget.beginScale + (1 - widget.beginScale) * t,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Convenience: stagger a list of children with an increasing entrance delay.
class EntranceList extends StatelessWidget {
  const EntranceList({
    super.key,
    required this.children,
    this.step = const Duration(milliseconds: 70),
    this.start = Duration.zero,
  });

  final List<Widget> children;
  final Duration step;
  final Duration start;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < children.length; i++)
          Entrance(
            delay: start + step * i,
            child: children[i],
          ),
      ],
    );
  }
}

/// A slowly drifting version of the brand gradient background, for depth.
class AnimatedGradientBackground extends StatefulWidget {
  const AnimatedGradientBackground({super.key, required this.child});

  final Widget child;

  @override
  State<AnimatedGradientBackground> createState() =>
      _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState extends State<AnimatedGradientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_c.value);
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1, -1 + t),
              end: Alignment(1, 1 - t * 0.4),
              colors: const [
                Color(0xFFDAF0FE),
                Color(0xFF009FFD),
                Color(0xFF00A2FF),
              ],
              stops: [0.0, 0.35 + t * 0.1, 1.0],
            ),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Tactile gradient button with a glow and press animation. Backs the primary
/// / bottom buttons so the whole app shares one 3D button feel.
class Button3D extends StatelessWidget {
  const Button3D({
    super.key,
    required this.label,
    required this.onPressed,
    this.disabled = false,
    this.gradient,
    this.height = 48,
    this.width,
    this.radius = 10,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool disabled;
  final Gradient? gradient;
  final double height;
  final double? width;
  final double radius;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isDisabled = disabled || onPressed == null;
    final g = gradient ?? AppDepth.primaryButton;
    final content = Container(
      height: height,
      width: width,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: isDisabled ? null : g,
        color: isDisabled ? const Color(0xFF93C5FD) : null,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: isDisabled
            ? null
            : AppDepth.buttonGlow(AppColors.btnPrimary),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
              ),
              child: Icon(icon, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 10),
          ],
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
    return Pressable3D(
      onTap: isDisabled ? null : onPressed,
      borderRadius: radius,
      child: content,
    );
  }
}
