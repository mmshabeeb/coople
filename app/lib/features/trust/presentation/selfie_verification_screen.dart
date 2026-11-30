import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import '../../../core/supabase/error_formatter.dart';
import '../../../core/theme/coople_theme.dart';
import '../../../core/widgets/coople_widgets.dart';
import '../data/trust_repository.dart';

enum HeadChallenge {
  left('Turn left', Icons.arrow_back_rounded),
  right('Turn right', Icons.arrow_forward_rounded),
  up('Look up', Icons.arrow_upward_rounded),
  down('Look down', Icons.arrow_downward_rounded);

  const HeadChallenge(this.label, this.icon);
  final String label;
  final IconData icon;
}

class SelfieVerificationScreen extends ConsumerStatefulWidget {
  const SelfieVerificationScreen({super.key});

  @override
  ConsumerState<SelfieVerificationScreen> createState() =>
      _SelfieVerificationScreenState();
}

class _SelfieVerificationScreenState
    extends ConsumerState<SelfieVerificationScreen> {
  CameraController? _controller;
  CameraDescription? _frontCamera;
  late final FaceDetector _faceDetector;
  late final List<HeadChallenge> _challenges;

  bool _straightCaptured = false;
  int _step = 0;
  final List<bool> _done = [false, false, false];
  final List<Uint8List> _capturedImages = [];
  final List<String> _capturedLabels = [];

  bool _isProcessingFrame = false;
  bool _capturingShot = false;
  bool _uploading = false;
  bool _submitted = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final all = List<HeadChallenge>.from(HeadChallenge.values)..shuffle(Random());
    _challenges = all.take(3).toList();
    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        performanceMode: FaceDetectorMode.fast,
      ),
    );
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      final front = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      _frontCamera = front;
      final ctrl = CameraController(
        front,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );
      await ctrl.initialize();
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      _controller = ctrl;
      await ctrl.startImageStream(_onCameraFrame);
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) {
        setState(() => _error = formatAppError(e));
      }
    }
  }

  InputImage? _toInputImage(CameraImage image) {
    final cam = _frontCamera;
    if (cam == null) return null;
    final rotation =
        InputImageRotationValue.fromRawValue(cam.sensorOrientation) ??
            InputImageRotation.rotation270deg;
    final format = InputImageFormatValue.fromRawValue(image.format.raw) ??
        (Platform.isAndroid
            ? InputImageFormat.nv21
            : InputImageFormat.bgra8888);

    final WriteBuffer allBytes = WriteBuffer();
    for (final plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  bool _isStraight(Face face) {
    final yaw = (face.headEulerAngleY ?? 0).abs();
    final pitch = (face.headEulerAngleX ?? 0).abs();
    return yaw < 10 && pitch < 10;
  }

  bool _matchesChallenge(Face face, HeadChallenge challenge) {
    final yaw = face.headEulerAngleY ?? 0;
    final pitch = face.headEulerAngleX ?? 0;
    return switch (challenge) {
      HeadChallenge.left => yaw > 15,
      HeadChallenge.right => yaw < -15,
      HeadChallenge.up => pitch > 12,
      HeadChallenge.down => pitch < -12,
    };
  }

  Future<void> _captureStepPhoto(String label, {required bool isLast}) async {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) return;
    _capturingShot = true;
    try {
      if (ctrl.value.isStreamingImages) {
        await ctrl.stopImageStream();
      }
      final shot = await ctrl.takePicture();
      final bytes = await shot.readAsBytes();
      _capturedImages.add(bytes);
      _capturedLabels.add(label);

      if (isLast) {
        await _uploadAll();
      } else if (mounted && ctrl.value.isInitialized) {
        await ctrl.startImageStream(_onCameraFrame);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = formatAppError(e));
      }
    } finally {
      _capturingShot = false;
    }
  }

  Future<void> _onCameraFrame(CameraImage image) async {
    if (_isProcessingFrame ||
        _capturingShot ||
        _uploading ||
        _submitted) {
      return;
    }
    _isProcessingFrame = true;

    try {
      final input = _toInputImage(image);
      if (input == null) return;
      final faces = await _faceDetector.processImage(input);
      if (faces.isEmpty || !mounted) return;

      final face = faces.first;

      if (!_straightCaptured) {
        if (_isStraight(face)) {
          setState(() => _straightCaptured = true);
          await _captureStepPhoto('straight', isLast: false);
        }
        return;
      }

      if (_step < _challenges.length &&
          _matchesChallenge(face, _challenges[_step])) {
        final matchedChallenge = _challenges[_step];
        final isLast = _step == _challenges.length - 1;
        setState(() {
          _done[_step] = true;
          _step++;
        });
        await _captureStepPhoto(matchedChallenge.name, isLast: isLast);
      }
    } catch (_) {
      // Skip malformed frame
    } finally {
      _isProcessingFrame = false;
    }
  }

  Future<void> _uploadAll() async {
    if (!mounted) return;
    setState(() => _uploading = true);
    try {
      await ref.read(trustRepositoryProvider).submitSelfieBatch(
            images: _capturedImages,
            labels: _capturedLabels,
          );
      if (!mounted) return;
      setState(() {
        _uploading = false;
        _submitted = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _uploading = false;
        _error = formatAppError(e);
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _faceDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_submitted) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: const BoxDecoration(
                      color: CoopleColors.greenBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.verified_user_rounded,
                      size: 40,
                      color: CoopleColors.green,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Selfie verification processing',
                    style: theme.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'All 4 verification photos have been submitted. Our team will verify and approve them shortly—your profile will then show as Selfie Verified.',
                    style: TextStyle(
                      fontSize: 14,
                      color: CoopleColors.subtext,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  CooplePrimaryButton(
                    key: const Key('selfie_done_btn'),
                    label: 'Back to profile',
                    onPressed: () =>
                        context.canPop() ? context.pop(true) : context.go('/profile'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final currentChallenge =
        _straightCaptured && _step < _challenges.length
            ? _challenges[_step]
            : null;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  CoopleBackButton(
                    size: 44,
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/profile'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'LIVE SELFIE CHECK',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: CoopleColors.peach,
                            letterSpacing: 0.4,
                          ),
                        ),
                        Text(
                          'Straight + 3 head moves',
                          style: theme.textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: _straightCaptured
                                  ? CoopleColors.greenBg
                                  : CoopleColors.selectedBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _straightCaptured
                                    ? CoopleColors.green
                                    : CoopleColors.pink,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _straightCaptured
                                      ? Icons.check_circle_rounded
                                      : Icons.face_rounded,
                                  size: 15,
                                  color: _straightCaptured
                                      ? CoopleColors.green
                                      : CoopleColors.text,
                                ),
                                const SizedBox(width: 3),
                                const Flexible(
                                  child: Text(
                                    'Straight',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        for (var i = 0; i < _challenges.length; i++) ...[
                          const SizedBox(width: 6),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: _done[i]
                                    ? CoopleColors.greenBg
                                    : (_straightCaptured && i == _step
                                        ? CoopleColors.selectedBg
                                        : CoopleColors.surface),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _done[i]
                                      ? CoopleColors.green
                                      : (_straightCaptured && i == _step
                                          ? CoopleColors.pink
                                          : CoopleColors.border),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _done[i]
                                        ? Icons.check_circle_rounded
                                        : _challenges[i].icon,
                                    size: 15,
                                    color: _done[i]
                                        ? CoopleColors.green
                                        : CoopleColors.text,
                                  ),
                                  const SizedBox(width: 3),
                                  Flexible(
                                    child: Text(
                                      _challenges[i].label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: _done[i]
                                            ? CoopleColors.green
                                            : CoopleColors.text,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (_controller != null &&
                                _controller!.value.isInitialized)
                              CameraPreview(_controller!)
                            else
                              Container(
                                color: CoopleColors.surface,
                                alignment: Alignment.center,
                                child: const CircularProgressIndicator(
                                  color: CoopleColors.pink,
                                ),
                              ),
                            Center(
                              child: Container(
                                width: 220,
                                height: 280,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(140),
                                  border: Border.all(
                                    color: _step >= _challenges.length
                                        ? CoopleColors.green
                                        : CoopleColors.pink,
                                    width: 3,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 16,
                              right: 16,
                              bottom: 16,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xCC141118),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (_uploading) ...[
                                      const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: CoopleColors.pink,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      const Text(
                                        'Uploading 4 verification photos…',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ] else if (!_straightCaptured) ...[
                                      const Icon(
                                        Icons.face_rounded,
                                        color: CoopleColors.peach,
                                        size: 22,
                                      ),
                                      const SizedBox(width: 8),
                                      const Text(
                                        'Look straight at the camera',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ] else if (currentChallenge != null) ...[
                                      Icon(
                                        currentChallenge.icon,
                                        color: CoopleColors.peach,
                                        size: 22,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Step ${_step + 1}/3: ${currentChallenge.label}',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      CoopleErrorBanner(message: _error!),
                    ],
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
