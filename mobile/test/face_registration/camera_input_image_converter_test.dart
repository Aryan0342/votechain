import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:votechain_mobile/features/face_registration/data/camera_input_image_converter.dart';

void main() {
  group('inputRotationDegrees', () {
    test('iOS uses the sensor orientation as-is', () {
      expect(
        inputRotationDegrees(
          sensorOrientation: 90,
          deviceOrientationDegrees: 0,
          isFrontCamera: true,
          isAndroid: false,
        ),
        90,
      );
    });

    test('Android front camera adds the device orientation', () {
      expect(
        inputRotationDegrees(
          sensorOrientation: 270,
          deviceOrientationDegrees: 0,
          isFrontCamera: true,
          isAndroid: true,
        ),
        270,
      );
      expect(
        inputRotationDegrees(
          sensorOrientation: 270,
          deviceOrientationDegrees: 90,
          isFrontCamera: true,
          isAndroid: true,
        ),
        0,
      );
    });

    test('Android back camera subtracts the device orientation', () {
      expect(
        inputRotationDegrees(
          sensorOrientation: 90,
          deviceOrientationDegrees: 270,
          isFrontCamera: false,
          isAndroid: true,
        ),
        180,
      );
    });
  });

  test('uprightFrameSize swaps width/height for rotated Android frames', () {
    final rotated = uprightFrameSize(
      imageWidth: 640,
      imageHeight: 480,
      rotationDegrees: 270,
      isAndroid: true,
    );
    expect(rotated.width, 480);
    expect(rotated.height, 640);

    final ios = uprightFrameSize(
      imageWidth: 480,
      imageHeight: 640,
      rotationDegrees: 90,
      isAndroid: false,
    );
    expect(ios.width, 480);
  });

  test('yuv420ToNv21 packs Y then interleaved V/U honouring strides', () {
    // 4x2 image, Y row stride 6 (2 bytes padding per row).
    final y = Uint8List.fromList([
      1, 2, 3, 4, 0, 0, //
      5, 6, 7, 8, 0, 0,
    ]);
    // Semi-planar chroma (pixel stride 2): 2x1 chroma samples.
    final u = Uint8List.fromList([10, 0, 11]);
    final v = Uint8List.fromList([20, 0, 21]);

    final nv21 = yuv420ToNv21(
      width: 4,
      height: 2,
      yBytes: y,
      yRowStride: 6,
      uBytes: u,
      vBytes: v,
      uvRowStride: 4,
      uvPixelStride: 2,
    );

    expect(nv21, [1, 2, 3, 4, 5, 6, 7, 8, 20, 10, 21, 11]);
  });
}
