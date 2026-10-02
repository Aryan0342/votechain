import 'dart:typed_data';
import 'dart:ui' show Size;

import 'package:camera/camera.dart';
import 'package:flutter/services.dart' show DeviceOrientation;
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import '../domain/liveness/liveness_challenge.dart';

/// Degrees for each [DeviceOrientation], as used by ML Kit rotation maths.
const Map<DeviceOrientation, int> deviceOrientationDegrees = {
  DeviceOrientation.portraitUp: 0,
  DeviceOrientation.landscapeLeft: 90,
  DeviceOrientation.portraitDown: 180,
  DeviceOrientation.landscapeRight: 270,
};

/// Rotation (degrees) ML Kit must apply to make a stream frame upright.
///
/// iOS frames only need the sensor orientation. On Android the device
/// orientation is compensated, mirrored for the front camera.
int inputRotationDegrees({
  required int sensorOrientation,
  required int deviceOrientationDegrees,
  required bool isFrontCamera,
  required bool isAndroid,
}) {
  if (!isAndroid) return sensorOrientation % 360;
  if (isFrontCamera) {
    return (sensorOrientation + deviceOrientationDegrees) % 360;
  }
  return (sensorOrientation - deviceOrientationDegrees + 360) % 360;
}

/// Packs three YUV_420_888 planes into one NV21 buffer (Y then interleaved VU).
Uint8List yuv420ToNv21({
  required int width,
  required int height,
  required Uint8List yBytes,
  required int yRowStride,
  required Uint8List uBytes,
  required Uint8List vBytes,
  required int uvRowStride,
  required int uvPixelStride,
}) {
  final uvWidth = width ~/ 2;
  final uvHeight = height ~/ 2;
  final out = Uint8List(width * height + uvWidth * uvHeight * 2);

  var index = 0;
  for (var row = 0; row < height; row++) {
    final start = row * yRowStride;
    final end = start + width;
    if (end <= yBytes.length) {
      out.setRange(index, index + width, yBytes, start);
    }
    index += width;
  }

  for (var row = 0; row < uvHeight; row++) {
    for (var col = 0; col < uvWidth; col++) {
      final offset = row * uvRowStride + col * uvPixelStride;
      out[index++] = offset < vBytes.length ? vBytes[offset] : 128;
      out[index++] = offset < uBytes.length ? uBytes[offset] : 128;
    }
  }
  return out;
}

/// Converts a live [CameraImage] into an ML Kit [InputImage].
///
/// Supports Android NV21 (single plane) and YUV_420_888 (three planes,
/// repacked to NV21) and iOS BGRA8888. Returns null for unsupported frames.
InputImage? inputImageFromCameraImage(
  CameraImage image, {
  required int rotationDegrees,
  required bool isAndroid,
}) {
  final rotation = InputImageRotationValue.fromRawValue(rotationDegrees);
  if (rotation == null) return null;

  final size = Size(image.width.toDouble(), image.height.toDouble());

  if (isAndroid) {
    Uint8List bytes;
    if (image.planes.length == 1) {
      bytes = image.planes.first.bytes;
    } else if (image.planes.length == 3 &&
        image.format.group == ImageFormatGroup.yuv420) {
      final y = image.planes[0];
      final u = image.planes[1];
      final v = image.planes[2];
      bytes = yuv420ToNv21(
        width: image.width,
        height: image.height,
        yBytes: y.bytes,
        yRowStride: y.bytesPerRow,
        uBytes: u.bytes,
        vBytes: v.bytes,
        uvRowStride: u.bytesPerRow,
        uvPixelStride: u.bytesPerPixel ?? 1,
      );
    } else {
      return null;
    }

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: size,
        rotation: rotation,
        format: InputImageFormat.nv21,
        bytesPerRow: image.width,
      ),
    );
  }

  final raw = image.format.raw;
  if (raw is! int) return null;
  final format = InputImageFormatValue.fromRawValue(raw);
  if (format != InputImageFormat.bgra8888 || image.planes.length != 1) {
    return null;
  }
  final plane = image.planes.first;
  return InputImage.fromBytes(
    bytes: plane.bytes,
    metadata: InputImageMetadata(
      size: size,
      rotation: rotation,
      format: format!,
      bytesPerRow: plane.bytesPerRow,
    ),
  );
}

/// Frame size in the upright coordinate system ML Kit reports boxes in.
Size uprightFrameSize({
  required int imageWidth,
  required int imageHeight,
  required int rotationDegrees,
  required bool isAndroid,
}) {
  final swap = isAndroid && (rotationDegrees == 90 || rotationDegrees == 270);
  return swap
      ? Size(imageHeight.toDouble(), imageWidth.toDouble())
      : Size(imageWidth.toDouble(), imageHeight.toDouble());
}

/// Maps an ML Kit [Face] to a camera-agnostic [FaceMeasurement].
///
/// ML Kit reports a positive Euler Y when the face turns towards the right of
/// the (unmirrored) sensor image, which for the front camera is the user's own
/// left. [isFrontCamera] flips the sign for the rear camera so that positive
/// yaw always means "user turned to their left".
FaceMeasurement faceMeasurementFromFace(
  Face face, {
  required Size frameSize,
  required bool isFrontCamera,
}) {
  final box = face.boundingBox;
  final width = frameSize.width <= 0 ? 1.0 : frameSize.width;
  final height = frameSize.height <= 0 ? 1.0 : frameSize.height;
  final yaw = face.headEulerAngleY;

  return FaceMeasurement(
    centerX: (box.center.dx / width).clamp(0.0, 1.0),
    centerY: (box.center.dy / height).clamp(0.0, 1.0),
    widthFraction: box.width / width,
    leftEyeOpenProbability: face.leftEyeOpenProbability,
    rightEyeOpenProbability: face.rightEyeOpenProbability,
    yawDegrees: yaw == null ? null : (isFrontCamera ? yaw : -yaw),
    trackingId: face.trackingId,
  );
}
