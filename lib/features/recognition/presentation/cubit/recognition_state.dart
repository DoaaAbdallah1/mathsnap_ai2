
import 'dart:io';

import 'package:equatable/equatable.dart';

import '../../domain/entities/recognition_result.dart';
import '../../domain/entities/solve_result.dart';

enum RecognitionStatus {
  initial,
  imageSelected,
  loading,
  success,
  failure,
}

enum SolveStatus {
  initial,
  loading,
  success,
  failure,
}

class RecognitionState extends Equatable {
  const RecognitionState({
    this.status = RecognitionStatus.initial,
    this.image,
    this.result,
    this.errorMessage,
    this.solveStatus = SolveStatus.initial,
    this.solveResult,
    this.solveError,
  });

  final RecognitionStatus status;
  final File? image;
  final RecognitionResult? result;
  final String? errorMessage;

  final SolveStatus solveStatus;
  final SolveResult? solveResult;
  final String? solveError;

  RecognitionState copyWith({
    RecognitionStatus? status,
    File? image,
    RecognitionResult? result,
    String? errorMessage,
    SolveStatus? solveStatus,
    SolveResult? solveResult,
    String? solveError,
    bool clearImage = false,
    bool clearResult = false,
    bool clearError = false,
    bool clearSolveResult = false,
    bool clearSolveError = false,
  }) {
    return RecognitionState(
      status: status ?? this.status,
      image: clearImage ? null : image ?? this.image,
      result: clearResult ? null : result ?? this.result,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      solveStatus: solveStatus ?? this.solveStatus,
      solveResult:
          clearSolveResult ? null : solveResult ?? this.solveResult,
      solveError: clearSolveError ? null : solveError ?? this.solveError,
    );
  }

  @override
  List<Object?> get props => [
        status,
        image?.path,
        result,
        errorMessage,
        solveStatus,
        solveResult,
        solveError,
      ];
}
