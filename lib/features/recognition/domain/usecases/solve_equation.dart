
import '../entities/solve_result.dart';
import '../repositories/math_solver_repository.dart';

class SolveEquation {
  const SolveEquation(this.repository);

  final MathSolverRepository repository;

  Future<SolveResult> call(String latex) {
    return repository.solve(latex);
  }
}
