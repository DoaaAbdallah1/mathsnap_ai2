
import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

import '../../../../core/constants/app_colors.dart';

class CameraScanPage extends StatefulWidget {
  const CameraScanPage({super.key});

  @override
  State<CameraScanPage> createState() => _CameraScanPageState();
}

class _CameraScanPageState extends State<CameraScanPage> {
  CameraController? _controller;
  bool _initializing = true;
  bool _capturing = false;
  String? _error;

  // The scan frame occupies 88% of preview width and 38% of its height.
  static const double _frameWidth = 0.88;
  static const double _frameHeight = 0.38;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        throw Exception('No camera was found on this device.');
      }

      final backCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        backCamera,
        ResolutionPreset.max,
        enableAudio: false,
      );

      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
        _initializing = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _initializing = false;
        _error = 'Could not open the camera. Please check camera permission.';
      });
    }
  }

  Future<void> _captureImage() async {
    final controller = _controller;

    if (controller == null ||
        !controller.value.isInitialized ||
        _capturing) {
      return;
    }

    setState(() => _capturing = true);

    try {
      final XFile photo = await controller.takePicture();
      final bytes = await photo.readAsBytes();

      final decodedImage = img.decodeImage(bytes);

      if (decodedImage == null) {
        throw Exception('Could not process the captured image.');
      }

      // Crop only the area inside the on-screen scanning frame.
      final cropWidth = (decodedImage.width * _frameWidth).round();
      final cropHeight = (decodedImage.height * _frameHeight).round();

      final cropX = ((decodedImage.width - cropWidth) / 2).round();
      final cropY = ((decodedImage.height - cropHeight) / 2).round();

      final croppedImage = img.copyCrop(
        decodedImage,
        x: cropX,
        y: cropY,
        width: cropWidth,
        height: cropHeight,
      );

      final croppedBytes = Uint8List.fromList(
        img.encodeJpg(croppedImage, quality: 95),
      );

      final outputFile = File(
        '${Directory.systemTemp.path}/mathsnap_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      await outputFile.writeAsBytes(croppedBytes, flush: true);

      if (!mounted) return;

      Navigator.of(context).pop(outputFile);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not capture the equation. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _capturing = false);
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _initializing
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF9B7BFF),
                      ),
                    )
                  : _error != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        )
                      : controller == null
                          ? const SizedBox.shrink()
                          : Center(
                              child: AspectRatio(
                                aspectRatio: controller.value.aspectRatio,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    CameraPreview(controller),
                                    CustomPaint(
                                      painter: _ScanFramePainter(
                                        frameWidth: _frameWidth,
                                        frameHeight: _frameHeight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
            ),
            _buildBottomPanel(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded, color: Colors.white),
          ),
          const Spacer(),
          const Text(
            'Scan equation',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildBottomPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 26),
      decoration: const BoxDecoration(
        color: Color(0xFF15131D),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const Text(
            'Place your equation inside the frame',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Keep the paper flat and make sure the equation is clear.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white60,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 22),
          GestureDetector(
            onTap: _captureImage,
            child: Container(
              width: 70,
              height: 70,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF9B7BFF),
                  shape: BoxShape.circle,
                ),
                child: _capturing
                    ? const Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.camera_alt_rounded,
                        color: Colors.white,
                        size: 27,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanFramePainter extends CustomPainter {
  const _ScanFramePainter({
    required this.frameWidth,
    required this.frameHeight,
  });

  final double frameWidth;
  final double frameHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width * frameWidth;
    final height = size.height * frameHeight;

    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: width,
      height: height,
    );

    // Darken everything outside the scanning frame.
    final overlayPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.48);

    final fullPath = Path()..addRect(Offset.zero & size);
    final framePath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(16)),
      );

    canvas.drawPath(
      Path.combine(PathOperation.difference, fullPath, framePath),
      overlayPaint,
    );

    // Draw the scanning frame.
    final borderPaint = Paint()
      ..color = const Color(0xFFB49AFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(16)),
      borderPaint,
    );

    // Draw corner accents.
    final cornerPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    const cornerLength = 23.0;
    final corners = [
      [rect.topLeft, 1.0, 1.0],
      [rect.topRight, -1.0, 1.0],
      [rect.bottomLeft, 1.0, -1.0],
      [rect.bottomRight, -1.0, -1.0],
    ];

    for (final corner in corners) {
      final point = corner[0] as Offset;
      final dx = corner[1] as double;
      final dy = corner[2] as double;

      canvas.drawLine(
        point,
        point.translate(dx * cornerLength, 0),
        cornerPaint,
      );

      canvas.drawLine(
        point,
        point.translate(0, dy * cornerLength),
        cornerPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ScanFramePainter oldDelegate) {
    return oldDelegate.frameWidth != frameWidth ||
        oldDelegate.frameHeight != frameHeight;
  }
}
