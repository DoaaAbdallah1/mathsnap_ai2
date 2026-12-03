
import '../../domain/entities/solve_result.dart';
import '../../domain/repositories/math_solver_repository.dart';
import '../datasources/math_solver_remote_data_source.dart';

class MathSolverRepositoryImpl implements MathSolverRepository {
  const MathSolverRepositoryImpl(this.remoteDataSource);

  final MathSolverRemoteDataSource remoteDataSource;

  @override
  Future<SolveResult> solve(String latex) async {
    final data = await remoteDataSource.solve(latex);
    return SolveResult(data: data);
  }
}
