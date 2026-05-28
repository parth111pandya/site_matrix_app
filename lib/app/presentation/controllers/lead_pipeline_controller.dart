import 'package:get/get.dart';
import '../../data/models/company_model.dart';
import 'company_controller.dart';

/// Thin controller that owns drag-and-drop Kanban state.
/// Delegates all persistence to CompanyController.
class LeadPipelineController extends GetxController {
  final CompanyController _companyCtrl;

  LeadPipelineController(this._companyCtrl);

  Map<LeadStatus, List<CompanyModel>> get pipeline => _companyCtrl.pipeline;

  final RxBool isDragging = false.obs;
  final Rx<CompanyModel?> draggingCompany = Rx<CompanyModel?>(null);

  void onDragStart(CompanyModel company) {
    isDragging.value = true;
    draggingCompany.value = company;
  }

  void onDragEnd() {
    isDragging.value = false;
    draggingCompany.value = null;
  }

  Future<void> onDropped(LeadStatus targetStatus) async {
    final company = draggingCompany.value;
    if (company == null || company.leadStatus == targetStatus) {
      onDragEnd();
      return;
    }
    await _companyCtrl.moveToStatus(company, targetStatus);
    onDragEnd();
  }

  List<CompanyModel> companiesForStatus(LeadStatus status) =>
      pipeline[status] ?? [];
}
