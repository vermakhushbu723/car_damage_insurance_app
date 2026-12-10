import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/routing/app_back.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/services/media_storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/depth.dart';
import '../../../../core/widgets/document_picker_modal.dart';
import '../../../../core/widgets/image_header.dart';
import '../../state/claim_flow_provider.dart';

class _DocType {
  const _DocType(
    this.id,
    this.label,
    this.desc,
    this.icon,
    this.bg,
    this.border, {
    this.required = false,
    this.frontBack = false,
    this.isOther = false,
  });

  final String id;
  final String label;
  final String desc;
  final IconData icon;
  final Color bg;
  final Color border;
  final bool required;
  final bool frontBack;
  final bool isOther;

  DocPickerMode get mode =>
      isOther ? DocPickerMode.other : (frontBack ? DocPickerMode.frontBack : DocPickerMode.multiple);
}

const _docList = [
  _DocType(
    'claim_form', 'Claim Form', 'Insurance Claim Application Form',
    Icons.camera_alt_outlined, Color(0x408A64FF), Color(0xFF8A64FF),
    required: true,
  ),
  _DocType(
    'driving_license', 'Driving License', 'DL Of Driver At the time of accident',
    Icons.badge_outlined, Color(0x40FF7870), Color(0xFFFF4D57),
    required: true, frontBack: true,
  ),
  _DocType(
    'rc', 'Registration Certificate', 'Registration Certificate of insured vehicle',
    Icons.directions_car_filled, Color(0x40009348), Color(0xFF1BB85A),
    required: true, frontBack: true,
  ),
  _DocType(
    'repair_estimate', 'Repair Estimate', 'Repair estimate of insured vehicle',
    Icons.build, Color(0x40DB6F37), Color(0xFFF07A2E),
  ),
  _DocType(
    'aadhar', 'Aadhar Card', 'Aadhar of the insured Person',
    Icons.badge, Color(0x401FA0D9), Color(0xFF29A8EC),
    frontBack: true,
  ),
  _DocType(
    'pan', 'Pan Card', 'Pan of the insured person',
    Icons.credit_card, Color(0x401FA0D9), Color(0xFF29A8EC),
    required: true, frontBack: true,
  ),
  _DocType(
    'others', 'Others', 'PUC, Fitness, Police papers & any other documents required in support of claim',
    Icons.description_outlined, Color(0x4001A0FE), Color(0xFF01A0FE),
    isOther: true,
  ),
];

/// Port of `DocumentUploadPage.jsx`.
///
/// The web app drives the "Submited"/"pending" badge purely off
/// `doc.required`, so every mandatory document claimed to be submitted before
/// anything was uploaded. Here the badge, the tick icon and the progress line
/// all read the same real capture state: a document only turns Submitted once
/// its images are saved from the picker sheet.
class DocumentUploadPage extends ConsumerStatefulWidget {
  const DocumentUploadPage({super.key});

  @override
  ConsumerState<DocumentUploadPage> createState() => _DocumentUploadPageState();
}

class _DocumentUploadPageState extends ConsumerState<DocumentUploadPage> {
  final _mediaStorage = MediaStorageService();
  final Map<String, List<(String, String)>> _otherDocuments = {}; // docId -> [(name, path)]

  Future<void> _openPicker(_DocType doc, ImageSource source) async {
    if (!mounted) return;
    await DocumentPickerModal.show(
      context,
      docName: doc.label,
      mode: doc.mode,
      source: source,
      onSaveSides: (sides) async {
        for (final entry in sides.entries) {
          final saved = await _mediaStorage.savePhoto('${doc.id}_${entry.key}', entry.value);
          ref.read(claimFlowProvider.notifier).addDocumentUpload(doc.id, saved);
        }
      },
      onSaveMulti: (name, paths) async {
        final saved = <String>[];
        for (final p in paths) {
          saved.add(await _mediaStorage.savePhoto('${doc.id}_${saved.length}', p));
        }
        for (final s in saved) {
          ref.read(claimFlowProvider.notifier).addDocumentUpload(doc.id, s);
        }
        if (doc.isOther) {
          setState(() {
            final list = _otherDocuments.putIfAbsent(doc.id, () => []);
            for (final s in saved) {
              list.add((name, s));
            }
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final uploads = ref.watch(claimFlowProvider).documentUploads;
    bool isUploaded(_DocType d) => uploads[d.id]?.isNotEmpty ?? false;
    final completedCount = _docList.where(isUploaded).length;
    final totalCount = _docList.length;

    return Scaffold(
      backgroundColor: const Color(0xFF071A3C),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF123E86), Color(0xFF0C2C60), Color(0xFF071A3C)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Column(
        children: [
          ImageHeader(
            asset: 'assets/images/hero/hdr_document.png',
            onBack: () => appBack(context, AppRoutes.ownerVehicleDetails),
          ),
          // Progress is a single slim line + count rather than the old boxed
          // card, which used to push the first document below the fold.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: totalCount == 0 ? 0 : completedCount / totalCount,
                      minHeight: 8,
                      backgroundColor: const Color(0xFF0A2242),
                      valueColor: const AlwaysStoppedAnimation(Color(0xFF2CB7FF)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '$completedCount / $totalCount',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              children: [
                EntranceList(
                  step: const Duration(milliseconds: 60),
                  children: [
                    for (final doc in _docList) _DocCard(
                      doc: doc,
                      uploaded: isUploaded(doc),
                      otherDocuments: _otherDocuments[doc.id] ?? const [],
                      onCamera: () => _openPicker(doc, ImageSource.camera),
                      onGallery: () => _openPicker(doc, ImageSource.gallery),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const _NeedHelpCard(),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => context.go(AppRoutes.inspectionDetails),
                  child: Container(
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Color(0xFF0057FF), Color(0xFF0095FF), Color(0xFF00C2FF)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0095FF).withValues(alpha: 0.5),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                          spreadRadius: -2,
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.file_upload_outlined, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Text('Next',
                            style: TextStyle(
                                color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _NeedHelpCard extends StatelessWidget {
  const _NeedHelpCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF2CB7FF), Color(0xFF0183FE)],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0183FE).withValues(alpha: 0.5),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                  spreadRadius: -2,
                ),
              ],
            ),
            child: const Icon(Icons.phone_outlined, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Need Help?',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                SizedBox(height: 2),
                Text('Contact Our Toll Free Number',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            '+91 1234567890',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF2CB7FF)),
          ),
        ],
      ),
    );
  }
}

class _DocCard extends StatelessWidget {
  const _DocCard({
    required this.doc,
    required this.uploaded,
    required this.otherDocuments,
    required this.onCamera,
    required this.onGallery,
  });

  final _DocType doc;

  /// Whether images for this document have actually been saved.
  final bool uploaded;
  final List<(String, String)> otherDocuments;
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    final pillGrad = uploaded
        ? const LinearGradient(colors: [Color(0xFF16A34A), Color(0xFF22C55E)])
        : const LinearGradient(colors: [Color(0xFFE11D2A), Color(0xFFF0603A)]);
    final pillGlow = uploaded ? const Color(0xFF22C55E) : const Color(0xFFF0603A);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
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
            color: const Color(0xFF2CB7FF).withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 6),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Vivid glowing icon box.
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [doc.border, Color.lerp(doc.border, Colors.black, 0.4)!],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: doc.border.withValues(alpha: 0.5),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                      spreadRadius: -2,
                    ),
                  ],
                ),
                child: Icon(doc.icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(doc.label,
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                              overflow: TextOverflow.ellipsis),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          uploaded ? Icons.check_circle : Icons.hourglass_empty,
                          size: 15,
                          color: uploaded ? AppColors.statusCompleted : AppColors.statusPending,
                        ),
                        if (doc.required)
                          const Padding(
                            padding: EdgeInsets.only(left: 4),
                            child: Text('*',
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.statusPending)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(doc.desc,
                        style: TextStyle(
                            fontSize: 12, color: Colors.white.withValues(alpha: 0.65))),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Filled status pill.
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  gradient: pillGrad,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: pillGlow.withValues(alpha: 0.45),
                      blurRadius: 10,
                      spreadRadius: -2,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(uploaded ? Icons.check_circle : Icons.access_time,
                        color: Colors.white, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      uploaded ? 'Submitted' : 'Pending',
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (doc.isOther && otherDocuments.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 58, top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final entry in otherDocuments)
                    Row(
                      children: [
                        Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
                        const SizedBox(width: 8),
                        Text(entry.$1, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                      ],
                    ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _CameraButton(onTap: onCamera)),
              const SizedBox(width: 10),
              Expanded(child: _GalleryButton(onTap: onGallery)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Blue-gradient "Camera" button with a camera glyph.
class _CameraButton extends StatelessWidget {
  const _CameraButton({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF0183FE), Color(0xFF2CB7FF)],
          ),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2CB7FF).withValues(alpha: 0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
              spreadRadius: -2,
            ),
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_alt_outlined, color: Colors.white, size: 17),
            SizedBox(width: 7),
            Text('Camera',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

/// Dark outline "Gallery" button with an image glyph.
class _GalleryButton extends StatelessWidget {
  const _GalleryButton({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF0A2140),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF2CB7FF), width: 1.2),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_outlined, color: Colors.white, size: 17),
            SizedBox(width: 7),
            Text('Gallery',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
