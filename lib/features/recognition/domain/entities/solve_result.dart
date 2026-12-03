
import 'package:equatable/equatable.dart';

class SolveResult extends Equatable {
  const SolveResult({required this.data});

  final Map<String, dynamic> data;

  String get type => data['type']?.toString() ?? 'expression';

  String get message =>
      data['message']?.toString() ?? 'Solved successfully.';

  dynamic get result => data['result'];

  String? get latexResult => data['latex_result']?.toString();

  String? get numericResult => data['numeric_result']?.toString();

  @override
  List<Object?> get props => [data];
}
