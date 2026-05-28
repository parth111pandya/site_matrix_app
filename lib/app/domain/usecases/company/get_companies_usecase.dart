import '../../../data/models/company_model.dart';
import '../../repositories/company_repository.dart';

class GetCompaniesUseCase {
  final CompanyRepository _repository;
  GetCompaniesUseCase(this._repository);

  Future<List<CompanyModel>> call({
    String? userId,
    bool adminView = false,
    String? searchQuery,
    CompanyCategory? category,
    LeadStatus? status,
  }) async {
    if (searchQuery != null && searchQuery.isNotEmpty) {
      return _repository.search(searchQuery);
    }
    if (category != null) {
      return _repository.filterByCategory(category);
    }
    if (status != null) {
      return _repository.filterByStatus(status);
    }
    return _repository.getAll(userId: userId, adminView: adminView);
  }

  Stream<List<CompanyModel>> watch({String? userId, bool adminView = false}) =>
      _repository.watchAll(userId: userId, adminView: adminView);
}
