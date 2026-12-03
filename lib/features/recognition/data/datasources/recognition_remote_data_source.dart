
import 'dart:io';

import 'package:dio/dio.dart';

class RecognitionRemoteDataSource {
  RecognitionRemoteDataSource(Dio dio) : _dio = dio;

  final Dio _dio;

  Future<String> predict(File image) async {
    print('========== MATHSNAP DEBUG ==========');
    print('Base URL: ${_dio.options.baseUrl}');
    print('Image path: ${image.path}');
    print('Image exists: ${await image.exists()}');

    try {
      if (!await image.exists()) {
        throw const FileSystemException(
          'Selected image does not exist.',
        );
      }

      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          image.path,
          filename: image.uri.pathSegments.isNotEmpty
              ? image.uri.pathSegments.last
              : 'equation.jpg',
        ),
      });

      print('Sending POST /predict...');
      print('Request URL: ${_dio.options.baseUrl}/predict');

      final response = await _dio.post<Map<String, dynamic>>(
        '/predict',
        data: formData,
      );

      print('Response status: ${response.statusCode}');
      print('Response data: ${response.data}');

      final latex = response.data?['latex']?.toString().trim();

      if (latex == null || latex.isEmpty) {
        throw const FormatException(
          'The AI returned an empty equation.',
        );
      }

      print('Recognized equation: $latex');
      print('========== END DEBUG ==========');

      return latex;
    } on DioException catch (e) {
      print('========== DIO ERROR ==========');
      print('Error type: ${e.type}');
      print('Error message: ${e.message}');
      print('Error details: ${e.error}');
      print('Request URL: ${e.requestOptions.uri}');
      print('Response status: ${e.response?.statusCode}');
      print('Response data: ${e.response?.data}');
      print('========== END ERROR ==========');

      rethrow;
    } catch (e) {
      print('========== OTHER ERROR ==========');
      print('Error: $e');
      print('========== END ERROR ==========');

      rethrow;
    }
  }
}
