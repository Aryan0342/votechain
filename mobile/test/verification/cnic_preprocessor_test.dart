import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:votechain_mobile/features/verification/data/cnic_image_preprocessor.dart';
import 'package:votechain_mobile/features/verification/domain/failures/verification_failure.dart';

Future<XFile> _photo(img.Image image, String name) async {
  final file = File('${Directory.systemTemp.path}/$name');
  await file.writeAsBytes(img.encodeJpg(image, quality: 95));
  return XFile(file.path);
}

void main() {
  const preprocessor = CnicImagePreprocessor();

  test('a sharp photo is processed off the UI isolate and saved', () async {
    // Fine black-and-white stripes: plenty of edges, like printed text.
    final image = img.Image(width: 900, height: 570);
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        final on = ((x ~/ 3) + (y ~/ 3)) % 2 == 0;
        image.setPixelRgb(x, y, on ? 230 : 70, on ? 230 : 70, on ? 230 : 70);
      }
    }

    final result =
        await preprocessor.preprocess(await _photo(image, 'sharp.jpg'));

    expect(await File(result.file.path).exists(), isTrue);
    expect(result.originalWidth, 900);
    expect(result.processedWidth, greaterThan(0));
  });

  test('a flat, blurry photo is refused with a clear message', () async {
    final image = img.Image(width: 900, height: 570);
    img.fill(image, color: img.ColorRgb8(128, 128, 128));

    final flat = await _photo(image, 'flat.jpg');
    await expectLater(
      preprocessor.preprocess(flat),
      throwsA(
        isA<VerificationFailure>().having(
          (e) => e.message,
          'message',
          contains('blurry'),
        ),
      ),
    );
  });

  test('a file that is not a picture is refused', () async {
    final file = File('${Directory.systemTemp.path}/not_a_photo.jpg');
    await file.writeAsString('hello');

    Object? caught;
    try {
      await preprocessor.preprocess(XFile(file.path));
    } catch (error) {
      caught = error;
    }
    expect(caught, isA<VerificationFailure>());
  });
}
