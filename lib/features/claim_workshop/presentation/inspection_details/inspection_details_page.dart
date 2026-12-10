import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_back.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/utils/orientation.dart';
import '../../../../core/widgets/location_modal.dart';
import '../../../../core/widgets/rotate_device_modal.dart';

/// Port of `InspectionDetailsPage.jsx`.
///
/// Rendered with native widgets (glowing dark-blue theme) so the text and
/// icons stay crisp at any screen size and the layout fills the screen without
/// side gaps.
class InspectionDetailsPage extends StatefulWidget {
  const InspectionDetailsPage({super.key});

  @override
  State<InspectionDetailsPage> createState() => _InspectionDetailsPageState();
}

class _DetailRow {
  const _DetailRow(this.icon, this.color, this.label, this.value);
  final IconData icon;
  final Color color;
  final String label;
  final String value;
}

class _Instruction {
  const _Instruction(this.icon, this.c1, this.c2, this.title, this.body);
  final IconData icon;
  final Color c1;
  final Color c2;
  final String title;
  final String body;
}

const _details = [
  _DetailRow(Icons.apartment, Color(0xFF3B82F6), 'Insurance Company', 'New India Assurance Co. Ltd.'),
  _DetailRow(Icons.person, Color(0xFF22C55E), 'Insured Name', 'Rahul Sharma'),
  _DetailRow(Icons.directions_car, Color(0xFFEF4444), 'Vehicle Number', 'MH 01 BS 1234'),
  _DetailRow(Icons.assignment, Color(0xFF8B5CF6), 'Claim Number', '1234567898765MAN'),
  _DetailRow(Icons.verified_user, Color(0xFF16A34A), 'Policy Number', '1234 5678 9012'),
];

const _instructions = [
  _Instruction(Icons.sync, Color(0xFF0E9488), Color(0xFF2CD4C0), 'Enable Auto-Rotate',
      'Switch on auto-rotate and hold your phone horizontally to capture the full vehicle frame.'),
  _Instruction(Icons.location_on, Color(0xFF7C3AED), Color(0xFFA855F7), 'Turn On GPS Location',
      'Ensure location services are enabled to verify inspection time and location.'),
  _Instruction(Icons.photo_camera, Color(0xFF0183FE), Color(0xFF2CB7FF), 'Capture 360° Photos',
      'Take clear photos of the front, rear, and both sides of the vehicle.'),
  _Instruction(Icons.description, Color(0xFFEA580C), Color(0xFFF59E0B), 'Ensure Document Clarity',
      'Place documents on a flat surface with good lighting. Avoid shadows and glare.'),
  _Instruction(Icons.image, Color(0xFFDB2777), Color(0xFFF472B6), 'Final Review Before Submission',
      'Double-check that all images are clear and the vehicle is fully visible.'),
];

class _InspectionDetailsPageState extends State<InspectionDetailsPage> {
  bool _showLocation = false;
  bool _showRotate = false;

  void _handleStartPhotos() => setState(() => _showLocation = true);

  void _handleLocationAllow() => setState(() {
        _showLocation = false;
        _showRotate = true;
      });

  Future<void> _handleRotateAllow() async {
    setState(() => _showRotate = false);
    await AppOrientation.lockLandscape();
    if (mounted) context.go(AppRoutes.photoCaptureSelection);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF02142E),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF123E86), Color(0xFF0C2C60), Color(0xFF071A3C)],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _buildHeader(context),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                      children: [
                        _GlowCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (var i = 0; i < _details.length; i++)
                                _detailRow(_details[i], last: i == _details.length - 1),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            _IconBox(icon: Icons.description, c1: const Color(0xFF0183FE), c2: const Color(0xFF2CB7FF)),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Important Instructions',
                                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                                  Text('Please follow these steps before starting survey',
                                      style: TextStyle(fontSize: 12, color: Color(0xFFBBD8FF))),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        for (final ins in _instructions) _instructionCard(ins),
                        const SizedBox(height: 6),
                      ],
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
                      child: SizedBox(
                        width: double.infinity,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: const LinearGradient(colors: [Color(0xFF0057FF), Color(0xFF0095FF), Color(0xFF00C2FF)]),
                            boxShadow: const [BoxShadow(color: Color(0x662CB7FF), blurRadius: 16)],
                          ),
                          child: ElevatedButton.icon(
                            onPressed: _handleStartPhotos,
                            icon: const Icon(Icons.check_circle, size: 20),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            label: const Text('Continue  →', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_showLocation) LocationModal(onAllow: _handleLocationAllow),
          if (_showRotate) RotateDeviceModal(onAllow: _handleRotateAllow),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 112,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF0A2550), Color(0xFF103A72)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 240,
            child: ShaderMask(
              shaderCallback: (rect) => const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Colors.transparent, Colors.white],
                stops: [0.0, 0.5],
              ).createShader(rect),
              blendMode: BlendMode.dstIn,
              child: Image.asset('assets/images/hero/car_hero.jpg', fit: BoxFit.cover, alignment: Alignment.centerRight),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => appBack(context, AppRoutes.documentUpload),
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF0E2F63),
                      border: Border.all(color: const Color(0xFF2E8BF0), width: 1.5),
                      boxShadow: const [BoxShadow(color: Color(0x552CB7FF), blurRadius: 10)],
                    ),
                    child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
                  ),
                ),
                const SizedBox(width: 14),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text.rich(
                      TextSpan(children: [
                        TextSpan(text: 'Inspection ', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                        TextSpan(text: 'Details', style: TextStyle(color: Color(0xFF2CB7FF), fontSize: 22, fontWeight: FontWeight.bold)),
                      ]),
                    ),
                    SizedBox(height: 2),
                    Text('Your Survey & Inspection Information',
                        style: TextStyle(color: Color(0xFFBBD8FF), fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(_DetailRow r, {required bool last}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: Color(0x332CB7FF))),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [r.color.withValues(alpha: 0.45), const Color(0xFF0B2550)]),
              border: Border.all(color: r.color, width: 1.8),
              boxShadow: [BoxShadow(color: r.color.withValues(alpha: 0.55), blurRadius: 10)],
            ),
            child: Icon(r.icon, size: 19, color: Colors.white),
          ),
          const SizedBox(width: 14),
          SizedBox(
            width: 120,
            child: Text(r.label, style: const TextStyle(fontSize: 14, color: Color(0xFFBBD8FF), fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(r.value, style: const TextStyle(fontSize: 15, color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _instructionCard(_Instruction ins) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF103A72), Color(0xFF0A2550)],
        ),
        border: Border.all(color: const Color(0xFF2E8BF0), width: 1.2),
        boxShadow: const [BoxShadow(color: Color(0x332CB7FF), blurRadius: 12)],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _IconBox(icon: ins.icon, c1: ins.c1, c2: ins.c2),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ins.title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: ins.c2)),
                const SizedBox(height: 3),
                Text(ins.body, style: const TextStyle(fontSize: 12, color: Color(0xFFCFE4FF), height: 1.35)),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right, color: Color(0xFF8FD3FF), size: 24),
        ],
      ),
    );
  }
}

class _GlowCard extends StatelessWidget {
  const _GlowCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF103A72), Color(0xFF0A2550)],
        ),
        border: Border.all(color: const Color(0xFF2E8BF0), width: 1.4),
        boxShadow: const [BoxShadow(color: Color(0x442CB7FF), blurRadius: 18)],
      ),
      child: child,
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox({required this.icon, required this.c1, required this.c2});
  final IconData icon;
  final Color c1;
  final Color c2;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(11),
        gradient: LinearGradient(colors: [c1, c2]),
        boxShadow: [BoxShadow(color: c2.withValues(alpha: 0.5), blurRadius: 12)],
      ),
      child: Icon(icon, color: Colors.white, size: 24),
    );
  }
}
