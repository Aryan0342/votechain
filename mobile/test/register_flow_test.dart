import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:votechain_mobile/features/authentication/domain/entities/auth_user.dart';
import 'package:votechain_mobile/features/authentication/domain/repositories/auth_repository.dart';
import 'package:votechain_mobile/features/authentication/presentation/pages/register_page.dart';
import 'package:votechain_mobile/features/authentication/presentation/providers/auth_controllers.dart';
import 'package:votechain_mobile/features/authentication/presentation/providers/auth_providers.dart';
import 'package:votechain_mobile/l10n/generated/app_localizations.dart';
import 'package:votechain_mobile/theme/app_theme.dart';

class _FakeAuth implements AuthRepository {
  int registered = 0;
  int cleared = 0;

  @override
  Future<AuthUser> register(RegisterRequest request) async {
    registered++;
    return const AuthUser(
      id: 'u1',
      fullName: 'Test User',
      email: 'test@example.com',
      phone: '+923001234567',
      role: UserRole.voter,
      approvalStatus: ApprovalStatus.pending,
      verificationStatus: VerificationStatus.notStarted,
      faceRegistered: false,
    );
  }

  @override
  Future<void> clearSession() async => cleared++;

  @override
  Future<AuthUser> login({
    required String identifier,
    required String password,
  }) =>
      throw UnimplementedError();

  @override
  Future<AuthUser> getCurrentUser() => throw UnimplementedError();

  @override
  Future<AuthUser?> restoreSession() async => null;

  @override
  Future<int> sendEmailCode() => throw UnimplementedError();

  @override
  Future<AuthUser> verifyEmail(String code) => throw UnimplementedError();

  @override
  Future<AuthUser> changeEmail(String email) => throw UnimplementedError();

  @override
  Future<void> requestPasswordReset({required String identifier}) async {}
}

ProviderContainer _container(_FakeAuth auth) => ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(auth)],
    );

void _fill(RegisterController c) {
  c
    ..setFullName('Test User')
    ..setCnic('35202-1234567-1')
    ..setEmail('test@example.com')
    ..setPhone('+923001234567')
    ..setPassword('password123')
    ..setConfirmPassword('password123');
}

void main() {
  test('coming back and pressing Continue again does not register twice',
      () async {
    final auth = _FakeAuth();
    final container = _container(auth);
    addTearDown(container.dispose);
    final controller = container.read(registerControllerProvider.notifier);

    _fill(controller);
    expect(await controller.submit(), isTrue);
    expect(auth.registered, 1);

    // Same details after Back from the CNIC step: just carry on.
    expect(await controller.submit(), isTrue);
    expect(auth.registered, 1);

    // Changed details are a new request.
    controller.setEmail('other@example.com');
    await controller.submit();
    expect(auth.registered, 2);
  });

  test('reset forgets the form', () async {
    final auth = _FakeAuth();
    final container = _container(auth);
    addTearDown(container.dispose);
    final controller = container.read(registerControllerProvider.notifier);

    _fill(controller);
    await controller.submit();
    controller.reset();

    final state = container.read(registerControllerProvider);
    expect(state.user, isNull);
    expect(state.fullName, isEmpty);
  });

  testWidgets('leaving the form clears it: nothing typed comes back',
      (tester) async {
    final auth = _FakeAuth();
    final container = _container(auth);
    addTearDown(container.dispose);

    Widget app(Widget home) => UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.dark,
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: home,
          ),
        );

    await tester.pumpWidget(app(const RegisterPage()));
    await tester.pump();
    final controller = container.read(registerControllerProvider.notifier);
    _fill(controller);
    await tester.pump();
    expect(container.read(registerControllerProvider).email, 'test@example.com');

    // Leave the page, then come back.
    await tester.pumpWidget(app(const SizedBox()));
    await tester.pump();
    await tester.pumpWidget(app(const RegisterPage()));
    await tester.pump();

    expect(find.text('Test User'), findsNothing);
    expect(find.text('test@example.com'), findsNothing);
    expect(container.read(registerControllerProvider).email, isEmpty);
  });
}
