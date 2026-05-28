import '../../data/models/company_model.dart';

abstract class CompanyRepository {
  Future<List<CompanyModel>> getAll({String? userId, bool adminView = false});
  Future<CompanyModel?> getById(int localId);
  Future<CompanyModel?> getByRemoteId(String remoteId);
  Future<int> save(CompanyModel company);
  Future<void> softDelete(int localId);
  Future<List<CompanyModel>> search(String query);
  Future<List<CompanyModel>> filterByCategory(CompanyCategory category);
  Future<List<CompanyModel>> filterByStatus(LeadStatus status);
  Stream<List<CompanyModel>> watchAll({String? userId, bool adminView = false});
  Future<void> updateLeadStatus(int localId, LeadStatus status);
}
