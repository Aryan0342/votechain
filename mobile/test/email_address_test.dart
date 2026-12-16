import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:votechain_mobile/features/authentication/domain/email_address.dart';
import 'package:votechain_mobile/features/authentication/presentation/pages/register_page.dart';
import 'package:votechain_mobile/l10n/error_messages.dart';
import 'package:votechain_mobile/l10n/generated/app_localizations.dart';
import 'package:votechain_mobile/l10n/generated/app_localizations_ur.dart';
import 'package:votechain_mobile/theme/app_theme.dart';

void main() {
  test('ordinary addresses are accepted', () {
    for (final email in [
      'ali@gmail.com',
      ' ali@gmail.com ',
      'Ali.Khan+vote@Gmail.com',
      "o'brien_1@mail.co.uk",
      'a-b@my-uni.edu.pk',
    ]) {
      expect(EmailAddresses.check(email), isNull, reason: email);
    }
  });

  test('each mistake gets its own reason', () {
    final cases = {
      '': EmailIssue.empty,
      '   ': EmailIssue.empty,
      'ali khan@gmail.com': EmailIssue.space,
      'ali': EmailIssue.missingAt,
      'ali@@gmail.com': EmailIssue.extraAt,
      'a@b@gmail.com': EmailIssue.extraAt,
      '@gmail.com': EmailIssue.missingName,
      'ali@': EmailIssue.missingDomain,
      'ali@gmail': EmailIssue.incompleteDomain,
      'ali@gmail.': EmailIssue.incompleteDomain,
      'ali@gmail.c': EmailIssue.incompleteDomain,
      'ali@gmail.123': EmailIssue.incompleteDomain,
      '.ali@gmail.com': EmailIssue.dots,
      'ali.@gmail.com': EmailIssue.dots,
      'ali..khan@gmail.com': EmailIssue.dots,
      'ali@gmail..com': EmailIssue.dots,
      'ali,khan@gmail.com': EmailIssue.invalidCharacters,
      'ali@gm_ail.com': EmailIssue.invalidCharacters,
      'ali@-gmail.com': EmailIssue.invalidCharacters,
      '${'a' * 65}@gmail.com': EmailIssue.tooLong,
    };
    cases.forEach((email, issue) {
      expect(EmailAddresses.check(email), issue, reason: email);
    });
  });

  test('every message is translated to Urdu', () {
    final urdu = AppLocalizationsUr();
    for (final issue in EmailIssue.values) {
      final message = EmailAddresses.message(issue);
      expect(localizeMessage(urdu, message), isNot(message), reason: message);
    }
  });

  testWidgets('the error under the email field follows what is typed',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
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
          home: const RegisterPage(),
        ),
      ),
    );
    await tester.pump();

    String text(EmailIssue issue) => EmailAddresses.message(issue);
    final field = find.byType(TextField).at(2);

    // Nothing typed yet: no error.
    expect(find.text(text(EmailIssue.empty)), findsNothing);

    await tester.enterText(field, 'ali');
    await tester.pump();
    expect(find.text(text(EmailIssue.missingAt)), findsOneWidget);

    await tester.enterText(field, 'ali@gmail');
    await tester.pump();
    expect(find.text(text(EmailIssue.missingAt)), findsNothing);
    expect(find.text(text(EmailIssue.incompleteDomain)), findsOneWidget);

    // Typing in another field does not hide it.
    await tester.enterText(find.byType(TextField).first, 'Ali Khan');
    await tester.pump();
    expect(find.text(text(EmailIssue.incompleteDomain)), findsOneWidget);

    await tester.enterText(field, 'ali@gmail.com');
    await tester.pump();
    expect(find.textContaining('Email address is'), findsNothing);

    await tester.enterText(field, '');
    await tester.pump();
    expect(find.text(text(EmailIssue.empty)), findsOneWidget);
  });
}
