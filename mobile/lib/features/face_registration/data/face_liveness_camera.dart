import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show DeviceOrientation;
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import '../domain/failures/face_registration_failure.dart';
import '../domain/liveness/liveness_challenge.dart';
import 'camera_input_image_converter.dart';

/// Front camera + on-device ML Kit face detection for the liveness check.
///
/// Streams frames through ML Kit (skipping frames while a detection is in
/// flight) and reports camera-agnostic [LivenessFrame]s.
class FaceLivenessCamera {
  FaceLivenessCamera({FaceDetector? detector})
      : _detector = detector ??
            FaceDetector(
              options: FaceDetectorOptions(
                enableClassification: true,
                enableTracking: true,
                performanceMode: FaceDetectorMode.accurate,
                minFaceSize: 0.15,
              ),
            );

  final FaceDetector _detector;
  CameraController? _controller;
  CameraDescription? _camera;
  final Stopwatch _clock = Stopwatch();
  bool _analyzing = false;
  bool _busy = false;
  bool _closed = false;

  CameraController? get controller => _controller;

  bool get isInitialized => _controller?.value.isInitialized ?? false;

  bool get _isAndroid => !kIsWeb && Platform.isAndroid;

  /// Opens the front camera. Triggers the OS camera permission prompt.
  Future<void> initialize() async {
    await disposeCamera();

    final List<CameraDescription> cameras;
    try {
      cameras = await availableCameras();
    } on CameraException catch (error) {
      throw _mapCameraException(error);
    }

    final front = cameras
        .where((c) => c.lensDirection == CameraLensDirection.front)
        .firstOrNull;
    if (front == null) {
      throw const FaceCameraFailure(
        FaceCameraFailureKind.unavailable,
        'No front camera was found on this device.',
      );
    }

    final controller = CameraController(
      front,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup:
          _isAndroid ? ImageFormatGroup.nv21 : ImageFormatGroup.bgra8888,
    );

    try {
      await controller.initialize();
    } on CameraException catch (error) {
      await controller.dispose();
      throw _mapCameraException(error);
    }

    if (_closed) {
      await controller.dispose();
      return;
    }

    _camera = front;
    _controller = controller;
  }

  /// Starts streaming frames to ML Kit; [onFrame] receives each analysed frame.
  Future<void> startAnalysis(
    void Function(LivenessFrame frame) onFrame, {
    void Function(Object error)? onError,
  }) async {
    final controller = _controller;
    final camera = _camera;
    if (controller == null ||
        camera == null ||
        !controller.value.isInitialized) {
      return;
    }
    if (controller.value.isStreamingImages) {
      await controller.stopImageStream();
    }

    _busy = false;
    _analyzing = true;
    _clock
      ..reset()
      ..start();

    await controller.startImageStream((image) {
      if (!_analyzing || _busy || _closed) return;
      _busy = true;
      final timestamp = _clock.elapsed;
      _analyze(image, controller, camera, timestamp).then((frame) {
        if (frame != null && _analyzing) onFrame(frame);
      }).catchError((Object error) {
        onError?.call(error);
      }).whenComplete(() => _busy = false);
    });
  }

  Future<LivenessFrame?> _analyze(
    CameraImage image,
    CameraController controller,
    CameraDescription camera,
    Duration timestamp,
  ) async {
    final isFront = camera.lensDirection == CameraLensDirection.front;
    final rotationDegrees = inputRotationDegrees(
      sensorOrientation: camera.sensorOrientation,
      deviceOrientationDegrees:
          deviceOrientationDegrees[controller.value.deviceOrientation] ??
              deviceOrientationDegrees[DeviceOrientation.portraitUp]!,
      isFrontCamera: isFront,
      isAndroid: _isAndroid,
    );

    final input = inputImageFromCameraImage(
      image,
      rotationDegrees: rotationDegrees,
      isAndroid: _isAndroid,
    );
    if (input == null) return null;

    final faces = await _detector.processImage(input);
    final frameSize = uprightFrameSize(
      imageWidth: image.width,
      imageHeight: image.height,
      rotationDegrees: rotationDegrees,
      isAndroid: _isAndroid,
    );

    return LivenessFrame(
      timestamp: timestamp,
      faces: [
        for (final face in faces)
          faceMeasurementFromFace(
            face,
            frameSize: frameSize,
            isFrontCamera: isFront,
          ),
      ],
    );
  }

  /// Stops the frame stream (camera stays open for preview / capture).
  Future<void> stopAnalysis() async {
    _analyzing = false;
    _clock.stop();
    final controller = _controller;
    if (controller != null &&
        controller.value.isInitialized &&
        controller.value.isStreamingImages) {
      await controller.stopImageStream();
    }
  }

  /// Stops analysis and captures a still selfie; returns the file path.
  Future<String> takePicture() async {
    await stopAnalysis();
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      throw const FaceRegistrationFailure(
        'Camera is not ready. Please try again.',
      );
    }
    try {
      final file = await controller.takePicture();
      return file.path;
    } on CameraException {
      throw const FaceRegistrationFailure(
        'Could not capture your selfie. Please try again.',
      );
    }
  }

  /// Releases the camera (detector stays open for reuse).
  Future<void> disposeCamera() async {
    _analyzing = false;
    final controller = _controller;
    _controller = null;
    _camera = null;
    if (controller != null) {
      try {
        if (controller.value.isStreamingImages) {
          await controller.stopImageStream();
        }
      } catch (_) {}
      await controller.dispose();
    }
  }

  /// Releases the camera and ML Kit detector. The instance is unusable after.
  Future<void> close() async {
    _closed = true;
    await disposeCamera();
    await _detector.close();
  }

  static FaceCameraFailure _mapCameraException(CameraException error) {
    final code = error.code;
    if (code.contains('AccessDenied') || code.contains('AccessRestricted')) {
      return const FaceCameraFailure(
        FaceCameraFailureKind.permissionDenied,
        'Camera access is required for the liveness check. Allow camera '
        'access for VoteChain in your device settings, then try again.',
      );
    }
    return FaceCameraFailure(
      FaceCameraFailureKind.failed,
      'Unable to start the camera (${error.description ?? code}).',
    );
  }
}
