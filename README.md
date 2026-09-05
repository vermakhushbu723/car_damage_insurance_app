# Car Damage Insurance — Claim Workshop (Flutter)

Native Flutter port of the **ClaimWorkshop** claim-survey flow from the
[`car-damage-insurance-web-app`](../car-damage-insurance-web-app) React app.
Only this flow is implemented here — it was the complete, reference flow in
the web app (`/claim-workshop/login` → … → `/claim-workshop/repair-submission`,
looping back to the dashboard). The other five web flows (Claim Surveyor,
Claim Weblink, Pre-Inspection Agent/Surveyor/Weblink) are not ported; they
share nearly all of these same screens in the web app, so this flow's
screens are the template to extend from if/when they're needed.

## Getting started

```bash
flutter pub get
flutter run
```

Requires a device/emulator with a camera and location services to exercise
the photo/video capture screens end-to-end. `flutter analyze` and
`flutter test` both run clean with no device attached.

## How it maps to the web app

| Web app | This app |
|---|---|
| React Router (`react-router-dom`) | `go_router` — route paths match the web app's `ROUTES` 1:1 (e.g. `/claim-workshop/login`, `/claim-workshop/camera-capture/:angle`) |
| Redux (`vehicleSlice`, `workflowSlice`) + `sessionStorage`/`localStorage` | A single Riverpod-managed `ClaimFlowState` (`lib/features/claim_workshop/state/`) holding the whole session: owner/vehicle form, captured photo manifest, workflow branch, declarations, signatures |
| `localStorage['damage_photos']` (base64 in a JS object) | Real files on disk via `path_provider`, referenced by path in `ClaimFlowState.photos` |
| `getUserMedia` / `MediaRecorder` / `navigator.geolocation` | `camera`, `video_player`, and `geolocator` packages |
| CSS canvas `SignaturePad.jsx` | `CustomPainter` + `GestureDetector`, exported to PNG via `RenderRepaintBoundary` |
| Detect-and-prompt orientation (`OrientationGuard.jsx`) | Direct `SystemChrome.setPreferredOrientations` lock/unlock per screen (native doesn't need the web's fallback workaround) |

## Folder structure

```
lib/
  app.dart                 # MaterialApp.router + theme + ProviderScope root
  main.dart
  core/                    # Shared across the whole app
    theme/                 # Colors/text styles ported from theme.js
    routing/                # Route path constants + GoRouter config
    widgets/               # Shared components (AppHeader, buttons, SignaturePad, ...)
    services/              # camera/location/media-storage wrappers
    utils/                 # validators, orientation helpers
  features/
    claim_workshop/
      data/                # Seed data (demo claims) + vehicle asset lookup
      domain/              # Enums + models (WorkflowOption, VehicleCategory, OwnerVehicleDetails, ...)
      state/               # ClaimFlowState + the Riverpod notifier/provider
      presentation/
        <screen_name>/     # One folder per screen, e.g. login/, dashboard/, camera_capture/
assets/
  icons/                   # Copied 1:1 from the web app's src/assets/icons
  images/vehicles/{car,bike,truck}/  # Vehicle silhouette + per-angle guide PNGs
  images/logos/
test/
  core/                    # Validators + router coverage
  features/                # ClaimFlowNotifier state-transition coverage
  widget_test.dart         # App boot smoke test
```

Each screen lives in its own `presentation/<screen_name>/` folder — open one
folder to see everything for that screen, the same way the web app has one
file per page under `ClaimWorkshop/`.

## Notable differences from the web app (intentional)

- **DamageReviewPage / VehicleInformationPage / InspectionDetailsPage**
  show the real owner/vehicle data captured on the Owner & Vehicle Details
  screen instead of the web app's hardcoded mock values.
- **AddOthersPhotosPage**'s progress bar is computed from real capture state
  — the web version hardcoded it to a fixed 48%/"3 of 7" regardless of
  actual progress.
- **Camera guide overlay** is a plain translucent silhouette image layered
  over the live preview, not the web app's hand-rolled flood-fill alpha-mask
  (that algorithm exists only to fake a CSS backdrop-blur cutout, which
  natively isn't needed).
- **PhotoCaptureSelectionPage** shows capture points as a simple grid of
  tiles rather than pixel-positioned circular buttons with computed
  directional arrows (the web version measures the rendered image via
  `ResizeObserver` to place those — unnecessary once you can just lay out
  widgets natively).
- Claim/policy number and insurer name shown on InspectionDetails/
  DamageReview/VehicleInformation are still static placeholders (`CLM…`,
  `POL…`, "New India Assurance Co. Ltd.") since no backend/claim-lookup
  API is wired up yet in either app — only the owner/vehicle fields the
  user actually enters are threaded through real state.

## Known follow-ups

- Wire a real backend instead of the in-memory `ClaimFlowState` (currently
  local-only, matching the web app's own local-only prototype state).
- If the other five flows are needed, they can reuse almost everything
  under `core/` and most of `features/claim_workshop/presentation/*` —
  only the route prefix and a couple of screens (e.g. no reinspection/
  repair-submission loop for pre-inspection flows) differ per the web app.
