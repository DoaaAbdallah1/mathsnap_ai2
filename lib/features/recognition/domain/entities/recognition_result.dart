import 'package:equatable/equatable.dart';

class RecognitionResult extends Equatable {
  const RecognitionResult({required this.latex});

  final String latex;

  @override
  List<Object?> get props => [latex];
}
