import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_math_fork/flutter_math.dart';

import '../../../../core/constants/app_colors.dart';

class EquationResultCard extends StatefulWidget {
  const EquationResultCard({
    required this.latex,
    required this.onScanAgain,
    this.onEquationChanged,
    required this.onSolve,
    this.solving = false,
    super.key,
  });

  final String latex;
  final VoidCallback onScanAgain;
  final ValueChanged<String>? onEquationChanged;
  final ValueChanged<String> onSolve;
  final bool solving;

  @override
  State<EquationResultCard> createState() => _EquationResultCardState();
}

class _EquationResultCardState extends State<EquationResultCard> {
  late final TextEditingController _controller;
  late String _currentLatex;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _currentLatex = widget.latex;
    _controller = TextEditingController(text: widget.latex);
  }

  @override
  void didUpdateWidget(covariant EquationResultCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.latex != widget.latex) {
      _currentLatex = widget.latex;
      _controller.text = widget.latex;
      _isEditing = false;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _saveEquation() {
    final value = _controller.text.trim();

    if (value.isEmpty) return;

    setState(() {
      _currentLatex = value;
      _isEditing = false;
    });

    widget.onEquationChanged?.call(value);
  }

  Future<void> _copyEquation() async {
    await Clipboard.setData(
      ClipboardData(text: _currentLatex),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Equation copied')),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                size: 19,
              ),
              SizedBox(width: 8),
              Text(
                'Equation recognized',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 19),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.lavender,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: _isEditing
                  ? TextField(
                      controller: _controller,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Enter equation in LaTeX...',
                        border: OutlineInputBorder(),
                      ),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: _MathPreview(latex: _currentLatex),
                    ),
            ),
          ),
          const SizedBox(height: 13),
          const Text(
            'RECOGNIZED LATEX',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 6),
          if (!_isEditing)
            SelectableText(
              _currentLatex,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      if (_isEditing) {
                        _controller.text = _currentLatex;
                        _isEditing = false;
                      } else {
                        _controller.text = _currentLatex;
                        _isEditing = true;
                      }
                    });
                  },
                  icon: Icon(
                    _isEditing ? Icons.close_rounded : Icons.edit_rounded,
                    size: 17,
                  ),
                  label: Text(_isEditing ? 'Cancel' : 'Edit'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isEditing ? _saveEquation : _copyEquation,
                  icon: Icon(
                    _isEditing ? Icons.check_rounded : Icons.copy_rounded,
                    size: 17,
                  ),
                  label: Text(_isEditing ? 'Save' : 'Copy'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed:widget. solving ? null : () => widget.onSolve(_currentLatex),
              icon: widget.solving
                  ? const SizedBox(
                      width: 19,
                      height: 19,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.functions_rounded),
              label: Text(widget.solving ? 'Solving...' : 'Solve equation'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
          const SizedBox(height: 9),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: widget.onScanAgain,
              icon: const Icon(Icons.camera_alt_rounded, size: 18),
              label: const Text('Scan another equation'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'AI recognition may contain mistakes. Review your equation before solving.',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _MathPreview extends StatelessWidget {
  const _MathPreview({required this.latex});

  final String latex;

  @override
  Widget build(BuildContext context) {
    try {
      return Math.tex(
        latex,
        textStyle: const TextStyle(
          fontSize: 25,
          color: AppColors.ink,
        ),
        mathStyle: MathStyle.display,
      );
    } catch (error) {
      return const Text(
        'Unable to render this equation. Please edit it.',
        style: TextStyle(
          fontSize: 13,
          color: Colors.red,
        ),
      );
    }
  }
}
