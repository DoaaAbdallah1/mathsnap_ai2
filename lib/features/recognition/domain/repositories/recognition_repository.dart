import 'dart:io';

import '../entities/recognition_result.dart';

abstract interface class RecognitionRepository {
  Future<RecognitionResult> recognize(File image);
}
