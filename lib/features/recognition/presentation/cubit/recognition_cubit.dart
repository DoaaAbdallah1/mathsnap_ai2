
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../domain/usecases/recognize_equation.dart';
import '../../domain/usecases/solve_equation.dart';
import 'recognition_state.dart';

class RecognitionCubit extends Cubit<RecognitionState> {
  RecognitionCubit(
    this._recognizeEquation,
    this._solveEquation,
  ) : super(const RecognitionState());

  final RecognizeEquation _recognizeEquation;
  final SolveEquation _solveEquation;

  final ImagePicker _imagePicker = ImagePicker();

  Future<void> pickFromGallery() async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 92,
        maxWidth: 2200,
      );

      if (picked == null) return;

      setImage(File(picked.path));
    } catch (_) {
      _emitRecognitionError('Could not open the image. Please try again.');
    }
  }

  void setImage(File image) {
    emit(
      RecognitionState(
        status: RecognitionStatus.imageSelected,
        image: image,
      ),
    );
  }

  Future<void> recognize() async {
    final image = state.image;
    if (image == null) return;

    emit(
      state.copyWith(
        status: RecognitionStatus.loading,
        clearError: true,
        clearResult: true,
        solveStatus: SolveStatus.initial,
        clearSolveResult: true,
        clearSolveError: true,
      ),
    );

    try {
      final result = await _recognizeEquation(image);

      emit(
        state.copyWith(
          status: RecognitionStatus.success,
          result: result,
          clearError: true,
        ),
      );
    } on DioException catch (error) {
      final message = error.response?.data is Map
          ? (error.response?.data['detail']?.toString() ??
              'The recognition server returned an error.')
          : 'Could not connect to MathSnap AI. Check the server and network.';

      _emitRecognitionError(message);
    } on FormatException catch (error) {
      _emitRecognitionError(error.message);
    } catch (_) {
      _emitRecognitionError('Something went wrong. Please try again.');
    }
  }

  Future<void> solve(String latex) async {
    final expression = latex.trim();

    if (expression.isEmpty) {
      _emitSolveError('Please enter a mathematical expression.');
      return;
    }

    emit(
      state.copyWith(
        solveStatus: SolveStatus.loading,
        clearSolveResult: true,
        clearSolveError: true,
      ),
    );

    try {
      final result = await _solveEquation(expression);

      emit(
        state.copyWith(
          solveStatus: SolveStatus.success,
          solveResult: result,
          clearSolveError: true,
        ),
      );
    } on DioException catch (error) {
      final message = error.response?.data is Map
          ? (error.response?.data['detail']?.toString() ??
              'The solver returned an error.')
          : 'Could not connect to the math solver. Check the server.';

      _emitSolveError(message);
    } on FormatException catch (error) {
      _emitSolveError(error.message);
    } catch (_) {
      _emitSolveError('Could not solve this expression. Please try again.');
    }
  }

  void clear() {
    emit(const RecognitionState());
  }

  void _emitRecognitionError(String message) {
    emit(
      state.copyWith(
        status: RecognitionStatus.failure,
        errorMessage: message,
      ),
    );
  }

  void _emitSolveError(String message) {
    emit(
      state.copyWith(
        solveStatus: SolveStatus.failure,
        solveError: message,
      ),
    );
  }
}
