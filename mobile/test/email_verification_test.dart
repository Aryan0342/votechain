import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:votechain_mobile/features/authentication/domain/entities/auth_user.dart';
import 'package:votechain_mobile/features/authentication/domain/failures/auth_failure.dart';
import 'package:votechain_mobile/features/authentication/domain/repositories/auth_repository.dart';
import 'package:votechain_mobile/features/authentication/presentation/auth_navigation.dart';
import 'package:votechain_mobile/features/authentication/presentation/auth_routes.dart';
import 'package:votechain_mobile/features/authentication/presentation/pages/email_verification_page.dart';
import 'package:votechain_mobile/features/authentication/presentation/providers/auth_providers.dart';
import 'package:votechain_mobile/features/verification/presentation/verification_routes.dart';
import 'package:votechain_mobile/l10n/generated/app_localizations.dart';
import 'package:votechain_mobile/theme/app_theme.dart';

AuthUser _user({String email = 'ali@gmail.com', bool verified = false}) =>
    AuthUser(
      id: 'u1',
      fullName: 'Ali Khan',
      email: email,
      phone: '+923001234567',
      role: UserRole.voter,
      approvalStatus: ApprovalStatus.pending,
      verificationStatus: VerificationStatus.notStarted,
      faceRegistered: false,
      emailVerified: verified,
    );

class _FakeAuth implements AuthRepository {
  int sent = 0;
  bool failSending = false;

  @override
  Future<int> sendEmailCode() async {
    if (failSending) {
      throw const AuthFailure(
        'We could not send the email. Please try again in a few minutes.',
      );
    }
    sent++;
    return 60;
  }

  @override
  Future<AuthUser> verifyEmail(String code) async {
    if (code != '123456') {
      throw const AuthFailure(
        'The code is wrong. Please check it and try again.',
      );
    }
    return _user(verified: true);
  }

  @override
  Future<AuthUser> changeEmail(String email) async => _user(email: email);

  @override
  Future<void> clearSession() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _open(WidgetTester tester, _FakeAuth auth,
    {Locale locale = const Locale('en')}) async {
  FlutterSecureStorage.setMockInitialValues({});
  final container = ProviderContainer(
    overrides: [authRepositoryProvider.overrideWithValue(auth)],
  );
  addTearDown(container.dispose);
  container.read(authSessionProvider.notifier).setUser(_user());
  final router = GoRouter(
    initialLocation: AuthRoutes.verifyEmail,
    routes: [
      GoRoute(
        path: AuthRoutes.verifyEmail,
        builder: (_, __) => const EmailVerificationPage(),
      ),
      GoRoute(
        path: VerificationRoutes.uploadCnic,
        builder: (_, __) => const Text('CNIC step'),
      ),
      GoRoute(
        path: AuthRoutes.login,
        builder: (_, __) => const Text('Login page'),
      ),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: AppTheme.dark,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: router,
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  test('an unverified voter is sent to the code page, others are not', () {
    expect(resolvePostAuthRoute(_user()), AuthRoutes.verifyEmail);
    expect(
      resolvePostAuthRoute(_user(verified: true)),
      VerificationRoutes.uploadCnic,
    );
    // Servers without the feature do not send the field.
    expect(AuthUser.fromJson(const {'_id': 'x'}).emailVerified, isTrue);
  });

  testWidgets('opening sends a code; a wrong one fails, the right one goes on',
      (tester) async {
    final auth = _FakeAuth();
    await _open(tester, auth);
    expect(auth.sent, 1);
    expect(find.textContaining('We sent a 6-digit code'), findsOneWidget);
    expect(find.textContaining('Send a new code in'), findsOneWidget);

    await _tap(tester, find.text('Verify'));
    expect(find.text('Enter the 6-digit code.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '000000');
    await _tap(tester, find.text('Verify'));
    expect(find.textContaining('The code is wrong'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '123456');
    await _tap(tester, find.text('Verify'));
    expect(find.text('CNIC step'), findsOneWidget);
  });

  testWidgets('a new code can be requested after the wait', (tester) async {
    final auth = _FakeAuth();
    await _open(tester, auth);
    for (var i = 0; i < 61; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await _tap(tester, find.text('Send a new code'));
    expect(auth.sent, 2);
  });

  testWidgets('when sending fails the page says so and allows a retry',
      (tester) async {
    final auth = _FakeAuth()..failSending = true;
    await _open(tester, auth);
    expect(find.textContaining('We could not send the email'), findsOneWidget);
    expect(find.textContaining('We sent a'), findsNothing);

    auth.failSending = false;
    await _tap(tester, find.text('Send a new code'));
    expect(auth.sent, 1);
    expect(find.textContaining('We could not send the email'), findsNothing);
  });

  testWidgets('a mistyped address can be corrected', (tester) async {
    final auth = _FakeAuth();
    await _open(tester, auth);
    await _tap(tester, find.text('Change email address'));
    final field = find.byType(TextField).last;

    await tester.enterText(field, 'ali@gmail');
    await _tap(tester, find.text('Save'));
    expect(find.textContaining('Email address is incomplete'), findsOneWidget);

    await tester.enterText(field, 'new@gmail.com');
    await _tap(tester, find.text('Save'));
    expect(find.textContaining('new@gmail.com'), findsOneWidget);
    expect(auth.sent, 2);
  });

  testWidgets('works in Urdu', (tester) async {
    await _open(tester, _FakeAuth(), locale: const Locale('ur'));
    expect(find.text('اپنی ای میل کی تصدیق کریں'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
