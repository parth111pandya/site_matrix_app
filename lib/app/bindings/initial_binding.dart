import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../core/network/network_info.dart';
import '../data/datasources/remote/ai_datasource.dart';
import '../data/repositories/company_repository_impl.dart';
import '../data/repositories/project_repository_impl.dart';
import '../data/repositories/contact_repository_impl.dart';
import '../domain/repositories/company_repository.dart';
import '../domain/repositories/project_repository.dart';
import '../domain/repositories/contact_repository.dart';
import '../domain/usecases/company/get_companies_usecase.dart';
import '../domain/usecases/company/save_company_usecase.dart';
import '../domain/usecases/project/get_projects_usecase.dart';
import '../domain/usecases/project/save_project_usecase.dart';
import '../domain/usecases/ai/extract_billboard_usecase.dart';
import '../services/isar_service.dart';
import '../services/auth_service.dart';
import '../services/sync_service.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';

/// Registered once at app boot via GetMaterialApp.initialBinding.
/// Puts all long-lived services and infrastructure singletons into Get.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // ── Core ──────────────────────────────────────────────────────────────
    Get.put(NetworkInfoImpl(Connectivity()), permanent: true);

    // ── Networking ────────────────────────────────────────────────────────
    final dio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 15)));
    Get.put<Dio>(dio, permanent: true);

    // ── Services (GetxService = permanent by default) ─────────────────────
    // IsarService and AuthService are registered lazily here; the async
    // init() calls happen in main.dart before runApp.
    Get.find<IsarService>(); // already registered in main
    Get.find<AuthService>();
    Get.find<SyncService>();
    Get.find<LocationService>();
    Get.find<NotificationService>();

    // ── Repositories ──────────────────────────────────────────────────────
    Get.lazyPut<CompanyRepository>(
      () => CompanyRepositoryImpl(Get.find()),
      fenix: true,
    );
    Get.lazyPut<ProjectRepository>(
      () => ProjectRepositoryImpl(Get.find()),
      fenix: true,
    );
    Get.lazyPut<ContactRepository>(
      () => ContactRepositoryImpl(Get.find()),
      fenix: true,
    );

    // ── AI DataSource ─────────────────────────────────────────────────────
    Get.lazyPut<AiDataSource>(
      () => AiDataSourceImpl(
        Get.find<Dio>(),
        const String.fromEnvironment('AI_BASE_URL', defaultValue: 'https://api.sitematrix.app'),
      ),
      fenix: true,
    );

    // ── Use Cases ─────────────────────────────────────────────────────────
    Get.lazyPut(() => GetCompaniesUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => SaveCompanyUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => GetProjectsUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => SaveProjectUseCase(Get.find()), fenix: true);
    Get.lazyPut(
      () => ExtractBillboardUseCase(Get.find()),
      fenix: true,
    );
  }
}
