import 'package:get/get.dart';
import '../controllers/company_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CompanyController(
          getCompanies: Get.find(),
          saveCompany: Get.find(),
          getProjects: Get.find(),
          contactRepo: Get.find(),
          auth: Get.find(),
          sync: Get.find(),
        ));
  }
}
