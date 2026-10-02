import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import '../domain/failures/verification_failure.dart';

/// Downscales and re-encodes photos before upload so each stays well under
/// the backend's 3 MB limit (typically 100–300 KB).
class VerificationImagePreparer {
  const VerificationImagePreparer({
    this.maxLongSide = 1280,
    this.jpegQuality = 75,
  });

  /// Backend per-file limit.
  static const int maxUploadBytes = 3 * 1024 * 1024;

  final int maxLongSide;
  final int jpegQuality;

  /// Returns JPEG bytes for the image at [path]. Heavy work runs in an isolate.
  Future<Uint8List> prepare(String path) async {
    if (!await File(path).exists()) {
      throw const VerificationFailure(
        'A verification photo is no longer available on this device. '
        'Please capture it again.',
      );
    }

    final Uint8List? bytes;
    try {
      bytes = await compute(
        prepareJpegFile,
        PrepareImageRequest(
          path: path,
          maxLongSide: maxLongSide,
          jpegQuality: jpegQuality,
        ),
      );
    } catch (_) {
      throw const VerificationFailure(
        'Unable to prepare a verification photo. Please capture it again.',
      );
    }

    if (bytes == null) {
      throw const VerificationFailure(
        'A verification photo could not be read. Please capture it again.',
      );
    }
    if (bytes.lengthInBytes > maxUploadBytes) {
      throw const VerificationFailure(
        'A verification photo is too large to upload. Please capture it again.',
      );
    }
    return bytes;
  }
}

/// Isolate message for [prepareJpegFile].
class PrepareImageRequest {
  const PrepareImageRequest({
    required this.path,
    required this.maxLongSide,
    required this.jpegQuality,
  });

  final String path;
  final int maxLongSide;
  final int jpegQuality;
}

/// Isolate entry point: decode, apply EXIF orientation, downscale, re-encode.
Uint8List? prepareJpegFile(PrepareImageRequest request) {
  final source = File(request.path).readAsBytesSync();
  return prepareJpegBytes(
    source,
    maxLongSide: request.maxLongSide,
    jpegQuality: request.jpegQuality,
  );
}

/// Pure image transform used by [prepareJpegFile]; null if undecodable.
Uint8List? prepareJpegBytes(
  Uint8List source, {
  int maxLongSide = 1280,
  int jpegQuality = 75,
}) {
  final decoded = img.decodeImage(source);
  if (decoded == null) return null;

  var image = img.bakeOrientation(decoded);
  final longSide = image.width > image.height ? image.width : image.height;
  if (longSide > maxLongSide) {
    image = image.width >= image.height
        ? img.copyResize(
            image,
            width: maxLongSide,
            interpolation: img.Interpolation.average,
          )
        : img.copyResize(
            image,
            height: maxLongSide,
            interpolation: img.Interpolation.average,
          );
  }

  return img.encodeJpg(image, quality: jpegQuality);
}
