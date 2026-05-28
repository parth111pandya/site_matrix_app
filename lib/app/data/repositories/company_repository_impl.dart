import 'package:isar/isar.dart';
import '../../domain/repositories/company_repository.dart';
import '../../data/models/company_model.dart';
import '../../services/isar_service.dart';

class CompanyRepositoryImpl implements CompanyRepository {
  final IsarService _isarService;
  Isar get _db => _isarService.isar;

  CompanyRepositoryImpl(this._isarService);

  @override
  Future<List<CompanyModel>> getAll({
    String? userId,
    bool adminView = false,
  }) async {
    var query = _db.companyModels.filter().isDeletedEqualTo(false);
    if (!adminView && userId != null) {
      query = query.createdByUserIdEqualTo(userId)
          .or()
          .assignedToUserIdEqualTo(userId);
    }
    return query.sortByUpdatedAtDesc().findAll();
  }

  @override
  Future<CompanyModel?> getById(int localId) =>
      _db.companyModels.get(localId);

  @override
  Future<CompanyModel?> getByRemoteId(String remoteId) =>
      _db.companyModels.filter().remoteIdEqualTo(remoteId).findFirst();

  @override
  Future<int> save(CompanyModel company) async {
    late int savedId;
    await _db.writeTxn(() async {
      savedId = await _db.companyModels.put(company);
    });
    return savedId;
  }

  @override
  Future<void> softDelete(int localId) async {
    await _db.writeTxn(() async {
      final company = await _db.companyModels.get(localId);
      if (company != null) {
        company.isDeleted = true;
        company.isSynced = false;
        company.updatedAt = DateTime.now();
        await _db.companyModels.put(company);
      }
    });
  }

  @override
  Future<List<CompanyModel>> search(String query) => _db.companyModels
      .filter()
      .isDeletedEqualTo(false)
      .nameContains(query, caseSensitive: false)
      .sortByName()
      .findAll();

  @override
  Future<List<CompanyModel>> filterByCategory(CompanyCategory category) =>
      _db.companyModels
          .filter()
          .isDeletedEqualTo(false)
          .categoryEqualTo(category)
          .sortByUpdatedAtDesc()
          .findAll();

  @override
  Future<List<CompanyModel>> filterByStatus(LeadStatus status) =>
      _db.companyModels
          .filter()
          .isDeletedEqualTo(false)
          .leadStatusEqualTo(status)
          .sortByUpdatedAtDesc()
          .findAll();

  @override
  Stream<List<CompanyModel>> watchAll({
    String? userId,
    bool adminView = false,
  }) {
    return _db.companyModels
        .filter()
        .isDeletedEqualTo(false)
        .sortByUpdatedAtDesc()
        .watch(fireImmediately: true);
  }

  @override
  Future<void> updateLeadStatus(int localId, LeadStatus status) async {
    await _db.writeTxn(() async {
      final company = await _db.companyModels.get(localId);
      if (company != null) {
        company.leadStatus = status;
        company.updatedAt = DateTime.now();
        company.isSynced = false;
        await _db.companyModels.put(company);
      }
    });
  }
}
