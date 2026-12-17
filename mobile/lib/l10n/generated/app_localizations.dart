import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'VoteChain'**
  String get appName;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Secure, transparent mobile voting'**
  String get splashTagline;

  /// No description provided for @splashStatus.
  ///
  /// In en, this message translates to:
  /// **'Preparing VoteChain…'**
  String get splashStatus;

  /// No description provided for @splashSlow.
  ///
  /// In en, this message translates to:
  /// **'Still getting things ready…'**
  String get splashSlow;

  /// No description provided for @commonSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get commonSkip;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get commonGetStarted;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get commonLanguage;

  /// No description provided for @languageSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get languageSheetTitle;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonTryAgain;

  /// No description provided for @commonSomethingWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get commonSomethingWrong;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'STEP {current} OF {total}'**
  String stepOf(int current, int total);

  /// No description provided for @stepSemantics.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}: {name}'**
  String stepSemantics(int current, int total, String name);

  /// No description provided for @securityFooter.
  ///
  /// In en, this message translates to:
  /// **'Your data is encrypted and secured using blockchain technology.'**
  String get securityFooter;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to continue voting securely.'**
  String get loginSubtitle;

  /// No description provided for @identifierLabel.
  ///
  /// In en, this message translates to:
  /// **'Email or CNIC'**
  String get identifierLabel;

  /// No description provided for @identifierHint.
  ///
  /// In en, this message translates to:
  /// **'Enter email or CNIC'**
  String get identifierHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @forgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordLink;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginButton;

  /// No description provided for @loginLoading.
  ///
  /// In en, this message translates to:
  /// **'Securing connection…'**
  String get loginLoading;

  /// No description provided for @noAccountPrefix.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get noAccountPrefix;

  /// No description provided for @registerLink.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerLink;

  /// No description provided for @registerStep.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get registerStep;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your details to get started.'**
  String get registerSubtitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get fullNameHint;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Min. 8 characters'**
  String get passwordHint;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Repeat your password'**
  String get confirmPasswordHint;

  /// No description provided for @registerInfo.
  ///
  /// In en, this message translates to:
  /// **'The next step verifies your identity with your CNIC and your face, so that voting stays secure.'**
  String get registerInfo;

  /// No description provided for @haveAccountPrefix.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get haveAccountPrefix;

  /// No description provided for @loginLink.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginLink;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered email or CNIC.'**
  String get forgotSubtitle;

  /// No description provided for @forgotHint.
  ///
  /// In en, this message translates to:
  /// **'Email or CNIC'**
  String get forgotHint;

  /// No description provided for @forgotUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Password reset is not available yet.'**
  String get forgotUnavailable;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLink;

  /// No description provided for @sendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sendingLabel;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get backToLogin;

  /// No description provided for @resetLinkSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset link sent successfully.'**
  String get resetLinkSent;

  /// No description provided for @errIdentifierRequired.
  ///
  /// In en, this message translates to:
  /// **'Email or CNIC is required.'**
  String get errIdentifierRequired;

  /// No description provided for @errPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get errPasswordRequired;

  /// No description provided for @errFullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name is required.'**
  String get errFullNameRequired;

  /// No description provided for @errNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Full name must not exceed 120 characters.'**
  String get errNameTooLong;

  /// No description provided for @errEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email address is required.'**
  String get errEmailRequired;

  /// No description provided for @errEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get errEmailInvalid;

  /// No description provided for @errEmailSpace.
  ///
  /// In en, this message translates to:
  /// **'Email address cannot contain spaces.'**
  String get errEmailSpace;

  /// No description provided for @errEmailMissingAt.
  ///
  /// In en, this message translates to:
  /// **'Email address must contain @, for example name@gmail.com.'**
  String get errEmailMissingAt;

  /// No description provided for @errEmailExtraAt.
  ///
  /// In en, this message translates to:
  /// **'Email address can contain only one @.'**
  String get errEmailExtraAt;

  /// No description provided for @errEmailMissingName.
  ///
  /// In en, this message translates to:
  /// **'Email address needs a name before the @.'**
  String get errEmailMissingName;

  /// No description provided for @errEmailMissingDomain.
  ///
  /// In en, this message translates to:
  /// **'Email address needs a domain after the @, for example gmail.com.'**
  String get errEmailMissingDomain;

  /// No description provided for @errEmailIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Email address is incomplete. It must end like gmail.com or yahoo.com.'**
  String get errEmailIncomplete;

  /// No description provided for @errEmailDots.
  ///
  /// In en, this message translates to:
  /// **'Email address has a dot in the wrong place.'**
  String get errEmailDots;

  /// No description provided for @errEmailCharacters.
  ///
  /// In en, this message translates to:
  /// **'Email address contains a character that is not allowed.'**
  String get errEmailCharacters;

  /// No description provided for @errEmailTooLong.
  ///
  /// In en, this message translates to:
  /// **'Email address is too long.'**
  String get errEmailTooLong;

  /// No description provided for @errPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required.'**
  String get errPhoneRequired;

  /// No description provided for @errPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number.'**
  String get errPhoneInvalid;

  /// No description provided for @errPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get errPasswordShort;

  /// No description provided for @errPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get errPasswordMismatch;

  /// No description provided for @errResetUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Password reset is not available yet. Please contact support.'**
  String get errResetUnavailable;

  /// No description provided for @errSignInWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Please sign in with your registered email address.'**
  String get errSignInWithEmail;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check your internet connection and try again.'**
  String get errNetwork;

  /// No description provided for @errTimeout.
  ///
  /// In en, this message translates to:
  /// **'The request took too long. Please try again.'**
  String get errTimeout;

  /// No description provided for @errUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errUnexpected;

  /// No description provided for @errInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get errInvalidCredentials;

  /// No description provided for @errEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered.'**
  String get errEmailTaken;

  /// No description provided for @errCnicTaken.
  ///
  /// In en, this message translates to:
  /// **'This CNIC is already registered to another account.'**
  String get errCnicTaken;

  /// No description provided for @errSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get errSessionExpired;

  /// No description provided for @errNoPermission.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to do this.'**
  String get errNoPermission;

  /// No description provided for @errValidation.
  ///
  /// In en, this message translates to:
  /// **'Please check the details you entered.'**
  String get errValidation;

  /// No description provided for @errUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'Account not found.'**
  String get errUserNotFound;

  /// No description provided for @errElectionNotFound.
  ///
  /// In en, this message translates to:
  /// **'Election not found.'**
  String get errElectionNotFound;

  /// No description provided for @errCandidateNotFound.
  ///
  /// In en, this message translates to:
  /// **'Candidate not found.'**
  String get errCandidateNotFound;

  /// No description provided for @errVotingClosed.
  ///
  /// In en, this message translates to:
  /// **'Voting is not open for this election.'**
  String get errVotingClosed;

  /// No description provided for @errAlreadyVoted.
  ///
  /// In en, this message translates to:
  /// **'You have already voted in this election.'**
  String get errAlreadyVoted;

  /// No description provided for @errNotApproved.
  ///
  /// In en, this message translates to:
  /// **'Only verified and approved voters can vote.'**
  String get errNotApproved;

  /// No description provided for @errResultsLater.
  ///
  /// In en, this message translates to:
  /// **'Results are available after voting ends.'**
  String get errResultsLater;

  /// No description provided for @errNotVoted.
  ///
  /// In en, this message translates to:
  /// **'You have not voted in this election.'**
  String get errNotVoted;

  /// No description provided for @errLedgerBusy.
  ///
  /// In en, this message translates to:
  /// **'The system is busy. Please try again.'**
  String get errLedgerBusy;

  /// No description provided for @errCnicImageRequired.
  ///
  /// In en, this message translates to:
  /// **'A CNIC image is required.'**
  String get errCnicImageRequired;

  /// No description provided for @errUploadBoth.
  ///
  /// In en, this message translates to:
  /// **'Upload both CNIC images before submitting.'**
  String get errUploadBoth;

  /// No description provided for @errAlreadySubmitted.
  ///
  /// In en, this message translates to:
  /// **'Verification has already been submitted.'**
  String get errAlreadySubmitted;

  /// No description provided for @errVerificationComplete.
  ///
  /// In en, this message translates to:
  /// **'Verification is already complete.'**
  String get errVerificationComplete;

  /// No description provided for @errDocumentsLocked.
  ///
  /// In en, this message translates to:
  /// **'Documents cannot be changed after verification is submitted.'**
  String get errDocumentsLocked;

  /// No description provided for @errImageType.
  ///
  /// In en, this message translates to:
  /// **'Images must be JPEG, PNG or WebP.'**
  String get errImageType;

  /// No description provided for @errOcrUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The document scanner is unavailable right now. Please try again shortly.'**
  String get errOcrUnavailable;

  /// No description provided for @errCnicFormat.
  ///
  /// In en, this message translates to:
  /// **'CNIC must be in the format 35202-1234567-1.'**
  String get errCnicFormat;

  /// No description provided for @errCnicRequired.
  ///
  /// In en, this message translates to:
  /// **'CNIC number is required.'**
  String get errCnicRequired;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning, {name}'**
  String homeGreetingMorning(String name);

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon, {name}'**
  String homeGreetingAfternoon(String name);

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening, {name}'**
  String homeGreetingEvening(String name);

  /// No description provided for @homeVoterFallback.
  ///
  /// In en, this message translates to:
  /// **'Voter'**
  String get homeVoterFallback;

  /// No description provided for @homeVerifiedVoter.
  ///
  /// In en, this message translates to:
  /// **'Verified Voter'**
  String get homeVerifiedVoter;

  /// No description provided for @homeVoterLabel.
  ///
  /// In en, this message translates to:
  /// **'Voter'**
  String get homeVoterLabel;

  /// No description provided for @homeViewActive.
  ///
  /// In en, this message translates to:
  /// **'View active election'**
  String get homeViewActive;

  /// No description provided for @homeNoActive.
  ///
  /// In en, this message translates to:
  /// **'No active elections right now'**
  String get homeNoActive;

  /// No description provided for @homeQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get homeQuickActions;

  /// No description provided for @homeBrowseElections.
  ///
  /// In en, this message translates to:
  /// **'Browse Elections'**
  String get homeBrowseElections;

  /// No description provided for @homeElectionResults.
  ///
  /// In en, this message translates to:
  /// **'Election Results'**
  String get homeElectionResults;

  /// No description provided for @homeSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get homeSignOutTitle;

  /// No description provided for @homeSignOutMessage.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again to vote.'**
  String get homeSignOutMessage;

  /// No description provided for @homeSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get homeSignOut;

  /// No description provided for @homeBadgeVerified.
  ///
  /// In en, this message translates to:
  /// **'Identity Verified'**
  String get homeBadgeVerified;

  /// No description provided for @homeBadgePending.
  ///
  /// In en, this message translates to:
  /// **'Verification pending'**
  String get homeBadgePending;

  /// No description provided for @homeIdentityVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Identity is Verified'**
  String get homeIdentityVerifiedTitle;

  /// No description provided for @homeIdentityReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Your identity is under review'**
  String get homeIdentityReviewTitle;

  /// No description provided for @homeCheckIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity verified'**
  String get homeCheckIdentity;

  /// No description provided for @homeCheckFace.
  ///
  /// In en, this message translates to:
  /// **'Face registered'**
  String get homeCheckFace;

  /// No description provided for @homeCheckEligible.
  ///
  /// In en, this message translates to:
  /// **'Eligible to vote'**
  String get homeCheckEligible;

  /// No description provided for @homeStatActive.
  ///
  /// In en, this message translates to:
  /// **'Active\nElections'**
  String get homeStatActive;

  /// No description provided for @homeStatUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming\nElections'**
  String get homeStatUpcoming;

  /// No description provided for @homeStatVoted.
  ///
  /// In en, this message translates to:
  /// **'Elections You\nVoted In'**
  String get homeStatVoted;

  /// No description provided for @electionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Elections'**
  String get electionsTitle;

  /// No description provided for @electionsAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available Elections'**
  String get electionsAvailable;

  /// No description provided for @electionsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search elections or candidates…'**
  String get electionsSearchHint;

  /// No description provided for @electionsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No elections found'**
  String get electionsEmptyTitle;

  /// No description provided for @electionsEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'Try a different filter or search term.'**
  String get electionsEmptyFiltered;

  /// No description provided for @electionsEmptyNone.
  ///
  /// In en, this message translates to:
  /// **'There are no elections available right now. Pull down to refresh.'**
  String get electionsEmptyNone;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get filterActive;

  /// No description provided for @filterUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get filterUpcoming;

  /// No description provided for @filterEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get filterEnded;

  /// No description provided for @phaseActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get phaseActive;

  /// No description provided for @phaseUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get phaseUpcoming;

  /// No description provided for @phaseEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get phaseEnded;

  /// No description provided for @phaseClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get phaseClosed;

  /// No description provided for @badgeVoted.
  ///
  /// In en, this message translates to:
  /// **'Voted'**
  String get badgeVoted;

  /// No description provided for @electionCandidates.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 candidate} other{{count} candidates}}'**
  String electionCandidates(int count);

  /// No description provided for @electionEndsIn.
  ///
  /// In en, this message translates to:
  /// **'Ends in {duration}'**
  String electionEndsIn(String duration);

  /// No description provided for @electionStartsIn.
  ///
  /// In en, this message translates to:
  /// **'Starts in {duration}'**
  String electionStartsIn(String duration);

  /// No description provided for @electionEndedOn.
  ///
  /// In en, this message translates to:
  /// **'Ended {date}'**
  String electionEndedOn(String date);

  /// No description provided for @durationDaysHours.
  ///
  /// In en, this message translates to:
  /// **'{days}d {hours}h'**
  String durationDaysHours(int days, int hours);

  /// No description provided for @durationDays.
  ///
  /// In en, this message translates to:
  /// **'{days}d'**
  String durationDays(int days);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h'**
  String durationHours(int hours);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String durationMinutes(int minutes);

  /// No description provided for @durationUnderMinute.
  ///
  /// In en, this message translates to:
  /// **'<1m'**
  String get durationUnderMinute;

  /// No description provided for @actionViewAndVote.
  ///
  /// In en, this message translates to:
  /// **'View Details & Vote'**
  String get actionViewAndVote;

  /// No description provided for @actionViewReceipt.
  ///
  /// In en, this message translates to:
  /// **'View Receipt'**
  String get actionViewReceipt;

  /// No description provided for @actionViewResults.
  ///
  /// In en, this message translates to:
  /// **'View Results'**
  String get actionViewResults;

  /// No description provided for @actionStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts {date}'**
  String actionStarts(String date);

  /// No description provided for @actionVotingStarts.
  ///
  /// In en, this message translates to:
  /// **'Voting starts {date}'**
  String actionVotingStarts(String date);

  /// No description provided for @actionCastVote.
  ///
  /// In en, this message translates to:
  /// **'Cast Your Vote'**
  String get actionCastVote;

  /// No description provided for @detailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Election Details'**
  String get detailsTitle;

  /// No description provided for @detailsLive.
  ///
  /// In en, this message translates to:
  /// **'Live Election'**
  String get detailsLive;

  /// No description provided for @detailsTotalCandidates.
  ///
  /// In en, this message translates to:
  /// **'Total Candidates'**
  String get detailsTotalCandidates;

  /// No description provided for @detailsStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get detailsStatus;

  /// No description provided for @detailsAbout.
  ///
  /// In en, this message translates to:
  /// **'About this Election'**
  String get detailsAbout;

  /// No description provided for @detailsTimeline.
  ///
  /// In en, this message translates to:
  /// **'Voting Timeline'**
  String get detailsTimeline;

  /// No description provided for @detailsStarts.
  ///
  /// In en, this message translates to:
  /// **'Voting Starts'**
  String get detailsStarts;

  /// No description provided for @detailsEnds.
  ///
  /// In en, this message translates to:
  /// **'Voting Ends'**
  String get detailsEnds;

  /// No description provided for @detailsCandidates.
  ///
  /// In en, this message translates to:
  /// **'Candidates'**
  String get detailsCandidates;

  /// No description provided for @detailsNoCandidates.
  ///
  /// In en, this message translates to:
  /// **'No candidates have been added yet.'**
  String get detailsNoCandidates;

  /// No description provided for @detailsRules.
  ///
  /// In en, this message translates to:
  /// **'Election Rules'**
  String get detailsRules;

  /// No description provided for @rule1Title.
  ///
  /// In en, this message translates to:
  /// **'One vote per voter'**
  String get rule1Title;

  /// No description provided for @rule1Body.
  ///
  /// In en, this message translates to:
  /// **'Each verified voter can cast exactly one ballot. A vote cannot be changed once submitted.'**
  String get rule1Body;

  /// No description provided for @rule2Title.
  ///
  /// In en, this message translates to:
  /// **'Verifiable on the blockchain'**
  String get rule2Title;

  /// No description provided for @rule2Body.
  ///
  /// In en, this message translates to:
  /// **'Every vote is recorded on the Ethereum blockchain and your receipt links to the transaction on Etherscan.'**
  String get rule2Body;

  /// No description provided for @rule3Title.
  ///
  /// In en, this message translates to:
  /// **'Results after voting closes'**
  String get rule3Title;

  /// No description provided for @rule3Body.
  ///
  /// In en, this message translates to:
  /// **'Results are published once the voting period ends.'**
  String get rule3Body;

  /// No description provided for @candidateProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Candidate Profile'**
  String get candidateProfileTitle;

  /// No description provided for @candidateMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Candidate not found'**
  String get candidateMissingTitle;

  /// No description provided for @candidateMissingBody.
  ///
  /// In en, this message translates to:
  /// **'This candidate is no longer part of the election.'**
  String get candidateMissingBody;

  /// No description provided for @candidateSelect.
  ///
  /// In en, this message translates to:
  /// **'Select Candidate'**
  String get candidateSelect;

  /// No description provided for @candidateSymbolTitle.
  ///
  /// In en, this message translates to:
  /// **'Election symbol'**
  String get candidateSymbolTitle;

  /// No description provided for @candidateSymbol.
  ///
  /// In en, this message translates to:
  /// **'Election symbol: {symbol}'**
  String candidateSymbol(String symbol);

  /// No description provided for @candidateManifesto.
  ///
  /// In en, this message translates to:
  /// **'Manifesto'**
  String get candidateManifesto;

  /// No description provided for @candidateNoManifesto.
  ///
  /// In en, this message translates to:
  /// **'This candidate has not published a manifesto.'**
  String get candidateNoManifesto;

  /// No description provided for @candidateSelectedSemantics.
  ///
  /// In en, this message translates to:
  /// **'{name}, selected'**
  String candidateSelectedSemantics(String name);

  /// No description provided for @candidateViewProfile.
  ///
  /// In en, this message translates to:
  /// **'View Profile'**
  String get candidateViewProfile;

  /// No description provided for @ballotTitle.
  ///
  /// In en, this message translates to:
  /// **'Ballot'**
  String get ballotTitle;

  /// No description provided for @ballotStamp.
  ///
  /// In en, this message translates to:
  /// **'VOTE'**
  String get ballotStamp;

  /// No description provided for @ballotChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose your candidate'**
  String get ballotChoose;

  /// No description provided for @ballotSelectOne.
  ///
  /// In en, this message translates to:
  /// **'Select one candidate to continue.'**
  String get ballotSelectOne;

  /// No description provided for @ballotAlreadyVotedTitle.
  ///
  /// In en, this message translates to:
  /// **'You have already voted'**
  String get ballotAlreadyVotedTitle;

  /// No description provided for @ballotAlreadyVotedBody.
  ///
  /// In en, this message translates to:
  /// **'Your ballot for this election has been recorded.'**
  String get ballotAlreadyVotedBody;

  /// No description provided for @ballotNotOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Voting is not open'**
  String get ballotNotOpenTitle;

  /// No description provided for @ballotNotOpenBody.
  ///
  /// In en, this message translates to:
  /// **'This election is not accepting votes right now.'**
  String get ballotNotOpenBody;

  /// No description provided for @ballotBackToElection.
  ///
  /// In en, this message translates to:
  /// **'Back to election'**
  String get ballotBackToElection;

  /// No description provided for @confirmStepIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get confirmStepIdentity;

  /// No description provided for @confirmStepBallot.
  ///
  /// In en, this message translates to:
  /// **'Ballot'**
  String get confirmStepBallot;

  /// No description provided for @confirmStepReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get confirmStepReview;

  /// No description provided for @confirmStepLedger.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get confirmStepLedger;

  /// No description provided for @confirmAlreadyVoted.
  ///
  /// In en, this message translates to:
  /// **'Already voted.'**
  String get confirmAlreadyVoted;

  /// No description provided for @confirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Review your vote'**
  String get confirmTitle;

  /// No description provided for @confirmRecordingTitle.
  ///
  /// In en, this message translates to:
  /// **'Recording Vote'**
  String get confirmRecordingTitle;

  /// No description provided for @confirmMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Candidate not found'**
  String get confirmMissingTitle;

  /// No description provided for @confirmMissingBody.
  ///
  /// In en, this message translates to:
  /// **'Please go back and choose a candidate.'**
  String get confirmMissingBody;

  /// No description provided for @confirmChangeSelection.
  ///
  /// In en, this message translates to:
  /// **'Change selection'**
  String get confirmChangeSelection;

  /// No description provided for @confirmAbout.
  ///
  /// In en, this message translates to:
  /// **'You are about to cast your official vote.'**
  String get confirmAbout;

  /// No description provided for @confirmButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm and cast vote'**
  String get confirmButton;

  /// No description provided for @confirmImportant.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get confirmImportant;

  /// No description provided for @confirmWarning.
  ///
  /// In en, this message translates to:
  /// **'Once your vote is submitted, it cannot be changed. It will be permanently recorded on the blockchain.'**
  String get confirmWarning;

  /// No description provided for @recordingTitle.
  ///
  /// In en, this message translates to:
  /// **'Recording Your Vote'**
  String get recordingTitle;

  /// No description provided for @recordingBody.
  ///
  /// In en, this message translates to:
  /// **'Please wait while your vote is securely recorded on the blockchain.'**
  String get recordingBody;

  /// No description provided for @recordingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Recording your vote'**
  String get recordingSemantics;

  /// No description provided for @recordingStepSelection.
  ///
  /// In en, this message translates to:
  /// **'Selection confirmed'**
  String get recordingStepSelection;

  /// No description provided for @recordingStepLedger.
  ///
  /// In en, this message translates to:
  /// **'Recording on the blockchain'**
  String get recordingStepLedger;

  /// No description provided for @recordingCaption.
  ///
  /// In en, this message translates to:
  /// **'Sending your ballot to the blockchain…'**
  String get recordingCaption;

  /// No description provided for @recordingStepReceipt.
  ///
  /// In en, this message translates to:
  /// **'Issuing your receipt'**
  String get recordingStepReceipt;

  /// No description provided for @recordingFooter.
  ///
  /// In en, this message translates to:
  /// **'Your vote cannot be modified once confirmed.'**
  String get recordingFooter;

  /// No description provided for @receiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receiptTitle;

  /// No description provided for @receiptHeading.
  ///
  /// In en, this message translates to:
  /// **'Your vote has been recorded'**
  String get receiptHeading;

  /// No description provided for @receiptPending.
  ///
  /// In en, this message translates to:
  /// **'Vote submitted'**
  String get receiptPending;

  /// No description provided for @receiptDetails.
  ///
  /// In en, this message translates to:
  /// **'View verification details'**
  String get receiptDetails;

  /// No description provided for @receiptCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy receipt'**
  String get receiptCopy;

  /// No description provided for @receiptCopied.
  ///
  /// In en, this message translates to:
  /// **'Receipt copied to clipboard'**
  String get receiptCopied;

  /// No description provided for @receiptOnChain.
  ///
  /// In en, this message translates to:
  /// **'Recorded securely on the Ethereum blockchain'**
  String get receiptOnChain;

  /// No description provided for @receiptOnLedger.
  ///
  /// In en, this message translates to:
  /// **'Your vote is saved. Recording it on the blockchain is in progress.'**
  String get receiptOnLedger;

  /// No description provided for @receiptIssuer.
  ///
  /// In en, this message translates to:
  /// **'Receipt issuer'**
  String get receiptIssuer;

  /// No description provided for @receiptConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get receiptConfirmed;

  /// No description provided for @receiptElection.
  ///
  /// In en, this message translates to:
  /// **'Election'**
  String get receiptElection;

  /// No description provided for @receiptCandidate.
  ///
  /// In en, this message translates to:
  /// **'Candidate'**
  String get receiptCandidate;

  /// No description provided for @receiptNumber.
  ///
  /// In en, this message translates to:
  /// **'Receipt No.'**
  String get receiptNumber;

  /// No description provided for @receiptCastAt.
  ///
  /// In en, this message translates to:
  /// **'Cast At'**
  String get receiptCastAt;

  /// No description provided for @receiptTransaction.
  ///
  /// In en, this message translates to:
  /// **'Ethereum Transaction (Sepolia)'**
  String get receiptTransaction;

  /// No description provided for @receiptCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy Etherscan link'**
  String get receiptCopyLink;

  /// No description provided for @receiptVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify on Etherscan'**
  String get receiptVerify;

  /// No description provided for @receiptId.
  ///
  /// In en, this message translates to:
  /// **'Receipt ID'**
  String get receiptId;

  /// No description provided for @receiptFooter.
  ///
  /// In en, this message translates to:
  /// **'Your vote is recorded on the Ethereum blockchain and cannot be changed by anyone. Tap \"Verify on Etherscan\" to check it yourself.'**
  String get receiptFooter;

  /// No description provided for @receiptBack.
  ///
  /// In en, this message translates to:
  /// **'Back to Elections'**
  String get receiptBack;

  /// No description provided for @receiptOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open Etherscan'**
  String get receiptOpenFailed;

  /// No description provided for @receiptLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Etherscan link copied to clipboard'**
  String get receiptLinkCopied;

  /// No description provided for @resultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get resultsTitle;

  /// No description provided for @resultsHeading.
  ///
  /// In en, this message translates to:
  /// **'Election Results'**
  String get resultsHeading;

  /// No description provided for @resultsVotesCast.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 vote cast} other{{count} votes cast}}'**
  String resultsVotesCast(int count);

  /// No description provided for @resultsVotes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 vote} other{{count} votes}}'**
  String resultsVotes(int count);

  /// No description provided for @resultsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No results are available for this election.'**
  String get resultsEmpty;

  /// No description provided for @resultsShare.
  ///
  /// In en, this message translates to:
  /// **'{name} share'**
  String resultsShare(String name);

  /// No description provided for @verifyStepLabel.
  ///
  /// In en, this message translates to:
  /// **'Identity Verification'**
  String get verifyStepLabel;

  /// No description provided for @uploadTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Your Identity'**
  String get uploadTitle;

  /// No description provided for @uploadBody.
  ///
  /// In en, this message translates to:
  /// **'Upload clear images of your CNIC to verify your identity before participating in elections. This process is fully automated and encrypted.'**
  String get uploadBody;

  /// No description provided for @uploadEncTitle.
  ///
  /// In en, this message translates to:
  /// **'End-to-End Encrypted'**
  String get uploadEncTitle;

  /// No description provided for @uploadEncSub.
  ///
  /// In en, this message translates to:
  /// **'Your data is secured using AES-256 encryption.'**
  String get uploadEncSub;

  /// No description provided for @uploadOcrTitle.
  ///
  /// In en, this message translates to:
  /// **'AI OCR Processing'**
  String get uploadOcrTitle;

  /// No description provided for @uploadOcrSub.
  ///
  /// In en, this message translates to:
  /// **'Automated character recognition for speed.'**
  String get uploadOcrSub;

  /// No description provided for @uploadPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal Data Protected'**
  String get uploadPrivacyTitle;

  /// No description provided for @uploadPrivacySub.
  ///
  /// In en, this message translates to:
  /// **'Compliant with global privacy standards.'**
  String get uploadPrivacySub;

  /// No description provided for @uploadFront.
  ///
  /// In en, this message translates to:
  /// **'Front Side of CNIC'**
  String get uploadFront;

  /// No description provided for @uploadBack.
  ///
  /// In en, this message translates to:
  /// **'Back Side of CNIC'**
  String get uploadBack;

  /// No description provided for @cardUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get cardUploaded;

  /// No description provided for @cardRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get cardRequired;

  /// No description provided for @cardCaptured.
  ///
  /// In en, this message translates to:
  /// **'Document captured successfully'**
  String get cardCaptured;

  /// No description provided for @cardTap.
  ///
  /// In en, this message translates to:
  /// **'Tap to capture or upload'**
  String get cardTap;

  /// No description provided for @cardSupported.
  ///
  /// In en, this message translates to:
  /// **'Supported: JPG, PNG (max 5 MB)'**
  String get cardSupported;

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scanning Your CNIC'**
  String get scanTitle;

  /// No description provided for @scanBody.
  ///
  /// In en, this message translates to:
  /// **'Please wait while our AI securely extracts your identity information.'**
  String get scanBody;

  /// No description provided for @scanUploadTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload Complete'**
  String get scanUploadTitle;

  /// No description provided for @scanUploadSub.
  ///
  /// In en, this message translates to:
  /// **'Securely transferred'**
  String get scanUploadSub;

  /// No description provided for @scanDetectTitle.
  ///
  /// In en, this message translates to:
  /// **'Detecting Document'**
  String get scanDetectTitle;

  /// No description provided for @scanDetectSub.
  ///
  /// In en, this message translates to:
  /// **'CNIC front recognised'**
  String get scanDetectSub;

  /// No description provided for @scanExtractTitle.
  ///
  /// In en, this message translates to:
  /// **'Extracting Information'**
  String get scanExtractTitle;

  /// No description provided for @scanExtractSub.
  ///
  /// In en, this message translates to:
  /// **'Reading the card details…'**
  String get scanExtractSub;

  /// No description provided for @scanFaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Face Verification'**
  String get scanFaceTitle;

  /// No description provided for @scanFaceSub.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get scanFaceSub;

  /// No description provided for @scanProcessing.
  ///
  /// In en, this message translates to:
  /// **'PROCESSING'**
  String get scanProcessing;

  /// No description provided for @reviewReturn.
  ///
  /// In en, this message translates to:
  /// **'Return to Upload'**
  String get reviewReturn;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Your Information'**
  String get reviewTitle;

  /// No description provided for @reviewBody.
  ///
  /// In en, this message translates to:
  /// **'Our AI extracted the following details from your CNIC. Please verify them against your physical document.'**
  String get reviewBody;

  /// No description provided for @reviewAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Document Analysis'**
  String get reviewAnalysis;

  /// No description provided for @reviewOcr.
  ///
  /// In en, this message translates to:
  /// **'OCR Confidence: '**
  String get reviewOcr;

  /// No description provided for @fieldFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fieldFullName;

  /// No description provided for @fieldCnic.
  ///
  /// In en, this message translates to:
  /// **'CNIC Number'**
  String get fieldCnic;

  /// No description provided for @fieldDob.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get fieldDob;

  /// No description provided for @fieldGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get fieldGender;

  /// No description provided for @fieldFather.
  ///
  /// In en, this message translates to:
  /// **'Father\'s/Husband\'s Name'**
  String get fieldFather;

  /// No description provided for @fieldIssue.
  ///
  /// In en, this message translates to:
  /// **'Issue Date'**
  String get fieldIssue;

  /// No description provided for @fieldExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date'**
  String get fieldExpiry;

  /// No description provided for @reviewNote.
  ///
  /// In en, this message translates to:
  /// **'If any information is incorrect, please edit before continuing. This data will be cryptographically hashed and linked to your biometric identity.'**
  String get reviewNote;

  /// No description provided for @reviewCheckField.
  ///
  /// In en, this message translates to:
  /// **'Please check this against your card'**
  String get reviewCheckField;

  /// No description provided for @reviewContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue to Verification'**
  String get reviewContinue;

  /// No description provided for @reviewEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {field}'**
  String reviewEditTitle(String field);

  /// No description provided for @pendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification Submitted Successfully'**
  String get pendingTitle;

  /// No description provided for @pendingBody.
  ///
  /// In en, this message translates to:
  /// **'Your identity documents have been received. An administrator will review your submission before you can access the voting platform.'**
  String get pendingBody;

  /// No description provided for @pendingTime.
  ///
  /// In en, this message translates to:
  /// **'Within 24 Hours'**
  String get pendingTime;

  /// No description provided for @pendingReturn.
  ///
  /// In en, this message translates to:
  /// **'Return to Login'**
  String get pendingReturn;

  /// No description provided for @pendingSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get pendingSupport;

  /// No description provided for @pendingSupportMail.
  ///
  /// In en, this message translates to:
  /// **'Support: support@votechain.app'**
  String get pendingSupportMail;

  /// No description provided for @tlDone.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get tlDone;

  /// No description provided for @tlOcr.
  ///
  /// In en, this message translates to:
  /// **'OCR Verification'**
  String get tlOcr;

  /// No description provided for @tlFace.
  ///
  /// In en, this message translates to:
  /// **'Face Registration'**
  String get tlFace;

  /// No description provided for @tlWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Admin Approval'**
  String get tlWaiting;

  /// No description provided for @tlWaitingSub.
  ///
  /// In en, this message translates to:
  /// **'Our team is validating your data'**
  String get tlWaitingSub;

  /// No description provided for @faceProcTitle.
  ///
  /// In en, this message translates to:
  /// **'Preparing Your Verification'**
  String get faceProcTitle;

  /// No description provided for @faceProcBody.
  ///
  /// In en, this message translates to:
  /// **'Checking your selfie and securely uploading your CNIC photos for administrator review.'**
  String get faceProcBody;

  /// No description provided for @faceProcDetected.
  ///
  /// In en, this message translates to:
  /// **'Face Detected in Selfie'**
  String get faceProcDetected;

  /// No description provided for @faceProcOptimize.
  ///
  /// In en, this message translates to:
  /// **'Optimizing Photos'**
  String get faceProcOptimize;

  /// No description provided for @faceProcUpload.
  ///
  /// In en, this message translates to:
  /// **'Uploading CNIC Photos & Selfie'**
  String get faceProcUpload;

  /// No description provided for @faceProcReady.
  ///
  /// In en, this message translates to:
  /// **'Ready for Admin Review'**
  String get faceProcReady;

  /// No description provided for @faceRecaptureCnic.
  ///
  /// In en, this message translates to:
  /// **'Recapture CNIC Photo'**
  String get faceRecaptureCnic;

  /// No description provided for @faceRepeatLiveness.
  ///
  /// In en, this message translates to:
  /// **'Repeat Liveness Check'**
  String get faceRepeatLiveness;

  /// No description provided for @faceRetryUpload.
  ///
  /// In en, this message translates to:
  /// **'Retry Upload'**
  String get faceRetryUpload;

  /// No description provided for @faceBackToCapture.
  ///
  /// In en, this message translates to:
  /// **'Back to Capture'**
  String get faceBackToCapture;

  /// No description provided for @faceRegTitle.
  ///
  /// In en, this message translates to:
  /// **'Register Your Face'**
  String get faceRegTitle;

  /// No description provided for @faceRegBody.
  ///
  /// In en, this message translates to:
  /// **'A quick liveness check confirms a real person is present. Your selfie is reviewed by an administrator together with your CNIC.'**
  String get faceRegBody;

  /// No description provided for @faceTipLook.
  ///
  /// In en, this message translates to:
  /// **'Look directly at the camera'**
  String get faceTipLook;

  /// No description provided for @faceTipGlasses.
  ///
  /// In en, this message translates to:
  /// **'Remove glasses if possible'**
  String get faceTipGlasses;

  /// No description provided for @faceTipLight.
  ///
  /// In en, this message translates to:
  /// **'Ensure good lighting'**
  String get faceTipLight;

  /// No description provided for @faceTipFrame.
  ///
  /// In en, this message translates to:
  /// **'Keep face inside the frame'**
  String get faceTipFrame;

  /// No description provided for @faceBadgeSecure.
  ///
  /// In en, this message translates to:
  /// **'Stored Securely'**
  String get faceBadgeSecure;

  /// No description provided for @faceBadgeLiveness.
  ///
  /// In en, this message translates to:
  /// **'Liveness Check'**
  String get faceBadgeLiveness;

  /// No description provided for @faceBadgeOnly.
  ///
  /// In en, this message translates to:
  /// **'Used Only For Voting'**
  String get faceBadgeOnly;

  /// No description provided for @faceCapture.
  ///
  /// In en, this message translates to:
  /// **'Capture Face'**
  String get faceCapture;

  /// No description provided for @faceConsent.
  ///
  /// In en, this message translates to:
  /// **'By proceeding, you agree to on-device face detection and to your selfie being uploaded for administrator review.'**
  String get faceConsent;

  /// No description provided for @faceDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification Complete'**
  String get faceDoneTitle;

  /// No description provided for @faceDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Your liveness check passed and your CNIC photos and selfie were uploaded. Submit them for administrator approval.'**
  String get faceDoneBody;

  /// No description provided for @faceDoneLiveness.
  ///
  /// In en, this message translates to:
  /// **'Liveness Check'**
  String get faceDoneLiveness;

  /// No description provided for @faceDonePassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get faceDonePassed;

  /// No description provided for @faceDoneContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue to Approval'**
  String get faceDoneContinue;

  /// No description provided for @faceDoneUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading documents…'**
  String get faceDoneUploading;

  /// No description provided for @faceDoneSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get faceDoneSubmitting;

  /// No description provided for @faceFixCnic.
  ///
  /// In en, this message translates to:
  /// **'Fix CNIC Details'**
  String get faceFixCnic;

  /// No description provided for @faceRegisterAgain.
  ///
  /// In en, this message translates to:
  /// **'Register Face Again'**
  String get faceRegisterAgain;

  /// No description provided for @liveAppBar.
  ///
  /// In en, this message translates to:
  /// **'VoteChain | Identity Verification'**
  String get liveAppBar;

  /// No description provided for @liveHeading.
  ///
  /// In en, this message translates to:
  /// **'Liveness Check'**
  String get liveHeading;

  /// No description provided for @liveBody.
  ///
  /// In en, this message translates to:
  /// **'Follow the prompts so we can confirm a real person is in front of the camera.'**
  String get liveBody;

  /// No description provided for @liveStepCentered.
  ///
  /// In en, this message translates to:
  /// **'Face centered'**
  String get liveStepCentered;

  /// No description provided for @liveStepBlink.
  ///
  /// In en, this message translates to:
  /// **'Blink your eyes'**
  String get liveStepBlink;

  /// No description provided for @liveStepTurn.
  ///
  /// In en, this message translates to:
  /// **'Turn head left and right'**
  String get liveStepTurn;

  /// No description provided for @liveStepStraight.
  ///
  /// In en, this message translates to:
  /// **'Look straight'**
  String get liveStepStraight;

  /// No description provided for @liveBadgeDevice.
  ///
  /// In en, this message translates to:
  /// **'On-Device'**
  String get liveBadgeDevice;

  /// No description provided for @liveBadgeLiveness.
  ///
  /// In en, this message translates to:
  /// **'Liveness Detection'**
  String get liveBadgeLiveness;

  /// No description provided for @liveBadgeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin Review'**
  String get liveBadgeAdmin;

  /// No description provided for @liveAllowCamera.
  ///
  /// In en, this message translates to:
  /// **'Allow Camera Access'**
  String get liveAllowCamera;

  /// No description provided for @liveTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get liveTryAgain;

  /// No description provided for @liveCapturing.
  ///
  /// In en, this message translates to:
  /// **'Capturing…'**
  String get liveCapturing;

  /// No description provided for @liveInProgress.
  ///
  /// In en, this message translates to:
  /// **'Liveness check in progress…'**
  String get liveInProgress;

  /// No description provided for @liveFooter.
  ///
  /// In en, this message translates to:
  /// **'Your selfie is sent securely for administrator review and is never stored on-chain.'**
  String get liveFooter;

  /// No description provided for @liveStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting camera…'**
  String get liveStarting;

  /// No description provided for @liveCameraNeeded.
  ///
  /// In en, this message translates to:
  /// **'Camera access needed'**
  String get liveCameraNeeded;

  /// No description provided for @liveCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable'**
  String get liveCameraUnavailable;

  /// No description provided for @liveHoldStill.
  ///
  /// In en, this message translates to:
  /// **'Hold still — capturing selfie…'**
  String get liveHoldStill;

  /// No description provided for @livePassed.
  ///
  /// In en, this message translates to:
  /// **'Liveness check passed'**
  String get livePassed;

  /// No description provided for @liveNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'Check not completed'**
  String get liveNotCompleted;

  /// No description provided for @livePositionOval.
  ///
  /// In en, this message translates to:
  /// **'Position your face inside the oval'**
  String get livePositionOval;

  /// No description provided for @liveTurnLeftSlow.
  ///
  /// In en, this message translates to:
  /// **'Slowly turn your head to the left'**
  String get liveTurnLeftSlow;

  /// No description provided for @liveTurnLeftNow.
  ///
  /// In en, this message translates to:
  /// **'Now turn your head to the left'**
  String get liveTurnLeftNow;

  /// No description provided for @liveTurnRightSlow.
  ///
  /// In en, this message translates to:
  /// **'Slowly turn your head to the right'**
  String get liveTurnRightSlow;

  /// No description provided for @liveTurnRightNow.
  ///
  /// In en, this message translates to:
  /// **'Now turn your head to the right'**
  String get liveTurnRightNow;

  /// No description provided for @liveLookStraight.
  ///
  /// In en, this message translates to:
  /// **'Look straight at the camera'**
  String get liveLookStraight;

  /// No description provided for @liveHintNoFace.
  ///
  /// In en, this message translates to:
  /// **'Position your face inside the frame'**
  String get liveHintNoFace;

  /// No description provided for @liveHintMultiple.
  ///
  /// In en, this message translates to:
  /// **'Only one person should be in the frame'**
  String get liveHintMultiple;

  /// No description provided for @liveHintCloser.
  ///
  /// In en, this message translates to:
  /// **'Move a little closer'**
  String get liveHintCloser;

  /// No description provided for @liveHintBack.
  ///
  /// In en, this message translates to:
  /// **'Move a little further away'**
  String get liveHintBack;

  /// No description provided for @liveHintCenter.
  ///
  /// In en, this message translates to:
  /// **'Center your face in the frame'**
  String get liveHintCenter;

  /// No description provided for @liveFailNoFace.
  ///
  /// In en, this message translates to:
  /// **'Your face left the frame. Keep your face inside the oval and try again.'**
  String get liveFailNoFace;

  /// No description provided for @liveFailMultiple.
  ///
  /// In en, this message translates to:
  /// **'More than one face was detected. Make sure only you are in front of the camera and try again.'**
  String get liveFailMultiple;

  /// No description provided for @liveFailChanged.
  ///
  /// In en, this message translates to:
  /// **'A different face was detected during the check. Please try again.'**
  String get liveFailChanged;

  /// No description provided for @liveFailTimeout.
  ///
  /// In en, this message translates to:
  /// **'The liveness check timed out. Find good lighting, follow the instructions and try again.'**
  String get liveFailTimeout;

  /// No description provided for @errCnicFrontMissing.
  ///
  /// In en, this message translates to:
  /// **'CNIC front image is missing. Please upload again.'**
  String get errCnicFrontMissing;

  /// No description provided for @errVerifyContinue.
  ///
  /// In en, this message translates to:
  /// **'Unable to continue verification. Please try again.'**
  String get errVerifyContinue;

  /// No description provided for @errVerifyUpload.
  ///
  /// In en, this message translates to:
  /// **'Unable to upload your documents. Please try again.'**
  String get errVerifyUpload;

  /// No description provided for @errCnicInvalidReview.
  ///
  /// In en, this message translates to:
  /// **'CNIC is missing or invalid. Go back and enter your CNIC (35202-1234567-1) on the review screen.'**
  String get errCnicInvalidReview;

  /// No description provided for @errVerifySubmit.
  ///
  /// In en, this message translates to:
  /// **'Unable to submit verification. Please try again.'**
  String get errVerifySubmit;

  /// No description provided for @errCnicPhotoGone.
  ///
  /// In en, this message translates to:
  /// **'Your saved CNIC photo is no longer available on this device. Please capture the missing side again.'**
  String get errCnicPhotoGone;

  /// No description provided for @errCnicFormatBefore.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid CNIC in the format 35202-1234567-1 before continuing.'**
  String get errCnicFormatBefore;

  /// No description provided for @errServerDocs.
  ///
  /// In en, this message translates to:
  /// **'The server did not confirm all documents. Please try again.'**
  String get errServerDocs;

  /// No description provided for @errVerifyIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Verification data is incomplete. Please restart the flow.'**
  String get errVerifyIncomplete;

  /// No description provided for @errSelfieMissing.
  ///
  /// In en, this message translates to:
  /// **'Your selfie is missing. Please repeat the face liveness check.'**
  String get errSelfieMissing;

  /// No description provided for @errNoPhotos.
  ///
  /// In en, this message translates to:
  /// **'No verification photos to upload.'**
  String get errNoPhotos;

  /// No description provided for @errReadCnic.
  ///
  /// In en, this message translates to:
  /// **'Unable to read the CNIC image. Please try another photo.'**
  String get errReadCnic;

  /// No description provided for @errReadCnicClearer.
  ///
  /// In en, this message translates to:
  /// **'Unable to read the CNIC. Please upload a clearer image.'**
  String get errReadCnicClearer;

  /// No description provided for @errPhotoGone.
  ///
  /// In en, this message translates to:
  /// **'A verification photo is no longer available on this device. Please capture it again.'**
  String get errPhotoGone;

  /// No description provided for @errPrepPhoto.
  ///
  /// In en, this message translates to:
  /// **'Unable to prepare a verification photo. Please capture it again.'**
  String get errPrepPhoto;

  /// No description provided for @errNoFrontCamera.
  ///
  /// In en, this message translates to:
  /// **'No front camera was found on this device.'**
  String get errNoFrontCamera;

  /// No description provided for @errCameraNotReady.
  ///
  /// In en, this message translates to:
  /// **'Camera is not ready. Please try again.'**
  String get errCameraNotReady;

  /// No description provided for @errCaptureFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not capture your selfie. Please try again.'**
  String get errCaptureFailed;

  /// No description provided for @errCameraPermission.
  ///
  /// In en, this message translates to:
  /// **'Camera access is required for the liveness check. Allow camera access for VoteChain in your device settings, then try again.'**
  String get errCameraPermission;

  /// No description provided for @errCameraStart.
  ///
  /// In en, this message translates to:
  /// **'Unable to start the camera. Please try again.'**
  String get errCameraStart;

  /// No description provided for @errCameraAnalyse.
  ///
  /// In en, this message translates to:
  /// **'Unable to analyse the camera feed. Please try again.'**
  String get errCameraAnalyse;

  /// No description provided for @errSelfieGone.
  ///
  /// In en, this message translates to:
  /// **'Your selfie is no longer available. Please repeat the liveness check.'**
  String get errSelfieGone;

  /// No description provided for @errSelfieAnalyse.
  ///
  /// In en, this message translates to:
  /// **'Could not analyse your selfie. Please repeat the liveness check.'**
  String get errSelfieAnalyse;

  /// No description provided for @errNoFaceInSelfie.
  ///
  /// In en, this message translates to:
  /// **'No face was found in the captured selfie. Please try again in good lighting.'**
  String get errNoFaceInSelfie;

  /// No description provided for @errManyFacesInSelfie.
  ///
  /// In en, this message translates to:
  /// **'More than one face was found in the selfie. Make sure only you are in the frame.'**
  String get errManyFacesInSelfie;

  /// No description provided for @errNoSelfie.
  ///
  /// In en, this message translates to:
  /// **'No selfie was captured. Please complete the liveness check.'**
  String get errNoSelfie;

  /// No description provided for @errSelfieCheck.
  ///
  /// In en, this message translates to:
  /// **'Could not check your selfie. Please try again.'**
  String get errSelfieCheck;

  /// No description provided for @faceProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'CURRENT PROGRESS'**
  String get faceProgressLabel;

  /// No description provided for @facePrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Your CNIC photos and selfie are compressed on your device and sent over a secure connection for administrator review. They are never written to the blockchain.'**
  String get facePrivacyNote;

  /// No description provided for @faceLivePreview.
  ///
  /// In en, this message translates to:
  /// **'Live Preview'**
  String get faceLivePreview;

  /// No description provided for @faceLiveLink.
  ///
  /// In en, this message translates to:
  /// **'Live Link Active'**
  String get faceLiveLink;

  /// No description provided for @errPhoneShort.
  ///
  /// In en, this message translates to:
  /// **'Phone number is too short. Check the digits after the country code.'**
  String get errPhoneShort;

  /// No description provided for @errPhoneLong.
  ///
  /// In en, this message translates to:
  /// **'Phone number is too long. Check the digits after the country code.'**
  String get errPhoneLong;

  /// No description provided for @errPhonePakistan.
  ///
  /// In en, this message translates to:
  /// **'Phone number: a Pakistani mobile number has 10 digits and starts with 3, for example 300 1234567.'**
  String get errPhonePakistan;

  /// No description provided for @phoneCountryTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your country'**
  String get phoneCountryTitle;

  /// No description provided for @phoneCountryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Country code'**
  String get phoneCountryTooltip;

  /// No description provided for @exitTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit VoteChain?'**
  String get exitTitle;

  /// No description provided for @exitMessage.
  ///
  /// In en, this message translates to:
  /// **'Do you want to close the app?'**
  String get exitMessage;

  /// No description provided for @exitStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get exitStay;

  /// No description provided for @exitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitConfirm;

  /// No description provided for @homeLiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Live Elections Right Now'**
  String get homeLiveTitle;

  /// No description provided for @homeLiveBadge.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get homeLiveBadge;

  /// No description provided for @homeLiveVoteNow.
  ///
  /// In en, this message translates to:
  /// **'Vote now'**
  String get homeLiveVoteNow;

  /// No description provided for @homeLiveVoted.
  ///
  /// In en, this message translates to:
  /// **'You have voted'**
  String get homeLiveVoted;

  /// No description provided for @filterVoted.
  ///
  /// In en, this message translates to:
  /// **'Voted'**
  String get filterVoted;

  /// No description provided for @electionsHeadingActive.
  ///
  /// In en, this message translates to:
  /// **'Active Elections'**
  String get electionsHeadingActive;

  /// No description provided for @electionsHeadingUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Elections'**
  String get electionsHeadingUpcoming;

  /// No description provided for @electionsHeadingVoted.
  ///
  /// In en, this message translates to:
  /// **'Elections You Voted In'**
  String get electionsHeadingVoted;

  /// No description provided for @resultsOfficial.
  ///
  /// In en, this message translates to:
  /// **'Official Results'**
  String get resultsOfficial;

  /// No description provided for @resultsEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get resultsEnded;

  /// No description provided for @resultsInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get resultsInProgress;

  /// No description provided for @resultsWinner.
  ///
  /// In en, this message translates to:
  /// **'Winner'**
  String get resultsWinner;

  /// No description provided for @resultsLeading.
  ///
  /// In en, this message translates to:
  /// **'Leading'**
  String get resultsLeading;

  /// No description provided for @resultsUncontested.
  ///
  /// In en, this message translates to:
  /// **'Uncontested'**
  String get resultsUncontested;

  /// No description provided for @resultsTied.
  ///
  /// In en, this message translates to:
  /// **'Election tied'**
  String get resultsTied;

  /// No description provided for @resultsTiedBody.
  ///
  /// In en, this message translates to:
  /// **'These candidates received the same number of votes.'**
  String get resultsTiedBody;

  /// No description provided for @resultsNoVotesTitle.
  ///
  /// In en, this message translates to:
  /// **'No votes were cast'**
  String get resultsNoVotesTitle;

  /// No description provided for @resultsNoVotesBody.
  ///
  /// In en, this message translates to:
  /// **'This election ended without any recorded votes.'**
  String get resultsNoVotesBody;

  /// No description provided for @resultsYourVote.
  ///
  /// In en, this message translates to:
  /// **'Your vote'**
  String get resultsYourVote;

  /// No description provided for @resultsYouVotedFor.
  ///
  /// In en, this message translates to:
  /// **'You voted for this candidate'**
  String get resultsYouVotedFor;

  /// No description provided for @resultsStatTotal.
  ///
  /// In en, this message translates to:
  /// **'Total votes'**
  String get resultsStatTotal;

  /// No description provided for @resultsStatMargin.
  ///
  /// In en, this message translates to:
  /// **'Winner margin'**
  String get resultsStatMargin;

  /// No description provided for @resultsStatEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended on'**
  String get resultsStatEnded;

  /// No description provided for @resultsStatCandidates.
  ///
  /// In en, this message translates to:
  /// **'Candidates'**
  String get resultsStatCandidates;

  /// No description provided for @resultsRanking.
  ///
  /// In en, this message translates to:
  /// **'Ranked results'**
  String get resultsRanking;

  /// No description provided for @resultsComparison.
  ///
  /// In en, this message translates to:
  /// **'Head to head'**
  String get resultsComparison;

  /// No description provided for @resultsVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Verified on blockchain'**
  String get resultsVerifiedTitle;

  /// No description provided for @resultsVerifiedBody.
  ///
  /// In en, this message translates to:
  /// **'Your vote can be checked independently.'**
  String get resultsVerifiedBody;

  /// No description provided for @resultsVerifiedAction.
  ///
  /// In en, this message translates to:
  /// **'View your vote record'**
  String get resultsVerifiedAction;

  /// No description provided for @resultsCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy result summary'**
  String get resultsCopy;

  /// No description provided for @resultsCopied.
  ///
  /// In en, this message translates to:
  /// **'Result summary copied'**
  String get resultsCopied;

  /// No description provided for @resultsRowSemantics.
  ///
  /// In en, this message translates to:
  /// **'{name}, rank {rank}, {votes}, {percent}'**
  String resultsRowSemantics(
      String name, int rank, String votes, String percent);

  /// No description provided for @resultsMarginVotes.
  ///
  /// In en, this message translates to:
  /// **'+{count, plural, =1{1 vote} other{{count} votes}}'**
  String resultsMarginVotes(int count);

  /// No description provided for @resultsSummary.
  ///
  /// In en, this message translates to:
  /// **'VoteChain result: {title}\nWinner: {winner} ({percent}, {votes})\nTotal votes: {total}'**
  String resultsSummary(
      String title, String winner, String percent, String votes, int total);

  /// No description provided for @resultsSummaryTie.
  ///
  /// In en, this message translates to:
  /// **'VoteChain result: {title}\nThe election ended in a tie.\nTotal votes: {total}'**
  String resultsSummaryTie(String title, int total);

  /// No description provided for @resultsSummaryNone.
  ///
  /// In en, this message translates to:
  /// **'VoteChain result: {title}\nNo votes were cast.'**
  String resultsSummaryNone(String title);

  /// No description provided for @resultsVoteShare.
  ///
  /// In en, this message translates to:
  /// **'Vote share'**
  String get resultsVoteShare;

  /// No description provided for @resultsTop10.
  ///
  /// In en, this message translates to:
  /// **'Top 10'**
  String get resultsTop10;

  /// No description provided for @resultsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get resultsAll;

  /// No description provided for @resultsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search candidates or parties…'**
  String get resultsSearchHint;

  /// No description provided for @resultsNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No candidate matches your search.'**
  String get resultsNoMatches;

  /// No description provided for @resultsShareImage.
  ///
  /// In en, this message translates to:
  /// **'Share result card'**
  String get resultsShareImage;

  /// No description provided for @resultsShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share the result card.'**
  String get resultsShareFailed;

  /// No description provided for @resultsShareCardFooter.
  ///
  /// In en, this message translates to:
  /// **'Official result · VoteChain'**
  String get resultsShareCardFooter;

  /// No description provided for @resultsOthers.
  ///
  /// In en, this message translates to:
  /// **'Others: {count} candidates ({percent})'**
  String resultsOthers(int count, String percent);

  /// No description provided for @resultsYourCandidate.
  ///
  /// In en, this message translates to:
  /// **'Your candidate: #{rank}'**
  String resultsYourCandidate(int rank);

  /// No description provided for @cardRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get cardRetake;

  /// No description provided for @cardChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get cardChoosePhoto;

  /// No description provided for @cardReplaceHint.
  ///
  /// In en, this message translates to:
  /// **'Tap Retake or Choose photo to replace it.'**
  String get cardReplaceHint;

  /// No description provided for @scanFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'We could not read this CNIC'**
  String get scanFailedTitle;

  /// No description provided for @scanFailedBody.
  ///
  /// In en, this message translates to:
  /// **'The photo may be blurry, too dark, cut off or not a CNIC.'**
  String get scanFailedBody;

  /// No description provided for @scanTipLight.
  ///
  /// In en, this message translates to:
  /// **'Use good light and avoid glare or shadows'**
  String get scanTipLight;

  /// No description provided for @scanTipFlat.
  ///
  /// In en, this message translates to:
  /// **'Lay the card flat and keep the phone steady'**
  String get scanTipFlat;

  /// No description provided for @scanTipFrame.
  ///
  /// In en, this message translates to:
  /// **'Fit all four corners of the card inside the frame'**
  String get scanTipFrame;

  /// No description provided for @scanRetakeFront.
  ///
  /// In en, this message translates to:
  /// **'Retake the front photo'**
  String get scanRetakeFront;

  /// No description provided for @scanTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get scanTryAgain;

  /// No description provided for @scanLongWait.
  ///
  /// In en, this message translates to:
  /// **'This is taking longer than usual. Hold on…'**
  String get scanLongWait;

  /// No description provided for @landingBadge.
  ///
  /// In en, this message translates to:
  /// **'Secured by blockchain'**
  String get landingBadge;

  /// No description provided for @landingHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your vote, verified and permanent'**
  String get landingHeadline;

  /// No description provided for @landingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Secure mobile voting for verified voters. Register with your CNIC, vote from anywhere, and check your vote on the blockchain yourself.'**
  String get landingSubtitle;

  /// No description provided for @landingCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get landingCreateAccount;

  /// No description provided for @landingSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get landingSignIn;

  /// No description provided for @landingTrust1.
  ///
  /// In en, this message translates to:
  /// **'Verified voters only'**
  String get landingTrust1;

  /// No description provided for @landingTrust2.
  ///
  /// In en, this message translates to:
  /// **'One person, one vote'**
  String get landingTrust2;

  /// No description provided for @landingTrust3.
  ///
  /// In en, this message translates to:
  /// **'Public receipt'**
  String get landingTrust3;

  /// No description provided for @landingReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Vote confirmed'**
  String get landingReceiptTitle;

  /// No description provided for @landingReceiptSub.
  ///
  /// In en, this message translates to:
  /// **'Recorded on Ethereum Sepolia'**
  String get landingReceiptSub;

  /// No description provided for @landingHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get landingHowTitle;

  /// No description provided for @landingStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Register with your CNIC'**
  String get landingStep1Title;

  /// No description provided for @landingStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Your CNIC and name are checked against the official voter list.'**
  String get landingStep1Body;

  /// No description provided for @landingStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity'**
  String get landingStep2Title;

  /// No description provided for @landingStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Scan your CNIC and take a quick live selfie, once.'**
  String get landingStep2Body;

  /// No description provided for @landingStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Cast your vote'**
  String get landingStep3Title;

  /// No description provided for @landingStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Pick your candidate while the election is open. One vote, final.'**
  String get landingStep3Body;

  /// No description provided for @landingStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Check it on the blockchain'**
  String get landingStep4Title;

  /// No description provided for @landingStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Your receipt links to the public record, so anyone can confirm your vote was counted.'**
  String get landingStep4Body;

  /// No description provided for @landingWhyTitle.
  ///
  /// In en, this message translates to:
  /// **'Built to be trusted'**
  String get landingWhyTitle;

  /// No description provided for @landingFeature1Title.
  ///
  /// In en, this message translates to:
  /// **'Verified identity'**
  String get landingFeature1Title;

  /// No description provided for @landingFeature1Body.
  ///
  /// In en, this message translates to:
  /// **'A CNIC scan and a live face check keep fake accounts out.'**
  String get landingFeature1Body;

  /// No description provided for @landingFeature2Title.
  ///
  /// In en, this message translates to:
  /// **'Tamper-proof record'**
  String get landingFeature2Title;

  /// No description provided for @landingFeature2Body.
  ///
  /// In en, this message translates to:
  /// **'Every vote is written to Ethereum. Once recorded, it cannot be changed or deleted.'**
  String get landingFeature2Body;

  /// No description provided for @landingFeature3Title.
  ///
  /// In en, this message translates to:
  /// **'Private ballot'**
  String get landingFeature3Title;

  /// No description provided for @landingFeature3Body.
  ///
  /// In en, this message translates to:
  /// **'Only anonymous codes go on the blockchain. Your name and CNIC never do.'**
  String get landingFeature3Body;

  /// No description provided for @landingFeature4Title.
  ///
  /// In en, this message translates to:
  /// **'Urdu and English'**
  String get landingFeature4Title;

  /// No description provided for @landingFeature4Body.
  ///
  /// In en, this message translates to:
  /// **'Use the whole app in the language you are most comfortable with.'**
  String get landingFeature4Body;

  /// No description provided for @landingCandidateTitle.
  ///
  /// In en, this message translates to:
  /// **'Standing as a candidate?'**
  String get landingCandidateTitle;

  /// No description provided for @landingCandidateBody.
  ///
  /// In en, this message translates to:
  /// **'Candidates get their own login from the election office to manage their profile and follow the results.'**
  String get landingCandidateBody;

  /// No description provided for @landingCandidateSignIn.
  ///
  /// In en, this message translates to:
  /// **'Candidate sign in'**
  String get landingCandidateSignIn;

  /// No description provided for @landingFinalTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to vote?'**
  String get landingFinalTitle;

  /// No description provided for @landingFooter.
  ///
  /// In en, this message translates to:
  /// **'VoteChain · Final Year Project'**
  String get landingFooter;

  /// No description provided for @registerCnicHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter your CNIC and your name exactly as on your card. They are checked against the voter list.'**
  String get registerCnicHelp;

  /// No description provided for @errNotOnVoterList.
  ///
  /// In en, this message translates to:
  /// **'This CNIC is not on the voter list. Check the number, or contact the election office.'**
  String get errNotOnVoterList;

  /// No description provided for @errNameNotOnList.
  ///
  /// In en, this message translates to:
  /// **'The name does not match the voter list for this CNIC. Enter your name exactly as on your CNIC.'**
  String get errNameNotOnList;

  /// No description provided for @errVoterAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'This voter is already registered with another account.'**
  String get errVoterAlreadyRegistered;

  /// No description provided for @errFaceMismatch.
  ///
  /// In en, this message translates to:
  /// **'Your selfie does not match your photo on the voter list. Repeat the face check in good light, facing the camera.'**
  String get errFaceMismatch;

  /// No description provided for @errCnicNotYours.
  ///
  /// In en, this message translates to:
  /// **'The CNIC on this card does not match the CNIC you registered with. Scan your own CNIC.'**
  String get errCnicNotYours;

  /// No description provided for @errCurrentPasswordWrong.
  ///
  /// In en, this message translates to:
  /// **'Current password is incorrect.'**
  String get errCurrentPasswordWrong;

  /// No description provided for @errCandidateRemoved.
  ///
  /// In en, this message translates to:
  /// **'Your candidate profile was removed. Contact the election office.'**
  String get errCandidateRemoved;

  /// No description provided for @candTabElections.
  ///
  /// In en, this message translates to:
  /// **'My elections'**
  String get candTabElections;

  /// No description provided for @candTabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get candTabProfile;

  /// No description provided for @candRole.
  ///
  /// In en, this message translates to:
  /// **'Candidate'**
  String get candRole;

  /// No description provided for @candHello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String candHello(String name);

  /// No description provided for @candNoElectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'You are not on a ballot yet'**
  String get candNoElectionsTitle;

  /// No description provided for @candNoElectionsBody.
  ///
  /// In en, this message translates to:
  /// **'When the election office adds you to an election, it will show up here.'**
  String get candNoElectionsBody;

  /// No description provided for @candStarts.
  ///
  /// In en, this message translates to:
  /// **'Voting opens {date}'**
  String candStarts(String date);

  /// No description provided for @candEnds.
  ///
  /// In en, this message translates to:
  /// **'Voting closes {date}'**
  String candEnds(String date);

  /// No description provided for @candEnded.
  ///
  /// In en, this message translates to:
  /// **'Voting ended {date}'**
  String candEnded(String date);

  /// No description provided for @candResultsLater.
  ///
  /// In en, this message translates to:
  /// **'Your votes appear here when voting ends.'**
  String get candResultsLater;

  /// No description provided for @candStatVotes.
  ///
  /// In en, this message translates to:
  /// **'Votes'**
  String get candStatVotes;

  /// No description provided for @candStatShare.
  ///
  /// In en, this message translates to:
  /// **'Vote share'**
  String get candStatShare;

  /// No description provided for @candStatPosition.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get candStatPosition;

  /// No description provided for @candPositionOf.
  ///
  /// In en, this message translates to:
  /// **'{rank} of {total}'**
  String candPositionOf(int rank, int total);

  /// No description provided for @candWon.
  ///
  /// In en, this message translates to:
  /// **'You won this election'**
  String get candWon;

  /// No description provided for @candTotalVotes.
  ///
  /// In en, this message translates to:
  /// **'{count} votes cast in total'**
  String candTotalVotes(int count);

  /// No description provided for @candFullResults.
  ///
  /// In en, this message translates to:
  /// **'Full results'**
  String get candFullResults;

  /// No description provided for @candProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get candProfileTitle;

  /// No description provided for @candParty.
  ///
  /// In en, this message translates to:
  /// **'Party'**
  String get candParty;

  /// No description provided for @candSymbol.
  ///
  /// In en, this message translates to:
  /// **'Election symbol'**
  String get candSymbol;

  /// No description provided for @candIndependent.
  ///
  /// In en, this message translates to:
  /// **'Independent'**
  String get candIndependent;

  /// No description provided for @candManifesto.
  ///
  /// In en, this message translates to:
  /// **'Manifesto'**
  String get candManifesto;

  /// No description provided for @candManifestoHint.
  ///
  /// In en, this message translates to:
  /// **'Tell voters what you stand for'**
  String get candManifestoHint;

  /// No description provided for @candManifestoNote.
  ///
  /// In en, this message translates to:
  /// **'Changes appear on ballots that have not opened yet. Once voting starts, a ballot is fixed.'**
  String get candManifestoNote;

  /// No description provided for @candSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get candSaved;

  /// No description provided for @candNameNote.
  ///
  /// In en, this message translates to:
  /// **'Your name, party and symbol are set by the election office.'**
  String get candNameNote;

  /// No description provided for @candChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get candChangePassword;

  /// No description provided for @candCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get candCurrentPassword;

  /// No description provided for @candNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password (at least 8 characters)'**
  String get candNewPassword;

  /// No description provided for @candPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get candPasswordChanged;

  /// No description provided for @candLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile. Pull down to try again.'**
  String get candLoadError;

  /// No description provided for @actionNotEligible.
  ///
  /// In en, this message translates to:
  /// **'Not eligible for this election'**
  String get actionNotEligible;

  /// No description provided for @ballotNotEligibleTitle.
  ///
  /// In en, this message translates to:
  /// **'You are not eligible to vote in this election'**
  String get ballotNotEligibleTitle;

  /// No description provided for @ballotNotEligibleBody.
  ///
  /// In en, this message translates to:
  /// **'This election is only for certain voter groups, and you are not in one of them. You can still see the candidates and, after voting ends, the results.'**
  String get ballotNotEligibleBody;

  /// No description provided for @candTabConcerns.
  ///
  /// In en, this message translates to:
  /// **'Concerns'**
  String get candTabConcerns;

  /// No description provided for @concernsIntro.
  ///
  /// In en, this message translates to:
  /// **'If something about an election looks wrong to you, tell the election office here. They will check the election again and answer you in simple words.'**
  String get concernsIntro;

  /// No description provided for @concernsRaise.
  ///
  /// In en, this message translates to:
  /// **'Raise a concern'**
  String get concernsRaise;

  /// No description provided for @concernsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No concerns raised'**
  String get concernsEmptyTitle;

  /// No description provided for @concernsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'If you think something is not right, press the button above. You will see the answer here.'**
  String get concernsEmptyBody;

  /// No description provided for @concernStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get concernStatusOpen;

  /// No description provided for @concernStatusReview.
  ///
  /// In en, this message translates to:
  /// **'Being checked'**
  String get concernStatusReview;

  /// No description provided for @concernStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get concernStatusResolved;

  /// No description provided for @concernStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get concernStatusRejected;

  /// No description provided for @concernAnswerTitle.
  ///
  /// In en, this message translates to:
  /// **'Answer from the election office'**
  String get concernAnswerTitle;

  /// No description provided for @concernAuditVerified.
  ///
  /// In en, this message translates to:
  /// **'We re-checked this election: everything matches.'**
  String get concernAuditVerified;

  /// No description provided for @concernAuditReview.
  ///
  /// In en, this message translates to:
  /// **'We re-checked this election: no cheating was found, with a few notes.'**
  String get concernAuditReview;

  /// No description provided for @concernAuditDiscrepancy.
  ///
  /// In en, this message translates to:
  /// **'We re-checked this election: a problem was found and is being investigated.'**
  String get concernAuditDiscrepancy;

  /// No description provided for @concernCatResult.
  ///
  /// In en, this message translates to:
  /// **'The vote count looks wrong'**
  String get concernCatResult;

  /// No description provided for @concernCatIneligible.
  ///
  /// In en, this message translates to:
  /// **'Someone who should not vote, voted'**
  String get concernCatIneligible;

  /// No description provided for @concernCatBlocked.
  ///
  /// In en, this message translates to:
  /// **'Voters were stopped from voting'**
  String get concernCatBlocked;

  /// No description provided for @concernCatMissing.
  ///
  /// In en, this message translates to:
  /// **'Votes are missing'**
  String get concernCatMissing;

  /// No description provided for @concernCatOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get concernCatOther;

  /// No description provided for @concernFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Raise a concern'**
  String get concernFormTitle;

  /// No description provided for @concernWhichElection.
  ///
  /// In en, this message translates to:
  /// **'Which election?'**
  String get concernWhichElection;

  /// No description provided for @concernNoElection.
  ///
  /// In en, this message translates to:
  /// **'Not about one election'**
  String get concernNoElection;

  /// No description provided for @concernAbout.
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get concernAbout;

  /// No description provided for @concernSubject.
  ///
  /// In en, this message translates to:
  /// **'Short title'**
  String get concernSubject;

  /// No description provided for @concernDescription.
  ///
  /// In en, this message translates to:
  /// **'Tell us what happened'**
  String get concernDescription;

  /// No description provided for @concernSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get concernSend;

  /// No description provided for @concernSent.
  ///
  /// In en, this message translates to:
  /// **'Your concern was sent. The answer will appear here.'**
  String get concernSent;

  /// No description provided for @concernTooShort.
  ///
  /// In en, this message translates to:
  /// **'Please write a little more so we can understand.'**
  String get concernTooShort;

  /// No description provided for @candCheckResult.
  ///
  /// In en, this message translates to:
  /// **'Check my result'**
  String get candCheckResult;

  /// No description provided for @auditTitle.
  ///
  /// In en, this message translates to:
  /// **'Check the result'**
  String get auditTitle;

  /// No description provided for @auditVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your result is verified'**
  String get auditVerifiedTitle;

  /// No description provided for @auditVerifiedBody.
  ///
  /// In en, this message translates to:
  /// **'Every vote is accounted for and the app agrees with the public record.'**
  String get auditVerifiedBody;

  /// No description provided for @auditReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Verified, with notes'**
  String get auditReviewTitle;

  /// No description provided for @auditReviewBody.
  ///
  /// In en, this message translates to:
  /// **'No cheating was found, but a few points need a look by the election office.'**
  String get auditReviewBody;

  /// No description provided for @auditDiscrepancyTitle.
  ///
  /// In en, this message translates to:
  /// **'Something does not add up'**
  String get auditDiscrepancyTitle;

  /// No description provided for @auditDiscrepancyBody.
  ///
  /// In en, this message translates to:
  /// **'The election office must investigate before this result is trusted.'**
  String get auditDiscrepancyBody;

  /// No description provided for @auditChecksTitle.
  ///
  /// In en, this message translates to:
  /// **'What we checked'**
  String get auditChecksTitle;

  /// No description provided for @auditVotesCast.
  ///
  /// In en, this message translates to:
  /// **'People voted'**
  String get auditVotesCast;

  /// No description provided for @auditEligible.
  ///
  /// In en, this message translates to:
  /// **'Allowed to vote'**
  String get auditEligible;

  /// No description provided for @auditTurnout.
  ///
  /// In en, this message translates to:
  /// **'Turnout'**
  String get auditTurnout;

  /// No description provided for @auditResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Votes'**
  String get auditResultTitle;

  /// No description provided for @auditHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How can I trust this?'**
  String get auditHowTitle;

  /// No description provided for @auditHowBody.
  ///
  /// In en, this message translates to:
  /// **'Every vote is also saved on a public record (a blockchain) that nobody at VoteChain can change. We compare the app with that record. You can download the full report for yourself or for an expert to check.'**
  String get auditHowBody;

  /// No description provided for @auditDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF report'**
  String get auditDownloadPdf;

  /// No description provided for @auditDownloadCsv.
  ///
  /// In en, this message translates to:
  /// **'Download vote list (CSV)'**
  String get auditDownloadCsv;

  /// No description provided for @auditOpenPublic.
  ///
  /// In en, this message translates to:
  /// **'See the public record'**
  String get auditOpenPublic;

  /// No description provided for @auditReportCode.
  ///
  /// In en, this message translates to:
  /// **'Report code'**
  String get auditReportCode;

  /// No description provided for @auditNotHappy.
  ///
  /// In en, this message translates to:
  /// **'Still not satisfied? Raise a concern'**
  String get auditNotHappy;

  /// No description provided for @auditDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not download the file. Please try again.'**
  String get auditDownloadFailed;

  /// No description provided for @auditLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the check. Please try again.'**
  String get auditLoadError;

  /// No description provided for @concernAutoBadge.
  ///
  /// In en, this message translates to:
  /// **'Auto-checked'**
  String get concernAutoBadge;

  /// No description provided for @concernEscalatedBadge.
  ///
  /// In en, this message translates to:
  /// **'Sent to the office'**
  String get concernEscalatedBadge;

  /// No description provided for @concernProofTitle.
  ///
  /// In en, this message translates to:
  /// **'Proof'**
  String get concernProofTitle;

  /// No description provided for @concernProofChecked.
  ///
  /// In en, this message translates to:
  /// **'Checked on {time}'**
  String concernProofChecked(String time);

  /// No description provided for @concernProofChain.
  ///
  /// In en, this message translates to:
  /// **'Total votes: blockchain {chain}, app {app}'**
  String concernProofChain(String chain, String app);

  /// No description provided for @concernProofMine.
  ///
  /// In en, this message translates to:
  /// **'Your votes: app {app}, blockchain {chain}'**
  String concernProofMine(String app, String chain);

  /// No description provided for @concernProofTx.
  ///
  /// In en, this message translates to:
  /// **'Your votes on the blockchain'**
  String get concernProofTx;

  /// No description provided for @concernProofBlock.
  ///
  /// In en, this message translates to:
  /// **'Block {block}'**
  String concernProofBlock(String block);

  /// No description provided for @concernProofOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get concernProofOpen;

  /// No description provided for @concernProofContract.
  ///
  /// In en, this message translates to:
  /// **'Open the public contract'**
  String get concernProofContract;

  /// No description provided for @concernProofCode.
  ///
  /// In en, this message translates to:
  /// **'Report code: {code}'**
  String concernProofCode(String code);

  /// No description provided for @concernNotSatisfied.
  ///
  /// In en, this message translates to:
  /// **'I am not satisfied'**
  String get concernNotSatisfied;

  /// No description provided for @concernReopened.
  ///
  /// In en, this message translates to:
  /// **'Sent to the election office for a manual review.'**
  String get concernReopened;

  /// No description provided for @candHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Your election history'**
  String get candHistoryTitle;

  /// No description provided for @candHistoryContested.
  ///
  /// In en, this message translates to:
  /// **'Elections contested'**
  String get candHistoryContested;

  /// No description provided for @candHistoryWon.
  ///
  /// In en, this message translates to:
  /// **'Won'**
  String get candHistoryWon;

  /// No description provided for @candHistoryVotes.
  ///
  /// In en, this message translates to:
  /// **'Total votes received'**
  String get candHistoryVotes;

  /// No description provided for @loginAsCandidate.
  ///
  /// In en, this message translates to:
  /// **'Login as a candidate'**
  String get loginAsCandidate;

  /// No description provided for @candLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Candidate login'**
  String get candLoginTitle;

  /// No description provided for @candLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the email and password the election office gave you.'**
  String get candLoginSubtitle;

  /// No description provided for @candLoginNotCandidate.
  ///
  /// In en, this message translates to:
  /// **'This is not a candidate account. Use the normal login instead.'**
  String get candLoginNotCandidate;

  /// No description provided for @candLoginBack.
  ///
  /// In en, this message translates to:
  /// **'Back to voter login'**
  String get candLoginBack;

  /// No description provided for @landingSubtitleShort.
  ///
  /// In en, this message translates to:
  /// **'Vote from your phone in elections you are eligible for. Safe, private, and checked on a public blockchain.'**
  String get landingSubtitleShort;

  /// No description provided for @landingStepsShort.
  ///
  /// In en, this message translates to:
  /// **'3 simple steps'**
  String get landingStepsShort;

  /// No description provided for @landingHeadline2.
  ///
  /// In en, this message translates to:
  /// **'Secure online voting, on blockchain'**
  String get landingHeadline2;

  /// No description provided for @landingSubtitle2.
  ///
  /// In en, this message translates to:
  /// **'Vote from anywhere on your phone. Every vote is stored on the blockchain, so nobody can change it.'**
  String get landingSubtitle2;

  /// No description provided for @landingBox1Title.
  ///
  /// In en, this message translates to:
  /// **'Stored on blockchain'**
  String get landingBox1Title;

  /// No description provided for @landingBox1Body.
  ///
  /// In en, this message translates to:
  /// **'Every vote is saved on a public blockchain.'**
  String get landingBox1Body;

  /// No description provided for @landingBox2Title.
  ///
  /// In en, this message translates to:
  /// **'Tamper-proof'**
  String get landingBox2Title;

  /// No description provided for @landingBox2Body.
  ///
  /// In en, this message translates to:
  /// **'Once recorded, a vote can never be changed or deleted.'**
  String get landingBox2Body;

  /// No description provided for @landingBox3Title.
  ///
  /// In en, this message translates to:
  /// **'Vote from anywhere'**
  String get landingBox3Title;

  /// No description provided for @landingBox3Body.
  ///
  /// In en, this message translates to:
  /// **'Vote online from your phone, wherever you are.'**
  String get landingBox3Body;

  /// No description provided for @landingBox4Title.
  ///
  /// In en, this message translates to:
  /// **'Audit and verify'**
  String get landingBox4Title;

  /// No description provided for @landingBox4Body.
  ///
  /// In en, this message translates to:
  /// **'Anyone can re-check the result with an audit report.'**
  String get landingBox4Body;

  /// No description provided for @landingBox5Title.
  ///
  /// In en, this message translates to:
  /// **'Live counts'**
  String get landingBox5Title;

  /// No description provided for @landingBox5Body.
  ///
  /// In en, this message translates to:
  /// **'Votes are counted the moment they are cast.'**
  String get landingBox5Body;

  /// No description provided for @landingBox6Title.
  ///
  /// In en, this message translates to:
  /// **'Verified voters'**
  String get landingBox6Title;

  /// No description provided for @landingBox6Body.
  ///
  /// In en, this message translates to:
  /// **'CNIC and face check keep fake accounts out.'**
  String get landingBox6Body;

  /// No description provided for @landingHowTitle2.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get landingHowTitle2;

  /// No description provided for @errNotCnic.
  ///
  /// In en, this message translates to:
  /// **'This does not look like a CNIC. Place the front of your CNIC flat in good light and take a clear photo.'**
  String get errNotCnic;

  /// No description provided for @errNoCnicPhoto.
  ///
  /// In en, this message translates to:
  /// **'We could not see the portrait photo on this card. Take a clear photo of the front of your CNIC with your picture visible.'**
  String get errNoCnicPhoto;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {email}. Enter it here.'**
  String verifyEmailSent(String email);

  /// No description provided for @verifyEmailFor.
  ///
  /// In en, this message translates to:
  /// **'We need to check that {email} is yours.'**
  String verifyEmailFor(String email);

  /// No description provided for @verifyEmailCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code from the email'**
  String get verifyEmailCodeLabel;

  /// No description provided for @verifyEmailButton.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyEmailButton;

  /// No description provided for @verifyEmailResend.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get verifyEmailResend;

  /// No description provided for @verifyEmailResendIn.
  ///
  /// In en, this message translates to:
  /// **'Send a new code in {seconds} s'**
  String verifyEmailResendIn(int seconds);

  /// No description provided for @verifyEmailChange.
  ///
  /// In en, this message translates to:
  /// **'Change email address'**
  String get verifyEmailChange;

  /// No description provided for @verifyEmailSpamHint.
  ///
  /// In en, this message translates to:
  /// **'The code works for 10 minutes. If you do not see the email, check your spam folder.'**
  String get verifyEmailSpamHint;

  /// No description provided for @errCodeFormat.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code.'**
  String get errCodeFormat;

  /// No description provided for @errCodeWrong.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong. Please check it and try again.'**
  String get errCodeWrong;

  /// No description provided for @errCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Request a new one.'**
  String get errCodeExpired;

  /// No description provided for @errCodeAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong codes. Request a new one.'**
  String get errCodeAttempts;

  /// No description provided for @errCodeDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'Too many codes requested today. Please try again tomorrow.'**
  String get errCodeDailyLimit;

  /// No description provided for @errEmailNotSent.
  ///
  /// In en, this message translates to:
  /// **'We could not send the email. Please try again in a few minutes.'**
  String get errEmailNotSent;

  /// No description provided for @errEmailUnverified.
  ///
  /// In en, this message translates to:
  /// **'Please verify your email address first.'**
  String get errEmailUnverified;

  /// No description provided for @errEmailAlreadyVerified.
  ///
  /// In en, this message translates to:
  /// **'This email address is already verified.'**
  String get errEmailAlreadyVerified;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
