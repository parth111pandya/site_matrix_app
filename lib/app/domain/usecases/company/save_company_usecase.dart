import '../../../data/models/company_model.dart';
import '../../repositories/company_repository.dart';

class SaveCompanyUseCase {
  final CompanyRepository _repository;
  SaveCompanyUseCase(this._repository);

  Future<int> call(CompanyModel company) => _repository.save(company);

  Future<void> updateStatus(int localId, LeadStatus status) =>
      _repository.updateLeadStatus(localId, status);

  Future<void> delete(int localId) => _repository.softDelete(localId);
}
