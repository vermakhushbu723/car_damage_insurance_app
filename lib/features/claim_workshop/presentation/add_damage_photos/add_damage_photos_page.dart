import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_back.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/orientation.dart';
import '../../../../core/widgets/depth.dart';
import '../../../../core/widgets/image_header.dart';
import '../../domain/workflow_option.dart';
import '../../state/claim_flow_provider.dart';

class _Section {
  const _Section(this.label, this.prefix, this.guideAsset);
  final String label;
  final String prefix;

  /// A real reference photo-strip of this side of the car, shown so it stays
  /// clear *which* shots this section wants. It is a guide, not captured
  /// output, so it never gets replaced by the photos the surveyor takes.
  final String guideAsset;
}

const _sections = [
  _Section('Front side', 'front', 'assets/images/vehicles/car/guide_front.png'),
  _Section('Left side', 'lh', 'assets/images/vehicles/car/guide_left.png'),
  _Section('Right side', 'rh', 'assets/images/vehicles/car/guide_right.png'),
  _Section('Rear side', 'rear', 'assets/images/vehicles/car/guide_rear.png'),
];

/// Port of `AddDamagePhotosPage.jsx` (Group 1 workflow branch).
class AddDamagePhotosPage extends ConsumerStatefulWidget {
  const AddDamagePhotosPage({super.key});

  @override
  ConsumerState<AddDamagePhotosPage> createState() => _AddDamagePhotosPageState();
}

class _AddDamagePhotosPageState extends ConsumerState<AddDamagePhotosPage> {
  @override
  void initState() {
    super.initState();
    AppOrientation.lockPortrait();
  }

  List<MapEntry<String, String>> _photosForPrefix(Map<String, String> photos, String prefix) {
    return photos.entries.where((e) => e.key.startsWith(prefix)).toList();
  }

  Future<void> _addPhoto(String prefix) async {
    final existing = _photosForPrefix(ref.read(claimFlowProvider).photos, prefix).length;
    final key = '$prefix-damage-${existing + 1}';
    await context.push(AppRoutes.cameraCapturePath(key));
    // Whatever the camera route did to the orientation, this page is portrait.
    await AppOrientation.lockPortrait();
  }

  Future<void> _addAdditionalPhoto(int nextIndex) async {
    await context.push(AppRoutes.cameraCapturePath('additional-damage-$nextIndex'));
    await AppOrientation.lockPortrait();
  }

  void _removePhoto(String key) {
    ref.read(claimFlowProvider.notifier).removePhoto(key);
  }

  Future<void> _submit() async {
    final notifier = ref.read(claimFlowProvider.notifier);
    if (ref.read(claimFlowProvider).workflowOption == null) {
      await notifier.setWorkflowOption(WorkflowOption.group1);
    }
    if (mounted) context.go(AppRoutes.damageReview);
  }

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(claimFlowProvider);
    final photos = flow.photos;
    final additionalPhotos = photos.entries.where((e) => e.key.startsWith('additional-damage')).toList();
    final completedCount = _sections.where((s) => _photosForPrefix(photos, s.prefix).isNotEmpty).length;
    final totalCount = _sections.length + 1;
    final progress = totalCount == 0 ? 0 : ((completedCount / totalCount) * 100).round();

    return Scaffold(
      backgroundColor: const Color(0xFF071A3C),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B295C), Color(0xFF081D40), Color(0xFF040F24)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Column(
        children: [
          ImageHeader(
            asset: 'assets/images/hero/hdr_damage.png',
            onBack: () => appBack(context, AppRoutes.photoCaptureSelection),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
              child: ListView(
                children: [
                  _DarkCard(
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF2CB7FF), Color(0xFF0183FE)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF2CB7FF).withValues(alpha: 0.5),
                                blurRadius: 12,
                                spreadRadius: -2,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.camera_alt, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Upload Progress',
                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                                  Text('$progress%',
                                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2CB7FF))),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: progress / 100,
                                  minHeight: 8,
                                  backgroundColor: const Color(0xFF0A2242),
                                  valueColor: const AlwaysStoppedAnimation(Color(0xFF2CB7FF)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  EntranceList(
                    step: const Duration(milliseconds: 70),
                    children: [
                      for (final section in _sections)
                        _PhotoSection(
                          label: section.label,
                          guideAsset: section.guideAsset,
                          photos: _photosForPrefix(photos, section.prefix).map((e) => e.value).toList(),
                          onCapture: () => _addPhoto(section.prefix),
                        ),
                    ],
                  ),
                  _DarkCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Additional Photos Of Damage',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                        const SizedBox(height: 10),
                        if (additionalPhotos.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final entry in additionalPhotos)
                                  _RemovableThumbnail(path: entry.value, onRemove: () => _removePhoto(entry.key)),
                              ],
                            ),
                          ),
                        _GradientButton(
                          icon: Icons.camera_alt_outlined,
                          label: additionalPhotos.isNotEmpty ? '+ Add Another Photo' : 'Capture',
                          onTap: () => _addAdditionalPhoto(additionalPhotos.length),
                        ),
                      ],
                    ),
                  ),
                  if (completedCount >= _sections.length)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _GradientButton(
                        icon: Icons.check_circle_outline,
                        label: 'Save & Submit',
                        onTap: _submit,
                        colors: const [Color(0xFF16A34A), Color(0xFF22C55E)],
                      ),
                    ),
                  Image.asset('assets/images/hero/damage_tips.png', width: double.infinity, fit: BoxFit.fitWidth),
                ],
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }
}

/// Dark glowing card used throughout the damage-photo page.
class _DarkCard extends StatelessWidget {
  const _DarkCard({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF103A72), Color(0xFF0A2550)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2E8BF0), width: 1.3),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2CB7FF).withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
            spreadRadius: -4,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Blue (or custom) gradient full-width button with a leading icon.
class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.colors = const [Color(0xFF0183FE), Color(0xFF2CB7FF)],
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final List<Color> colors;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: colors.last.withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 5),
              spreadRadius: -2,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 19),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
          ],
        ),
      ),
    );
  }
}

class _PhotoSection extends StatelessWidget {
  const _PhotoSection({
    required this.label,
    required this.guideAsset,
    required this.photos,
    required this.onCapture,
  });

  final String label;
  final String guideAsset;
  final List<String> photos;
  final VoidCallback onCapture;

  @override
  Widget build(BuildContext context) {
    return _DarkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 10),
          // Real reference strip for this side -- shows exactly which photos
          // to take (front / right / rear etc). Stays put as shots are added.
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF0A2548),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0x332CB7FF)),
            ),
            padding: const EdgeInsets.all(8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                guideAsset,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) =>
                    const Icon(Icons.directions_car, color: Color(0xFF8FD3FF)),
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (photos.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final path in photos)
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(File(path), width: 72, height: 72, fit: BoxFit.cover),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF22C55E)),
                            child: const Icon(Icons.check, size: 9, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          _GradientButton(
            icon: Icons.camera_alt_outlined,
            label: 'Capture',
            onTap: onCapture,
          ),
        ],
      ),
    );
  }
}

class _RemovableThumbnail extends StatelessWidget {
  const _RemovableThumbnail({required this.path, required this.onRemove});

  final String path;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(File(path), width: 72, height: 72, fit: BoxFit.cover),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 18,
              height: 18,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFEF4444)),
              child: const Icon(Icons.close, size: 9, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
