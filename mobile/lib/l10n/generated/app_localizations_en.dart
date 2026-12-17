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
  String get splashTagline => 'Secure, transparent mobile voting';

  @override
  String get splashStatus => 'Preparing VoteChain…';

  @override
  String get splashSlow => 'Still getting things ready…';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonNext => 'Next';

  @override
  String get commonGetStarted => 'Get started';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonLanguage => 'Language';

  @override
  String get languageSheetTitle => 'Choose your language';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonBack => 'Back';

  @override
  String get commonTryAgain => 'Try again';

  @override
  String get commonSomethingWrong => 'Something went wrong';

  @override
  String stepOf(int current, int total) {
    return 'STEP $current OF $total';
  }

  @override
  String stepSemantics(int current, int total, String name) {
    return 'Step $current of $total: $name';
  }

  @override
  String get securityFooter =>
      'Your data is encrypted and secured using blockchain technology.';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Log in to continue voting securely.';

  @override
  String get identifierLabel => 'Email or CNIC';

  @override
  String get identifierHint => 'Enter email or CNIC';

  @override
  String get passwordLabel => 'Password';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get forgotPasswordLink => 'Forgot password?';

  @override
  String get loginButton => 'Log in';

  @override
  String get loginLoading => 'Securing connection…';

  @override
  String get noAccountPrefix => 'Don\'t have an account? ';

  @override
  String get registerLink => 'Register';

  @override
  String get registerStep => 'Personal Information';

  @override
  String get registerTitle => 'Create your account';

  @override
  String get registerSubtitle => 'Enter your details to get started.';

  @override
  String get fullNameLabel => 'Full Name';

  @override
  String get fullNameHint => 'Enter your full name';

  @override
  String get emailLabel => 'Email Address';

  @override
  String get phoneLabel => 'Phone Number';

  @override
  String get passwordHint => 'Min. 8 characters';

  @override
  String get confirmPasswordLabel => 'Confirm Password';

  @override
  String get confirmPasswordHint => 'Repeat your password';

  @override
  String get registerInfo =>
      'The next step verifies your identity with your CNIC and your face, so that voting stays secure.';

  @override
  String get haveAccountPrefix => 'Already have an account? ';

  @override
  String get loginLink => 'Login';

  @override
  String get forgotTitle => 'Forgot password?';

  @override
  String get forgotSubtitle => 'Enter your registered email or CNIC.';

  @override
  String get forgotHint => 'Email or CNIC';

  @override
  String get forgotUnavailable => 'Password reset is not available yet.';

  @override
  String get sendResetLink => 'Send Reset Link';

  @override
  String get sendingLabel => 'Sending…';

  @override
  String get backToLogin => 'Back to Login';

  @override
  String get resetLinkSent => 'Password reset link sent successfully.';

  @override
  String get errIdentifierRequired => 'Email or CNIC is required.';

  @override
  String get errPasswordRequired => 'Password is required.';

  @override
  String get errFullNameRequired => 'Full name is required.';

  @override
  String get errNameTooLong => 'Full name must not exceed 120 characters.';

  @override
  String get errEmailRequired => 'Email address is required.';

  @override
  String get errEmailInvalid => 'Enter a valid email address.';

  @override
  String get errEmailSpace => 'Email address cannot contain spaces.';

  @override
  String get errEmailMissingAt =>
      'Email address must contain @, for example name@gmail.com.';

  @override
  String get errEmailExtraAt => 'Email address can contain only one @.';

  @override
  String get errEmailMissingName => 'Email address needs a name before the @.';

  @override
  String get errEmailMissingDomain =>
      'Email address needs a domain after the @, for example gmail.com.';

  @override
  String get errEmailIncomplete =>
      'Email address is incomplete. It must end like gmail.com or yahoo.com.';

  @override
  String get errEmailDots => 'Email address has a dot in the wrong place.';

  @override
  String get errEmailCharacters =>
      'Email address contains a character that is not allowed.';

  @override
  String get errEmailTooLong => 'Email address is too long.';

  @override
  String get errPhoneRequired => 'Phone number is required.';

  @override
  String get errPhoneInvalid => 'Enter a valid phone number.';

  @override
  String get errPasswordShort => 'Password must be at least 8 characters.';

  @override
  String get errPasswordMismatch => 'Passwords do not match.';

  @override
  String get errResetUnavailable =>
      'Password reset is not available yet. Please contact support.';

  @override
  String get errSignInWithEmail =>
      'Please sign in with your registered email address.';

  @override
  String get errNetwork =>
      'Can\'t reach the server. Check your internet connection and try again.';

  @override
  String get errTimeout => 'The request took too long. Please try again.';

  @override
  String get errUnexpected => 'Something went wrong. Please try again.';

  @override
  String get errInvalidCredentials => 'Incorrect email or password.';

  @override
  String get errEmailTaken => 'This email is already registered.';

  @override
  String get errCnicTaken =>
      'This CNIC is already registered to another account.';

  @override
  String get errSessionExpired =>
      'Your session has expired. Please log in again.';

  @override
  String get errNoPermission => 'You do not have permission to do this.';

  @override
  String get errValidation => 'Please check the details you entered.';

  @override
  String get errUserNotFound => 'Account not found.';

  @override
  String get errElectionNotFound => 'Election not found.';

  @override
  String get errCandidateNotFound => 'Candidate not found.';

  @override
  String get errVotingClosed => 'Voting is not open for this election.';

  @override
  String get errAlreadyVoted => 'You have already voted in this election.';

  @override
  String get errNotApproved => 'Only verified and approved voters can vote.';

  @override
  String get errResultsLater => 'Results are available after voting ends.';

  @override
  String get errNotVoted => 'You have not voted in this election.';

  @override
  String get errLedgerBusy => 'The system is busy. Please try again.';

  @override
  String get errCnicImageRequired => 'A CNIC image is required.';

  @override
  String get errUploadBoth => 'Upload both CNIC images before submitting.';

  @override
  String get errAlreadySubmitted => 'Verification has already been submitted.';

  @override
  String get errVerificationComplete => 'Verification is already complete.';

  @override
  String get errDocumentsLocked =>
      'Documents cannot be changed after verification is submitted.';

  @override
  String get errImageType => 'Images must be JPEG, PNG or WebP.';

  @override
  String get errOcrUnavailable =>
      'The document scanner is unavailable right now. Please try again shortly.';

  @override
  String get errCnicFormat => 'CNIC must be in the format 35202-1234567-1.';

  @override
  String get errCnicRequired => 'CNIC number is required.';

  @override
  String homeGreetingMorning(String name) {
    return 'Good Morning, $name';
  }

  @override
  String homeGreetingAfternoon(String name) {
    return 'Good Afternoon, $name';
  }

  @override
  String homeGreetingEvening(String name) {
    return 'Good Evening, $name';
  }

  @override
  String get homeVoterFallback => 'Voter';

  @override
  String get homeVerifiedVoter => 'Verified Voter';

  @override
  String get homeVoterLabel => 'Voter';

  @override
  String get homeViewActive => 'View active election';

  @override
  String get homeNoActive => 'No active elections right now';

  @override
  String get homeQuickActions => 'Quick Actions';

  @override
  String get homeBrowseElections => 'Browse Elections';

  @override
  String get homeElectionResults => 'Election Results';

  @override
  String get homeSignOutTitle => 'Sign out?';

  @override
  String get homeSignOutMessage => 'You will need to sign in again to vote.';

  @override
  String get homeSignOut => 'Sign out';

  @override
  String get homeBadgeVerified => 'Identity Verified';

  @override
  String get homeBadgePending => 'Verification pending';

  @override
  String get homeIdentityVerifiedTitle => 'Your Identity is Verified';

  @override
  String get homeIdentityReviewTitle => 'Your identity is under review';

  @override
  String get homeCheckIdentity => 'Identity verified';

  @override
  String get homeCheckFace => 'Face registered';

  @override
  String get homeCheckEligible => 'Eligible to vote';

  @override
  String get homeStatActive => 'Active\nElections';

  @override
  String get homeStatUpcoming => 'Upcoming\nElections';

  @override
  String get homeStatVoted => 'Elections You\nVoted In';

  @override
  String get electionsTitle => 'Elections';

  @override
  String get electionsAvailable => 'Available Elections';

  @override
  String get electionsSearchHint => 'Search elections or candidates…';

  @override
  String get electionsEmptyTitle => 'No elections found';

  @override
  String get electionsEmptyFiltered => 'Try a different filter or search term.';

  @override
  String get electionsEmptyNone =>
      'There are no elections available right now. Pull down to refresh.';

  @override
  String get filterAll => 'All';

  @override
  String get filterActive => 'Active';

  @override
  String get filterUpcoming => 'Upcoming';

  @override
  String get filterEnded => 'Ended';

  @override
  String get phaseActive => 'Active';

  @override
  String get phaseUpcoming => 'Upcoming';

  @override
  String get phaseEnded => 'Ended';

  @override
  String get phaseClosed => 'Closed';

  @override
  String get badgeVoted => 'Voted';

  @override
  String electionCandidates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count candidates',
      one: '1 candidate',
    );
    return '$_temp0';
  }

  @override
  String electionEndsIn(String duration) {
    return 'Ends in $duration';
  }

  @override
  String electionStartsIn(String duration) {
    return 'Starts in $duration';
  }

  @override
  String electionEndedOn(String date) {
    return 'Ended $date';
  }

  @override
  String durationDaysHours(int days, int hours) {
    return '${days}d ${hours}h';
  }

  @override
  String durationDays(int days) {
    return '${days}d';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String durationHours(int hours) {
    return '${hours}h';
  }

  @override
  String durationMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String get durationUnderMinute => '<1m';

  @override
  String get actionViewAndVote => 'View Details & Vote';

  @override
  String get actionViewReceipt => 'View Receipt';

  @override
  String get actionViewResults => 'View Results';

  @override
  String actionStarts(String date) {
    return 'Starts $date';
  }

  @override
  String actionVotingStarts(String date) {
    return 'Voting starts $date';
  }

  @override
  String get actionCastVote => 'Cast Your Vote';

  @override
  String get detailsTitle => 'Election Details';

  @override
  String get detailsLive => 'Live Election';

  @override
  String get detailsTotalCandidates => 'Total Candidates';

  @override
  String get detailsStatus => 'Status';

  @override
  String get detailsAbout => 'About this Election';

  @override
  String get detailsTimeline => 'Voting Timeline';

  @override
  String get detailsStarts => 'Voting Starts';

  @override
  String get detailsEnds => 'Voting Ends';

  @override
  String get detailsCandidates => 'Candidates';

  @override
  String get detailsNoCandidates => 'No candidates have been added yet.';

  @override
  String get detailsRules => 'Election Rules';

  @override
  String get rule1Title => 'One vote per voter';

  @override
  String get rule1Body =>
      'Each verified voter can cast exactly one ballot. A vote cannot be changed once submitted.';

  @override
  String get rule2Title => 'Verifiable on the blockchain';

  @override
  String get rule2Body =>
      'Every vote is recorded on the Ethereum blockchain and your receipt links to the transaction on Etherscan.';

  @override
  String get rule3Title => 'Results after voting closes';

  @override
  String get rule3Body => 'Results are published once the voting period ends.';

  @override
  String get candidateProfileTitle => 'Candidate Profile';

  @override
  String get candidateMissingTitle => 'Candidate not found';

  @override
  String get candidateMissingBody =>
      'This candidate is no longer part of the election.';

  @override
  String get candidateSelect => 'Select Candidate';

  @override
  String get candidateSymbolTitle => 'Election symbol';

  @override
  String candidateSymbol(String symbol) {
    return 'Election symbol: $symbol';
  }

  @override
  String get candidateManifesto => 'Manifesto';

  @override
  String get candidateNoManifesto =>
      'This candidate has not published a manifesto.';

  @override
  String candidateSelectedSemantics(String name) {
    return '$name, selected';
  }

  @override
  String get candidateViewProfile => 'View Profile';

  @override
  String get ballotTitle => 'Ballot';

  @override
  String get ballotStamp => 'VOTE';

  @override
  String get ballotChoose => 'Choose your candidate';

  @override
  String get ballotSelectOne => 'Select one candidate to continue.';

  @override
  String get ballotAlreadyVotedTitle => 'You have already voted';

  @override
  String get ballotAlreadyVotedBody =>
      'Your ballot for this election has been recorded.';

  @override
  String get ballotNotOpenTitle => 'Voting is not open';

  @override
  String get ballotNotOpenBody =>
      'This election is not accepting votes right now.';

  @override
  String get ballotBackToElection => 'Back to election';

  @override
  String get confirmStepIdentity => 'Identity';

  @override
  String get confirmStepBallot => 'Ballot';

  @override
  String get confirmStepReview => 'Review';

  @override
  String get confirmStepLedger => 'Record';

  @override
  String get confirmAlreadyVoted => 'Already voted.';

  @override
  String get confirmTitle => 'Review your vote';

  @override
  String get confirmRecordingTitle => 'Recording Vote';

  @override
  String get confirmMissingTitle => 'Candidate not found';

  @override
  String get confirmMissingBody => 'Please go back and choose a candidate.';

  @override
  String get confirmChangeSelection => 'Change selection';

  @override
  String get confirmAbout => 'You are about to cast your official vote.';

  @override
  String get confirmButton => 'Confirm and cast vote';

  @override
  String get confirmImportant => 'Important';

  @override
  String get confirmWarning =>
      'Once your vote is submitted, it cannot be changed. It will be permanently recorded on the blockchain.';

  @override
  String get recordingTitle => 'Recording Your Vote';

  @override
  String get recordingBody =>
      'Please wait while your vote is securely recorded on the blockchain.';

  @override
  String get recordingSemantics => 'Recording your vote';

  @override
  String get recordingStepSelection => 'Selection confirmed';

  @override
  String get recordingStepLedger => 'Recording on the blockchain';

  @override
  String get recordingCaption => 'Sending your ballot to the blockchain…';

  @override
  String get recordingStepReceipt => 'Issuing your receipt';

  @override
  String get recordingFooter => 'Your vote cannot be modified once confirmed.';

  @override
  String get receiptTitle => 'Receipt';

  @override
  String get receiptHeading => 'Your vote has been recorded';

  @override
  String get receiptPending => 'Vote submitted';

  @override
  String get receiptDetails => 'View verification details';

  @override
  String get receiptCopy => 'Copy receipt';

  @override
  String get receiptCopied => 'Receipt copied to clipboard';

  @override
  String get receiptOnChain => 'Recorded securely on the Ethereum blockchain';

  @override
  String get receiptOnLedger =>
      'Your vote is saved. Recording it on the blockchain is in progress.';

  @override
  String get receiptIssuer => 'Receipt issuer';

  @override
  String get receiptConfirmed => 'Confirmed';

  @override
  String get receiptElection => 'Election';

  @override
  String get receiptCandidate => 'Candidate';

  @override
  String get receiptNumber => 'Receipt No.';

  @override
  String get receiptCastAt => 'Cast At';

  @override
  String get receiptTransaction => 'Ethereum Transaction (Sepolia)';

  @override
  String get receiptCopyLink => 'Copy Etherscan link';

  @override
  String get receiptVerify => 'Verify on Etherscan';

  @override
  String get receiptId => 'Receipt ID';

  @override
  String get receiptFooter =>
      'Your vote is recorded on the Ethereum blockchain and cannot be changed by anyone. Tap \"Verify on Etherscan\" to check it yourself.';

  @override
  String get receiptBack => 'Back to Elections';

  @override
  String get receiptOpenFailed => 'Could not open Etherscan';

  @override
  String get receiptLinkCopied => 'Etherscan link copied to clipboard';

  @override
  String get resultsTitle => 'Results';

  @override
  String get resultsHeading => 'Election Results';

  @override
  String resultsVotesCast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votes cast',
      one: '1 vote cast',
    );
    return '$_temp0';
  }

  @override
  String resultsVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votes',
      one: '1 vote',
    );
    return '$_temp0';
  }

  @override
  String get resultsEmpty => 'No results are available for this election.';

  @override
  String resultsShare(String name) {
    return '$name share';
  }

  @override
  String get verifyStepLabel => 'Identity Verification';

  @override
  String get uploadTitle => 'Verify Your Identity';

  @override
  String get uploadBody =>
      'Upload clear images of your CNIC to verify your identity before participating in elections. This process is fully automated and encrypted.';

  @override
  String get uploadEncTitle => 'End-to-End Encrypted';

  @override
  String get uploadEncSub => 'Your data is secured using AES-256 encryption.';

  @override
  String get uploadOcrTitle => 'AI OCR Processing';

  @override
  String get uploadOcrSub => 'Automated character recognition for speed.';

  @override
  String get uploadPrivacyTitle => 'Personal Data Protected';

  @override
  String get uploadPrivacySub => 'Compliant with global privacy standards.';

  @override
  String get uploadFront => 'Front Side of CNIC';

  @override
  String get uploadBack => 'Back Side of CNIC';

  @override
  String get cardUploaded => 'Uploaded';

  @override
  String get cardRequired => 'Required';

  @override
  String get cardCaptured => 'Document captured successfully';

  @override
  String get cardTap => 'Tap to capture or upload';

  @override
  String get cardSupported => 'Supported: JPG, PNG (max 5 MB)';

  @override
  String get scanTitle => 'Scanning Your CNIC';

  @override
  String get scanBody =>
      'Please wait while our AI securely extracts your identity information.';

  @override
  String get scanUploadTitle => 'Upload Complete';

  @override
  String get scanUploadSub => 'Securely transferred';

  @override
  String get scanDetectTitle => 'Detecting Document';

  @override
  String get scanDetectSub => 'CNIC front recognised';

  @override
  String get scanExtractTitle => 'Extracting Information';

  @override
  String get scanExtractSub => 'Reading the card details…';

  @override
  String get scanFaceTitle => 'Face Verification';

  @override
  String get scanFaceSub => 'Pending';

  @override
  String get scanProcessing => 'PROCESSING';

  @override
  String get reviewReturn => 'Return to Upload';

  @override
  String get reviewTitle => 'Confirm Your Information';

  @override
  String get reviewBody =>
      'Our AI extracted the following details from your CNIC. Please verify them against your physical document.';

  @override
  String get reviewAnalysis => 'Document Analysis';

  @override
  String get reviewOcr => 'OCR Confidence: ';

  @override
  String get fieldFullName => 'Full Name';

  @override
  String get fieldCnic => 'CNIC Number';

  @override
  String get fieldDob => 'Date of Birth';

  @override
  String get fieldGender => 'Gender';

  @override
  String get fieldFather => 'Father\'s/Husband\'s Name';

  @override
  String get fieldIssue => 'Issue Date';

  @override
  String get fieldExpiry => 'Expiry Date';

  @override
  String get reviewNote =>
      'If any information is incorrect, please edit before continuing. This data will be cryptographically hashed and linked to your biometric identity.';

  @override
  String get reviewCheckField => 'Please check this against your card';

  @override
  String get reviewContinue => 'Continue to Verification';

  @override
  String reviewEditTitle(String field) {
    return 'Edit $field';
  }

  @override
  String get pendingTitle => 'Verification Submitted Successfully';

  @override
  String get pendingBody =>
      'Your identity documents have been received. An administrator will review your submission before you can access the voting platform.';

  @override
  String get pendingTime => 'Within 24 Hours';

  @override
  String get pendingReturn => 'Return to Login';

  @override
  String get pendingSupport => 'Contact Support';

  @override
  String get pendingSupportMail => 'Support: support@votechain.app';

  @override
  String get tlDone => 'Completed';

  @override
  String get tlOcr => 'OCR Verification';

  @override
  String get tlFace => 'Face Registration';

  @override
  String get tlWaiting => 'Waiting for Admin Approval';

  @override
  String get tlWaitingSub => 'Our team is validating your data';

  @override
  String get faceProcTitle => 'Preparing Your Verification';

  @override
  String get faceProcBody =>
      'Checking your selfie and securely uploading your CNIC photos for administrator review.';

  @override
  String get faceProcDetected => 'Face Detected in Selfie';

  @override
  String get faceProcOptimize => 'Optimizing Photos';

  @override
  String get faceProcUpload => 'Uploading CNIC Photos & Selfie';

  @override
  String get faceProcReady => 'Ready for Admin Review';

  @override
  String get faceRecaptureCnic => 'Recapture CNIC Photo';

  @override
  String get faceRepeatLiveness => 'Repeat Liveness Check';

  @override
  String get faceRetryUpload => 'Retry Upload';

  @override
  String get faceBackToCapture => 'Back to Capture';

  @override
  String get faceRegTitle => 'Register Your Face';

  @override
  String get faceRegBody =>
      'A quick liveness check confirms a real person is present. Your selfie is reviewed by an administrator together with your CNIC.';

  @override
  String get faceTipLook => 'Look directly at the camera';

  @override
  String get faceTipGlasses => 'Remove glasses if possible';

  @override
  String get faceTipLight => 'Ensure good lighting';

  @override
  String get faceTipFrame => 'Keep face inside the frame';

  @override
  String get faceBadgeSecure => 'Stored Securely';

  @override
  String get faceBadgeLiveness => 'Liveness Check';

  @override
  String get faceBadgeOnly => 'Used Only For Voting';

  @override
  String get faceCapture => 'Capture Face';

  @override
  String get faceConsent =>
      'By proceeding, you agree to on-device face detection and to your selfie being uploaded for administrator review.';

  @override
  String get faceDoneTitle => 'Verification Complete';

  @override
  String get faceDoneBody =>
      'Your liveness check passed and your CNIC photos and selfie were uploaded. Submit them for administrator approval.';

  @override
  String get faceDoneLiveness => 'Liveness Check';

  @override
  String get faceDonePassed => 'Passed';

  @override
  String get faceDoneContinue => 'Continue to Approval';

  @override
  String get faceDoneUploading => 'Uploading documents…';

  @override
  String get faceDoneSubmitting => 'Submitting…';

  @override
  String get faceFixCnic => 'Fix CNIC Details';

  @override
  String get faceRegisterAgain => 'Register Face Again';

  @override
  String get liveAppBar => 'VoteChain | Identity Verification';

  @override
  String get liveHeading => 'Liveness Check';

  @override
  String get liveBody =>
      'Follow the prompts so we can confirm a real person is in front of the camera.';

  @override
  String get liveStepCentered => 'Face centered';

  @override
  String get liveStepBlink => 'Blink your eyes';

  @override
  String get liveStepTurn => 'Turn head left and right';

  @override
  String get liveStepStraight => 'Look straight';

  @override
  String get liveBadgeDevice => 'On-Device';

  @override
  String get liveBadgeLiveness => 'Liveness Detection';

  @override
  String get liveBadgeAdmin => 'Admin Review';

  @override
  String get liveAllowCamera => 'Allow Camera Access';

  @override
  String get liveTryAgain => 'Try Again';

  @override
  String get liveCapturing => 'Capturing…';

  @override
  String get liveInProgress => 'Liveness check in progress…';

  @override
  String get liveFooter =>
      'Your selfie is sent securely for administrator review and is never stored on-chain.';

  @override
  String get liveStarting => 'Starting camera…';

  @override
  String get liveCameraNeeded => 'Camera access needed';

  @override
  String get liveCameraUnavailable => 'Camera unavailable';

  @override
  String get liveHoldStill => 'Hold still — capturing selfie…';

  @override
  String get livePassed => 'Liveness check passed';

  @override
  String get liveNotCompleted => 'Check not completed';

  @override
  String get livePositionOval => 'Position your face inside the oval';

  @override
  String get liveTurnLeftSlow => 'Slowly turn your head to the left';

  @override
  String get liveTurnLeftNow => 'Now turn your head to the left';

  @override
  String get liveTurnRightSlow => 'Slowly turn your head to the right';

  @override
  String get liveTurnRightNow => 'Now turn your head to the right';

  @override
  String get liveLookStraight => 'Look straight at the camera';

  @override
  String get liveHintNoFace => 'Position your face inside the frame';

  @override
  String get liveHintMultiple => 'Only one person should be in the frame';

  @override
  String get liveHintCloser => 'Move a little closer';

  @override
  String get liveHintBack => 'Move a little further away';

  @override
  String get liveHintCenter => 'Center your face in the frame';

  @override
  String get liveFailNoFace =>
      'Your face left the frame. Keep your face inside the oval and try again.';

  @override
  String get liveFailMultiple =>
      'More than one face was detected. Make sure only you are in front of the camera and try again.';

  @override
  String get liveFailChanged =>
      'A different face was detected during the check. Please try again.';

  @override
  String get liveFailTimeout =>
      'The liveness check timed out. Find good lighting, follow the instructions and try again.';

  @override
  String get errCnicFrontMissing =>
      'CNIC front image is missing. Please upload again.';

  @override
  String get errVerifyContinue =>
      'Unable to continue verification. Please try again.';

  @override
  String get errVerifyUpload =>
      'Unable to upload your documents. Please try again.';

  @override
  String get errCnicInvalidReview =>
      'CNIC is missing or invalid. Go back and enter your CNIC (35202-1234567-1) on the review screen.';

  @override
  String get errVerifySubmit =>
      'Unable to submit verification. Please try again.';

  @override
  String get errCnicPhotoGone =>
      'Your saved CNIC photo is no longer available on this device. Please capture the missing side again.';

  @override
  String get errCnicFormatBefore =>
      'Enter a valid CNIC in the format 35202-1234567-1 before continuing.';

  @override
  String get errServerDocs =>
      'The server did not confirm all documents. Please try again.';

  @override
  String get errVerifyIncomplete =>
      'Verification data is incomplete. Please restart the flow.';

  @override
  String get errSelfieMissing =>
      'Your selfie is missing. Please repeat the face liveness check.';

  @override
  String get errNoPhotos => 'No verification photos to upload.';

  @override
  String get errReadCnic =>
      'Unable to read the CNIC image. Please try another photo.';

  @override
  String get errReadCnicClearer =>
      'Unable to read the CNIC. Please upload a clearer image.';

  @override
  String get errPhotoGone =>
      'A verification photo is no longer available on this device. Please capture it again.';

  @override
  String get errPrepPhoto =>
      'Unable to prepare a verification photo. Please capture it again.';

  @override
  String get errNoFrontCamera => 'No front camera was found on this device.';

  @override
  String get errCameraNotReady => 'Camera is not ready. Please try again.';

  @override
  String get errCaptureFailed =>
      'Could not capture your selfie. Please try again.';

  @override
  String get errCameraPermission =>
      'Camera access is required for the liveness check. Allow camera access for VoteChain in your device settings, then try again.';

  @override
  String get errCameraStart => 'Unable to start the camera. Please try again.';

  @override
  String get errCameraAnalyse =>
      'Unable to analyse the camera feed. Please try again.';

  @override
  String get errSelfieGone =>
      'Your selfie is no longer available. Please repeat the liveness check.';

  @override
  String get errSelfieAnalyse =>
      'Could not analyse your selfie. Please repeat the liveness check.';

  @override
  String get errNoFaceInSelfie =>
      'No face was found in the captured selfie. Please try again in good lighting.';

  @override
  String get errManyFacesInSelfie =>
      'More than one face was found in the selfie. Make sure only you are in the frame.';

  @override
  String get errNoSelfie =>
      'No selfie was captured. Please complete the liveness check.';

  @override
  String get errSelfieCheck => 'Could not check your selfie. Please try again.';

  @override
  String get faceProgressLabel => 'CURRENT PROGRESS';

  @override
  String get facePrivacyNote =>
      'Your CNIC photos and selfie are compressed on your device and sent over a secure connection for administrator review. They are never written to the blockchain.';

  @override
  String get faceLivePreview => 'Live Preview';

  @override
  String get faceLiveLink => 'Live Link Active';

  @override
  String get errPhoneShort =>
      'Phone number is too short. Check the digits after the country code.';

  @override
  String get errPhoneLong =>
      'Phone number is too long. Check the digits after the country code.';

  @override
  String get errPhonePakistan =>
      'Phone number: a Pakistani mobile number has 10 digits and starts with 3, for example 300 1234567.';

  @override
  String get phoneCountryTitle => 'Choose your country';

  @override
  String get phoneCountryTooltip => 'Country code';

  @override
  String get exitTitle => 'Exit VoteChain?';

  @override
  String get exitMessage => 'Do you want to close the app?';

  @override
  String get exitStay => 'Stay';

  @override
  String get exitConfirm => 'Exit';

  @override
  String get homeLiveTitle => 'Live Elections Right Now';

  @override
  String get homeLiveBadge => 'LIVE';

  @override
  String get homeLiveVoteNow => 'Vote now';

  @override
  String get homeLiveVoted => 'You have voted';

  @override
  String get filterVoted => 'Voted';

  @override
  String get electionsHeadingActive => 'Active Elections';

  @override
  String get electionsHeadingUpcoming => 'Upcoming Elections';

  @override
  String get electionsHeadingVoted => 'Elections You Voted In';

  @override
  String get resultsOfficial => 'Official Results';

  @override
  String get resultsEnded => 'Ended';

  @override
  String get resultsInProgress => 'In progress';

  @override
  String get resultsWinner => 'Winner';

  @override
  String get resultsLeading => 'Leading';

  @override
  String get resultsUncontested => 'Uncontested';

  @override
  String get resultsTied => 'Election tied';

  @override
  String get resultsTiedBody =>
      'These candidates received the same number of votes.';

  @override
  String get resultsNoVotesTitle => 'No votes were cast';

  @override
  String get resultsNoVotesBody =>
      'This election ended without any recorded votes.';

  @override
  String get resultsYourVote => 'Your vote';

  @override
  String get resultsYouVotedFor => 'You voted for this candidate';

  @override
  String get resultsStatTotal => 'Total votes';

  @override
  String get resultsStatMargin => 'Winner margin';

  @override
  String get resultsStatEnded => 'Ended on';

  @override
  String get resultsStatCandidates => 'Candidates';

  @override
  String get resultsRanking => 'Ranked results';

  @override
  String get resultsComparison => 'Head to head';

  @override
  String get resultsVerifiedTitle => 'Verified on blockchain';

  @override
  String get resultsVerifiedBody => 'Your vote can be checked independently.';

  @override
  String get resultsVerifiedAction => 'View your vote record';

  @override
  String get resultsCopy => 'Copy result summary';

  @override
  String get resultsCopied => 'Result summary copied';

  @override
  String resultsRowSemantics(
      String name, int rank, String votes, String percent) {
    return '$name, rank $rank, $votes, $percent';
  }

  @override
  String resultsMarginVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votes',
      one: '1 vote',
    );
    return '+$_temp0';
  }

  @override
  String resultsSummary(
      String title, String winner, String percent, String votes, int total) {
    return 'VoteChain result: $title\nWinner: $winner ($percent, $votes)\nTotal votes: $total';
  }

  @override
  String resultsSummaryTie(String title, int total) {
    return 'VoteChain result: $title\nThe election ended in a tie.\nTotal votes: $total';
  }

  @override
  String resultsSummaryNone(String title) {
    return 'VoteChain result: $title\nNo votes were cast.';
  }

  @override
  String get resultsVoteShare => 'Vote share';

  @override
  String get resultsTop10 => 'Top 10';

  @override
  String get resultsAll => 'All';

  @override
  String get resultsSearchHint => 'Search candidates or parties…';

  @override
  String get resultsNoMatches => 'No candidate matches your search.';

  @override
  String get resultsShareImage => 'Share result card';

  @override
  String get resultsShareFailed => 'Could not share the result card.';

  @override
  String get resultsShareCardFooter => 'Official result · VoteChain';

  @override
  String resultsOthers(int count, String percent) {
    return 'Others: $count candidates ($percent)';
  }

  @override
  String resultsYourCandidate(int rank) {
    return 'Your candidate: #$rank';
  }

  @override
  String get cardRetake => 'Retake';

  @override
  String get cardChoosePhoto => 'Choose photo';

  @override
  String get cardReplaceHint => 'Tap Retake or Choose photo to replace it.';

  @override
  String get scanFailedTitle => 'We could not read this CNIC';

  @override
  String get scanFailedBody =>
      'The photo may be blurry, too dark, cut off or not a CNIC.';

  @override
  String get scanTipLight => 'Use good light and avoid glare or shadows';

  @override
  String get scanTipFlat => 'Lay the card flat and keep the phone steady';

  @override
  String get scanTipFrame =>
      'Fit all four corners of the card inside the frame';

  @override
  String get scanRetakeFront => 'Retake the front photo';

  @override
  String get scanTryAgain => 'Try again';

  @override
  String get scanLongWait => 'This is taking longer than usual. Hold on…';

  @override
  String get landingBadge => 'Secured by blockchain';

  @override
  String get landingHeadline => 'Your vote, verified and permanent';

  @override
  String get landingSubtitle =>
      'Secure mobile voting for verified voters. Register with your CNIC, vote from anywhere, and check your vote on the blockchain yourself.';

  @override
  String get landingCreateAccount => 'Create account';

  @override
  String get landingSignIn => 'Sign in';

  @override
  String get landingTrust1 => 'Verified voters only';

  @override
  String get landingTrust2 => 'One person, one vote';

  @override
  String get landingTrust3 => 'Public receipt';

  @override
  String get landingReceiptTitle => 'Vote confirmed';

  @override
  String get landingReceiptSub => 'Recorded on Ethereum Sepolia';

  @override
  String get landingHowTitle => 'How it works';

  @override
  String get landingStep1Title => 'Register with your CNIC';

  @override
  String get landingStep1Body =>
      'Your CNIC and name are checked against the official voter list.';

  @override
  String get landingStep2Title => 'Verify your identity';

  @override
  String get landingStep2Body =>
      'Scan your CNIC and take a quick live selfie, once.';

  @override
  String get landingStep3Title => 'Cast your vote';

  @override
  String get landingStep3Body =>
      'Pick your candidate while the election is open. One vote, final.';

  @override
  String get landingStep4Title => 'Check it on the blockchain';

  @override
  String get landingStep4Body =>
      'Your receipt links to the public record, so anyone can confirm your vote was counted.';

  @override
  String get landingWhyTitle => 'Built to be trusted';

  @override
  String get landingFeature1Title => 'Verified identity';

  @override
  String get landingFeature1Body =>
      'A CNIC scan and a live face check keep fake accounts out.';

  @override
  String get landingFeature2Title => 'Tamper-proof record';

  @override
  String get landingFeature2Body =>
      'Every vote is written to Ethereum. Once recorded, it cannot be changed or deleted.';

  @override
  String get landingFeature3Title => 'Private ballot';

  @override
  String get landingFeature3Body =>
      'Only anonymous codes go on the blockchain. Your name and CNIC never do.';

  @override
  String get landingFeature4Title => 'Urdu and English';

  @override
  String get landingFeature4Body =>
      'Use the whole app in the language you are most comfortable with.';

  @override
  String get landingCandidateTitle => 'Standing as a candidate?';

  @override
  String get landingCandidateBody =>
      'Candidates get their own login from the election office to manage their profile and follow the results.';

  @override
  String get landingCandidateSignIn => 'Candidate sign in';

  @override
  String get landingFinalTitle => 'Ready to vote?';

  @override
  String get landingFooter => 'VoteChain · Final Year Project';

  @override
  String get registerCnicHelp =>
      'Enter your CNIC and your name exactly as on your card. They are checked against the voter list.';

  @override
  String get errNotOnVoterList =>
      'This CNIC is not on the voter list. Check the number, or contact the election office.';

  @override
  String get errNameNotOnList =>
      'The name does not match the voter list for this CNIC. Enter your name exactly as on your CNIC.';

  @override
  String get errVoterAlreadyRegistered =>
      'This voter is already registered with another account.';

  @override
  String get errFaceMismatch =>
      'Your selfie does not match your photo on the voter list. Repeat the face check in good light, facing the camera.';

  @override
  String get errCnicNotYours =>
      'The CNIC on this card does not match the CNIC you registered with. Scan your own CNIC.';

  @override
  String get errCurrentPasswordWrong => 'Current password is incorrect.';

  @override
  String get errCandidateRemoved =>
      'Your candidate profile was removed. Contact the election office.';

  @override
  String get candTabElections => 'My elections';

  @override
  String get candTabProfile => 'Profile';

  @override
  String get candRole => 'Candidate';

  @override
  String candHello(String name) {
    return 'Hello, $name';
  }

  @override
  String get candNoElectionsTitle => 'You are not on a ballot yet';

  @override
  String get candNoElectionsBody =>
      'When the election office adds you to an election, it will show up here.';

  @override
  String candStarts(String date) {
    return 'Voting opens $date';
  }

  @override
  String candEnds(String date) {
    return 'Voting closes $date';
  }

  @override
  String candEnded(String date) {
    return 'Voting ended $date';
  }

  @override
  String get candResultsLater => 'Your votes appear here when voting ends.';

  @override
  String get candStatVotes => 'Votes';

  @override
  String get candStatShare => 'Vote share';

  @override
  String get candStatPosition => 'Position';

  @override
  String candPositionOf(int rank, int total) {
    return '$rank of $total';
  }

  @override
  String get candWon => 'You won this election';

  @override
  String candTotalVotes(int count) {
    return '$count votes cast in total';
  }

  @override
  String get candFullResults => 'Full results';

  @override
  String get candProfileTitle => 'Your profile';

  @override
  String get candParty => 'Party';

  @override
  String get candSymbol => 'Election symbol';

  @override
  String get candIndependent => 'Independent';

  @override
  String get candManifesto => 'Manifesto';

  @override
  String get candManifestoHint => 'Tell voters what you stand for';

  @override
  String get candManifestoNote =>
      'Changes appear on ballots that have not opened yet. Once voting starts, a ballot is fixed.';

  @override
  String get candSaved => 'Profile saved';

  @override
  String get candNameNote =>
      'Your name, party and symbol are set by the election office.';

  @override
  String get candChangePassword => 'Change password';

  @override
  String get candCurrentPassword => 'Current password';

  @override
  String get candNewPassword => 'New password (at least 8 characters)';

  @override
  String get candPasswordChanged => 'Password changed';

  @override
  String get candLoadError =>
      'Could not load your profile. Pull down to try again.';

  @override
  String get actionNotEligible => 'Not eligible for this election';

  @override
  String get ballotNotEligibleTitle =>
      'You are not eligible to vote in this election';

  @override
  String get ballotNotEligibleBody =>
      'This election is only for certain voter groups, and you are not in one of them. You can still see the candidates and, after voting ends, the results.';

  @override
  String get candTabConcerns => 'Concerns';

  @override
  String get concernsIntro =>
      'If something about an election looks wrong to you, tell the election office here. They will check the election again and answer you in simple words.';

  @override
  String get concernsRaise => 'Raise a concern';

  @override
  String get concernsEmptyTitle => 'No concerns raised';

  @override
  String get concernsEmptyBody =>
      'If you think something is not right, press the button above. You will see the answer here.';

  @override
  String get concernStatusOpen => 'Sent';

  @override
  String get concernStatusReview => 'Being checked';

  @override
  String get concernStatusResolved => 'Answered';

  @override
  String get concernStatusRejected => 'Closed';

  @override
  String get concernAnswerTitle => 'Answer from the election office';

  @override
  String get concernAuditVerified =>
      'We re-checked this election: everything matches.';

  @override
  String get concernAuditReview =>
      'We re-checked this election: no cheating was found, with a few notes.';

  @override
  String get concernAuditDiscrepancy =>
      'We re-checked this election: a problem was found and is being investigated.';

  @override
  String get concernCatResult => 'The vote count looks wrong';

  @override
  String get concernCatIneligible => 'Someone who should not vote, voted';

  @override
  String get concernCatBlocked => 'Voters were stopped from voting';

  @override
  String get concernCatMissing => 'Votes are missing';

  @override
  String get concernCatOther => 'Something else';

  @override
  String get concernFormTitle => 'Raise a concern';

  @override
  String get concernWhichElection => 'Which election?';

  @override
  String get concernNoElection => 'Not about one election';

  @override
  String get concernAbout => 'What is it about?';

  @override
  String get concernSubject => 'Short title';

  @override
  String get concernDescription => 'Tell us what happened';

  @override
  String get concernSend => 'Send';

  @override
  String get concernSent =>
      'Your concern was sent. The answer will appear here.';

  @override
  String get concernTooShort =>
      'Please write a little more so we can understand.';

  @override
  String get candCheckResult => 'Check my result';

  @override
  String get auditTitle => 'Check the result';

  @override
  String get auditVerifiedTitle => 'Your result is verified';

  @override
  String get auditVerifiedBody =>
      'Every vote is accounted for and the app agrees with the public record.';

  @override
  String get auditReviewTitle => 'Verified, with notes';

  @override
  String get auditReviewBody =>
      'No cheating was found, but a few points need a look by the election office.';

  @override
  String get auditDiscrepancyTitle => 'Something does not add up';

  @override
  String get auditDiscrepancyBody =>
      'The election office must investigate before this result is trusted.';

  @override
  String get auditChecksTitle => 'What we checked';

  @override
  String get auditVotesCast => 'People voted';

  @override
  String get auditEligible => 'Allowed to vote';

  @override
  String get auditTurnout => 'Turnout';

  @override
  String get auditResultTitle => 'Votes';

  @override
  String get auditHowTitle => 'How can I trust this?';

  @override
  String get auditHowBody =>
      'Every vote is also saved on a public record (a blockchain) that nobody at VoteChain can change. We compare the app with that record. You can download the full report for yourself or for an expert to check.';

  @override
  String get auditDownloadPdf => 'Download PDF report';

  @override
  String get auditDownloadCsv => 'Download vote list (CSV)';

  @override
  String get auditOpenPublic => 'See the public record';

  @override
  String get auditReportCode => 'Report code';

  @override
  String get auditNotHappy => 'Still not satisfied? Raise a concern';

  @override
  String get auditDownloadFailed =>
      'Could not download the file. Please try again.';

  @override
  String get auditLoadError => 'Could not load the check. Please try again.';

  @override
  String get concernAutoBadge => 'Auto-checked';

  @override
  String get concernEscalatedBadge => 'Sent to the office';

  @override
  String get concernProofTitle => 'Proof';

  @override
  String concernProofChecked(String time) {
    return 'Checked on $time';
  }

  @override
  String concernProofChain(String chain, String app) {
    return 'Total votes: blockchain $chain, app $app';
  }

  @override
  String concernProofMine(String app, String chain) {
    return 'Your votes: app $app, blockchain $chain';
  }

  @override
  String get concernProofTx => 'Your votes on the blockchain';

  @override
  String concernProofBlock(String block) {
    return 'Block $block';
  }

  @override
  String get concernProofOpen => 'Open';

  @override
  String get concernProofContract => 'Open the public contract';

  @override
  String concernProofCode(String code) {
    return 'Report code: $code';
  }

  @override
  String get concernNotSatisfied => 'I am not satisfied';

  @override
  String get concernReopened =>
      'Sent to the election office for a manual review.';

  @override
  String get candHistoryTitle => 'Your election history';

  @override
  String get candHistoryContested => 'Elections contested';

  @override
  String get candHistoryWon => 'Won';

  @override
  String get candHistoryVotes => 'Total votes received';

  @override
  String get loginAsCandidate => 'Login as a candidate';

  @override
  String get candLoginTitle => 'Candidate login';

  @override
  String get candLoginSubtitle =>
      'Sign in with the email and password the election office gave you.';

  @override
  String get candLoginNotCandidate =>
      'This is not a candidate account. Use the normal login instead.';

  @override
  String get candLoginBack => 'Back to voter login';

  @override
  String get landingSubtitleShort =>
      'Vote from your phone in elections you are eligible for. Safe, private, and checked on a public blockchain.';

  @override
  String get landingStepsShort => '3 simple steps';

  @override
  String get landingHeadline2 => 'Secure online voting, on blockchain';

  @override
  String get landingSubtitle2 =>
      'Vote from anywhere on your phone. Every vote is stored on the blockchain, so nobody can change it.';

  @override
  String get landingBox1Title => 'Stored on blockchain';

  @override
  String get landingBox1Body => 'Every vote is saved on a public blockchain.';

  @override
  String get landingBox2Title => 'Tamper-proof';

  @override
  String get landingBox2Body =>
      'Once recorded, a vote can never be changed or deleted.';

  @override
  String get landingBox3Title => 'Vote from anywhere';

  @override
  String get landingBox3Body =>
      'Vote online from your phone, wherever you are.';

  @override
  String get landingBox4Title => 'Audit and verify';

  @override
  String get landingBox4Body =>
      'Anyone can re-check the result with an audit report.';

  @override
  String get landingBox5Title => 'Live counts';

  @override
  String get landingBox5Body => 'Votes are counted the moment they are cast.';

  @override
  String get landingBox6Title => 'Verified voters';

  @override
  String get landingBox6Body => 'CNIC and face check keep fake accounts out.';

  @override
  String get landingHowTitle2 => 'How it works';

  @override
  String get errNotCnic =>
      'This does not look like a CNIC. Place the front of your CNIC flat in good light and take a clear photo.';

  @override
  String get errNoCnicPhoto =>
      'We could not see the portrait photo on this card. Take a clear photo of the front of your CNIC with your picture visible.';

  @override
  String get verifyEmailTitle => 'Verify your email';

  @override
  String verifyEmailSent(String email) {
    return 'We sent a 6-digit code to $email. Enter it here.';
  }

  @override
  String verifyEmailFor(String email) {
    return 'We need to check that $email is yours.';
  }

  @override
  String get verifyEmailCodeLabel => 'Code from the email';

  @override
  String get verifyEmailButton => 'Verify';

  @override
  String get verifyEmailResend => 'Send a new code';

  @override
  String verifyEmailResendIn(int seconds) {
    return 'Send a new code in $seconds s';
  }

  @override
  String get verifyEmailChange => 'Change email address';

  @override
  String get verifyEmailSpamHint =>
      'The code works for 10 minutes. If you do not see the email, check your spam folder.';

  @override
  String get errCodeFormat => 'Enter the 6-digit code.';

  @override
  String get errCodeWrong =>
      'The code is wrong. Please check it and try again.';

  @override
  String get errCodeExpired => 'This code has expired. Request a new one.';

  @override
  String get errCodeAttempts => 'Too many wrong codes. Request a new one.';

  @override
  String get errCodeDailyLimit =>
      'Too many codes requested today. Please try again tomorrow.';

  @override
  String get errEmailNotSent =>
      'We could not send the email. Please try again in a few minutes.';

  @override
  String get errEmailUnverified => 'Please verify your email address first.';

  @override
  String get errEmailAlreadyVerified =>
      'This email address is already verified.';
}
