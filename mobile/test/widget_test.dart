import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:votechain_mobile/app.dart';
import 'package:votechain_mobile/core/storage/app_preferences.dart';
import 'package:votechain_mobile/features/authentication/data/mock/mock_auth_repository.dart';
import 'package:votechain_mobile/features/authentication/presentation/providers/auth_providers.dart';

/// In-memory stand-in for the secure storage used on a real phone.
class _FakePreferences extends AppPreferences {
  _FakePreferences({this.language, this.onboardingSeen = false});

  String? language;
  bool onboardingSeen;

  @override
  Future<String?> readLanguageCode() async => language;

  @override
  Future<void> saveLanguageCode(String code) async => language = code;

  @override
  Future<bool> readOnboardingSeen() async => onboardingSeen;

  @override
  Future<void> saveOnboardingSeen() async => onboardingSeen = true;
}

Future<void> _launch(WidgetTester tester, _FakePreferences preferences) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(MockAuthRepository()),
        appPreferencesProvider.overrideWithValue(preferences),
      ],
      child: const VoteChainApp(),
    ),
  );
  await tester.pump();
}

/// The splash keeps the logo up for a moment, then routes on.
Future<void> _finishSplash(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 3));
  await _settle(tester);
}

/// Lets async work (saving a preference, then navigating) finish and the page
/// transition play.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
}

void main() {
  testWidgets('splash shows the brand and the tagline', (tester) async {
    await _launch(tester, _FakePreferences());

    expect(find.text('VoteChain'), findsOneWidget);
    expect(
      find.text('Secure, transparent mobile voting'),
      findsOneWidget,
    );

    await _finishSplash(tester);
  });

  testWidgets('new voter: language, then onboarding, then login',
      (tester) async {
    final preferences = _FakePreferences();
    await _launch(tester, preferences);
    await _finishSplash(tester);

    // First launch asks for a language, in both languages at once.
    expect(find.text('Choose your language'), findsOneWidget);
    expect(find.text('اپنی زبان منتخب کریں'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await _settle(tester);

    expect(preferences.language, 'en');
    expect(find.text('Vote safely from your phone'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await _settle(tester);
    expect(find.text('Verify once. Vote with confidence.'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await _settle(tester);
    expect(find.text('Once cast, your vote is final'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('I already have an account'), findsOneWidget);

    await tester.tap(find.text('I already have an account'));
    await _settle(tester);

    expect(preferences.onboardingSeen, isTrue);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('skip leaves the onboarding for login', (tester) async {
    final preferences = _FakePreferences(language: 'en');
    await _launch(tester, preferences);
    await _finishSplash(tester);

    expect(find.text('Vote safely from your phone'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await _settle(tester);

    expect(preferences.onboardingSeen, isTrue);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('returning voter goes straight to login', (tester) async {
    await _launch(
      tester,
      _FakePreferences(language: 'en', onboardingSeen: true),
    );
    await _finishSplash(tester);

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Choose your language'), findsNothing);
  });

  testWidgets('Urdu is shown right-to-left', (tester) async {
    await _launch(tester, _FakePreferences(language: 'ur'));
    await _finishSplash(tester);

    expect(find.text('موبائل سے محفوظ طریقے سے ووٹ دیں'), findsOneWidget);

    final context = tester.element(find.text('موبائل سے محفوظ طریقے سے ووٹ دیں'));
    expect(Directionality.of(context), TextDirection.rtl);
  });
}
