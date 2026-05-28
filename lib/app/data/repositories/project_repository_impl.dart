import 'package:isar/isar.dart';
import '../../domain/repositories/project_repository.dart';
import '../../data/models/project_model.dart';
import '../../services/isar_service.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  final IsarService _isarService;
  Isar get _db => _isarService.isar;

  ProjectRepositoryImpl(this._isarService);

  @override
  Future<List<ProjectModel>> getByCompany(String companyRemoteId) =>
      _db.projectModels
          .filter()
          .companyRemoteIdEqualTo(companyRemoteId)
          .isDeletedEqualTo(false)
          .sortByCreatedAtDesc()
          .findAll();

  @override
  Future<ProjectModel?> getById(int localId) =>
      _db.projectModels.get(localId);

  @override
  Future<int> save(ProjectModel project) async {
    late int savedId;
    await _db.writeTxn(() async {
      savedId = await _db.projectModels.put(project);
    });
    return savedId;
  }

  @override
  Future<void> softDelete(int localId) async {
    await _db.writeTxn(() async {
      final project = await _db.projectModels.get(localId);
      if (project != null) {
        project.isDeleted = true;
        project.isSynced = false;
        project.updatedAt = DateTime.now();
        await _db.projectModels.put(project);
      }
    });
  }

  @override
  Stream<List<ProjectModel>> watchByCompany(String companyRemoteId) =>
      _db.projectModels
          .filter()
          .companyRemoteIdEqualTo(companyRemoteId)
          .isDeletedEqualTo(false)
          .watch(fireImmediately: true);

  @override
  Future<void> updateStatus(int localId, ProjectStatus status) async {
    await _db.writeTxn(() async {
      final project = await _db.projectModels.get(localId);
      if (project != null) {
        project.status = status;
        project.updatedAt = DateTime.now();
        project.isSynced = false;
        await _db.projectModels.put(project);
      }
    });
  }

  @override
  Future<void> toggleHighValue(int localId, bool isHighValue) async {
    await _db.writeTxn(() async {
      final project = await _db.projectModels.get(localId);
      if (project != null) {
        project.isHighValue = isHighValue;
        project.updatedAt = DateTime.now();
        project.isSynced = false;
        await _db.projectModels.put(project);
      }
    });
  }
}
