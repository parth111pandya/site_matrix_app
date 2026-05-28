import '../../data/models/project_model.dart';

abstract class ProjectRepository {
  Future<List<ProjectModel>> getByCompany(String companyRemoteId);
  Future<ProjectModel?> getById(int localId);
  Future<int> save(ProjectModel project);
  Future<void> softDelete(int localId);
  Stream<List<ProjectModel>> watchByCompany(String companyRemoteId);
  Future<void> updateStatus(int localId, ProjectStatus status);
  Future<void> toggleHighValue(int localId, bool isHighValue);
}
