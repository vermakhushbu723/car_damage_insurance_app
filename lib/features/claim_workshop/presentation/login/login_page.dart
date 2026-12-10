import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';

enum _LoginTab { claim, preInspection }

String _generateCaptcha() {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghjkmnpqrstuvwxyz23456789';
  final rand = Random();
  return List.generate(5, (_) => chars[rand.nextInt(chars.length)]).join();
}

// ── Color palette matching reference ─────────────────────────────────────────
const _cBg       = Color(0xFF000814); // near-black
const _cCard     = Color(0xFF050C1A); // dark navy card
const _cField    = Color(0xFF070F1E); // slightly lighter field
const _cBlue1    = Color(0xFF0057FF); // deep blue
const _cBlue2    = Color(0xFF00AAFF); // bright cyan-blue
const _cGlow     = Color(0xFF0088FF); // glow color
const _cBorder   = Color(0xFF1A4AFF); // border blue

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  _LoginTab _activeTab = _LoginTab.claim;
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _captchaCtrl  = TextEditingController();
  bool _showPassword  = false;
  late String _captchaText;
  String? _usernameErr;
  String? _passwordErr;
  String? _captchaErr;

  @override
  void initState() {
    super.initState();
    _captchaText = _generateCaptcha();
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _captchaCtrl.dispose();
    super.dispose();
  }

  void _refreshCaptcha() => setState(() {
        _captchaText = _generateCaptcha();
        _captchaCtrl.clear();
      });

  void _handleLogin() {
    final u = _usernameCtrl.text.trim();
    final p = _passwordCtrl.text.trim();
    final c = _captchaCtrl.text.trim();
    setState(() {
      _usernameErr = u.isEmpty ? 'Username is required' : null;
      _passwordErr = p.isEmpty ? 'Password is required' : null;
      _captchaErr  = c.isEmpty ? 'Captcha is required'
                   : c != _captchaText ? 'Captcha does not match' : null;
    });
    if (_usernameErr != null || _passwordErr != null || _captchaErr != null) {
      _refreshCaptcha();
      return;
    }
    context.go(AppRoutes.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      systemNavigationBarColor: Color(0xFF000814),
      systemNavigationBarIconBrightness: Brightness.light,
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    return Scaffold(
      backgroundColor: _cBg,
      body: Stack(
        children: [
          // ── atmospheric background ─────────────────────────────────────
          const Positioned.fill(child: _AtmoBg()),

          SafeArea(
            top: true,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Hero (logo + car)
                  const _HeroSection(),

                  // 2. Tabs
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                    child: _TabRow(
                      active: _activeTab,
                      onChanged: (t) => setState(() => _activeTab = t),
                    ),
                  ),

                  // 3. Form card with blue glow border
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: _FormCard(
                      usernameCtrl: _usernameCtrl,
                      passwordCtrl: _passwordCtrl,
                      captchaCtrl:  _captchaCtrl,
                      showPassword: _showPassword,
                      captchaText:  _captchaText,
                      usernameErr:  _usernameErr,
                      passwordErr:  _passwordErr,
                      captchaErr:   _captchaErr,
                      onTogglePassword: () =>
                          setState(() => _showPassword = !_showPassword),
                      onRefreshCaptcha: _refreshCaptcha,
                      onLogin:          _handleLogin,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 4. Footer
                  const _Footer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// 1. Atmospheric background
// ══════════════════════════════════════════════════════════════════════════════

class _AtmoBg extends StatelessWidget {
  const _AtmoBg();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF000814),
            Color(0xFF010D22),
            Color(0xFF010D22),
            Color(0xFF000814),
          ],
          stops: [0.0, 0.3, 0.7, 1.0],
        ),
      ),
      child: CustomPaint(
        painter: _BgGlowPainter(),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _BgGlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width; final h = size.height;
    // Top-right glow
    canvas.drawCircle(
      Offset(w * 0.75, h * 0.08),
      w * 0.55,
      Paint()..shader = RadialGradient(colors: [
        const Color(0xFF0057FF).withValues(alpha: 0.22),
        Colors.transparent,
      ]).createShader(Rect.fromCircle(center: Offset(w*0.75, h*0.08), radius: w*0.55)),
    );
    // Left mid glow
    canvas.drawCircle(
      Offset(w * 0.1, h * 0.5),
      w * 0.4,
      Paint()..shader = RadialGradient(colors: [
        const Color(0xFF0033AA).withValues(alpha: 0.15),
        Colors.transparent,
      ]).createShader(Rect.fromCircle(center: Offset(w*0.1, h*0.5), radius: w*0.4)),
    );
  }
  @override
  bool shouldRepaint(_) => false;
}

// ══════════════════════════════════════════════════════════════════════════════
// 2. Hero section — logo top-left, car fills right
// ══════════════════════════════════════════════════════════════════════════════

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    // Full hero rendered from the design image (logo + car + welcome text baked in).
    return Image.asset(
      'assets/images/hero/header_bg.png',
      width: double.infinity,
      fit: BoxFit.fitWidth,
      alignment: Alignment.topCenter,
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// 3. Tab row — Claim / Pre-Inspection
// ══════════════════════════════════════════════════════════════════════════════

class _TabRow extends StatelessWidget {
  const _TabRow({required this.active, required this.onChanged});
  final _LoginTab active;
  final ValueChanged<_LoginTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: const Color(0xFF08102A),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFF1A3A80), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: _cGlow.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            Expanded(child: _Tab(
              icon: Icons.verified_user_outlined,
              label: 'Claim',
              active: active == _LoginTab.claim,
              onTap: () => onChanged(_LoginTab.claim),
            )),
            Expanded(child: _Tab(
              icon: Icons.search,
              label: 'Pre-Inspection',
              active: active == _LoginTab.preInspection,
              onTap: () => onChanged(_LoginTab.preInspection),
            )),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.icon, required this.label, required this.active, required this.onTap});
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: double.infinity,
        decoration: active
            ? BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xFF0040CC), Color(0xFF0088EE), Color(0xFF00BBFF)],
                ),
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0066FF).withValues(alpha: 0.6),
                    blurRadius: 14,
                    spreadRadius: -2,
                    offset: const Offset(0, 2),
                  ),
                ],
              )
            : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: active ? Colors.white : Colors.white.withValues(alpha: 0.45),
              size: 17,
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : Colors.white.withValues(alpha: 0.45),
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// 4. Form card with blue glow border
// ══════════════════════════════════════════════════════════════════════════════

class _FormCard extends StatelessWidget {
  const _FormCard({
    required this.usernameCtrl,
    required this.passwordCtrl,
    required this.captchaCtrl,
    required this.showPassword,
    required this.captchaText,
    required this.usernameErr,
    required this.passwordErr,
    required this.captchaErr,
    required this.onTogglePassword,
    required this.onRefreshCaptcha,
    required this.onLogin,
  });

  final TextEditingController usernameCtrl;
  final TextEditingController passwordCtrl;
  final TextEditingController captchaCtrl;
  final bool showPassword;
  final String captchaText;
  final String? usernameErr;
  final String? passwordErr;
  final String? captchaErr;
  final VoidCallback onTogglePassword;
  final VoidCallback onRefreshCaptcha;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _cCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _cBorder.withValues(alpha: 0.8), width: 1.5),
        boxShadow: [
          // outer blue glow
          BoxShadow(
            color: _cGlow.withValues(alpha: 0.35),
            blurRadius: 24,
            spreadRadius: -2,
            offset: const Offset(0, 0),
          ),
          BoxShadow(
            color: _cGlow.withValues(alpha: 0.15),
            blurRadius: 50,
            spreadRadius: 2,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _FieldRow(
              icon: Icons.person_outline,
              child: _Field(
                ctrl: usernameCtrl,
                label: 'User Name',
                hint: 'Enter your user name',
                err: usernameErr,
              ),
            ),
            const SizedBox(height: 12),
            _FieldRow(
              icon: Icons.lock_outline,
              child: _Field(
                ctrl: passwordCtrl,
                label: 'Password',
                hint: 'Enter your password',
                obscure: !showPassword,
                suffix: GestureDetector(
                  onTap: onTogglePassword,
                  child: Icon(
                    showPassword ? Icons.visibility_off_outlined : Icons.visibility_off_outlined,
                    color: Colors.white.withValues(alpha: 0.4),
                    size: 18,
                  ),
                ),
                err: passwordErr,
              ),
            ),
            const SizedBox(height: 12),
            _FieldRow(
              icon: Icons.verified_user_outlined,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Captcha',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      // Captcha display - dashed border
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF030810),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _cBorder.withValues(alpha: 0.6),
                            width: 1.5,
                            strokeAlign: BorderSide.strokeAlignOutside,
                          ),
                        ),
                        child: CustomPaint(
                          foregroundPainter: _DashedBorderPainter(),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: Text(
                              captchaText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 4,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: onRefreshCaptcha,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: _cGlow.withValues(alpha: 0.6), width: 1.5),
                            color: _cCard,
                          ),
                          child: Icon(
                            Icons.refresh_rounded,
                            color: _cBlue2,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _Field(
                    ctrl: captchaCtrl,
                    hint: 'Enter captcha',
                    err: captchaErr,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            // Login button — center-bright gradient + neon border
            GestureDetector(
              onTap: onLogin,
              child: Container(
                height: 54,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  // outer neon glow border
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0088FF).withValues(alpha: 0.9),
                      blurRadius: 18,
                      spreadRadius: 0,
                      offset: const Offset(0, 0),
                    ),
                    BoxShadow(
                      color: const Color(0xFF00AAFF).withValues(alpha: 0.4),
                      blurRadius: 30,
                      spreadRadius: 4,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    gradient: const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color(0xFF0044CC), // dark left edge
                        Color(0xFF0077FF), // mid
                        Color(0xFF00AAFF), // bright center-right
                        Color(0xFF0077FF), // mid
                        Color(0xFF0044CC), // dark right edge
                      ],
                      stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                    ),
                    border: Border.all(
                      color: const Color(0xFF44CCFF).withValues(alpha: 0.6),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.22),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.6), width: 1.5),
                        ),
                        child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 17),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Login',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Field row: 3D circle icon + field ────────────────────────────────────────

class _FieldRow extends StatelessWidget {
  const _FieldRow({required this.icon, required this.child});
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 24),
        child: _Sphere3D(icon: icon),
      ),
      const SizedBox(width: 12),
      Expanded(child: child),
    ],
  );
}

// 3D sphere icon effect matching reference
class _Sphere3D extends StatelessWidget {
  const _Sphere3D({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.4, -0.5),
          radius: 1.0,
          colors: [
            Color(0xFF55AAFF), // bright top highlight
            Color(0xFF1166EE), // mid bright blue
            Color(0xFF0033AA), // deeper blue
            Color(0xFF001880), // dark navy edge
          ],
          stops: [0.0, 0.35, 0.65, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0055FF).withValues(alpha: 0.7),
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: -3,
          ),
          BoxShadow(
            color: const Color(0xFF0088FF).withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 2),
            spreadRadius: -1,
          ),
        ],
      ),
      child: Center(child: Icon(icon, color: Colors.white, size: 21)),
    );
  }
}

// ── Input field ───────────────────────────────────────────────────────────────

class _Field extends StatelessWidget {
  const _Field({
    required this.ctrl,
    required this.hint,
    this.label,
    this.suffix,
    this.obscure = false,
    this.err,
    this.onChanged,
  });
  final TextEditingController ctrl;
  final String hint;
  final String? label;
  final Widget? suffix;
  final bool obscure;
  final String? err;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(label!, style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          )),
          const SizedBox(height: 6),
        ],
        Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: _cField,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: err != null
                  ? const Color(0xFFFF4444)
                  : const Color(0xFF0A2050),
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: ctrl,
                  obscureText: obscure,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  onChanged: onChanged,
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(
                      color: Colors.white.withValues(alpha: 0.3),
                      fontSize: 13,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              if (suffix != null) suffix!,
            ],
          ),
        ),
        if (err != null)
          Padding(
            padding: const EdgeInsets.only(top: 3, left: 2),
            child: Text(err!, style: const TextStyle(color: Color(0xFFFF6B6B), fontSize: 11)),
          ),
      ],
    );
  }
}

// Dashed border painter for captcha box
class _DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0088FF).withValues(alpha: 0.5)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    const dash = 5.0;
    const gap = 4.0;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          const Radius.circular(8)));
    final metrics = path.computeMetrics();
    for (final m in metrics) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + dash), paint);
        d += dash + gap;
      }
    }
  }
  @override
  bool shouldRepaint(_) => false;
}

// ══════════════════════════════════════════════════════════════════════════════
// 5. Footer with vibrant blue wave
// ══════════════════════════════════════════════════════════════════════════════

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    // Footer rendered from the design image (Powered by text + wave baked in).
    return Image.asset(
      'assets/images/hero/footer_bg.png',
      width: double.infinity,
      fit: BoxFit.fitWidth,
      alignment: Alignment.bottomCenter,
    );
  }
}
