import 'package:get/get.dart';
import '../controllers/company_controller.dart';
import '../controllers/lead_pipeline_controller.dart';

class PipelineBinding extends Bindings {
  @override
  void dependencies() {
    // CompanyController may already be alive from home route; fenix: true
    // ensures it is created if not.
    Get.lazyPut(
      () => CompanyController(
        getCompanies: Get.find(),
        saveCompany: Get.find(),
        getProjects: Get.find(),
        contactRepo: Get.find(),
        auth: Get.find(),
        sync: Get.find(),
      ),
      fenix: true,
    );
    Get.lazyPut(() => LeadPipelineController(Get.find()));
  }
}
