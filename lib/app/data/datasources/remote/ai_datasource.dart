import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../../../core/errors/exceptions.dart';

/// Sends a billboard image to the AI pipeline and returns structured JSON.
/// The backend receives the image, runs Vision OCR, then calls an LLM
/// (Gemini Flash / GPT-4o-mini) to produce a structured response.
abstract class AiDataSource {
  Future<Map<String, dynamic>> extractFromImage(File imageFile);
}

class AiDataSourceImpl implements AiDataSource {
  final Dio _dio;
  final String _baseUrl;
  final _log = Logger();

  AiDataSourceImpl(this._dio, this._baseUrl);

  @override
  Future<Map<String, dynamic>> extractFromImage(File imageFile) async {
    try {
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          imageFile.path,
          filename: 'billboard.jpg',
        ),
      });

      final response = await _dio.post(
        '$_baseUrl/api/v1/extract-billboard',
        data: formData,
        options: Options(
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        // Response shape the backend/LLM must return:
        // {
        //   "company_name": "...",
        //   "category": "construction|engineering|interior",
        //   "phone": "...",
        //   "email": "...",
        //   "website": "...",
        //   "project_name": "...",
        //   "address": "...",
        //   "description": "..."
        // }
        if (data is String) return json.decode(data) as Map<String, dynamic>;
        return data as Map<String, dynamic>;
      }

      throw AiExtractionException('Unexpected status: ${response.statusCode}');
    } on DioException catch (e) {
      // Network/host unreachable — return empty map so the review screen
      // still opens and the user can fill in data manually.
      _log.w('AI extraction unavailable (${e.type.name}), proceeding with empty draft');
      return {};
    } catch (e) {
      _log.w('AI extraction error, proceeding with empty draft: $e');
      return {};
    }
  }
}
