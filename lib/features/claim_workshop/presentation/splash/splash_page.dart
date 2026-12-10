import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';

/// Branded splash shown on launch: the full baked design image, then it moves
/// on to Login. Pure UI — it only forwards the first screen after a short beat.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) context.go(AppRoutes.login);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1F7AE0),
      body: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final h = c.maxHeight;
          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/hero/splash_full.jpg',
                fit: BoxFit.cover,
              ),
              // Live (animated) loading spinner, placed over the baked one.
              Positioned(
                left: w / 2 - 26,
                top: h * 0.555 - 26,
                width: 52,
                height: 52,
                child: Container(
                  color: const Color(0xFFFBFCFE),
                  padding: const EdgeInsets.all(8),
                  child: const CircularProgressIndicator(
                    strokeWidth: 3.2,
                    valueColor: AlwaysStoppedAnimation(Color(0xFF0E63C8)),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
