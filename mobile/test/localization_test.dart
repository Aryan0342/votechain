import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:votechain_mobile/app.dart';
import 'package:votechain_mobile/core/storage/app_preferences.dart';
import 'package:votechain_mobile/features/authentication/data/mock/mock_auth_repository.dart';
import 'package:votechain_mobile/features/authentication/presentation/providers/auth_providers.dart';
import 'package:votechain_mobile/l10n/error_messages.dart';
import 'package:votechain_mobile/l10n/generated/app_localizations_en.dart';
import 'package:votechain_mobile/l10n/generated/app_localizations_ur.dart';

class _Prefs extends AppPreferences {
  _Prefs(this.language);

  final String language;

  @override
  Future<String?> readLanguageCode() async => language;

  @override
  Future<void> saveLanguageCode(String code) async {}
}

/// Layout errors seen so far, with the widget that caused each one.
final _layoutErrors = <FlutterErrorDetails>[];

/// Fails if a layout error (such as an overflow) happened, naming the widget.
void expectNoLayoutError(WidgetTester tester) {
  final error = tester.takeException();
  if (error == null) return;

  final where = _layoutErrors
      .expand((details) => details.toString().split('\n'))
      .where((line) => line.contains('file:///') || line.contains('creator:'))
      .join(' | ');
  fail('$error  [$where]');
}

void main() {
  group('error messages', () {
    final en = AppLocalizationsEn();
    final ur = AppLocalizationsUr();

    test('known app and server messages are translated', () {
      expect(
        localizeMessage(en, 'Invalid email or password'),
        'Incorrect email or password.',
      );
      expect(
        localizeMessage(ur, 'Invalid email or password'),
        'ای میل یا پاس ورڈ درست نہیں ہے۔',
      );
      expect(
        localizeMessage(ur, 'You have already voted in this election'),
        'آپ اس انتخاب میں پہلے ہی ووٹ ڈال چکے ہیں۔',
      );
      expect(
        localizeMessage(ur, 'Passwords do not match.'),
        'پاس ورڈ آپس میں مطابقت نہیں رکھتے۔',
      );
    });

    test('matching ignores case and the trailing full stop', () {
      expect(
        localizeMessage(ur, 'FULL NAME IS REQUIRED'),
        'پورا نام درج کرنا ضروری ہے۔',
      );
    });

    test('technical network text never reaches the voter', () {
      const technical = 'Dio connectionError: SocketException | url: https://x';
      expect(localizeMessage(en, technical), en.errNetwork);
      expect(localizeMessage(ur, technical), ur.errNetwork);
      expect(
        localizeMessage(en, 'Dio receiveTimeout: timed out | url: https://x'),
        en.errTimeout,
      );
    });

    test('messages the app does not know are left as they are', () {
      expect(
        localizeMessage(ur, 'Something totally new'),
        'Something totally new',
      );
    });
  });

  group('Urdu layout', () {
    Future<void> launch(WidgetTester tester, {double textScale = 1.0}) async {
      _layoutErrors.clear();
      final previousHandler = FlutterError.onError;
      FlutterError.onError = (details) {
        _layoutErrors.add(details);
        previousHandler?.call(details);
      };
      addTearDown(() => FlutterError.onError = previousHandler);

      // A small phone (360 x 640) and, optionally, a large text setting.
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(MockAuthRepository()),
            appPreferencesProvider.overrideWithValue(_Prefs('ur')),
          ],
          child: const VoteChainApp(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
    }

    Future<void> go(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
    }

    for (final scale in [1.0, 1.4]) {
      testWidgets(
          'landing, login, register and forgot password fit at text scale $scale',
          (tester) async {
        await launch(tester, textScale: scale);

        // The landing page is the first screen; read it top to bottom.
        expect(find.text('محفوظ آن لائن ووٹنگ، بلاک چین پر'), findsOneWidget);
        expectNoLayoutError(tester);
        for (var i = 0; i < 8; i++) {
          await tester.drag(find.byType(ListView).first, const Offset(0, -500));
          await tester.pump();
          expectNoLayoutError(tester);
        }
        await tester.ensureVisible(find.text('سائن اِن کریں').first);
        await tester.pump();
        await tester.tap(find.text('سائن اِن کریں').first);
        await go(tester);

        expect(find.text('دوبارہ خوش آمدید'), findsOneWidget);
        expectNoLayoutError(tester);

        await tester.ensureVisible(find.text('رجسٹر کریں'));
        await tester.tap(find.text('رجسٹر کریں'));
        await go(tester);
        expect(find.text('اپنا اکاؤنٹ بنائیں'), findsOneWidget);
        expectNoLayoutError(tester);

        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await go(tester);

        await tester.ensureVisible(find.text('پاس ورڈ بھول گئے؟'));
        await tester.tap(find.text('پاس ورڈ بھول گئے؟'));
        await go(tester);
        expect(find.text('پاس ورڈ بھول گئے؟'), findsWidgets);
        expectNoLayoutError(tester);
      });
    }
  });
}
