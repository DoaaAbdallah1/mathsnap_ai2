
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/solve_result.dart';

class SolveResultCard extends StatelessWidget {
  const SolveResultCard({
    required this.result,
    super.key,
  });

  final SolveResult result;

  @override
  Widget build(BuildContext context) {
    final isEquation = result.type == 'equation';
    final latex = result.latexResult;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: AppColors.success,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Solution',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (isEquation)
            _EquationSolutions(result: result)
          else ...[
            if (latex != null && latex.isNotEmpty)
              Center(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Math.tex(
                    latex,
                    mathStyle: MathStyle.display,
                    textStyle: const TextStyle(
                      fontSize: 25,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              )
            else
              SelectableText(result.result.toString()),
            if (result.numericResult != null) ...[
              const SizedBox(height: 14),
              _ResultLine(
                label: 'Numeric result',
                value: result.numericResult!,
              ),
            ],
          ],

          const SizedBox(height: 14),
          Text(
            result.message,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _EquationSolutions extends StatelessWidget {
  const _EquationSolutions({required this.result});

  final SolveResult result;

  @override
  Widget build(BuildContext context) {
    final solutions = result.result;

    if (solutions is! List || solutions.isEmpty) {
      return const Text(
        'No solutions found.',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < solutions.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.lavender,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              (solutions[i] as Map).entries
                  .map((entry) => '${entry.key} = ${entry.value}')
                  .join(', '),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ResultLine extends StatelessWidget {
  const _ResultLine({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.lavender,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 12,
              ),
            ),
          ),
          Flexible(
            child: SelectableText(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
