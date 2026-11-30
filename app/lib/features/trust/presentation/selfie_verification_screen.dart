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

  int _step = 0;
  final List<bool> _done = [false, false, false];
  bool _isProcessingFrame = false;
  bool _recordingVideo = false;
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

  Future<void> _onCameraFrame(CameraImage image) async {
    if (_isProcessingFrame || _recordingVideo || _uploading || _submitted) {
      return;
    }
    if (_step >= _challenges.length) return;
    _isProcessingFrame = true;

    try {
      final input = _toInputImage(image);
      if (input == null) return;
      final faces = await _faceDetector.processImage(input);
      if (faces.isEmpty || !mounted) return;

      final face = faces.first;
      if (_matchesChallenge(face, _challenges[_step])) {
        setState(() {
          _done[_step] = true;
          _step++;
        });
        if (_step >= _challenges.length) {
          unawaited(_recordAndSubmit());
        }
      }
    } catch (_) {
      // Skip malformed frame
    } finally {
      _isProcessingFrame = false;
    }
  }

  Future<void> _recordAndSubmit() async {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) return;
    setState(() => _recordingVideo = true);
    try {
      if (ctrl.value.isStreamingImages) {
        await ctrl.stopImageStream();
      }
      final thumbFile = await ctrl.takePicture();
      final thumbBytes = await thumbFile.readAsBytes();

      await ctrl.startVideoRecording();
      await Future<void>.delayed(const Duration(milliseconds: 2500));
      final videoFile = await ctrl.stopVideoRecording();
      final videoBytes = await videoFile.readAsBytes();

      if (!mounted) return;
      setState(() {
        _recordingVideo = false;
        _uploading = true;
      });

      await ref.read(trustRepositoryProvider).submitSelfieVideo(
            videoBytes: videoBytes,
            thumbnailBytes: thumbBytes,
            challenges: _challenges.map((c) => c.name).toList(),
          );
      if (!mounted) return;
      setState(() {
        _uploading = false;
        _submitted = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _recordingVideo = false;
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
                    'Your selfie video has been saved and submitted. Our team will verify and approve it shortly—your profile will then show as Selfie Verified.',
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
        _step < _challenges.length ? _challenges[_step] : null;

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
                          'Follow the 3 head moves',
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
                    // 3 random challenge status pills with green ticks
                    Row(
                      children: [
                        for (var i = 0; i < _challenges.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: _done[i]
                                    ? CoopleColors.greenBg
                                    : (i == _step
                                        ? CoopleColors.selectedBg
                                        : CoopleColors.surface),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _done[i]
                                      ? CoopleColors.green
                                      : (i == _step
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
                                    size: 16,
                                    color: _done[i]
                                        ? CoopleColors.green
                                        : CoopleColors.text,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      _challenges[i].label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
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
                                        'Saving & submitting selfie video…',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ] else if (_recordingVideo) ...[
                                      const Icon(
                                        Icons.videocam_rounded,
                                        color: CoopleColors.green,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      const Text(
                                        'All 3 matched! Recording short video…',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: CoopleColors.green,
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
