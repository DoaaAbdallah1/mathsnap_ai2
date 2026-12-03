import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../cubit/recognition_cubit.dart';
import '../cubit/recognition_state.dart';
import '../widgets/action_button.dart';
import '../widgets/equation_result_card.dart';
import 'camera_scan_page.dart';
import '../widgets/solve_result_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<RecognitionCubit, RecognitionState>(
          builder: (context, state) {
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 32),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _Header(onHistoryTap: () => _showComingSoon(context)),
                      const SizedBox(height: 34),
                      const _HeroSection(),
                      const SizedBox(height: 26),
                      _UploadPanel(
                        image: state.image,
                        onGallery:
                            context.read<RecognitionCubit>().pickFromGallery,
                        onCamera: () async {
                          final image = await Navigator.of(context).push<File>(
                            MaterialPageRoute(
                              builder: (_) => const CameraScanPage(),
                            ),
                          );

                          if (image != null && context.mounted) {
                            context.read<RecognitionCubit>().setImage(image);
                          }
                        },
                        onClear: context.read<RecognitionCubit>().clear,
                      ),
                      if (state.image != null) ...[
                        const SizedBox(height: 18),
                        _RecognizeButton(
                          loading: state.status == RecognitionStatus.loading,
                          onPressed: context.read<RecognitionCubit>().recognize,
                        ),
                      ],
                      if (state.status == RecognitionStatus.failure &&
                          state.errorMessage != null) ...[
                        const SizedBox(height: 16),
                        _ErrorCard(message: state.errorMessage!),
                      ],
                      if (state.result != null) ...[
                        const SizedBox(height: 24),
                        EquationResultCard(
                          latex: state.result!.latex,
                          solving: state.solveStatus == SolveStatus.loading,
                          onSolve: context.read<RecognitionCubit>().solve,
                          onScanAgain: context.read<RecognitionCubit>().clear,
                        ),
                      ],
                      if (state.solveStatus == SolveStatus.success &&
                          state.solveResult != null) ...[
                        const SizedBox(height: 16),
                        SolveResultCard(result: state.solveResult!),
                      ],
                      if (state.solveStatus == SolveStatus.failure &&
                          state.solveError != null) ...[
                        const SizedBox(height: 16),
                        _ErrorCard(message: state.solveError!),
                      ],
                      const SizedBox(height: 30),
                      const _HowItWorks(),
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Your saved scans are coming soon.')),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onHistoryTap});

  final VoidCallback onHistoryTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF9B7BFF), AppColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.functions_rounded, color: Colors.white),
        ),
        const SizedBox(width: 11),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MathSnap',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            Text(
              'AI MATH RECOGNITION',
              style: TextStyle(
                fontSize: 9,
                letterSpacing: 1.35,
                color: AppColors.muted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const Spacer(),
        IconButton(
          onPressed: onHistoryTap,
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.ink,
          ),
          icon: const Icon(Icons.history_rounded),
          tooltip: 'History',
        ),
      ],
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.violetLight,
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome, size: 14, color: AppColors.primary),
              SizedBox(width: 6),
              Text(
                'YOUR AI MATH COMPANION',
                style: TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Math, meet',
          style: TextStyle(
            fontSize: 38,
            height: 1.08,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.6,
          ),
        ),
        const Text(
          'your smarter side.',
          style: TextStyle(
            fontSize: 38,
            height: 1.08,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.6,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 13),
        const Text(
          'Turn handwritten equations into clean digital math in seconds.',
          style: TextStyle(
            fontSize: 15,
            height: 1.55,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }
}

class _UploadPanel extends StatelessWidget {
  const _UploadPanel({
    required this.image,
    required this.onGallery,
    required this.onCamera,
    required this.onClear,
  });

  final File? image;
  final VoidCallback onGallery;
  final VoidCallback onCamera;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          if (image == null)
            Container(
              height: 188,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.lavender,
                borderRadius: BorderRadius.circular(19),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.18),
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.document_scanner_rounded,
                      color: AppColors.primary,
                      size: 29,
                    ),
                  ),
                  const SizedBox(height: 13),
                  const Text(
                    'Drop your math here',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'A clear photo works best',
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ],
              ),
            )
          else
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(19),
                  child: Image.file(
                    image!,
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: IconButton.filled(
                    onPressed: onClear,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.95),
                      foregroundColor: AppColors.ink,
                    ),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: ActionButton(
                  label: 'Gallery',
                  icon: Icons.photo_library_outlined,
                  onPressed: onGallery,
                  outlined: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ActionButton(
                  label: 'Take photo',
                  icon: Icons.camera_alt_rounded,
                  onPressed: onCamera,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecognizeButton extends StatelessWidget {
  const _RecognizeButton({
    required this.loading,
    required this.onPressed,
  });

  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF9272FF), AppColors.primaryDark],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.25),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: loading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: loading
              ? const SizedBox(
                  width: 23,
                  height: 23,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Colors.white,
                  ),
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.auto_awesome, color: Colors.white, size: 19),
                    SizedBox(width: 9),
                    Text(
                      'Recognize equation',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEEF1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.error, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'How it works',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        const _StepTile(
          number: '01',
          icon: Icons.camera_alt_outlined,
          title: 'Snap your equation',
          subtitle: 'Take a photo or choose one from your gallery.',
        ),
        const _StepTile(
          number: '02',
          icon: Icons.auto_awesome,
          title: 'Let AI read it',
          subtitle: 'Our model recognizes your handwritten math.',
        ),
        const _StepTile(
          number: '03',
          icon: Icons.functions_rounded,
          title: 'Get digital math',
          subtitle: 'See your equation in a clean, readable format.',
        ),
      ],
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.number,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final String number;
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          Text(
            number,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 13),
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: AppColors.violetLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
