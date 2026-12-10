import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/claim_workshop/presentation/add_damage_photos/add_damage_photos_page.dart';
import '../../features/claim_workshop/presentation/add_others_photos/add_others_photos_page.dart';
import '../../features/claim_workshop/presentation/camera_capture/camera_capture_page.dart';
import '../../features/claim_workshop/presentation/claim_start/claim_start_page.dart';
import '../../features/claim_workshop/presentation/customer_declaration/customer_declaration_page.dart';
import '../../features/claim_workshop/presentation/damage_review/damage_review_page.dart';
import '../../features/claim_workshop/presentation/dashboard/dashboard_page.dart';
import '../../features/claim_workshop/presentation/document_upload/document_upload_page.dart';
import '../../features/claim_workshop/presentation/inspection_details/inspection_details_page.dart';
import '../../features/claim_workshop/presentation/inspector_declaration/inspector_declaration_page.dart';
import '../../features/claim_workshop/presentation/login/login_page.dart';
import '../../features/claim_workshop/presentation/owner_vehicle_details/owner_vehicle_details_page.dart';
import '../../features/claim_workshop/presentation/photo_capture_selection/photo_capture_selection_page.dart';
import '../../features/claim_workshop/presentation/reinspection_photos/reinspection_photos_page.dart';
import '../../features/claim_workshop/presentation/repair_submission/repair_submission_page.dart';
import '../../features/claim_workshop/presentation/splash/splash_page.dart';
import '../../features/claim_workshop/presentation/submitted/submitted_page.dart';
import '../../features/claim_workshop/presentation/vehicle_information/vehicle_information_page.dart';
import '../../features/claim_workshop/presentation/walk_around_video/walk_around_video_page.dart';
import 'app_routes.dart';

/// Shared page transition: every screen fades + lifts + scales in, so the
/// whole flow has a consistent, slightly 3D entrance animation. Applied to
/// every route so no page is left without it.
CustomTransitionPage<void> _fx(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 430),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.05),
            end: Offset.zero,
          ).animate(curved),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.98, end: 1.0).animate(curved),
            child: child,
          ),
        ),
      );
    },
  );
}

/// Builds a fresh GoRouter config for the ClaimWorkshop flow. Route list
/// order mirrors `src/pages/flows/claim/ClaimWorkshop/routesConfig.jsx`.
///
/// A function rather than a bare singleton so widget tests can each get
/// their own instance — reusing one `GoRouter` (and its internal
/// `Navigator` GlobalKey) across multiple `pumpWidget` calls in the same
/// test file causes "Duplicate GlobalKey" element-tree corruption.
GoRouter createAppRouter() => GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      // No transition: the branded splash must appear instantly and fully
      // (no fade-in), right as the app opens.
      pageBuilder: (context, state) =>
          NoTransitionPage<void>(key: state.pageKey, child: const SplashPage()),
    ),
    GoRoute(
      path: AppRoutes.login,
      pageBuilder: (context, state) => _fx(state, const LoginPage()),
    ),
    GoRoute(
      path: AppRoutes.dashboard,
      pageBuilder: (context, state) => _fx(state, const DashboardPage()),
    ),
    GoRoute(
      path: AppRoutes.claimStart,
      pageBuilder: (context, state) => _fx(state, const ClaimStartPage()),
    ),
    GoRoute(
      path: AppRoutes.ownerVehicleDetails,
      pageBuilder: (context, state) =>
          _fx(state, const OwnerVehicleDetailsPage()),
    ),
    GoRoute(
      path: AppRoutes.documentUpload,
      pageBuilder: (context, state) => _fx(state, const DocumentUploadPage()),
    ),
    GoRoute(
      path: AppRoutes.inspectionDetails,
      pageBuilder: (context, state) =>
          _fx(state, const InspectionDetailsPage()),
    ),
    GoRoute(
      path: AppRoutes.photoCaptureSelection,
      pageBuilder: (context, state) =>
          _fx(state, const PhotoCaptureSelectionPage()),
    ),
    GoRoute(
      path: AppRoutes.cameraCapture,
      pageBuilder: (context, state) {
        final angle = state.pathParameters['angle']!;
        return _fx(state, CameraCapturePage(angle: angle));
      },
    ),
    GoRoute(
      path: AppRoutes.walkAroundVideo,
      pageBuilder: (context, state) => _fx(state, const WalkAroundVideoPage()),
    ),
    GoRoute(
      path: AppRoutes.addDamagePhotos,
      pageBuilder: (context, state) => _fx(state, const AddDamagePhotosPage()),
    ),
    GoRoute(
      path: AppRoutes.addOthersPhotos,
      pageBuilder: (context, state) => _fx(state, const AddOthersPhotosPage()),
    ),
    GoRoute(
      path: AppRoutes.damageReview,
      pageBuilder: (context, state) => _fx(state, const DamageReviewPage()),
    ),
    GoRoute(
      path: AppRoutes.submitted,
      pageBuilder: (context, state) => _fx(state, const SubmittedPage()),
    ),
    GoRoute(
      path: AppRoutes.reinspectionPhotos,
      pageBuilder: (context, state) =>
          _fx(state, const ReinspectionPhotosPage()),
    ),
    GoRoute(
      path: AppRoutes.repairSubmission,
      pageBuilder: (context, state) => _fx(state, const RepairSubmissionPage()),
    ),
    GoRoute(
      path: AppRoutes.vehicleInformation,
      pageBuilder: (context, state) =>
          _fx(state, const VehicleInformationPage()),
    ),
    GoRoute(
      path: AppRoutes.customerDeclaration,
      pageBuilder: (context, state) =>
          _fx(state, const CustomerDeclarationPage()),
    ),
    GoRoute(
      path: AppRoutes.inspectorDeclaration,
      pageBuilder: (context, state) =>
          _fx(state, const InspectorDeclarationPage()),
    ),
  ],
);

/// Single shared instance used by the running app (see `app.dart`).
final GoRouter appRouter = createAppRouter();
