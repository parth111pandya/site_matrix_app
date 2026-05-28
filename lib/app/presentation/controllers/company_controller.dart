import 'dart:async';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:logger/logger.dart';
import '../../data/models/company_model.dart';
import '../../data/models/project_model.dart';
import '../../data/models/contact_model.dart';
import '../../domain/usecases/company/get_companies_usecase.dart';
import '../../domain/usecases/company/save_company_usecase.dart';
import '../../domain/usecases/project/get_projects_usecase.dart';
import '../../domain/repositories/contact_repository.dart';
import '../../services/auth_service.dart';
import '../../services/location_service.dart';
import '../../services/sync_service.dart';
import '../../routes/app_routes.dart';

/// ──────────────────────────────────────────────────────────────────────────
/// CompanyController
///
/// Responsibilities:
///  • Own the reactive company list (with category / status / search filters)
///  • Load and expose per-company projects and contacts for detail screens
///  • Derive map route coordinates for the selected company
///  • Update lead pipeline status (Kanban moves)
///  • Delegate persistence to use cases; trigger sync via SyncService
/// ──────────────────────────────────────────────────────────────────────────
class CompanyController extends GetxController {
  // ── Dependencies (injected via binding) ───────────────────────────────────
  final GetCompaniesUseCase _getCompanies;
  final SaveCompanyUseCase _saveCompany;
  final GetProjectsUseCase _getProjects;
  final ContactRepository _contactRepo;
  final AuthService _auth;
  final SyncService _sync;
  final _log = Logger();

  CompanyController({
    required GetCompaniesUseCase getCompanies,
    required SaveCompanyUseCase saveCompany,
    required GetProjectsUseCase getProjects,
    required ContactRepository contactRepo,
    required AuthService auth,
    required SyncService sync,
  })  : _getCompanies = getCompanies,
        _saveCompany = saveCompany,
        _getProjects = getProjects,
        _contactRepo = contactRepo,
        _auth = auth,
        _sync = sync;

  // ── Observable state ──────────────────────────────────────────────────────

  final RxList<CompanyModel> companies = <CompanyModel>[].obs;
  final RxList<CompanyModel> filteredCompanies = <CompanyModel>[].obs;

  // Detail-screen state
  final Rx<CompanyModel?> selectedCompany = Rx<CompanyModel?>(null);
  final RxList<ProjectModel> companyProjects = <ProjectModel>[].obs;
  final RxList<ContactModel> companyContacts = <ContactModel>[].obs;

  // Map route state
  final RxList<LatLng> routeCoordinates = <LatLng>[].obs;
  final RxSet<Marker> mapMarkers = <Marker>{}.obs;

  // Kanban / pipeline: companies grouped by LeadStatus
  final RxMap<LeadStatus, List<CompanyModel>> pipeline =
      <LeadStatus, List<CompanyModel>>{}.obs;

  // UI state
  final RxBool isLoading = false.obs;
  final RxBool isDetailLoading = false.obs;
  final RxBool isRouteLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // Filters
  final Rx<CompanyCategory?> activeCategory = Rx<CompanyCategory?>(null);
  final Rx<LeadStatus?> activeStatus = Rx<LeadStatus?>(null);
  final RxString searchQuery = ''.obs;

  StreamSubscription? _companiesWatchSub;
  Timer? _searchDebounce;

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    _startWatching();
    // Reactive search — debounced 300 ms
    debounce(
      searchQuery,
      (_) => _applyFilters(),
      time: const Duration(milliseconds: 300),
    );
  }

  @override
  void onClose() {
    _companiesWatchSub?.cancel();
    _searchDebounce?.cancel();
    super.onClose();
  }

  // ── Watch (reactive) ──────────────────────────────────────────────────────

  void _startWatching() {
    _companiesWatchSub = _getCompanies
        .watch(
          userId: _auth.userId,
          adminView: _auth.isAdmin,
        )
        .listen(
          (data) {
            companies.assignAll(data);
            _applyFilters();
            _rebuildPipeline();
          },
          onError: (e) => _setError('Failed to load companies: $e'),
        );
  }

  // ── Filter / Search ───────────────────────────────────────────────────────

  void setSearchQuery(String query) => searchQuery.value = query;

  void setCategoryFilter(CompanyCategory? category) {
    activeCategory.value = category;
    _applyFilters();
  }

  void setStatusFilter(LeadStatus? status) {
    activeStatus.value = status;
    _applyFilters();
  }

  void clearFilters() {
    activeCategory.value = null;
    activeStatus.value = null;
    searchQuery.value = '';
    filteredCompanies.assignAll(companies);
  }

  void _applyFilters() {
    var result = companies.toList();

    if (searchQuery.value.isNotEmpty) {
      final q = searchQuery.value.toLowerCase();
      result = result
          .where((c) =>
              c.name.toLowerCase().contains(q) ||
              (c.phone?.contains(q) ?? false) ||
              (c.email?.toLowerCase().contains(q) ?? false))
          .toList();
    }

    if (activeCategory.value != null) {
      result = result
          .where((c) => c.category == activeCategory.value)
          .toList();
    }

    if (activeStatus.value != null) {
      result = result
          .where((c) => c.leadStatus == activeStatus.value)
          .toList();
    }

    filteredCompanies.assignAll(result);
  }

  // ── Pipeline (Kanban) ─────────────────────────────────────────────────────

  void _rebuildPipeline() {
    final map = <LeadStatus, List<CompanyModel>>{};
    for (final status in LeadStatus.values) {
      map[status] = companies.where((c) => c.leadStatus == status).toList();
    }
    pipeline.assignAll(map);
  }

  Future<void> moveToStatus(CompanyModel company, LeadStatus newStatus) async {
    try {
      await _saveCompany.updateStatus(company.id, newStatus);
      // Isar watcher will re-trigger _rebuildPipeline via stream
      unawaited(_sync.triggerManualSync());
    } catch (e) {
      _setError('Could not update status: $e');
    }
  }

  // ── Detail screen ─────────────────────────────────────────────────────────

  Future<void> selectCompany(CompanyModel company) async {
    selectedCompany.value = company;
    isDetailLoading.value = true;
    errorMessage.value = '';

    try {
      await Future.wait([
        _loadProjects(company.remoteId ?? ''),
        _loadContacts(company.remoteId ?? ''),
      ]);
    } catch (e) {
      _setError('Could not load company details: $e');
    } finally {
      isDetailLoading.value = false;
    }
  }

  Future<void> _loadProjects(String companyRemoteId) async {
    final projects = await _getProjects.byCompany(companyRemoteId);
    companyProjects.assignAll(projects);
    // Push high-value projects to LocationService for geofencing
    Get.find<LocationService>().updateGeofenceProjects(projects);
  }

  Future<void> _loadContacts(String companyRemoteId) async {
    final contacts = await _contactRepo.getByCompany(companyRemoteId);
    companyContacts.assignAll(contacts);
  }

  // ── Map route ─────────────────────────────────────────────────────────────

  /// Fetches route coordinates for the selected company's active projects
  /// and builds Markers.  Called by MapController or directly from map view.
  Future<void> loadRouteForSelectedCompany() async {
    final company = selectedCompany.value;
    if (company?.remoteId == null) return;

    isRouteLoading.value = true;
    try {
      final coords = await _getProjects
          .getRouteCoordinates(company!.remoteId!);
      routeCoordinates.assignAll(coords);
      _buildMarkers(companyProjects);
    } catch (e) {
      _setError('Could not load route: $e');
    } finally {
      isRouteLoading.value = false;
    }
  }

  void _buildMarkers(List<ProjectModel> projects) {
    final markers = projects
        .where((p) => p.status == ProjectStatus.active)
        .map(
          (p) => Marker(
            markerId: MarkerId('project_${p.id}'),
            position: LatLng(p.latitude, p.longitude),
            infoWindow: InfoWindow(
              title: p.name,
              snippet: p.address,
            ),
            icon: p.isHighValue
                ? BitmapDescriptor.defaultMarkerWithHue(
                    BitmapDescriptor.hueOrange)
                : BitmapDescriptor.defaultMarkerWithHue(
                    BitmapDescriptor.hueAzure),
            onTap: () => _onMarkerTapped(p),
          ),
        )
        .toSet();
    mapMarkers.assignAll(markers);
  }

  void _onMarkerTapped(ProjectModel project) {
    Get.toNamed(AppRoutes.projectDetail, arguments: project);
  }

  // ── CRUD ──────────────────────────────────────────────────────────────────

  Future<void> saveCompany(CompanyModel company) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final stamped = company.copyWith()
        ..createdByUserId = _auth.userId ?? ''
        ..updatedAt = DateTime.now()
        ..isSynced = false;
      await _saveCompany(stamped);
      unawaited(_sync.triggerManualSync());
      Get.back();
      Get.snackbar('Saved', '${company.name} has been saved.');
    } catch (e) {
      _setError('Could not save company: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteCompany(CompanyModel company) async {
    try {
      await _saveCompany.delete(company.id);
      unawaited(_sync.triggerManualSync());
      Get.snackbar('Deleted', '${company.name} removed.');
    } catch (e) {
      _setError('Could not delete: $e');
    }
  }

  // ── Navigation helpers ────────────────────────────────────────────────────

  void goToAddCompany() => Get.toNamed(AppRoutes.companyForm);

  void goToCompanyDetail(CompanyModel company) {
    selectCompany(company);
    Get.toNamed(AppRoutes.companyDetail, arguments: company);
  }

  void goToCompanyMap(CompanyModel company) {
    selectCompany(company).then((_) => loadRouteForSelectedCompany());
    Get.toNamed(AppRoutes.companyMap, arguments: company);
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  void _setError(String msg) {
    _log.e(msg);
    errorMessage.value = msg;
  }
}
