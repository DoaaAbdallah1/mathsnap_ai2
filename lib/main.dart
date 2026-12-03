
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';

import 'features/recognition/data/datasources/recognition_remote_data_source.dart';
import 'features/recognition/data/datasources/math_solver_remote_data_source.dart';

import 'features/recognition/data/repositories/recognition_repository_impl.dart';
import 'features/recognition/data/repositories/math_solver_repository_impl.dart';

import 'features/recognition/domain/usecases/recognize_equation.dart';
import 'features/recognition/domain/usecases/solve_equation.dart';

import 'features/recognition/presentation/cubit/recognition_cubit.dart';
import 'features/recognition/presentation/pages/home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Configure the shared API connection.
  final dio = Dio(
    BaseOptions(
      baseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: '',
      ),
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 90),
      sendTimeout: const Duration(seconds: 60),
      headers: {'Accept': 'application/json'},
    ),
  );

  // Recognition dependencies.
  final recognitionDataSource = RecognitionRemoteDataSource(dio);
  final recognitionRepository =
      RecognitionRepositoryImpl(recognitionDataSource);
  final recognizeEquation = RecognizeEquation(recognitionRepository);

  // Math solver dependencies.
  final solverDataSource = MathSolverRemoteDataSource(dio);
  final solverRepository = MathSolverRepositoryImpl(solverDataSource);
  final solveEquation = SolveEquation(solverRepository);

  runApp(
    BlocProvider(
      create: (_) => RecognitionCubit(
        recognizeEquation,
        solveEquation,
      ),
      child: const MathSnapApp(),
    ),
  );
}

class MathSnapApp extends StatelessWidget {
  const MathSnapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MathSnap AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const HomePage(),
    );
  }
}
