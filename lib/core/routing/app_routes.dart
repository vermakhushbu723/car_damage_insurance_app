/// Route path constants for the ClaimWorkshop flow.
///
/// Paths mirror the web app's `src/pages/flows/claim/ClaimWorkshop/routes.js`
/// 1:1 so the URL scheme stays recognizable across both apps.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/claim-workshop/splash';
  static const String login = '/claim-workshop/login';
  static const String dashboard = '/claim-workshop/dashboard';
  static const String claimStart = '/claim-workshop/claim-start';
  static const String ownerVehicleDetails =
      '/claim-workshop/owner-vehicle-details';
  static const String documentUpload = '/claim-workshop/document-upload';
  static const String inspectionDetails = '/claim-workshop/inspection-details';
  static const String photoCaptureSelection =
      '/claim-workshop/photo-capture-selection';

  /// Path param `angle` identifies which capture point/side is being shot.
  static const String cameraCapture = '/claim-workshop/camera-capture/:angle';
  static String cameraCapturePath(String angle) =>
      '/claim-workshop/camera-capture/$angle';

  static const String walkAroundVideo = '/claim-workshop/walk-around-video';
  static const String addDamagePhotos = '/claim-workshop/add-damage-photos';
  static const String addOthersPhotos = '/claim-workshop/add-others-photos';
  static const String damageReview = '/claim-workshop/damage-review';
  static const String submitted = '/claim-workshop/submitted';
  static const String reinspectionPhotos =
      '/claim-workshop/reinspection-photos';
  static const String repairSubmission = '/claim-workshop/repair-submission';
  static const String vehicleInformation =
      '/claim-workshop/vehicle-information';
  static const String customerDeclaration =
      '/claim-workshop/customer-declaration';
  static const String inspectorDeclaration =
      '/claim-workshop/inspector-declaration';
}
