
import 'package:dio/dio.dart';

class MathSolverRemoteDataSource {
  MathSolverRemoteDataSource(Dio dio) : _dio = dio;

  final Dio _dio;

  Future<Map<String, dynamic>> solve(String latex) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/solve',
      data: {'latex': latex},
    );

    final data = response.data;

    if (data == null || data['success'] != true) {
      throw const FormatException('Could not solve this expression.');
    }

    return data;
  }
}
