
import '../entities/solve_result.dart';

abstract interface class MathSolverRepository {
  Future<SolveResult> solve(String latex);
}
