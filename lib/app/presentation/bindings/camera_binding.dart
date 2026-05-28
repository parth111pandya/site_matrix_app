import 'package:get/get.dart';
import '../controllers/camera_controller.dart';

class CameraBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CaptureController(
          extractBillboard: Get.find(),
          saveCompany: Get.find(),
          saveProject: Get.find(),
          location: Get.find(),
          auth: Get.find(),
          sync: Get.find(),
        ));
  }
}
