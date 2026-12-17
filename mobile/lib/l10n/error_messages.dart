import 'package:flutter/widgets.dart';

import 'generated/app_localizations.dart';

/// Turns the messages the app and the server produce (always English) into the
/// voter's language.
///
/// Messages come from three places: the app's own checks, the voting API and
/// the camera / image code. They arrive as plain strings, so this maps the
/// known ones to translations and leaves anything unknown as it is.
String localizeMessage(AppLocalizations l10n, String message) {
  final text = _normalize(message);
  if (text.isEmpty) return message;

  final exact = _exact(l10n)[text];
  if (exact != null) return exact;

  // Technical network text (e.g. "Dio connectionError: … | url: …") must never
  // reach a voter; show a plain explanation instead.
  if (text.startsWith('dio ') || text.contains('| url:')) {
    return text.contains('timeout') || text.contains('timed out')
        ? l10n.errTimeout
        : l10n.errNetwork;
  }
  if (text.startsWith('unexpected error')) return l10n.errUnexpected;
  if (text.startsWith('unable to start the camera (')) return l10n.errCameraStart;

  return message;
}

String _normalize(String message) {
  return message
      .toLowerCase()
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .replaceAll(RegExp(r'[.!]+$'), '');
}

Map<String, String> _exact(AppLocalizations l) => {
      // Sign in / register
      'email or cnic is required': l.errIdentifierRequired,
      'password is required': l.errPasswordRequired,
      'full name is required': l.errFullNameRequired,
      'full name must not exceed 120 characters': l.errNameTooLong,
      'email address is required': l.errEmailRequired,
      'email is required': l.errEmailRequired,
      'enter a valid email address': l.errEmailInvalid,
      'a valid email address is required': l.errEmailInvalid,
      'email address cannot contain spaces':
          l.errEmailSpace,
      'email address must contain @, for example name@gmail.com':
          l.errEmailMissingAt,
      'email address can contain only one @':
          l.errEmailExtraAt,
      'email address needs a name before the @':
          l.errEmailMissingName,
      'email address needs a domain after the @, for example gmail.com':
          l.errEmailMissingDomain,
      'email address is incomplete. it must end like gmail.com or yahoo.com':
          l.errEmailIncomplete,
      'email address has a dot in the wrong place':
          l.errEmailDots,
      'email address contains a character that is not allowed':
          l.errEmailCharacters,
      'email address is too long':
          l.errEmailTooLong,
      'phone number is required': l.errPhoneRequired,
      'a valid phone number is required': l.errPhoneInvalid,
      'phone number is too short. check the digits after the country code':
          l.errPhoneShort,
      'phone number is too long. check the digits after the country code':
          l.errPhoneLong,
      'phone number: a pakistani mobile number has 10 digits and starts with 3, for example 300 1234567':
          l.errPhonePakistan,
      'password must be at least 8 characters': l.errPasswordShort,
      'passwords do not match': l.errPasswordMismatch,
      'password reset is not available yet. please contact support':
          l.errResetUnavailable,
      'please sign in with your registered email address':
          l.errSignInWithEmail,
      'invalid email or password': l.errInvalidCredentials,
      'email is already registered': l.errEmailTaken,
      'enter the 6-digit code':
          l.errCodeFormat,
      'the code is wrong. please check it and try again':
          l.errCodeWrong,
      'this code has expired. request a new one':
          l.errCodeExpired,
      'too many wrong codes. request a new one':
          l.errCodeAttempts,
      'too many codes requested today. please try again tomorrow':
          l.errCodeDailyLimit,
      'we could not send the email. please try again in a few minutes':
          l.errEmailNotSent,
      'please verify your email address first':
          l.errEmailUnverified,
      'this email address is already verified':
          l.errEmailAlreadyVerified,
      'cnic is already registered': l.errCnicTaken,
      'cnic is already registered to another account': l.errCnicTaken,
      'authentication required': l.errSessionExpired,
      'invalid or expired token': l.errSessionExpired,
      'insufficient permissions': l.errNoPermission,
      'validation failed': l.errValidation,
      'user not found': l.errUserNotFound,
      'voter not found': l.errUserNotFound,

      // Elections and voting
      'election not found': l.errElectionNotFound,
      'candidate not found': l.errCandidateNotFound,
      'voting is not open for this election': l.errVotingClosed,
      'you have already voted in this election': l.errAlreadyVoted,
      'only verified and approved voters can vote': l.errNotApproved,
      'results are available after voting ends': l.errResultsLater,
      'you have not voted in this election': l.errNotVoted,
      'the ledger is busy, please try again': l.errLedgerBusy,
      'already voted': l.confirmAlreadyVoted,

      // Verification (server)
      'cnic image is required': l.errCnicImageRequired,
      'upload both cnic images before submitting': l.errUploadBoth,
      'verification has already been submitted': l.errAlreadySubmitted,
      'verification is already complete': l.errVerificationComplete,
      'documents cannot change after verification is submitted':
          l.errDocumentsLocked,
      'images must be jpeg, png or webp': l.errImageType,
      'unsupported file type': l.errImageType,
      'unable to reach ocr service': l.errOcrUnavailable,
      'cnic must be in the format 35202-1234567-1': l.errCnicFormat,
      'cnic number is required': l.errCnicRequired,
      'cnic is required': l.errCnicRequired,
      'this cnic is not on the voter list. check the number, or contact the election office':
          l.errNotOnVoterList,
      'the name does not match the voter list for this cnic. enter your name exactly as on your cnic':
          l.errNameNotOnList,
      'this voter is already registered with another account':
          l.errVoterAlreadyRegistered,
      'the cnic on this card does not match the cnic you registered with. scan your own cnic':
          l.errCnicNotYours,
      'your selfie does not match your photo on the voter list. repeat the face check in good light, facing the camera':
          l.errFaceMismatch,
      'you are not eligible to vote in this election': l.ballotNotEligibleTitle,
      'current password is incorrect': l.errCurrentPasswordWrong,
      'your candidate profile was removed. contact the election office':
          l.errCandidateRemoved,

      // Generic / network
      'something went wrong. please try again': l.errUnexpected,
      'request failed. please try again': l.errUnexpected,
      'unexpected response from authentication api': l.errUnexpected,
      'empty response from authentication api': l.errUnexpected,
      'login response did not include an access token': l.errUnexpected,
      'login response did not include user data': l.errUnexpected,
      'unexpected response from verification api': l.errUnexpected,
      'empty response from verification api': l.errUnexpected,
      'connection timed out. check your network and try again': l.errTimeout,
      'network request failed. please try again': l.errNetwork,
      'unable to reach the server. check your connection and api url':
          l.errNetwork,

      // Verification (app)
      'cnic front image is missing. please upload again':
          l.errCnicFrontMissing,
      'unable to continue verification. please try again': l.errVerifyContinue,
      'unable to upload your documents. please try again': l.errVerifyUpload,
      'cnic is missing or invalid. go back and enter your cnic (35202-1234567-1) on the review screen':
          l.errCnicInvalidReview,
      'unable to submit verification. please try again': l.errVerifySubmit,
      'your saved cnic photo is no longer available on this device. please capture the missing side again':
          l.errCnicPhotoGone,
      'enter a valid cnic in the format 35202-1234567-1 before continuing':
          l.errCnicFormatBefore,
      'the server did not confirm all documents. please try again':
          l.errServerDocs,
      'verification data is incomplete. please restart the flow':
          l.errVerifyIncomplete,
      'your selfie is missing. please repeat the face liveness check':
          l.errSelfieMissing,
      'no verification photos to upload': l.errNoPhotos,
      'unable to read the cnic image. please try another photo': l.errReadCnic,
      'this does not look like a cnic. place the front of your cnic flat in good light and take a clear photo.':
          l.errNotCnic,
      'we could not see the portrait photo on this card. take a clear photo of the front of your cnic with your picture visible.':
          l.errNoCnicPhoto,
      'unable to read the cnic. please upload a clearer image':
          l.errReadCnicClearer,
      'a verification photo is no longer available on this device. please capture it again':
          l.errPhotoGone,
      'unable to prepare a verification photo. please capture it again':
          l.errPrepPhoto,

      // Camera and selfie
      'no front camera was found on this device': l.errNoFrontCamera,
      'camera is not ready. please try again': l.errCameraNotReady,
      'could not capture your selfie. please try again': l.errCaptureFailed,
      'camera access is required for the liveness check. allow camera access for votechain in your device settings, then try again':
          l.errCameraPermission,
      'unable to start the camera. please try again': l.errCameraStart,
      'unable to analyse the camera feed. please try again': l.errCameraAnalyse,
      'your selfie is no longer available. please repeat the liveness check':
          l.errSelfieGone,
      'could not analyse your selfie. please repeat the liveness check':
          l.errSelfieAnalyse,
      'no face was found in the captured selfie. please try again in good lighting':
          l.errNoFaceInSelfie,
      'more than one face was found in the selfie. make sure only you are in the frame':
          l.errManyFacesInSelfie,
      'no selfie was captured. please complete the liveness check':
          l.errNoSelfie,
      'could not check your selfie. please try again': l.errSelfieCheck,
    };

/// `context.localize(message)`: a message translated for the current language.
extension LocalizedMessages on BuildContext {
  String localize(String message) =>
      localizeMessage(AppLocalizations.of(this), message);
}
