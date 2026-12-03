import 'dart:io';

import '../../domain/entities/recognition_result.dart';
import '../../domain/repositories/recognition_repository.dart';
import '../datasources/recognition_remote_data_source.dart';

class RecognitionRepositoryImpl implements RecognitionRepository {
  const RecognitionRepositoryImpl(this.remoteDataSource);

  final RecognitionRemoteDataSource remoteDataSource;

  @override
  Future<RecognitionResult> recognize(File image) async {
    final latex = await remoteDataSource.predict(image);
    return RecognitionResult(latex: latex);
  }
}
