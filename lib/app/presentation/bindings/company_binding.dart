import 'package:get/get.dart';
import '../controllers/company_controller.dart';
import '../controllers/map_controller.dart';

class CompanyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => CompanyController(
        getCompanies: Get.find(),
        saveCompany: Get.find(),
        getProjects: Get.find(),
        contactRepo: Get.find(),
        auth: Get.find(),
        sync: Get.find(),
      ),
    );
    Get.lazyPut(
      () => MapController(
        location: Get.find(),
        companyCtrl: Get.find(),
        mapsApiKey: const String.fromEnvironment(
          'GOOGLE_MAPS_API_KEY',
          defaultValue: 'AIzaSyCZUurw97I9ACxtyVcDAymss2-idD5AYTo',
        ),
      ),
    );
  }
}
