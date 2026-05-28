import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart' as cam;
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import '../../data/models/company_model.dart';
import '../../data/models/project_model.dart';
import '../../domain/usecases/ai/extract_billboard_usecase.dart';
import '../../domain/usecases/company/save_company_usecase.dart';
import '../../domain/usecases/project/save_project_usecase.dart';
import '../../services/auth_service.dart';
import '../../services/location_service.dart';
import '../../services/sync_service.dart';
import '../../routes/app_routes.dart';

enum CameraState { idle, capturing, extracting, reviewing, saving }

/// GetX controller for the AI capture workflow.
/// Named [CaptureController] to avoid clash with package:camera's CameraController.
class CaptureController extends GetxController {
  final ExtractBillboardUseCase _extractBillboard;
  final SaveCompanyUseCase _saveCompany;
  final SaveProjectUseCase _saveProject;
  final LocationService _location;
  final AuthService _auth;
  final SyncService _sync;
  final _log = Logger();

  CaptureController({
    required ExtractBillboardUseCase extractBillboard,
    required SaveCompanyUseCase saveCompany,
    required SaveProjectUseCase saveProject,
    required LocationService location,
    required AuthService auth,
    required SyncService sync,
  }) : _extractBillboard = extractBillboard,
       _saveCompany = saveCompany,
       _saveProject = saveProject,
       _location = location,
       _auth = auth,
       _sync = sync;

  // ── State ─────────────────────────────────────────────────────────────────

  final Rx<CameraState> state = CameraState.idle.obs;
  final RxString errorMessage = ''.obs;

  // Captured image
  final Rx<File?> capturedImage = Rx<File?>(null);

  // AI-extracted + user-editable fields for review screen
  final Rx<CompanyModel?> draftCompany = Rx<CompanyModel?>(null);
  final Rx<ProjectModel?> draftProject = Rx<ProjectModel?>(null);

  // The actual camera plugin controller — typed with the package alias
  cam.CameraController? cameraPluginController;
  List<cam.CameraDescription> _availableCameras = [];

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  Future<void> onInit() async {
    super.onInit();
    await _initCamera();
  }

  @override
  void onClose() {
    cameraPluginController?.dispose();
    super.onClose();
  }

  // ── Camera init ───────────────────────────────────────────────────────────

  Future<void> _initCamera() async {
    try {
      // availableCameras() is a top-level function from package:camera
      _availableCameras = await cam.availableCameras();
      if (_availableCameras.isEmpty) return;

      cameraPluginController = cam.CameraController(
        _availableCameras.first,
        cam.ResolutionPreset.high,
        enableAudio: false,
      );
      await cameraPluginController!.initialize();
      update(); // notify GetBuilder in CameraView
    } catch (e) {
      _log.e('Camera init error: $e');
      errorMessage.value = 'Camera unavailable: $e';
    }
  }

  // ── Capture → Extract → Review flow ──────────────────────────────────────

  Future<void> captureAndExtract() async {
    if (cameraPluginController == null ||
        !cameraPluginController!.value.isInitialized) {
      return;
    }

    state.value = CameraState.capturing;
    errorMessage.value = '';

    try {
      final xfile = await cameraPluginController!.takePicture();
      capturedImage.value = File(xfile.path);

      // Grab GPS while image is being prepared
      state.value = CameraState.extracting;
      final position = await _location.getCurrentLatLng();
      final lat = position?.latitude ?? 0.0;
      final lng = position?.longitude ?? 0.0;

      final result = await _extractBillboard(
        imageFile: capturedImage.value!,
        latitude: lat,
        longitude: lng,
      );

      draftCompany.value = result.company..createdByUserId = _auth.userId ?? '';
      draftProject.value = result.project..createdByUserId = _auth.userId ?? '';

      state.value = CameraState.reviewing;
      Get.toNamed(AppRoutes.billboardReview);
    } catch (e) {
      _log.e('Capture/extract error: $e');
      errorMessage.value = e.toString();
      state.value = CameraState.idle;
    }
  }

  /// Called from the review screen after the user confirms / edits AI data.
  Future<void> confirmAndSave() async {
    final company = draftCompany.value;
    final project = draftProject.value;
    if (company == null || project == null) return;

    state.value = CameraState.saving;
    try {
      await _saveCompany(company);
      project.companyRemoteId = company.remoteId ?? '';
      project.company.value = company;
      await _saveProject(project);

      unawaited(_sync.triggerManualSync());

      state.value = CameraState.idle;
      Get.offAllNamed(AppRoutes.home);
      Get.snackbar('Saved', '${company.name} added to your leads.');
    } catch (e) {
      _log.e('Save error: $e');
      errorMessage.value = 'Could not save: $e';
      state.value = CameraState.reviewing;
    }
  }

  void resetCapture() {
    capturedImage.value = null;
    draftCompany.value = null;
    draftProject.value = null;
    errorMessage.value = '';
    state.value = CameraState.idle;
  }
}
