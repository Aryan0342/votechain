import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:votechain_mobile/core/constants/api_endpoints.dart';
import 'package:votechain_mobile/features/verification/data/verification_image_preparer.dart';
import 'package:votechain_mobile/features/verification/data/verification_remote_data_source.dart';
import 'package:votechain_mobile/features/verification/data/verification_repository_impl.dart';
import 'package:votechain_mobile/features/verification/domain/entities/verification_documents.dart';
import 'package:votechain_mobile/features/verification/domain/entities/verification_status_result.dart';
import 'package:votechain_mobile/features/verification/domain/failures/verification_failure.dart';

class _RecordedRequest {
  _RecordedRequest(this.options, this.body);

  final RequestOptions options;
  final Uint8List body;

  String get bodyText => latin1.decode(body);
}

/// Records requests and replies with canned JSON envelopes.
class _FakeAdapter implements HttpClientAdapter {
  final requests = <_RecordedRequest>[];
  final Map<String, (int, Map<String, dynamic>)> responses = {};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final chunks = <int>[];
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        chunks.addAll(chunk);
      }
    }
    requests.add(_RecordedRequest(options, Uint8List.fromList(chunks)));

    final (status, body) = responses['${options.method} ${options.path}'] ??
        (404, {'success': false, 'message': 'Not found'});
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _documentsEnvelope({bool selfie = true}) => {
      'success': true,
      'message': 'Documents uploaded',
      'data': {
        'documents': {
          'cnicFront': {'size': 120000, 'uploadedAt': '2026-10-01T10:00:00Z'},
          'cnicBack': {'size': 110000, 'uploadedAt': '2026-10-01T10:00:00Z'},
          'selfie': selfie
              ? {'size': 90000, 'uploadedAt': '2026-10-01T10:00:00Z'}
              : null,
        },
      },
      'errors': null,
    };

void main() {
  late Directory tempDir;
  late _FakeAdapter adapter;
  late VerificationRepositoryImpl repository;
  late String frontPath;
  late String backPath;
  late String selfiePath;

  String writeJpeg(String name, int width, int height) {
    final image = img.Image(width: width, height: height);
    for (var y = 0; y < height; y += 1) {
      for (var x = 0; x < width; x += 1) {
        image.setPixelRgb(x, y, (x * 7) % 256, (y * 5) % 256, (x + y) % 256);
      }
    }
    final file = File('${tempDir.path}${Platform.pathSeparator}$name')
      ..writeAsBytesSync(img.encodeJpg(image, quality: 98));
    return file.path;
  }

  setUpAll(() {
    tempDir = Directory.systemTemp.createTempSync('votechain_docs_test');
    frontPath = writeJpeg('front.jpg', 2400, 1500);
    backPath = writeJpeg('back.jpg', 1600, 1000);
    selfiePath = writeJpeg('selfie.jpg', 960, 1280);
  });

  tearDownAll(() {
    tempDir.deleteSync(recursive: true);
  });

  setUp(() {
    adapter = _FakeAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter;
    repository = VerificationRepositoryImpl(
      remoteDataSource: VerificationRemoteDataSource(dio),
    );
  });

  test('uploads cnicFront, cnicBack and selfie as multipart JPEGs', () async {
    adapter.responses['POST ${ApiEndpoints.verificationDocuments}'] =
        (201, _documentsEnvelope());

    final stages = <VerificationUploadStage>[];
    final status = await repository.uploadDocuments(
      VerificationDocumentFiles(
        cnicFrontPath: frontPath,
        cnicBackPath: backPath,
        selfiePath: selfiePath,
      ),
      onStage: stages.add,
    );

    expect(status.isComplete, isTrue);
    expect(status.cnicFront?.size, 120000);
    expect(stages, [
      VerificationUploadStage.preparing,
      VerificationUploadStage.uploading,
    ]);

    expect(adapter.requests, hasLength(1));
    final request = adapter.requests.single;
    expect(request.options.method, 'POST');
    expect(request.options.path, ApiEndpoints.verificationDocuments);
    expect(
      request.options.headers[Headers.contentTypeHeader],
      startsWith('multipart/form-data; boundary='),
    );

    final body = request.bodyText;
    for (final field in ['cnicFront', 'cnicBack', 'selfie']) {
      expect(
        body,
        contains('name="$field"; filename="$field.jpg"'),
        reason: 'missing multipart field $field',
      );
    }
    expect(
      RegExp('content-type: image/jpeg', caseSensitive: false)
          .allMatches(body)
          .length,
      3,
    );

    // Each prepared image must be far below the 3 MB backend limit.
    expect(request.body.length, lessThan(3 * 1024 * 1024));
  });

  test('downscales to max 1280px on the long side', () {
    final source = File(frontPath).readAsBytesSync();
    final prepared = prepareJpegBytes(source)!;
    final decoded = img.decodeJpg(prepared)!;
    expect(decoded.width, 1280);
    expect(decoded.height, 800);
    expect(prepared.length, lessThan(source.length));
  });

  test('missing local photo surfaces a readable failure, no request', () async {
    await expectLater(
      repository.uploadDocuments(
        VerificationDocumentFiles(
          cnicFrontPath: '${tempDir.path}/does-not-exist.jpg',
          cnicBackPath: backPath,
          selfiePath: selfiePath,
        ),
      ),
      throwsA(
        isA<VerificationFailure>().having(
          (f) => f.message,
          'message',
          contains('capture it again'),
        ),
      ),
    );
    expect(adapter.requests, isEmpty);
  });

  test('409 from documents endpoint is mapped to the API message', () async {
    adapter.responses['POST ${ApiEndpoints.verificationDocuments}'] = (
      409,
      {
        'success': false,
        'message': 'Verification is already pending review',
        'data': null,
        'errors': null,
      },
    );

    await expectLater(
      repository.uploadDocuments(
        VerificationDocumentFiles(selfiePath: selfiePath),
      ),
      throwsA(
        isA<VerificationFailure>().having(
          (f) => f.message,
          'message',
          'Verification is already pending review',
        ),
      ),
    );
  });

  test('submit sends only cnicNumber (no placeholder URLs)', () async {
    adapter.responses['POST ${ApiEndpoints.verificationSubmit}'] = (
      200,
      {
        'success': true,
        'message': 'Submitted',
        'data': {
          'status': {
            'verificationStatus': 'pending',
            'approvalStatus': 'pending',
            'faceRegistered': true,
            'cnic': '35202-1234567-1',
          },
        },
        'errors': null,
      },
    );

    final status = await repository.submitVerification(
      const VerificationSubmission(cnicNumber: '35202-1234567-1'),
    );

    expect(status.faceRegistered, isTrue);
    final request = adapter.requests.single;
    final json = jsonDecode(utf8.decode(request.body)) as Map<String, dynamic>;
    expect(json, {'cnicNumber': '35202-1234567-1'});
    expect(request.bodyText, isNot(contains('placeholder')));
    expect(json.containsKey('cnicFrontImageUrl'), isFalse);
    expect(json.containsKey('cnicBackImageUrl'), isFalse);
  });

  test('422 on submit is mapped to a readable error', () async {
    adapter.responses['POST ${ApiEndpoints.verificationSubmit}'] = (
      422,
      {
        'success': false,
        'message': 'Upload both CNIC images before submitting',
        'data': null,
        'errors': null,
      },
    );

    await expectLater(
      repository.submitVerification(
        const VerificationSubmission(cnicNumber: '35202-1234567-1'),
      ),
      throwsA(
        isA<VerificationFailure>().having(
          (f) => f.message,
          'message',
          'Upload both CNIC images before submitting',
        ),
      ),
    );
  });

  test('GET documents parses null entries', () async {
    adapter.responses['GET ${ApiEndpoints.verificationDocuments}'] =
        (200, _documentsEnvelope(selfie: false));

    final status = await repository.getDocuments();
    expect(status.hasCnicImages, isTrue);
    expect(status.selfie, isNull);
    expect(status.isComplete, isFalse);
  });
}
