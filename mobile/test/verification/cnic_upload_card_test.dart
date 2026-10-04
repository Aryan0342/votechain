import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:votechain_mobile/features/verification/presentation/widgets/cnic_upload_card.dart';
import 'package:votechain_mobile/l10n/generated/app_localizations.dart';
import 'package:votechain_mobile/theme/app_theme.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: AppTheme.dark,
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  testWidgets('before a photo: camera and gallery buttons', (tester) async {
    await tester.pumpWidget(
      _wrap(
        CnicUploadCard(
          title: 'Front',
          isUploaded: false,
          onCameraTap: () {},
          onGalleryTap: () {},
        ),
      ),
    );

    expect(find.byIcon(Icons.photo_camera_outlined), findsOneWidget);
    expect(find.text('Retake'), findsNothing);
  });

  testWidgets('after a photo: the card is shown with Retake / Choose photo',
      (tester) async {
    var retaken = 0;
    await tester.pumpWidget(
      _wrap(
        CnicUploadCard(
          title: 'Front',
          isUploaded: true,
          imagePath: '/no/such/photo.jpg',
          onCameraTap: () => retaken++,
          onGalleryTap: () {},
        ),
      ),
    );

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Retake'), findsOneWidget);
    expect(find.text('Choose photo'), findsOneWidget);

    await tester.tap(find.text('Retake'));
    expect(retaken, 1);
  });
}
