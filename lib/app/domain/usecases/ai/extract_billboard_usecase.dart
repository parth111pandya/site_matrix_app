import 'dart:io';
import '../../../data/datasources/remote/ai_datasource.dart';
import '../../../data/models/company_model.dart';
import '../../../data/models/project_model.dart';

class BillboardExtractionResult {
  final CompanyModel company;
  final ProjectModel project;
  const BillboardExtractionResult({required this.company, required this.project});
}

class ExtractBillboardUseCase {
  final AiDataSource _aiDataSource;
  ExtractBillboardUseCase(this._aiDataSource);

  Future<BillboardExtractionResult> call({
    required File imageFile,
    required double latitude,
    required double longitude,
  }) async {
    final extracted = await _aiDataSource.extractFromImage(imageFile);

    final company = CompanyModel.fromAiExtraction(extracted);
    final project = ProjectModel.fromAiExtraction(
      ai: extracted,
      latitude: latitude,
      longitude: longitude,
      imagePath: imageFile.path,
    );

    return BillboardExtractionResult(company: company, project: project);
  }
}
