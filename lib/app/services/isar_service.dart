import 'package:get/get.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../data/models/company_model.dart';
import '../data/models/project_model.dart';
import '../data/models/contact_model.dart';
import '../data/models/interaction_log_model.dart';
import '../data/models/task_model.dart';

/// Long-lived GetxService that owns the single Isar instance.
/// Obtained anywhere via `Get.find<IsarService>().isar`.
class IsarService extends GetxService {
  late Isar _isar;
  Isar get isar => _isar;

  Future<IsarService> init() async {
    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      [
        CompanyModelSchema,
        ProjectModelSchema,
        ContactModelSchema,
        InteractionLogModelSchema,
        TaskModelSchema,
      ],
      directory: dir.path,
      name: 'site_matrix_db',
    );
    return this;
  }

  @override
  void onClose() {
    _isar.close();
    super.onClose();
  }
}
