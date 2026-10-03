// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'VoteChain';

  @override
  String get splashTagline =>
      'Secure, transparent and intelligent mobile voting';

  @override
  String get splashStatus => 'Setting up a secure connection…';

  @override
  String get splashFooter => 'Encrypted and secure';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonNext => 'Next';

  @override
  String get commonGetStarted => 'Get Started';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonLanguage => 'Language';

  @override
  String get languageSheetTitle => 'Choose your language';

  @override
  String get onboardingTitle1 => 'Vote safely from your phone';

  @override
  String get onboardingBody1 =>
      'No queues and no travel. Cast your vote from anywhere, at any time while the election is open.';

  @override
  String get onboardingTitle2 => 'Verify once, vote with confidence';

  @override
  String get onboardingBody2 =>
      'Keep your CNIC ready. We check your ID and your face once, so that only you can vote in your name.';

  @override
  String get onboardingTitle3 => 'Your vote cannot be changed';

  @override
  String get onboardingBody3 =>
      'Every vote is saved on a public blockchain. You get a receipt and can check it yourself at any time.';

  @override
  String get onboardingHaveAccount => 'I already have an account';
}
