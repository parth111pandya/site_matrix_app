import 'package:get/get.dart';
import '../presentation/bindings/home_binding.dart';
import '../presentation/bindings/company_binding.dart';
import '../presentation/bindings/camera_binding.dart';
import '../presentation/bindings/pipeline_binding.dart';
import '../presentation/views/auth/login_view.dart';
import '../presentation/views/companies/company_list_view.dart';
import '../presentation/views/home/home_view.dart';
import '../presentation/views/companies/company_detail_view.dart';
import '../presentation/views/companies/company_form_view.dart';
import '../presentation/views/map/company_map_view.dart';
import '../presentation/views/camera/camera_view.dart';
import '../presentation/views/camera/billboard_review_view.dart';
import '../presentation/views/leads/lead_pipeline_view.dart';
import '../presentation/views/settings/settings_view.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static const initial = AppRoutes.home;

  static final routes = [
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.companyList,
      page: () => const CompanyListView(),
      binding: CompanyBinding(),
    ),
    GetPage(
      name: AppRoutes.companyDetail,
      page: () => const CompanyDetailView(),
      binding: CompanyBinding(),
    ),
    GetPage(
      name: AppRoutes.companyForm,
      page: () => const CompanyFormView(),
      binding: CompanyBinding(),
    ),
    GetPage(
      name: AppRoutes.companyMap,
      page: () => const CompanyMapView(),
      binding: CompanyBinding(),
    ),
    GetPage(
      name: AppRoutes.camera,
      page: () => const CameraView(),
      binding: CameraBinding(),
    ),
    GetPage(
      name: AppRoutes.billboardReview,
      page: () => const BillboardReviewView(),
      binding: CameraBinding(),
    ),
    GetPage(
      name: AppRoutes.pipeline,
      page: () => const LeadPipelineView(),
      binding: PipelineBinding(),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
    ),
  ];
}
