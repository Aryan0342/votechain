// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appName => 'ووٹ چین';

  @override
  String get splashTagline => 'محفوظ اور شفاف موبائل ووٹنگ';

  @override
  String get splashStatus => 'ایپ تیار کی جا رہی ہے…';

  @override
  String get splashSlow => 'تیاری میں معمول سے زیادہ وقت لگ رہا ہے…';

  @override
  String get commonSkip => 'چھوڑیں';

  @override
  String get commonNext => 'آگے';

  @override
  String get commonGetStarted => 'شروع کریں';

  @override
  String get commonContinue => 'آگے بڑھیں';

  @override
  String get commonLanguage => 'زبان';

  @override
  String get languageSheetTitle => 'اپنی زبان منتخب کریں';

  @override
  String get commonCancel => 'منسوخ کریں';

  @override
  String get commonSave => 'محفوظ کریں';

  @override
  String get commonBack => 'واپس';

  @override
  String get commonTryAgain => 'دوبارہ کوشش کریں';

  @override
  String get commonSomethingWrong => 'کچھ غلط ہو گیا';

  @override
  String stepOf(int current, int total) {
    return 'مرحلہ $current از $total';
  }

  @override
  String stepSemantics(int current, int total, String name) {
    return 'مرحلہ $current از $total: $name';
  }

  @override
  String get securityFooter =>
      'آپ کا ڈیٹا انکرپٹ اور بلاک چین ٹیکنالوجی سے محفوظ ہے۔';

  @override
  String get loginTitle => 'دوبارہ خوش آمدید';

  @override
  String get loginSubtitle => 'محفوظ طریقے سے ووٹ دینے کے لیے لاگ اِن کریں۔';

  @override
  String get identifierLabel => 'ای میل یا شناختی کارڈ نمبر';

  @override
  String get identifierHint => 'ای میل یا شناختی کارڈ نمبر درج کریں';

  @override
  String get passwordLabel => 'پاس ورڈ';

  @override
  String get rememberMe => 'مجھے یاد رکھیں';

  @override
  String get forgotPasswordLink => 'پاس ورڈ بھول گئے؟';

  @override
  String get loginButton => 'لاگ اِن کریں';

  @override
  String get loginLoading => 'محفوظ رابطہ قائم ہو رہا ہے…';

  @override
  String get noAccountPrefix => 'کیا آپ کا اکاؤنٹ نہیں ہے؟ ';

  @override
  String get registerLink => 'رجسٹر کریں';

  @override
  String get registerStep => 'ذاتی معلومات';

  @override
  String get registerTitle => 'اپنا اکاؤنٹ بنائیں';

  @override
  String get registerSubtitle =>
      'شروع کرنے کے لیے اپنی بنیادی معلومات درج کریں۔';

  @override
  String get fullNameLabel => 'پورا نام';

  @override
  String get fullNameHint => 'اپنا پورا نام لکھیں';

  @override
  String get emailLabel => 'ای میل ایڈریس';

  @override
  String get phoneLabel => 'فون نمبر';

  @override
  String get passwordHint => 'کم از کم 8 حروف';

  @override
  String get confirmPasswordLabel => 'پاس ورڈ کی تصدیق';

  @override
  String get confirmPasswordHint => 'پاس ورڈ دوبارہ لکھیں';

  @override
  String get registerInfo =>
      'اگلے مرحلے میں آپ کے شناختی کارڈ اور چہرے سے آپ کی شناخت کی تصدیق کی جائے گی تاکہ ووٹنگ محفوظ رہے۔';

  @override
  String get haveAccountPrefix => 'کیا آپ کا اکاؤنٹ پہلے سے موجود ہے؟ ';

  @override
  String get loginLink => 'لاگ ان کریں';

  @override
  String get forgotTitle => 'پاس ورڈ بھول گئے؟';

  @override
  String get forgotSubtitle =>
      'اپنا رجسٹرڈ ای میل یا شناختی کارڈ نمبر درج کریں۔';

  @override
  String get forgotHint => 'ای میل یا شناختی کارڈ نمبر';

  @override
  String get forgotUnavailable =>
      'پاس ورڈ ری سیٹ کی سہولت ابھی دستیاب نہیں ہے۔';

  @override
  String get sendResetLink => 'ری سیٹ لنک بھیجیں';

  @override
  String get sendingLabel => 'بھیجا جا رہا ہے…';

  @override
  String get backToLogin => 'لاگ ان پر واپس جائیں';

  @override
  String get resetLinkSent => 'پاس ورڈ ری سیٹ لنک کامیابی سے بھیج دیا گیا ہے۔';

  @override
  String get errIdentifierRequired =>
      'ای میل یا شناختی کارڈ نمبر درج کرنا ضروری ہے۔';

  @override
  String get errPasswordRequired => 'پاس ورڈ درج کرنا ضروری ہے۔';

  @override
  String get errFullNameRequired => 'پورا نام درج کرنا ضروری ہے۔';

  @override
  String get errNameTooLong => 'پورا نام 120 حروف سے زیادہ نہیں ہو سکتا۔';

  @override
  String get errEmailRequired => 'ای میل ایڈریس درج کرنا ضروری ہے۔';

  @override
  String get errEmailInvalid => 'درست ای میل ایڈریس درج کریں۔';

  @override
  String get errEmailSpace =>
      'ای میل ایڈریس میں خالی جگہ (اسپیس) نہیں ہو سکتی۔';

  @override
  String get errEmailMissingAt =>
      'ای میل ایڈریس میں @ ہونا ضروری ہے، مثلاً name@gmail.com۔';

  @override
  String get errEmailExtraAt => 'ای میل ایڈریس میں صرف ایک @ ہو سکتا ہے۔';

  @override
  String get errEmailMissingName => 'ای میل ایڈریس میں @ سے پہلے نام لکھیں۔';

  @override
  String get errEmailMissingDomain =>
      'ای میل ایڈریس میں @ کے بعد ڈومین لکھیں، مثلاً gmail.com۔';

  @override
  String get errEmailIncomplete =>
      'ای میل ایڈریس نامکمل ہے۔ اس کا آخر gmail.com یا yahoo.com جیسا ہونا چاہیے۔';

  @override
  String get errEmailDots => 'ای میل ایڈریس میں نقطہ (.) غلط جگہ پر ہے۔';

  @override
  String get errEmailCharacters =>
      'ای میل ایڈریس میں ایسا حرف یا نشان ہے جس کی اجازت نہیں۔';

  @override
  String get errEmailTooLong => 'ای میل ایڈریس بہت لمبا ہے۔';

  @override
  String get errPhoneRequired => 'فون نمبر درج کرنا ضروری ہے۔';

  @override
  String get errPhoneInvalid => 'درست فون نمبر درج کریں۔';

  @override
  String get errPasswordShort => 'پاس ورڈ کم از کم 8 حروف کا ہونا چاہیے۔';

  @override
  String get errPasswordMismatch => 'پاس ورڈ آپس میں مطابقت نہیں رکھتے۔';

  @override
  String get errResetUnavailable =>
      'پاس ورڈ ری سیٹ فی الحال دستیاب نہیں ہے۔ براہِ کرم سپورٹ سے رابطہ کریں۔';

  @override
  String get errSignInWithEmail =>
      'براہِ کرم اپنے رجسٹرڈ ای میل ایڈریس سے لاگ ان کریں۔';

  @override
  String get errNetwork =>
      'سرور سے رابطہ نہیں ہو سکا۔ اپنا انٹرنیٹ چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get errTimeout =>
      'درخواست میں بہت وقت لگ گیا۔ براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get errUnexpected => 'کچھ غلط ہو گیا۔ براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get errInvalidCredentials => 'ای میل یا پاس ورڈ درست نہیں ہے۔';

  @override
  String get errEmailTaken => 'یہ ای میل پہلے سے رجسٹرڈ ہے۔';

  @override
  String get errCnicTaken =>
      'یہ شناختی کارڈ نمبر پہلے ہی کسی اور اکاؤنٹ سے رجسٹرڈ ہے۔';

  @override
  String get errSessionExpired =>
      'آپ کا سیشن ختم ہو گیا ہے۔ براہِ کرم دوبارہ لاگ ان کریں۔';

  @override
  String get errNoPermission => 'آپ کو یہ کام کرنے کی اجازت نہیں ہے۔';

  @override
  String get errValidation =>
      'براہِ کرم آپ نے جو تفصیلات درج کی ہیں انہیں چیک کریں۔';

  @override
  String get errUserNotFound => 'اکاؤنٹ نہیں ملا۔';

  @override
  String get errElectionNotFound => 'انتخاب نہیں ملا۔';

  @override
  String get errCandidateNotFound => 'امیدوار نہیں ملا۔';

  @override
  String get errVotingClosed => 'اس انتخاب کے لیے ووٹنگ جاری نہیں ہے۔';

  @override
  String get errAlreadyVoted => 'آپ اس انتخاب میں پہلے ہی ووٹ ڈال چکے ہیں۔';

  @override
  String get errNotApproved =>
      'صرف تصدیق شدہ اور منظور شدہ ووٹر ہی ووٹ دے سکتے ہیں۔';

  @override
  String get errResultsLater => 'نتائج ووٹنگ ختم ہونے کے بعد دستیاب ہوں گے۔';

  @override
  String get errNotVoted => 'آپ نے اس انتخاب میں ووٹ نہیں ڈالا۔';

  @override
  String get errLedgerBusy => 'سسٹم مصروف ہے۔ براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get errCnicImageRequired => 'شناختی کارڈ کی تصویر ضروری ہے۔';

  @override
  String get errUploadBoth =>
      'جمع کرانے سے پہلے شناختی کارڈ کی دونوں تصاویر اپ لوڈ کریں۔';

  @override
  String get errAlreadySubmitted => 'تصدیق پہلے ہی جمع کرائی جا چکی ہے۔';

  @override
  String get errVerificationComplete => 'تصدیق پہلے ہی مکمل ہو چکی ہے۔';

  @override
  String get errDocumentsLocked =>
      'تصدیق جمع کرانے کے بعد دستاویزات تبدیل نہیں کی جا سکتیں۔';

  @override
  String get errImageType => 'تصاویر JPEG، PNG یا WebP فارمیٹ میں ہونی چاہئیں۔';

  @override
  String get errOcrUnavailable =>
      'دستاویز اسکینر فی الحال دستیاب نہیں ہے۔ براہِ کرم تھوڑی دیر بعد کوشش کریں۔';

  @override
  String get errCnicFormat =>
      'شناختی کارڈ نمبر اس شکل میں ہونا چاہیے: 35202-1234567-1۔';

  @override
  String get errCnicRequired => 'شناختی کارڈ نمبر درج کرنا ضروری ہے۔';

  @override
  String homeGreetingMorning(String name) {
    return 'صبح بخیر، $name';
  }

  @override
  String homeGreetingAfternoon(String name) {
    return 'دوپہر بخیر، $name';
  }

  @override
  String homeGreetingEvening(String name) {
    return 'شام بخیر، $name';
  }

  @override
  String get homeVoterFallback => 'ووٹر';

  @override
  String get homeVerifiedVoter => 'تصدیق شدہ ووٹر';

  @override
  String get homeVoterLabel => 'ووٹر';

  @override
  String get homeViewActive => 'جاری انتخاب دیکھیں';

  @override
  String get homeNoActive => 'اس وقت کوئی انتخاب جاری نہیں ہے';

  @override
  String get homeQuickActions => 'فوری اقدامات';

  @override
  String get homeBrowseElections => 'انتخابات دیکھیں';

  @override
  String get homeElectionResults => 'انتخابی نتائج';

  @override
  String get homeSignOutTitle => 'لاگ آؤٹ کریں؟';

  @override
  String get homeSignOutMessage =>
      'ووٹ دینے کے لیے آپ کو دوبارہ لاگ ان کرنا ہو گا۔';

  @override
  String get homeSignOut => 'لاگ آؤٹ';

  @override
  String get homeBadgeVerified => 'شناخت کی تصدیق ہو گئی';

  @override
  String get homeBadgePending => 'تصدیق زیرِ التوا';

  @override
  String get homeIdentityVerifiedTitle => 'آپ کی شناخت کی تصدیق ہو چکی ہے';

  @override
  String get homeIdentityReviewTitle => 'آپ کی شناخت کا جائزہ لیا جا رہا ہے';

  @override
  String get homeCheckIdentity => 'شناخت کی تصدیق';

  @override
  String get homeCheckFace => 'چہرہ رجسٹر ہو گیا';

  @override
  String get homeCheckEligible => 'ووٹ دینے کے اہل';

  @override
  String get homeStatActive => 'جاری\nانتخابات';

  @override
  String get homeStatUpcoming => 'آنے والے\nانتخابات';

  @override
  String get homeStatVoted => 'جن میں آپ نے\nووٹ ڈالا';

  @override
  String get electionsTitle => 'انتخابات';

  @override
  String get electionsAvailable => 'دستیاب انتخابات';

  @override
  String get electionsSearchHint => 'انتخابات یا امیدوار تلاش کریں…';

  @override
  String get electionsEmptyTitle => 'کوئی انتخاب نہیں ملا';

  @override
  String get electionsEmptyFiltered => 'کوئی اور فلٹر یا لفظ آزما کر دیکھیں۔';

  @override
  String get electionsEmptyNone =>
      'اس وقت کوئی انتخاب دستیاب نہیں ہے۔ تازہ کرنے کے لیے نیچے کھینچیں۔';

  @override
  String get filterAll => 'تمام';

  @override
  String get filterActive => 'جاری';

  @override
  String get filterUpcoming => 'آنے والے';

  @override
  String get filterEnded => 'ختم شدہ';

  @override
  String get phaseActive => 'جاری';

  @override
  String get phaseUpcoming => 'آنے والا';

  @override
  String get phaseEnded => 'ختم شدہ';

  @override
  String get phaseClosed => 'ختم شدہ';

  @override
  String get badgeVoted => 'ووٹ ڈال دیا';

  @override
  String electionCandidates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count امیدوار',
    );
    return '$_temp0';
  }

  @override
  String electionEndsIn(String duration) {
    return '$duration میں ختم ہو گا';
  }

  @override
  String electionStartsIn(String duration) {
    return '$duration میں شروع ہو گا';
  }

  @override
  String electionEndedOn(String date) {
    return '$date کو ختم ہوا';
  }

  @override
  String durationDaysHours(int days, int hours) {
    return '$days دن $hours گھنٹے';
  }

  @override
  String durationDays(int days) {
    return '$days دن';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours گھنٹے $minutes منٹ';
  }

  @override
  String durationHours(int hours) {
    return '$hours گھنٹے';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes منٹ';
  }

  @override
  String get durationUnderMinute => 'ایک منٹ سے کم';

  @override
  String get actionViewAndVote => 'تفصیل دیکھیں اور ووٹ ڈالیں';

  @override
  String get actionViewReceipt => 'رسید دیکھیں';

  @override
  String get actionViewResults => 'نتائج دیکھیں';

  @override
  String actionStarts(String date) {
    return '$date کو شروع ہو گا';
  }

  @override
  String actionVotingStarts(String date) {
    return 'ووٹنگ $date کو شروع ہو گی';
  }

  @override
  String get actionCastVote => 'اپنا ووٹ ڈالیں';

  @override
  String get detailsTitle => 'انتخاب کی تفصیل';

  @override
  String get detailsLive => 'جاری انتخاب';

  @override
  String get detailsTotalCandidates => 'کل امیدوار';

  @override
  String get detailsStatus => 'حالت';

  @override
  String get detailsAbout => 'اس انتخاب کے بارے میں';

  @override
  String get detailsTimeline => 'ووٹنگ کا شیڈول';

  @override
  String get detailsStarts => 'ووٹنگ شروع';

  @override
  String get detailsEnds => 'ووٹنگ ختم';

  @override
  String get detailsCandidates => 'امیدوار';

  @override
  String get detailsNoCandidates => 'ابھی تک کوئی امیدوار شامل نہیں کیا گیا۔';

  @override
  String get detailsRules => 'انتخابی اصول';

  @override
  String get rule1Title => 'ہر ووٹر کا ایک ووٹ';

  @override
  String get rule1Body =>
      'ہر تصدیق شدہ ووٹر صرف ایک ووٹ ڈال سکتا ہے۔ ووٹ جمع ہونے کے بعد تبدیل نہیں ہو سکتا۔';

  @override
  String get rule2Title => 'بلاک چین پر قابلِ تصدیق';

  @override
  String get rule2Body =>
      'ہر ووٹ ایتھیریم بلاک چین پر درج ہوتا ہے اور آپ کی رسید Etherscan پر اس ٹرانزیکشن سے جڑی ہوتی ہے۔';

  @override
  String get rule3Title => 'ووٹنگ ختم ہونے کے بعد نتائج';

  @override
  String get rule3Body =>
      'ووٹنگ کی مدت ختم ہونے کے بعد نتائج شائع کیے جاتے ہیں۔';

  @override
  String get candidateProfileTitle => 'امیدوار کا پروفائل';

  @override
  String get candidateMissingTitle => 'امیدوار نہیں ملا';

  @override
  String get candidateMissingBody => 'یہ امیدوار اب اس انتخاب کا حصہ نہیں ہے۔';

  @override
  String get candidateSelect => 'امیدوار منتخب کریں';

  @override
  String get candidateSymbolTitle => 'انتخابی نشان';

  @override
  String candidateSymbol(String symbol) {
    return 'انتخابی نشان: $symbol';
  }

  @override
  String get candidateManifesto => 'منشور';

  @override
  String get candidateNoManifesto => 'اس امیدوار نے منشور شائع نہیں کیا۔';

  @override
  String candidateSelectedSemantics(String name) {
    return '$name، منتخب';
  }

  @override
  String get candidateViewProfile => 'پروفائل دیکھیں';

  @override
  String get ballotTitle => 'بیلٹ';

  @override
  String get ballotStamp => 'ووٹ';

  @override
  String get ballotChoose => 'اپنا امیدوار منتخب کریں';

  @override
  String get ballotSelectOne => 'آگے بڑھنے کے لیے ایک امیدوار منتخب کریں۔';

  @override
  String get ballotAlreadyVotedTitle => 'آپ ووٹ ڈال چکے ہیں';

  @override
  String get ballotAlreadyVotedBody =>
      'اس انتخاب کے لیے آپ کا ووٹ درج ہو چکا ہے۔';

  @override
  String get ballotNotOpenTitle => 'ووٹنگ جاری نہیں ہے';

  @override
  String get ballotNotOpenBody => 'یہ انتخاب اس وقت ووٹ قبول نہیں کر رہا۔';

  @override
  String get ballotBackToElection => 'انتخاب پر واپس جائیں';

  @override
  String get confirmStepIdentity => 'شناخت';

  @override
  String get confirmStepBallot => 'بیلٹ';

  @override
  String get confirmStepReview => 'جائزہ';

  @override
  String get confirmStepLedger => 'اندراج';

  @override
  String get confirmAlreadyVoted => 'ووٹ پہلے ہی ڈالا جا چکا ہے۔';

  @override
  String get confirmTitle => 'اپنے ووٹ کا جائزہ لیں';

  @override
  String get confirmRecordingTitle => 'ووٹ درج ہو رہا ہے';

  @override
  String get confirmMissingTitle => 'امیدوار نہیں ملا';

  @override
  String get confirmMissingBody =>
      'براہِ کرم واپس جا کر کوئی امیدوار منتخب کریں۔';

  @override
  String get confirmChangeSelection => 'انتخاب تبدیل کریں';

  @override
  String get confirmAbout => 'آپ اپنا باقاعدہ ووٹ ڈالنے والے ہیں۔';

  @override
  String get confirmButton => 'تصدیق کریں اور ووٹ ڈالیں';

  @override
  String get confirmImportant => 'اہم';

  @override
  String get confirmWarning =>
      'ووٹ جمع ہونے کے بعد اسے تبدیل نہیں کیا جا سکتا۔ یہ مستقل طور پر بلاک چین پر درج ہو جائے گا۔';

  @override
  String get recordingTitle => 'آپ کا ووٹ درج کیا جا رہا ہے';

  @override
  String get recordingBody =>
      'براہِ کرم انتظار کریں، آپ کا ووٹ محفوظ طریقے سے بلاک چین پر درج کیا جا رہا ہے۔';

  @override
  String get recordingSemantics => 'آپ کا ووٹ درج ہو رہا ہے';

  @override
  String get recordingStepSelection => 'انتخاب کی تصدیق ہو گئی';

  @override
  String get recordingStepLedger => 'بلاک چین پر اندراج';

  @override
  String get recordingCaption => 'آپ کا ووٹ بلاک چین پر بھیجا جا رہا ہے…';

  @override
  String get recordingStepReceipt => 'آپ کی رسید تیار کی جا رہی ہے';

  @override
  String get recordingFooter =>
      'تصدیق کے بعد آپ کا ووٹ تبدیل نہیں کیا جا سکتا۔';

  @override
  String get receiptTitle => 'رسید';

  @override
  String get receiptHeading => 'آپ کا ووٹ درج ہو گیا ہے';

  @override
  String get receiptPending => 'ووٹ جمع ہو گیا ہے';

  @override
  String get receiptDetails => 'تصدیقی تفصیلات دیکھیں';

  @override
  String get receiptCopy => 'رسید کاپی کریں';

  @override
  String get receiptCopied => 'رسید کاپی ہو گئی';

  @override
  String get receiptOnChain =>
      'ووٹ ایتھیریم بلاک چین پر محفوظ طریقے سے درج ہو گیا ہے۔';

  @override
  String get receiptOnLedger =>
      'آپ کا ووٹ محفوظ ہو گیا ہے۔ بلاک چین پر درج کرنے کا عمل جاری ہے۔';

  @override
  String get receiptIssuer => 'رسید جاری کرنے والا';

  @override
  String get receiptConfirmed => 'تصدیق شدہ';

  @override
  String get receiptElection => 'انتخاب';

  @override
  String get receiptCandidate => 'امیدوار';

  @override
  String get receiptNumber => 'رسید نمبر';

  @override
  String get receiptCastAt => 'ووٹ کا وقت';

  @override
  String get receiptTransaction => 'ایتھیریم ٹرانزیکشن (Sepolia)';

  @override
  String get receiptCopyLink => 'Etherscan لنک کاپی کریں';

  @override
  String get receiptVerify => 'Etherscan پر تصدیق کریں';

  @override
  String get receiptId => 'رسید آئی ڈی';

  @override
  String get receiptFooter =>
      'آپ کا ووٹ ایتھیریم بلاک چین پر درج ہے اور کوئی بھی اسے تبدیل نہیں کر سکتا۔ خود جانچنے کے لیے \"Etherscan پر تصدیق کریں\" دبائیں۔';

  @override
  String get receiptBack => 'انتخابات پر واپس جائیں';

  @override
  String get receiptOpenFailed => 'Etherscan نہیں کھل سکا';

  @override
  String get receiptLinkCopied => 'Etherscan لنک کاپی ہو گیا';

  @override
  String get resultsTitle => 'نتائج';

  @override
  String get resultsHeading => 'انتخابی نتائج';

  @override
  String resultsVotesCast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ووٹ ڈالے گئے',
    );
    return '$_temp0';
  }

  @override
  String resultsVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ووٹ',
    );
    return '$_temp0';
  }

  @override
  String get resultsEmpty => 'اس انتخاب کے لیے کوئی نتیجہ دستیاب نہیں ہے۔';

  @override
  String resultsShare(String name) {
    return '$name کا حصہ';
  }

  @override
  String get verifyStepLabel => 'شناخت کی تصدیق';

  @override
  String get uploadTitle => 'اپنی شناخت کی تصدیق کریں';

  @override
  String get uploadBody =>
      'انتخابات میں حصہ لینے سے پہلے اپنی شناخت کی تصدیق کے لیے اپنے شناختی کارڈ کی صاف تصاویر اپ لوڈ کریں۔ یہ عمل مکمل طور پر خودکار اور انکرپٹڈ ہے۔';

  @override
  String get uploadEncTitle => 'مکمل انکرپٹڈ';

  @override
  String get uploadEncSub => 'آپ کا ڈیٹا AES-256 انکرپشن سے محفوظ ہے۔';

  @override
  String get uploadOcrTitle => 'اے آئی سے اسکیننگ';

  @override
  String get uploadOcrSub => 'تیزی کے لیے خودکار حروف کی شناخت۔';

  @override
  String get uploadPrivacyTitle => 'ذاتی ڈیٹا محفوظ';

  @override
  String get uploadPrivacySub => 'عالمی پرائیویسی معیارات کے مطابق۔';

  @override
  String get uploadFront => 'شناختی کارڈ کا اگلا حصہ';

  @override
  String get uploadBack => 'شناختی کارڈ کا پچھلا حصہ';

  @override
  String get cardUploaded => 'اپ لوڈ ہو گیا';

  @override
  String get cardRequired => 'ضروری';

  @override
  String get cardCaptured => 'دستاویز کامیابی سے لے لی گئی';

  @override
  String get cardTap => 'تصویر لینے یا اپ لوڈ کرنے کے لیے ٹیپ کریں';

  @override
  String get cardSupported => 'قابلِ قبول: JPG، PNG (زیادہ سے زیادہ 5 MB)';

  @override
  String get scanTitle => 'آپ کا شناختی کارڈ اسکین ہو رہا ہے';

  @override
  String get scanBody =>
      'براہِ کرم انتظار کریں، ہمارا اے آئی نظام محفوظ طریقے سے آپ کی شناختی معلومات نکال رہا ہے۔';

  @override
  String get scanUploadTitle => 'اپ لوڈ مکمل';

  @override
  String get scanUploadSub => 'محفوظ طریقے سے منتقل';

  @override
  String get scanDetectTitle => 'دستاویز کی شناخت';

  @override
  String get scanDetectSub => 'شناختی کارڈ کا اگلا حصہ پہچان لیا گیا';

  @override
  String get scanExtractTitle => 'معلومات نکالی جا رہی ہیں';

  @override
  String get scanExtractSub => 'کارڈ کی تفصیلات پڑھی جا رہی ہیں…';

  @override
  String get scanFaceTitle => 'چہرے کی تصدیق';

  @override
  String get scanFaceSub => 'زیرِ التوا';

  @override
  String get scanProcessing => 'پروسیسنگ';

  @override
  String get reviewReturn => 'اپ لوڈ پر واپس جائیں';

  @override
  String get reviewTitle => 'اپنی معلومات کی تصدیق کریں';

  @override
  String get reviewBody =>
      'ہمارے اے آئی نے آپ کے شناختی کارڈ سے درج ذیل تفصیلات نکالی ہیں۔ براہِ کرم انہیں اپنے اصل کارڈ سے ملا کر دیکھیں۔';

  @override
  String get reviewAnalysis => 'دستاویز کا تجزیہ';

  @override
  String get reviewOcr => 'درستگی کا اندازہ: ';

  @override
  String get fieldFullName => 'پورا نام';

  @override
  String get fieldCnic => 'شناختی کارڈ نمبر';

  @override
  String get fieldDob => 'تاریخِ پیدائش';

  @override
  String get fieldGender => 'جنس';

  @override
  String get fieldFather => 'والد / شوہر کا نام';

  @override
  String get fieldIssue => 'تاریخِ اجراء';

  @override
  String get fieldExpiry => 'تاریخِ میعاد';

  @override
  String get reviewNote =>
      'اگر کوئی معلومات غلط ہو تو آگے بڑھنے سے پہلے اسے درست کریں۔ یہ ڈیٹا کرپٹوگرافک ہیش میں تبدیل ہو کر آپ کی بایومیٹرک شناخت سے جوڑا جائے گا۔';

  @override
  String get reviewCheckField => 'براہِ کرم اسے اپنے کارڈ سے ملا کر دیکھیں';

  @override
  String get reviewContinue => 'تصدیق کی طرف بڑھیں';

  @override
  String reviewEditTitle(String field) {
    return '$field میں ترمیم کریں';
  }

  @override
  String get pendingTitle => 'تصدیق کامیابی سے جمع ہو گئی';

  @override
  String get pendingBody =>
      'آپ کی شناختی دستاویزات موصول ہو گئی ہیں۔ ووٹنگ پلیٹ فارم تک رسائی سے پہلے ایک ایڈمنسٹریٹر آپ کی جمع کرائی گئی معلومات کا جائزہ لے گا۔';

  @override
  String get pendingTime => '24 گھنٹوں کے اندر';

  @override
  String get pendingReturn => 'لاگ ان پر واپس جائیں';

  @override
  String get pendingSupport => 'سپورٹ سے رابطہ کریں';

  @override
  String get pendingSupportMail => 'سپورٹ: support@votechain.app';

  @override
  String get tlDone => 'مکمل';

  @override
  String get tlOcr => 'شناختی کارڈ کی اسکیننگ';

  @override
  String get tlFace => 'چہرے کی رجسٹریشن';

  @override
  String get tlWaiting => 'ایڈمنسٹریٹر کی منظوری کا انتظار';

  @override
  String get tlWaitingSub => 'ہماری ٹیم آپ کے ڈیٹا کی جانچ کر رہی ہے';

  @override
  String get faceProcTitle => 'آپ کی تصدیق تیار کی جا رہی ہے';

  @override
  String get faceProcBody =>
      'آپ کی سیلفی کی جانچ کی جا رہی ہے اور شناختی کارڈ کی تصاویر ایڈمنسٹریٹر کے جائزے کے لیے محفوظ طریقے سے اپ لوڈ ہو رہی ہیں۔';

  @override
  String get faceProcDetected => 'سیلفی میں چہرہ مل گیا';

  @override
  String get faceProcOptimize => 'تصاویر تیار کی جا رہی ہیں';

  @override
  String get faceProcUpload =>
      'شناختی کارڈ کی تصاویر اور سیلفی اپ لوڈ ہو رہی ہیں';

  @override
  String get faceProcReady => 'ایڈمنسٹریٹر کے جائزے کے لیے تیار';

  @override
  String get faceRecaptureCnic => 'شناختی کارڈ کی تصویر دوبارہ لیں';

  @override
  String get faceRepeatLiveness => 'زندہ شخص کی جانچ دوبارہ کریں';

  @override
  String get faceRetryUpload => 'اپ لوڈ دوبارہ کریں';

  @override
  String get faceBackToCapture => 'تصویر لینے پر واپس جائیں';

  @override
  String get faceRegTitle => 'اپنا چہرہ رجسٹر کریں';

  @override
  String get faceRegBody =>
      'ایک مختصر جانچ سے تصدیق ہوتی ہے کہ سامنے ایک حقیقی شخص موجود ہے۔ آپ کی سیلفی کا جائزہ ایڈمنسٹریٹر آپ کے شناختی کارڈ کے ساتھ لیتا ہے۔';

  @override
  String get faceTipLook => 'سیدھا کیمرے کی طرف دیکھیں';

  @override
  String get faceTipGlasses => 'ممکن ہو تو عینک اتار دیں';

  @override
  String get faceTipLight => 'روشنی اچھی رکھیں';

  @override
  String get faceTipFrame => 'چہرہ فریم کے اندر رکھیں';

  @override
  String get faceBadgeSecure => 'محفوظ طریقے سے محفوظ';

  @override
  String get faceBadgeLiveness => 'زندہ شخص کی جانچ';

  @override
  String get faceBadgeOnly => 'صرف ووٹنگ کے لیے استعمال';

  @override
  String get faceCapture => 'چہرہ کیپچر کریں';

  @override
  String get faceConsent =>
      'آگے بڑھ کر آپ فون پر چہرے کی شناخت اور اپنی سیلفی کو ایڈمنسٹریٹر کے جائزے کے لیے اپ لوڈ کرنے سے اتفاق کرتے ہیں۔';

  @override
  String get faceDoneTitle => 'تصدیق مکمل';

  @override
  String get faceDoneBody =>
      'آپ کی جانچ کامیاب رہی اور شناختی کارڈ کی تصاویر اور سیلفی اپ لوڈ ہو گئیں۔ انہیں ایڈمنسٹریٹر کی منظوری کے لیے جمع کرائیں۔';

  @override
  String get faceDoneLiveness => 'زندہ شخص کی جانچ';

  @override
  String get faceDonePassed => 'کامیاب';

  @override
  String get faceDoneContinue => 'منظوری کے لیے جاری رکھیں';

  @override
  String get faceDoneUploading => 'دستاویزات اپ لوڈ ہو رہی ہیں…';

  @override
  String get faceDoneSubmitting => 'جمع کی جا رہی ہے…';

  @override
  String get faceFixCnic => 'شناختی کارڈ کی تفصیلات درست کریں';

  @override
  String get faceRegisterAgain => 'چہرہ دوبارہ رجسٹر کریں';

  @override
  String get liveAppBar => 'ووٹ چین | شناخت کی تصدیق';

  @override
  String get liveHeading => 'زندہ شخص کی جانچ';

  @override
  String get liveBody =>
      'ہدایات پر عمل کریں تاکہ ہم تصدیق کر سکیں کہ کیمرے کے سامنے ایک حقیقی شخص موجود ہے۔';

  @override
  String get liveStepCentered => 'چہرہ درمیان میں';

  @override
  String get liveStepBlink => 'آنکھیں جھپکیں';

  @override
  String get liveStepTurn => 'سر دائیں بائیں گھمائیں';

  @override
  String get liveStepStraight => 'سیدھا دیکھیں';

  @override
  String get liveBadgeDevice => 'فون پر';

  @override
  String get liveBadgeLiveness => 'زندہ شخص کی شناخت';

  @override
  String get liveBadgeAdmin => 'ایڈمنسٹریٹر کا جائزہ';

  @override
  String get liveAllowCamera => 'کیمرے کی اجازت دیں';

  @override
  String get liveTryAgain => 'دوبارہ کوشش کریں';

  @override
  String get liveCapturing => 'تصویر لی جا رہی ہے…';

  @override
  String get liveInProgress => 'جانچ جاری ہے…';

  @override
  String get liveFooter =>
      'آپ کی سیلفی ایڈمنسٹریٹر کے جائزے کے لیے محفوظ طریقے سے بھیجی جاتی ہے اور کبھی بلاک چین پر محفوظ نہیں کی جاتی۔';

  @override
  String get liveStarting => 'کیمرہ شروع ہو رہا ہے…';

  @override
  String get liveCameraNeeded => 'کیمرے تک رسائی درکار ہے';

  @override
  String get liveCameraUnavailable => 'کیمرہ دستیاب نہیں';

  @override
  String get liveHoldStill => 'ساکت رہیں — سیلفی لی جا رہی ہے…';

  @override
  String get livePassed => 'جانچ کامیاب رہی';

  @override
  String get liveNotCompleted => 'جانچ مکمل نہیں ہوئی';

  @override
  String get livePositionOval => 'اپنا چہرہ بیضوی دائرے کے اندر رکھیں';

  @override
  String get liveTurnLeftSlow => 'آہستہ سے اپنا سر بائیں طرف گھمائیں';

  @override
  String get liveTurnLeftNow => 'اب اپنا سر بائیں طرف گھمائیں';

  @override
  String get liveTurnRightSlow => 'آہستہ سے اپنا سر دائیں طرف گھمائیں';

  @override
  String get liveTurnRightNow => 'اب اپنا سر دائیں طرف گھمائیں';

  @override
  String get liveLookStraight => 'سیدھا کیمرے کی طرف دیکھیں';

  @override
  String get liveHintNoFace => 'اپنا چہرہ فریم کے اندر رکھیں';

  @override
  String get liveHintMultiple => 'فریم میں صرف ایک شخص ہونا چاہیے';

  @override
  String get liveHintCloser => 'تھوڑا قریب آئیں';

  @override
  String get liveHintBack => 'تھوڑا پیچھے ہٹیں';

  @override
  String get liveHintCenter => 'اپنا چہرہ فریم کے درمیان میں رکھیں';

  @override
  String get liveFailNoFace =>
      'آپ کا چہرہ فریم سے باہر چلا گیا۔ چہرہ بیضوی دائرے کے اندر رکھیں اور دوبارہ کوشش کریں۔';

  @override
  String get liveFailMultiple =>
      'ایک سے زیادہ چہرے نظر آئے۔ یقینی بنائیں کہ کیمرے کے سامنے صرف آپ ہوں اور دوبارہ کوشش کریں۔';

  @override
  String get liveFailChanged =>
      'جانچ کے دوران کوئی مختلف چہرہ نظر آیا۔ براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get liveFailTimeout =>
      'جانچ کا وقت ختم ہو گیا۔ اچھی روشنی میں جائیں، ہدایات پر عمل کریں اور دوبارہ کوشش کریں۔';

  @override
  String get errCnicFrontMissing =>
      'شناختی کارڈ کے اگلے حصے کی تصویر موجود نہیں۔ براہِ کرم دوبارہ اپ لوڈ کریں۔';

  @override
  String get errVerifyContinue =>
      'تصدیق جاری نہیں رکھی جا سکی۔ براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get errVerifyUpload =>
      'آپ کی دستاویزات اپ لوڈ نہیں ہو سکیں۔ براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get errCnicInvalidReview =>
      'شناختی کارڈ نمبر موجود نہیں یا درست نہیں۔ واپس جا کر جائزے کی اسکرین پر اپنا شناختی کارڈ نمبر (35202-1234567-1) درج کریں۔';

  @override
  String get errVerifySubmit =>
      'تصدیق جمع نہیں کرائی جا سکی۔ براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get errCnicPhotoGone =>
      'آپ کی محفوظ شدہ شناختی کارڈ کی تصویر اس فون پر اب موجود نہیں۔ براہِ کرم غائب حصے کی تصویر دوبارہ لیں۔';

  @override
  String get errCnicFormatBefore =>
      'آگے بڑھنے سے پہلے شناختی کارڈ نمبر اس شکل میں درج کریں: 35202-1234567-1۔';

  @override
  String get errServerDocs =>
      'سرور نے تمام دستاویزات کی تصدیق نہیں کی۔ براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get errVerifyIncomplete =>
      'تصدیق کا ڈیٹا نامکمل ہے۔ براہِ کرم عمل دوبارہ شروع کریں۔';

  @override
  String get errSelfieMissing =>
      'آپ کی سیلفی موجود نہیں۔ براہِ کرم چہرے کی جانچ دوبارہ کریں۔';

  @override
  String get errNoPhotos => 'اپ لوڈ کرنے کے لیے تصدیقی تصاویر موجود نہیں۔';

  @override
  String get errReadCnic =>
      'شناختی کارڈ کی تصویر پڑھی نہیں جا سکی۔ براہِ کرم کوئی اور تصویر آزمائیں۔';

  @override
  String get errReadCnicClearer =>
      'شناختی کارڈ پڑھا نہیں جا سکا۔ براہِ کرم زیادہ صاف تصویر اپ لوڈ کریں۔';

  @override
  String get errPhotoGone =>
      'ایک تصدیقی تصویر اس فون پر اب موجود نہیں۔ براہِ کرم اسے دوبارہ لیں۔';

  @override
  String get errPrepPhoto =>
      'تصدیقی تصویر تیار نہیں ہو سکی۔ براہِ کرم اسے دوبارہ لیں۔';

  @override
  String get errNoFrontCamera => 'اس فون پر فرنٹ کیمرہ نہیں ملا۔';

  @override
  String get errCameraNotReady =>
      'کیمرہ تیار نہیں ہے۔ براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get errCaptureFailed =>
      'آپ کی سیلفی نہیں لی جا سکی۔ براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get errCameraPermission =>
      'زندہ شخص کی جانچ کے لیے کیمرے تک رسائی ضروری ہے۔ اپنے فون کی سیٹنگز میں ووٹ چین کو کیمرے کی اجازت دیں، پھر دوبارہ کوشش کریں۔';

  @override
  String get errCameraStart =>
      'کیمرہ شروع نہیں ہو سکا۔ براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get errCameraAnalyse =>
      'کیمرے کی ویڈیو کا تجزیہ نہیں ہو سکا۔ براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get errSelfieGone =>
      'آپ کی سیلفی اب موجود نہیں۔ براہِ کرم جانچ دوبارہ کریں۔';

  @override
  String get errSelfieAnalyse =>
      'آپ کی سیلفی کا تجزیہ نہیں ہو سکا۔ براہِ کرم جانچ دوبارہ کریں۔';

  @override
  String get errNoFaceInSelfie =>
      'لی گئی سیلفی میں کوئی چہرہ نہیں ملا۔ براہِ کرم اچھی روشنی میں دوبارہ کوشش کریں۔';

  @override
  String get errManyFacesInSelfie =>
      'سیلفی میں ایک سے زیادہ چہرے ملے۔ یقینی بنائیں کہ فریم میں صرف آپ ہوں۔';

  @override
  String get errNoSelfie =>
      'کوئی سیلفی نہیں لی گئی۔ براہِ کرم زندہ شخص کی جانچ مکمل کریں۔';

  @override
  String get errSelfieCheck =>
      'آپ کی سیلفی کی جانچ نہیں ہو سکی۔ براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get faceProgressLabel => 'موجودہ پیش رفت';

  @override
  String get facePrivacyNote =>
      'آپ کے شناختی کارڈ کی تصاویر اور سیلفی آپ کے فون پر چھوٹی کی جاتی ہیں اور ایڈمنسٹریٹر کے جائزے کے لیے محفوظ کنکشن کے ذریعے بھیجی جاتی ہیں۔ یہ کبھی بلاک چین پر درج نہیں کی جاتیں۔';

  @override
  String get faceLivePreview => 'لائیو پریویو';

  @override
  String get faceLiveLink => 'لائیو رابطہ فعال';

  @override
  String get errPhoneShort =>
      'فون نمبر بہت چھوٹا ہے۔ ملک کے کوڈ کے بعد کے ہندسے دوبارہ دیکھیں۔';

  @override
  String get errPhoneLong =>
      'فون نمبر بہت لمبا ہے۔ ملک کے کوڈ کے بعد کے ہندسے دوبارہ دیکھیں۔';

  @override
  String get errPhonePakistan =>
      'پاکستانی موبائل نمبر 10 ہندسوں کا ہوتا ہے اور 3 سے شروع ہوتا ہے، مثلاً 300 1234567۔';

  @override
  String get phoneCountryTitle => 'اپنا ملک منتخب کریں';

  @override
  String get phoneCountryTooltip => 'ملک کا کوڈ';

  @override
  String get exitTitle => 'ووٹ چین سے باہر نکلیں؟';

  @override
  String get exitMessage => 'کیا آپ ایپ بند کرنا چاہتے ہیں؟';

  @override
  String get exitStay => 'رکیں';

  @override
  String get exitConfirm => 'باہر نکلیں';

  @override
  String get homeLiveTitle => 'اس وقت جاری انتخابات';

  @override
  String get homeLiveBadge => 'لائیو';

  @override
  String get homeLiveVoteNow => 'ابھی ووٹ ڈالیں';

  @override
  String get homeLiveVoted => 'آپ ووٹ ڈال چکے ہیں';

  @override
  String get filterVoted => 'ڈالے گئے ووٹ';

  @override
  String get electionsHeadingActive => 'جاری انتخابات';

  @override
  String get electionsHeadingUpcoming => 'آنے والے انتخابات';

  @override
  String get electionsHeadingVoted => 'جن میں آپ نے ووٹ ڈالا';

  @override
  String get resultsOfficial => 'سرکاری نتائج';

  @override
  String get resultsEnded => 'ختم شدہ';

  @override
  String get resultsInProgress => 'جاری';

  @override
  String get resultsWinner => 'کامیاب امیدوار';

  @override
  String get resultsLeading => 'آگے';

  @override
  String get resultsUncontested => 'بلا مقابلہ';

  @override
  String get resultsTied => 'انتخاب برابر رہا';

  @override
  String get resultsTiedBody => 'ان امیدواروں کو برابر ووٹ ملے۔';

  @override
  String get resultsNoVotesTitle => 'کوئی ووٹ نہیں ڈالا گیا';

  @override
  String get resultsNoVotesBody => 'یہ انتخاب بغیر کسی ووٹ کے ختم ہوا۔';

  @override
  String get resultsYourVote => 'آپ کا ووٹ';

  @override
  String get resultsYouVotedFor => 'آپ نے اس امیدوار کو ووٹ دیا';

  @override
  String get resultsStatTotal => 'کل ووٹ';

  @override
  String get resultsStatMargin => 'جیت کا فرق';

  @override
  String get resultsStatEnded => 'اختتام';

  @override
  String get resultsStatCandidates => 'امیدوار';

  @override
  String get resultsRanking => 'درجہ بندی';

  @override
  String get resultsComparison => 'آمنے سامنے';

  @override
  String get resultsVerifiedTitle => 'بلاک چین پر تصدیق شدہ';

  @override
  String get resultsVerifiedBody =>
      'آپ کا ووٹ آزادانہ طور پر چیک کیا جا سکتا ہے۔';

  @override
  String get resultsVerifiedAction => 'اپنے ووٹ کا ریکارڈ دیکھیں';

  @override
  String get resultsCopy => 'نتیجے کا خلاصہ کاپی کریں';

  @override
  String get resultsCopied => 'نتیجے کا خلاصہ کاپی ہو گیا';

  @override
  String resultsRowSemantics(
      String name, int rank, String votes, String percent) {
    return '$name، درجہ $rank، $votes، $percent';
  }

  @override
  String resultsMarginVotes(int count) {
    return '+$count ووٹ';
  }

  @override
  String resultsSummary(
      String title, String winner, String percent, String votes, int total) {
    return 'ووٹ چین کا نتیجہ: $title\nکامیاب امیدوار: $winner ($percent، $votes)\nکل ووٹ: $total';
  }

  @override
  String resultsSummaryTie(String title, int total) {
    return 'ووٹ چین کا نتیجہ: $title\nانتخاب برابر رہا۔\nکل ووٹ: $total';
  }

  @override
  String resultsSummaryNone(String title) {
    return 'ووٹ چین کا نتیجہ: $title\nکوئی ووٹ نہیں ڈالا گیا۔';
  }

  @override
  String get resultsVoteShare => 'ووٹوں کا تناسب';

  @override
  String get resultsTop10 => 'ٹاپ 10';

  @override
  String get resultsAll => 'سب';

  @override
  String get resultsSearchHint => 'امیدوار یا جماعت تلاش کریں…';

  @override
  String get resultsNoMatches => 'آپ کی تلاش سے کوئی امیدوار نہیں ملا۔';

  @override
  String get resultsShareImage => 'نتیجے کا کارڈ شیئر کریں';

  @override
  String get resultsShareFailed => 'نتیجے کا کارڈ شیئر نہیں ہو سکا۔';

  @override
  String get resultsShareCardFooter => 'سرکاری نتیجہ · ووٹ چین';

  @override
  String resultsOthers(int count, String percent) {
    return 'دیگر: $count امیدوار ($percent)';
  }

  @override
  String resultsYourCandidate(int rank) {
    return 'آپ کا امیدوار: #$rank';
  }

  @override
  String get cardRetake => 'دوبارہ لیں';

  @override
  String get cardChoosePhoto => 'تصویر چنیں';

  @override
  String get cardReplaceHint =>
      'بدلنے کے لیے \"دوبارہ لیں\" یا \"تصویر چنیں\" دبائیں۔';

  @override
  String get scanFailedTitle => 'ہم یہ شناختی کارڈ پڑھ نہیں سکے';

  @override
  String get scanFailedBody =>
      'تصویر دھندلی، بہت تاریک یا کٹی ہوئی ہو سکتی ہے، یا یہ شناختی کارڈ نہیں ہے۔';

  @override
  String get scanTipLight => 'اچھی روشنی استعمال کریں، چمک اور سائے سے بچیں';

  @override
  String get scanTipFlat => 'کارڈ سیدھا رکھیں اور فون کو ہلنے نہ دیں';

  @override
  String get scanTipFrame => 'کارڈ کے چاروں کونے فریم کے اندر رکھیں';

  @override
  String get scanRetakeFront => 'اگلے رخ کی تصویر دوبارہ لیں';

  @override
  String get scanTryAgain => 'دوبارہ کوشش کریں';

  @override
  String get scanLongWait =>
      'معمول سے زیادہ وقت لگ رہا ہے۔ براہِ کرم انتظار کریں…';

  @override
  String get landingBadge => 'بلاک چین سے محفوظ';

  @override
  String get landingHeadline => 'آپ کا ووٹ، تصدیق شدہ اور مستقل';

  @override
  String get landingSubtitle =>
      'تصدیق شدہ ووٹرز کے لیے محفوظ موبائل ووٹنگ۔ اپنے شناختی کارڈ سے رجسٹر کریں، کہیں سے بھی ووٹ دیں، اور اپنا ووٹ بلاک چین پر خود دیکھ لیں۔';

  @override
  String get landingCreateAccount => 'اکاؤنٹ بنائیں';

  @override
  String get landingSignIn => 'سائن اِن کریں';

  @override
  String get landingTrust1 => 'صرف تصدیق شدہ ووٹرز';

  @override
  String get landingTrust2 => 'ایک شخص، ایک ووٹ';

  @override
  String get landingTrust3 => 'عوامی رسید';

  @override
  String get landingReceiptTitle => 'ووٹ کی تصدیق ہو گئی';

  @override
  String get landingReceiptSub => 'ایتھیریم سیپولیا پر درج';

  @override
  String get landingHowTitle => 'یہ کیسے کام کرتا ہے';

  @override
  String get landingStep1Title => 'اپنے شناختی کارڈ سے رجسٹر کریں';

  @override
  String get landingStep1Body =>
      'آپ کا شناختی کارڈ نمبر اور نام سرکاری ووٹر لسٹ سے ملایا جاتا ہے۔';

  @override
  String get landingStep2Title => 'اپنی شناخت کی تصدیق کریں';

  @override
  String get landingStep2Body =>
      'اپنا شناختی کارڈ اسکین کریں اور ایک بار فوری لائیو سیلفی لیں۔';

  @override
  String get landingStep3Title => 'اپنا ووٹ ڈالیں';

  @override
  String get landingStep3Body =>
      'انتخاب جاری ہونے پر اپنا امیدوار چنیں۔ ایک ووٹ، حتمی۔';

  @override
  String get landingStep4Title => 'بلاک چین پر خود دیکھیں';

  @override
  String get landingStep4Body =>
      'آپ کی رسید عوامی ریکارڈ سے جڑی ہوتی ہے، تاکہ کوئی بھی تصدیق کر سکے کہ ووٹ گنا گیا۔';

  @override
  String get landingWhyTitle => 'اعتماد کے لیے بنایا گیا';

  @override
  String get landingFeature1Title => 'تصدیق شدہ شناخت';

  @override
  String get landingFeature1Body =>
      'شناختی کارڈ اسکین اور لائیو چہرے کی جانچ جعلی اکاؤنٹس کو روکتی ہے۔';

  @override
  String get landingFeature2Title => 'چھیڑ چھاڑ سے محفوظ ریکارڈ';

  @override
  String get landingFeature2Body =>
      'ہر ووٹ ایتھیریم پر لکھا جاتا ہے۔ درج ہونے کے بعد اسے بدلا یا مٹایا نہیں جا سکتا۔';

  @override
  String get landingFeature3Title => 'خفیہ ووٹ';

  @override
  String get landingFeature3Body =>
      'بلاک چین پر صرف گمنام کوڈ جاتے ہیں۔ آپ کا نام اور شناختی کارڈ کبھی نہیں۔';

  @override
  String get landingFeature4Title => 'اردو اور انگریزی';

  @override
  String get landingFeature4Body =>
      'پوری ایپ اس زبان میں استعمال کریں جس میں آپ سہولت محسوس کرتے ہیں۔';

  @override
  String get landingCandidateTitle => 'کیا آپ امیدوار ہیں؟';

  @override
  String get landingCandidateBody =>
      'امیدواروں کو الیکشن آفس کی طرف سے اپنا لاگ اِن ملتا ہے، جس سے وہ اپنا پروفائل سنبھال اور نتائج دیکھ سکتے ہیں۔';

  @override
  String get landingCandidateSignIn => 'امیدوار سائن اِن';

  @override
  String get landingFinalTitle => 'ووٹ دینے کے لیے تیار ہیں؟';

  @override
  String get landingFooter => 'VoteChain · فائنل ایئر پراجیکٹ';

  @override
  String get registerCnicHelp =>
      'اپنا شناختی کارڈ نمبر اور نام بالکل ویسا لکھیں جیسا کارڈ پر ہے۔ انہیں ووٹر لسٹ سے ملایا جاتا ہے۔';

  @override
  String get errNotOnVoterList =>
      'یہ شناختی کارڈ نمبر ووٹر لسٹ میں موجود نہیں۔ نمبر دوبارہ دیکھیں یا الیکشن آفس سے رابطہ کریں۔';

  @override
  String get errNameNotOnList =>
      'اس شناختی کارڈ نمبر کے لیے ووٹر لسٹ میں درج نام سے یہ نام نہیں ملتا۔ اپنا نام بالکل ویسا لکھیں جیسا شناختی کارڈ پر ہے۔';

  @override
  String get errVoterAlreadyRegistered =>
      'یہ ووٹر پہلے ہی کسی اور اکاؤنٹ کے ساتھ رجسٹر ہے۔';

  @override
  String get errFaceMismatch =>
      'آپ کی سیلفی ووٹر لسٹ میں موجود آپ کی تصویر سے نہیں ملتی۔ اچھی روشنی میں، کیمرے کی طرف دیکھ کر چہرے کی جانچ دوبارہ کریں۔';

  @override
  String get errCnicNotYours =>
      'اس کارڈ کا شناختی کارڈ نمبر اس نمبر سے نہیں ملتا جس سے آپ نے رجسٹر کیا تھا۔ اپنا ہی شناختی کارڈ اسکین کریں۔';

  @override
  String get errCurrentPasswordWrong => 'موجودہ پاس ورڈ درست نہیں۔';

  @override
  String get errCandidateRemoved =>
      'آپ کا امیدوار پروفائل ہٹا دیا گیا ہے۔ الیکشن آفس سے رابطہ کریں۔';

  @override
  String get candTabElections => 'میرے انتخابات';

  @override
  String get candTabProfile => 'پروفائل';

  @override
  String get candRole => 'امیدوار';

  @override
  String candHello(String name) {
    return 'السلام علیکم، $name';
  }

  @override
  String get candNoElectionsTitle => 'آپ ابھی کسی بیلٹ پر نہیں ہیں';

  @override
  String get candNoElectionsBody =>
      'جب الیکشن آفس آپ کو کسی انتخاب میں شامل کرے گا تو وہ یہاں نظر آئے گا۔';

  @override
  String candStarts(String date) {
    return 'ووٹنگ $date کو شروع ہوگی';
  }

  @override
  String candEnds(String date) {
    return 'ووٹنگ $date کو ختم ہوگی';
  }

  @override
  String candEnded(String date) {
    return 'ووٹنگ $date کو ختم ہوئی';
  }

  @override
  String get candResultsLater =>
      'ووٹنگ ختم ہونے پر آپ کے ووٹ یہاں نظر آئیں گے۔';

  @override
  String get candStatVotes => 'ووٹ';

  @override
  String get candStatShare => 'ووٹ کا تناسب';

  @override
  String get candStatPosition => 'پوزیشن';

  @override
  String candPositionOf(int rank, int total) {
    return '$total میں سے $rank';
  }

  @override
  String get candWon => 'آپ نے یہ انتخاب جیت لیا';

  @override
  String candTotalVotes(int count) {
    return 'کل $count ووٹ ڈالے گئے';
  }

  @override
  String get candFullResults => 'مکمل نتائج';

  @override
  String get candProfileTitle => 'آپ کا پروفائل';

  @override
  String get candParty => 'جماعت';

  @override
  String get candSymbol => 'انتخابی نشان';

  @override
  String get candIndependent => 'آزاد';

  @override
  String get candManifesto => 'منشور';

  @override
  String get candManifestoHint => 'ووٹرز کو بتائیں کہ آپ کا مقصد کیا ہے';

  @override
  String get candManifestoNote =>
      'تبدیلیاں ان بیلٹس پر نظر آتی ہیں جو ابھی کھلے نہیں۔ ووٹنگ شروع ہونے کے بعد بیلٹ تبدیل نہیں ہوتا۔';

  @override
  String get candSaved => 'پروفائل محفوظ ہو گیا';

  @override
  String get candNameNote => 'آپ کا نام، جماعت اور نشان الیکشن آفس طے کرتا ہے۔';

  @override
  String get candChangePassword => 'پاس ورڈ تبدیل کریں';

  @override
  String get candCurrentPassword => 'موجودہ پاس ورڈ';

  @override
  String get candNewPassword => 'نیا پاس ورڈ (کم از کم 8 حروف)';

  @override
  String get candPasswordChanged => 'پاس ورڈ تبدیل ہو گیا';

  @override
  String get candLoadError =>
      'آپ کا پروفائل لوڈ نہیں ہو سکا۔ دوبارہ کوشش کے لیے نیچے کھینچیں۔';

  @override
  String get actionNotEligible => 'آپ اس انتخاب کے اہل نہیں';

  @override
  String get ballotNotEligibleTitle => 'آپ اس انتخاب میں ووٹ دینے کے اہل نہیں';

  @override
  String get ballotNotEligibleBody =>
      'یہ انتخاب صرف مخصوص ووٹر گروپس کے لیے ہے اور آپ ان میں شامل نہیں۔ آپ امیدواروں کو دیکھ سکتے ہیں اور ووٹنگ ختم ہونے کے بعد نتائج بھی۔';

  @override
  String get candTabConcerns => 'شکایات';

  @override
  String get concernsIntro =>
      'اگر آپ کو انتخاب میں کچھ غلط لگے تو یہاں الیکشن آفس کو بتائیں۔ وہ انتخاب دوبارہ چیک کریں گے اور آپ کو آسان الفاظ میں جواب دیں گے۔';

  @override
  String get concernsRaise => 'شکایت درج کریں';

  @override
  String get concernsEmptyTitle => 'کوئی شکایت درج نہیں';

  @override
  String get concernsEmptyBody =>
      'اگر آپ کو لگے کہ کچھ ٹھیک نہیں تو اوپر والا بٹن دبائیں۔ جواب یہاں نظر آئے گا۔';

  @override
  String get concernStatusOpen => 'بھیج دی گئی';

  @override
  String get concernStatusReview => 'جانچ جاری ہے';

  @override
  String get concernStatusResolved => 'جواب مل گیا';

  @override
  String get concernStatusRejected => 'بند';

  @override
  String get concernAnswerTitle => 'الیکشن آفس کا جواب';

  @override
  String get concernAuditVerified =>
      'ہم نے یہ انتخاب دوبارہ چیک کیا: سب کچھ درست ہے۔';

  @override
  String get concernAuditReview =>
      'ہم نے یہ انتخاب دوبارہ چیک کیا: کوئی دھاندلی نہیں ملی، کچھ نکات ہیں۔';

  @override
  String get concernAuditDiscrepancy =>
      'ہم نے یہ انتخاب دوبارہ چیک کیا: مسئلہ ملا ہے اور اس کی تحقیق ہو رہی ہے۔';

  @override
  String get concernCatResult => 'ووٹوں کی گنتی غلط لگتی ہے';

  @override
  String get concernCatIneligible => 'جس کو ووٹ نہیں دینا تھا اس نے ووٹ دیا';

  @override
  String get concernCatBlocked => 'ووٹرز کو ووٹ دینے سے روکا گیا';

  @override
  String get concernCatMissing => 'ووٹ غائب ہیں';

  @override
  String get concernCatOther => 'کچھ اور';

  @override
  String get concernFormTitle => 'شکایت درج کریں';

  @override
  String get concernWhichElection => 'کون سا انتخاب؟';

  @override
  String get concernNoElection => 'کسی ایک انتخاب کے بارے میں نہیں';

  @override
  String get concernAbout => 'یہ کس بارے میں ہے؟';

  @override
  String get concernSubject => 'مختصر عنوان';

  @override
  String get concernDescription => 'بتائیں کیا ہوا';

  @override
  String get concernSend => 'بھیجیں';

  @override
  String get concernSent => 'آپ کی شکایت بھیج دی گئی۔ جواب یہاں نظر آئے گا۔';

  @override
  String get concernTooShort => 'براہِ کرم تھوڑا مزید لکھیں تاکہ ہم سمجھ سکیں۔';

  @override
  String get candCheckResult => 'میرا نتیجہ چیک کریں';

  @override
  String get auditTitle => 'نتیجہ چیک کریں';

  @override
  String get auditVerifiedTitle => 'آپ کا نتیجہ تصدیق شدہ ہے';

  @override
  String get auditVerifiedBody =>
      'ہر ووٹ کا حساب ہے اور ایپ عوامی ریکارڈ سے مطابقت رکھتی ہے۔';

  @override
  String get auditReviewTitle => 'تصدیق شدہ، کچھ نکات کے ساتھ';

  @override
  String get auditReviewBody =>
      'کوئی دھاندلی نہیں ملی، لیکن کچھ نکات الیکشن آفس کو دیکھنے ہوں گے۔';

  @override
  String get auditDiscrepancyTitle => 'کچھ ٹھیک نہیں بیٹھ رہا';

  @override
  String get auditDiscrepancyBody =>
      'اس نتیجے پر بھروسا کرنے سے پہلے الیکشن آفس کو تحقیق کرنی ہوگی۔';

  @override
  String get auditChecksTitle => 'ہم نے کیا چیک کیا';

  @override
  String get auditVotesCast => 'ووٹ ڈالنے والے';

  @override
  String get auditEligible => 'ووٹ کے اہل';

  @override
  String get auditTurnout => 'ٹرن آؤٹ';

  @override
  String get auditResultTitle => 'ووٹ';

  @override
  String get auditHowTitle => 'میں اس پر بھروسا کیسے کروں؟';

  @override
  String get auditHowBody =>
      'ہر ووٹ ایک عوامی ریکارڈ (بلاک چین) میں بھی محفوظ ہوتا ہے جسے ووٹ چین میں کوئی تبدیل نہیں کر سکتا۔ ہم ایپ کا اس ریکارڈ سے موازنہ کرتے ہیں۔ آپ پوری رپورٹ ڈاؤن لوڈ کر کے خود یا کسی ماہر سے چیک کروا سکتے ہیں۔';

  @override
  String get auditDownloadPdf => 'PDF رپورٹ ڈاؤن لوڈ کریں';

  @override
  String get auditDownloadCsv => 'ووٹوں کی فہرست (CSV) ڈاؤن لوڈ کریں';

  @override
  String get auditOpenPublic => 'عوامی ریکارڈ دیکھیں';

  @override
  String get auditReportCode => 'رپورٹ کوڈ';

  @override
  String get auditNotHappy => 'اب بھی مطمئن نہیں؟ شکایت درج کریں';

  @override
  String get auditDownloadFailed =>
      'فائل ڈاؤن لوڈ نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get auditLoadError => 'چیک لوڈ نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get concernAutoBadge => 'خودکار جانچ';

  @override
  String get concernEscalatedBadge => 'آفس کو بھیجی گئی';

  @override
  String get concernProofTitle => 'ثبوت';

  @override
  String concernProofChecked(String time) {
    return 'جانچ کا وقت: $time';
  }

  @override
  String concernProofChain(String chain, String app) {
    return 'کل ووٹ: بلاک چین $chain، ایپ $app';
  }

  @override
  String concernProofMine(String app, String chain) {
    return 'آپ کے ووٹ: ایپ $app، بلاک چین $chain';
  }

  @override
  String get concernProofTx => 'بلاک چین پر آپ کے ووٹ';

  @override
  String concernProofBlock(String block) {
    return 'بلاک $block';
  }

  @override
  String get concernProofOpen => 'کھولیں';

  @override
  String get concernProofContract => 'عوامی کنٹریکٹ کھولیں';

  @override
  String concernProofCode(String code) {
    return 'رپورٹ کوڈ: $code';
  }

  @override
  String get concernNotSatisfied => 'میں مطمئن نہیں ہوں';

  @override
  String get concernReopened => 'دستی جائزے کے لیے الیکشن آفس کو بھیج دیا گیا۔';

  @override
  String get candHistoryTitle => 'آپ کی انتخابی تاریخ';

  @override
  String get candHistoryContested => 'لڑے گئے انتخابات';

  @override
  String get candHistoryWon => 'جیتے';

  @override
  String get candHistoryVotes => 'کل ملنے والے ووٹ';

  @override
  String get loginAsCandidate => 'امیدوار کے طور پر لاگ ان کریں';

  @override
  String get candLoginTitle => 'امیدوار لاگ ان';

  @override
  String get candLoginSubtitle =>
      'وہ ای میل اور پاس ورڈ استعمال کریں جو الیکشن آفس نے آپ کو دیا ہے۔';

  @override
  String get candLoginNotCandidate =>
      'یہ امیدوار کا اکاؤنٹ نہیں ہے۔ براہِ کرم عام لاگ ان استعمال کریں۔';

  @override
  String get candLoginBack => 'ووٹر لاگ ان پر واپس';

  @override
  String get landingSubtitleShort =>
      'اپنے فون سے ان انتخابات میں ووٹ دیں جن کے آپ اہل ہیں۔ محفوظ، خفیہ، اور عوامی بلاک چین پر چیک کیا گیا۔';

  @override
  String get landingStepsShort => 'صرف 3 آسان مرحلے';

  @override
  String get landingHeadline2 => 'محفوظ آن لائن ووٹنگ، بلاک چین پر';

  @override
  String get landingSubtitle2 =>
      'اپنے فون سے کہیں سے بھی ووٹ دیں۔ ہر ووٹ بلاک چین پر محفوظ ہوتا ہے، اس لیے کوئی اسے بدل نہیں سکتا۔';

  @override
  String get landingBox1Title => 'بلاک چین پر محفوظ';

  @override
  String get landingBox1Body => 'ہر ووٹ ایک عوامی بلاک چین پر محفوظ ہوتا ہے۔';

  @override
  String get landingBox2Title => 'چھیڑ چھاڑ ناممکن';

  @override
  String get landingBox2Body =>
      'ایک بار درج ہونے کے بعد ووٹ نہ بدلا جا سکتا ہے نہ مٹایا۔';

  @override
  String get landingBox3Title => 'کہیں سے بھی ووٹ';

  @override
  String get landingBox3Body => 'اپنے فون سے آن لائن ووٹ دیں، جہاں بھی ہوں۔';

  @override
  String get landingBox4Title => 'آڈٹ اور تصدیق';

  @override
  String get landingBox4Body =>
      'آڈٹ رپورٹ سے کوئی بھی نتیجہ دوبارہ چیک کر سکتا ہے۔';

  @override
  String get landingBox5Title => 'لائیو گنتی';

  @override
  String get landingBox5Body => 'ووٹ ڈلتے ہی فوراً گنے جاتے ہیں۔';

  @override
  String get landingBox6Title => 'تصدیق شدہ ووٹرز';

  @override
  String get landingBox6Body =>
      'شناختی کارڈ اور چہرے کی جانچ جعلی اکاؤنٹس روکتی ہے۔';

  @override
  String get landingHowTitle2 => 'یہ کیسے کام کرتا ہے';

  @override
  String get errNotCnic =>
      'یہ شناختی کارڈ نہیں لگتا۔ اپنے شناختی کارڈ کا اگلا حصہ روشنی میں سیدھا رکھ کر صاف تصویر لیں۔';

  @override
  String get errNoCnicPhoto =>
      'اس کارڈ پر تصویر نظر نہیں آئی۔ اپنے شناختی کارڈ کے اگلے حصے کی صاف تصویر لیں جس میں آپ کی تصویر نظر آئے۔';

  @override
  String get verifyEmailTitle => 'اپنی ای میل کی تصدیق کریں';

  @override
  String verifyEmailSent(String email) {
    return 'ہم نے $email پر 6 ہندسوں کا کوڈ بھیجا ہے۔ وہ یہاں درج کریں۔';
  }

  @override
  String verifyEmailFor(String email) {
    return 'ہمیں تصدیق کرنی ہے کہ $email آپ کی ای میل ہے۔';
  }

  @override
  String get verifyEmailCodeLabel => 'ای میل میں آیا کوڈ';

  @override
  String get verifyEmailButton => 'تصدیق کریں';

  @override
  String get verifyEmailResend => 'نیا کوڈ بھیجیں';

  @override
  String verifyEmailResendIn(int seconds) {
    return 'نیا کوڈ $seconds سیکنڈ بعد بھیجیں';
  }

  @override
  String get verifyEmailChange => 'ای میل ایڈریس تبدیل کریں';

  @override
  String get verifyEmailSpamHint =>
      'کوڈ 10 منٹ تک کام کرتا ہے۔ ای میل نظر نہ آئے تو اسپام فولڈر دیکھیں۔';

  @override
  String get errCodeFormat => '6 ہندسوں کا کوڈ درج کریں۔';

  @override
  String get errCodeWrong => 'کوڈ غلط ہے۔ دوبارہ دیکھ کر درج کریں۔';

  @override
  String get errCodeExpired => 'اس کوڈ کی مدت ختم ہو گئی ہے۔ نیا کوڈ منگوائیں۔';

  @override
  String get errCodeAttempts => 'کئی بار غلط کوڈ درج ہوا ہے۔ نیا کوڈ منگوائیں۔';

  @override
  String get errCodeDailyLimit =>
      'آج بہت زیادہ کوڈ منگوائے جا چکے ہیں۔ براہِ کرم کل دوبارہ کوشش کریں۔';

  @override
  String get errEmailNotSent =>
      'ای میل نہیں بھیجی جا سکی۔ چند منٹ بعد دوبارہ کوشش کریں۔';

  @override
  String get errEmailUnverified => 'پہلے اپنے ای میل ایڈریس کی تصدیق کریں۔';

  @override
  String get errEmailAlreadyVerified =>
      'اس ای میل ایڈریس کی تصدیق پہلے ہی ہو چکی ہے۔';
}
