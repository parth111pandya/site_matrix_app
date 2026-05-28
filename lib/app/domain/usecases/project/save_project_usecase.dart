import '../../../data/models/project_model.dart';
import '../../repositories/project_repository.dart';

class SaveProjectUseCase {
  final ProjectRepository _repository;
  SaveProjectUseCase(this._repository);

  Future<int> call(ProjectModel project) => _repository.save(project);

  Future<void> updateStatus(int localId, ProjectStatus status) =>
      _repository.updateStatus(localId, status);

  Future<void> toggleHighValue(int localId, bool isHighValue) =>
      _repository.toggleHighValue(localId, isHighValue);

  Future<void> delete(int localId) => _repository.softDelete(localId);
}
