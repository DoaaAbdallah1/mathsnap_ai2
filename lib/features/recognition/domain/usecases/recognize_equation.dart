import 'dart:io';

import '../entities/recognition_result.dart';
import '../repositories/recognition_repository.dart';

class RecognizeEquation {
  const RecognizeEquation(this.repository);

  final RecognitionRepository repository;

  Future<RecognitionResult> call(File image) {
    return repository.recognize(image);
  }
}
