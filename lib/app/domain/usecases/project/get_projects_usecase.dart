import '../../../data/models/project_model.dart';
import '../../repositories/project_repository.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class GetProjectsUseCase {
  final ProjectRepository _repository;
  GetProjectsUseCase(this._repository);

  Future<List<ProjectModel>> byCompany(String companyRemoteId) =>
      _repository.getByCompany(companyRemoteId);

  Stream<List<ProjectModel>> watchByCompany(String companyRemoteId) =>
      _repository.watchByCompany(companyRemoteId);

  /// Extracts active project LatLng points for map polyline drawing
  Future<List<LatLng>> getRouteCoordinates(String companyRemoteId) async {
    final projects = await _repository.getByCompany(companyRemoteId);
    return projects
        .where((p) => p.status == ProjectStatus.active)
        .map((p) => LatLng(p.latitude, p.longitude))
        .toList();
  }
}
