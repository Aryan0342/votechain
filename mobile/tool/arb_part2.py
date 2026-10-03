# -*- coding: utf-8 -*-
"""Translations, part 2: verification, face registration, liveness, and the
messages produced by the data and controller layers."""

T2 = {
    # ---- verification: upload --------------------------------------------
    'verifyStepLabel': ('Identity Verification', 'شناخت کی تصدیق'),
    'uploadTitle': ('Verify Your Identity', 'اپنی شناخت کی تصدیق کریں'),
    'uploadBody': (
        'Upload clear images of your CNIC to verify your identity before participating in elections. This process is fully automated and encrypted.',
        'انتخابات میں حصہ لینے سے پہلے اپنی شناخت کی تصدیق کے لیے اپنے شناختی کارڈ کی صاف تصاویر اپ لوڈ کریں۔ یہ عمل مکمل طور پر خودکار اور انکرپٹڈ ہے۔',
    ),
    'uploadEncTitle': ('End-to-End Encrypted', 'مکمل انکرپٹڈ'),
    'uploadEncSub': ('Your data is secured using AES-256 encryption.', 'آپ کا ڈیٹا AES-256 انکرپشن سے محفوظ ہے۔'),
    'uploadOcrTitle': ('AI OCR Processing', 'اے آئی سے اسکیننگ'),
    'uploadOcrSub': ('Automated character recognition for speed.', 'تیزی کے لیے خودکار حروف کی شناخت۔'),
    'uploadPrivacyTitle': ('Personal Data Protected', 'ذاتی ڈیٹا محفوظ'),
    'uploadPrivacySub': ('Compliant with global privacy standards.', 'عالمی پرائیویسی معیارات کے مطابق۔'),
    'uploadFront': ('Front Side of CNIC', 'شناختی کارڈ کا اگلا حصہ'),
    'uploadBack': ('Back Side of CNIC', 'شناختی کارڈ کا پچھلا حصہ'),
    'cardUploaded': ('Uploaded', 'اپ لوڈ ہو گیا'),
    'cardRequired': ('Required', 'ضروری'),
    'cardCaptured': ('Document captured successfully', 'دستاویز کامیابی سے لے لی گئی'),
    'cardTap': ('Tap to capture or upload', 'تصویر لینے یا اپ لوڈ کرنے کے لیے ٹیپ کریں'),
    'cardSupported': ('Supported: JPG, PNG (max 5 MB)', 'قابلِ قبول: JPG، PNG (زیادہ سے زیادہ 5 MB)'),

    # ---- verification: scanning ------------------------------------------
    'scanTitle': ('Scanning Your CNIC', 'آپ کا شناختی کارڈ اسکین ہو رہا ہے'),
    'scanBody': (
        'Please wait while our AI securely extracts your identity information.',
        'براہِ کرم انتظار کریں، ہمارا اے آئی نظام محفوظ طریقے سے آپ کی شناختی معلومات نکال رہا ہے۔',
    ),
    'scanUploadTitle': ('Upload Complete', 'اپ لوڈ مکمل'),
    'scanUploadSub': ('Securely transferred', 'محفوظ طریقے سے منتقل'),
    'scanDetectTitle': ('Detecting Document', 'دستاویز کی شناخت'),
    'scanDetectSub': ('CNIC front recognised', 'شناختی کارڈ کا اگلا حصہ پہچان لیا گیا'),
    'scanExtractTitle': ('Extracting Information', 'معلومات نکالی جا رہی ہیں'),
    'scanExtractSub': ('Reading the card details…', 'کارڈ کی تفصیلات پڑھی جا رہی ہیں…'),
    'scanFaceTitle': ('Face Verification', 'چہرے کی تصدیق'),
    'scanFaceSub': ('Pending', 'زیرِ التوا'),
    'scanProcessing': ('PROCESSING', 'پروسیسنگ'),

    # ---- verification: review --------------------------------------------
    'reviewReturn': ('Return to Upload', 'اپ لوڈ پر واپس جائیں'),
    'reviewTitle': ('Confirm Your Information', 'اپنی معلومات کی تصدیق کریں'),
    'reviewBody': (
        'Our AI extracted the following details from your CNIC. Please verify them against your physical document.',
        'ہمارے اے آئی نے آپ کے شناختی کارڈ سے درج ذیل تفصیلات نکالی ہیں۔ براہِ کرم انہیں اپنے اصل کارڈ سے ملا کر دیکھیں۔',
    ),
    'reviewAnalysis': ('Document Analysis', 'دستاویز کا تجزیہ'),
    'reviewOcr': ('OCR Confidence: ', 'درستگی کا اندازہ: '),
    'fieldFullName': ('Full Name', 'پورا نام'),
    'fieldCnic': ('CNIC Number', 'شناختی کارڈ نمبر'),
    'fieldDob': ('Date of Birth', 'تاریخِ پیدائش'),
    'fieldGender': ('Gender', 'جنس'),
    'fieldFather': ("Father's/Husband's Name", 'والد / شوہر کا نام'),
    'fieldIssue': ('Issue Date', 'تاریخِ اجراء'),
    'fieldExpiry': ('Expiry Date', 'تاریخِ میعاد'),
    'reviewNote': (
        'If any information is incorrect, please edit before continuing. This data will be cryptographically hashed and linked to your biometric identity.',
        'اگر کوئی معلومات غلط ہو تو آگے بڑھنے سے پہلے اسے درست کریں۔ یہ ڈیٹا کرپٹوگرافک ہیش میں تبدیل ہو کر آپ کی بایومیٹرک شناخت سے جوڑا جائے گا۔',
    ),
    'reviewContinue': ('Continue to Verification', 'تصدیق کی طرف بڑھیں'),
    'reviewEditTitle': ('Edit {field}', '{field} میں ترمیم کریں'),

    # ---- verification: pending / timeline ------------------------------------
    'pendingTitle': ('Verification Submitted Successfully', 'تصدیق کامیابی سے جمع ہو گئی'),
    'pendingBody': (
        'Your identity documents have been received. An administrator will review your submission before you can access the voting platform.',
        'آپ کی شناختی دستاویزات موصول ہو گئی ہیں۔ ووٹنگ پلیٹ فارم تک رسائی سے پہلے ایک ایڈمنسٹریٹر آپ کی جمع کرائی گئی معلومات کا جائزہ لے گا۔',
    ),
    'pendingTime': ('Within 24 Hours', '24 گھنٹوں کے اندر'),
    'pendingReturn': ('Return to Login', 'لاگ ان پر واپس جائیں'),
    'pendingSupport': ('Contact Support', 'سپورٹ سے رابطہ کریں'),
    'pendingSupportMail': ('Support: support@votechain.app', 'سپورٹ: support@votechain.app'),
    'tlDone': ('Completed', 'مکمل'),
    'tlOcr': ('OCR Verification', 'شناختی کارڈ کی اسکیننگ'),
    'tlFace': ('Face Registration', 'چہرے کی رجسٹریشن'),
    'tlWaiting': ('Waiting for Admin Approval', 'ایڈمنسٹریٹر کی منظوری کا انتظار'),
    'tlWaitingSub': ('Our team is validating your data', 'ہماری ٹیم آپ کے ڈیٹا کی جانچ کر رہی ہے'),

    # ---- face registration -----------------------------------------------
    'faceProcTitle': ('Preparing Your Verification', 'آپ کی تصدیق تیار کی جا رہی ہے'),
    'faceProcBody': (
        'Checking your selfie and securely uploading your CNIC photos for administrator review.',
        'آپ کی سیلفی کی جانچ کی جا رہی ہے اور شناختی کارڈ کی تصاویر ایڈمنسٹریٹر کے جائزے کے لیے محفوظ طریقے سے اپ لوڈ ہو رہی ہیں۔',
    ),
    'faceProcDetected': ('Face Detected in Selfie', 'سیلفی میں چہرہ مل گیا'),
    'faceProcOptimize': ('Optimizing Photos', 'تصاویر تیار کی جا رہی ہیں'),
    'faceProcUpload': ('Uploading CNIC Photos & Selfie', 'شناختی کارڈ کی تصاویر اور سیلفی اپ لوڈ ہو رہی ہیں'),
    'faceProcReady': ('Ready for Admin Review', 'ایڈمنسٹریٹر کے جائزے کے لیے تیار'),
    'faceRecaptureCnic': ('Recapture CNIC Photo', 'شناختی کارڈ کی تصویر دوبارہ لیں'),
    'faceRepeatLiveness': ('Repeat Liveness Check', 'زندہ شخص کی جانچ دوبارہ کریں'),
    'faceRetryUpload': ('Retry Upload', 'اپ لوڈ دوبارہ کریں'),
    'faceBackToCapture': ('Back to Capture', 'تصویر لینے پر واپس جائیں'),
    'faceRegTitle': ('Register Your Face', 'اپنا چہرہ رجسٹر کریں'),
    'faceRegBody': (
        'A quick liveness check confirms a real person is present. Your selfie is reviewed by an administrator together with your CNIC.',
        'ایک مختصر جانچ سے تصدیق ہوتی ہے کہ سامنے ایک حقیقی شخص موجود ہے۔ آپ کی سیلفی کا جائزہ ایڈمنسٹریٹر آپ کے شناختی کارڈ کے ساتھ لیتا ہے۔',
    ),
    'faceTipLook': ('Look directly at the camera', 'سیدھا کیمرے کی طرف دیکھیں'),
    'faceTipGlasses': ('Remove glasses if possible', 'ممکن ہو تو عینک اتار دیں'),
    'faceTipLight': ('Ensure good lighting', 'روشنی اچھی رکھیں'),
    'faceTipFrame': ('Keep face inside the frame', 'چہرہ فریم کے اندر رکھیں'),
    'faceBadgeSecure': ('Stored Securely', 'محفوظ طریقے سے محفوظ'),
    'faceBadgeLiveness': ('Liveness Check', 'زندہ شخص کی جانچ'),
    'faceBadgeOnly': ('Used Only For Voting', 'صرف ووٹنگ کے لیے استعمال'),
    'faceCapture': ('Capture Face', 'چہرہ کیپچر کریں'),
    'faceConsent': (
        'By proceeding, you agree to on-device face detection and to your selfie being uploaded for administrator review.',
        'آگے بڑھ کر آپ فون پر چہرے کی شناخت اور اپنی سیلفی کو ایڈمنسٹریٹر کے جائزے کے لیے اپ لوڈ کرنے سے اتفاق کرتے ہیں۔',
    ),
    'faceDoneTitle': ('Verification Complete', 'تصدیق مکمل'),
    'faceDoneBody': (
        'Your liveness check passed and your CNIC photos and selfie were uploaded. Submit them for administrator approval.',
        'آپ کی جانچ کامیاب رہی اور شناختی کارڈ کی تصاویر اور سیلفی اپ لوڈ ہو گئیں۔ انہیں ایڈمنسٹریٹر کی منظوری کے لیے جمع کرائیں۔',
    ),
    'faceDoneLiveness': ('Liveness Check', 'زندہ شخص کی جانچ'),
    'faceDonePassed': ('Passed', 'کامیاب'),
    'faceDoneContinue': ('Continue to Approval', 'منظوری کے لیے جاری رکھیں'),
    'faceDoneUploading': ('Uploading documents…', 'دستاویزات اپ لوڈ ہو رہی ہیں…'),
    'faceDoneSubmitting': ('Submitting…', 'جمع کی جا رہی ہے…'),
    'faceFixCnic': ('Fix CNIC Details', 'شناختی کارڈ کی تفصیلات درست کریں'),
    'faceRegisterAgain': ('Register Face Again', 'چہرہ دوبارہ رجسٹر کریں'),

    # ---- live liveness check ---------------------------------------------
    'liveAppBar': ('VoteChain | Identity Verification', 'ووٹ چین | شناخت کی تصدیق'),
    'liveHeading': ('Liveness Check', 'زندہ شخص کی جانچ'),
    'liveBody': (
        'Follow the prompts so we can confirm a real person is in front of the camera.',
        'ہدایات پر عمل کریں تاکہ ہم تصدیق کر سکیں کہ کیمرے کے سامنے ایک حقیقی شخص موجود ہے۔',
    ),
    'liveStepCentered': ('Face centered', 'چہرہ درمیان میں'),
    'liveStepBlink': ('Blink your eyes', 'آنکھیں جھپکیں'),
    'liveStepTurn': ('Turn head left and right', 'سر دائیں بائیں گھمائیں'),
    'liveStepStraight': ('Look straight', 'سیدھا دیکھیں'),
    'liveBadgeDevice': ('On-Device', 'فون پر'),
    'liveBadgeLiveness': ('Liveness Detection', 'زندہ شخص کی شناخت'),
    'liveBadgeAdmin': ('Admin Review', 'ایڈمنسٹریٹر کا جائزہ'),
    'liveAllowCamera': ('Allow Camera Access', 'کیمرے کی اجازت دیں'),
    'liveTryAgain': ('Try Again', 'دوبارہ کوشش کریں'),
    'liveCapturing': ('Capturing…', 'تصویر لی جا رہی ہے…'),
    'liveInProgress': ('Liveness check in progress…', 'جانچ جاری ہے…'),
    'liveFooter': (
        'Your selfie is sent securely for administrator review and is never stored on-chain.',
        'آپ کی سیلفی ایڈمنسٹریٹر کے جائزے کے لیے محفوظ طریقے سے بھیجی جاتی ہے اور کبھی بلاک چین پر محفوظ نہیں کی جاتی۔',
    ),
    'liveStarting': ('Starting camera…', 'کیمرہ شروع ہو رہا ہے…'),
    'liveCameraNeeded': ('Camera access needed', 'کیمرے تک رسائی درکار ہے'),
    'liveCameraUnavailable': ('Camera unavailable', 'کیمرہ دستیاب نہیں'),
    'liveHoldStill': ('Hold still — capturing selfie…', 'ساکت رہیں — سیلفی لی جا رہی ہے…'),
    'livePassed': ('Liveness check passed', 'جانچ کامیاب رہی'),
    'liveNotCompleted': ('Check not completed', 'جانچ مکمل نہیں ہوئی'),
    'livePositionOval': ('Position your face inside the oval', 'اپنا چہرہ بیضوی دائرے کے اندر رکھیں'),
    'liveTurnLeftSlow': ('Slowly turn your head to the left', 'آہستہ سے اپنا سر بائیں طرف گھمائیں'),
    'liveTurnLeftNow': ('Now turn your head to the left', 'اب اپنا سر بائیں طرف گھمائیں'),
    'liveTurnRightSlow': ('Slowly turn your head to the right', 'آہستہ سے اپنا سر دائیں طرف گھمائیں'),
    'liveTurnRightNow': ('Now turn your head to the right', 'اب اپنا سر دائیں طرف گھمائیں'),
    'liveLookStraight': ('Look straight at the camera', 'سیدھا کیمرے کی طرف دیکھیں'),
    'liveHintNoFace': ('Position your face inside the frame', 'اپنا چہرہ فریم کے اندر رکھیں'),
    'liveHintMultiple': ('Only one person should be in the frame', 'فریم میں صرف ایک شخص ہونا چاہیے'),
    'liveHintCloser': ('Move a little closer', 'تھوڑا قریب آئیں'),
    'liveHintBack': ('Move a little further away', 'تھوڑا پیچھے ہٹیں'),
    'liveHintCenter': ('Center your face in the frame', 'اپنا چہرہ فریم کے درمیان میں رکھیں'),
    'liveFailNoFace': (
        'Your face left the frame. Keep your face inside the oval and try again.',
        'آپ کا چہرہ فریم سے باہر چلا گیا۔ چہرہ بیضوی دائرے کے اندر رکھیں اور دوبارہ کوشش کریں۔',
    ),
    'liveFailMultiple': (
        'More than one face was detected. Make sure only you are in front of the camera and try again.',
        'ایک سے زیادہ چہرے نظر آئے۔ یقینی بنائیں کہ کیمرے کے سامنے صرف آپ ہوں اور دوبارہ کوشش کریں۔',
    ),
    'liveFailChanged': (
        'A different face was detected during the check. Please try again.',
        'جانچ کے دوران کوئی مختلف چہرہ نظر آیا۔ براہِ کرم دوبارہ کوشش کریں۔',
    ),
    'liveFailTimeout': (
        'The liveness check timed out. Find good lighting, follow the instructions and try again.',
        'جانچ کا وقت ختم ہو گیا۔ اچھی روشنی میں جائیں، ہدایات پر عمل کریں اور دوبارہ کوشش کریں۔',
    ),

    # ---- messages from the data / controller layers (error_messages.dart) ---
    'errCnicFrontMissing': (
        'CNIC front image is missing. Please upload again.',
        'شناختی کارڈ کے اگلے حصے کی تصویر موجود نہیں۔ براہِ کرم دوبارہ اپ لوڈ کریں۔',
    ),
    'errVerifyContinue': (
        'Unable to continue verification. Please try again.',
        'تصدیق جاری نہیں رکھی جا سکی۔ براہِ کرم دوبارہ کوشش کریں۔',
    ),
    'errVerifyUpload': (
        'Unable to upload your documents. Please try again.',
        'آپ کی دستاویزات اپ لوڈ نہیں ہو سکیں۔ براہِ کرم دوبارہ کوشش کریں۔',
    ),
    'errCnicInvalidReview': (
        'CNIC is missing or invalid. Go back and enter your CNIC (35202-1234567-1) on the review screen.',
        'شناختی کارڈ نمبر موجود نہیں یا درست نہیں۔ واپس جا کر جائزے کی اسکرین پر اپنا شناختی کارڈ نمبر (35202-1234567-1) درج کریں۔',
    ),
    'errVerifySubmit': (
        'Unable to submit verification. Please try again.',
        'تصدیق جمع نہیں کرائی جا سکی۔ براہِ کرم دوبارہ کوشش کریں۔',
    ),
    'errCnicPhotoGone': (
        'Your saved CNIC photo is no longer available on this device. Please capture the missing side again.',
        'آپ کی محفوظ شدہ شناختی کارڈ کی تصویر اس فون پر اب موجود نہیں۔ براہِ کرم غائب حصے کی تصویر دوبارہ لیں۔',
    ),
    'errCnicFormatBefore': (
        'Enter a valid CNIC in the format 35202-1234567-1 before continuing.',
        'آگے بڑھنے سے پہلے شناختی کارڈ نمبر اس شکل میں درج کریں: 35202-1234567-1۔',
    ),
    'errServerDocs': (
        'The server did not confirm all documents. Please try again.',
        'سرور نے تمام دستاویزات کی تصدیق نہیں کی۔ براہِ کرم دوبارہ کوشش کریں۔',
    ),
    'errVerifyIncomplete': (
        'Verification data is incomplete. Please restart the flow.',
        'تصدیق کا ڈیٹا نامکمل ہے۔ براہِ کرم عمل دوبارہ شروع کریں۔',
    ),
    'errSelfieMissing': (
        'Your selfie is missing. Please repeat the face liveness check.',
        'آپ کی سیلفی موجود نہیں۔ براہِ کرم چہرے کی جانچ دوبارہ کریں۔',
    ),
    'errNoPhotos': ('No verification photos to upload.', 'اپ لوڈ کرنے کے لیے تصدیقی تصاویر موجود نہیں۔'),
    'errReadCnic': (
        'Unable to read the CNIC image. Please try another photo.',
        'شناختی کارڈ کی تصویر پڑھی نہیں جا سکی۔ براہِ کرم کوئی اور تصویر آزمائیں۔',
    ),
    'errReadCnicClearer': (
        'Unable to read the CNIC. Please upload a clearer image.',
        'شناختی کارڈ پڑھا نہیں جا سکا۔ براہِ کرم زیادہ صاف تصویر اپ لوڈ کریں۔',
    ),
    'errPhotoGone': (
        'A verification photo is no longer available on this device. Please capture it again.',
        'ایک تصدیقی تصویر اس فون پر اب موجود نہیں۔ براہِ کرم اسے دوبارہ لیں۔',
    ),
    'errPrepPhoto': (
        'Unable to prepare a verification photo. Please capture it again.',
        'تصدیقی تصویر تیار نہیں ہو سکی۔ براہِ کرم اسے دوبارہ لیں۔',
    ),
    'errNoFrontCamera': ('No front camera was found on this device.', 'اس فون پر فرنٹ کیمرہ نہیں ملا۔'),
    'errCameraNotReady': ('Camera is not ready. Please try again.', 'کیمرہ تیار نہیں ہے۔ براہِ کرم دوبارہ کوشش کریں۔'),
    'errCaptureFailed': (
        'Could not capture your selfie. Please try again.',
        'آپ کی سیلفی نہیں لی جا سکی۔ براہِ کرم دوبارہ کوشش کریں۔',
    ),
    'errCameraPermission': (
        'Camera access is required for the liveness check. Allow camera access for VoteChain in your device settings, then try again.',
        'زندہ شخص کی جانچ کے لیے کیمرے تک رسائی ضروری ہے۔ اپنے فون کی سیٹنگز میں ووٹ چین کو کیمرے کی اجازت دیں، پھر دوبارہ کوشش کریں۔',
    ),
    'errCameraStart': (
        'Unable to start the camera. Please try again.',
        'کیمرہ شروع نہیں ہو سکا۔ براہِ کرم دوبارہ کوشش کریں۔',
    ),
    'errCameraAnalyse': (
        'Unable to analyse the camera feed. Please try again.',
        'کیمرے کی ویڈیو کا تجزیہ نہیں ہو سکا۔ براہِ کرم دوبارہ کوشش کریں۔',
    ),
    'errSelfieGone': (
        'Your selfie is no longer available. Please repeat the liveness check.',
        'آپ کی سیلفی اب موجود نہیں۔ براہِ کرم جانچ دوبارہ کریں۔',
    ),
    'errSelfieAnalyse': (
        'Could not analyse your selfie. Please repeat the liveness check.',
        'آپ کی سیلفی کا تجزیہ نہیں ہو سکا۔ براہِ کرم جانچ دوبارہ کریں۔',
    ),
    'errNoFaceInSelfie': (
        'No face was found in the captured selfie. Please try again in good lighting.',
        'لی گئی سیلفی میں کوئی چہرہ نہیں ملا۔ براہِ کرم اچھی روشنی میں دوبارہ کوشش کریں۔',
    ),
    'errManyFacesInSelfie': (
        'More than one face was found in the selfie. Make sure only you are in the frame.',
        'سیلفی میں ایک سے زیادہ چہرے ملے۔ یقینی بنائیں کہ فریم میں صرف آپ ہوں۔',
    ),
    'errNoSelfie': (
        'No selfie was captured. Please complete the liveness check.',
        'کوئی سیلفی نہیں لی گئی۔ براہِ کرم زندہ شخص کی جانچ مکمل کریں۔',
    ),
    'errSelfieCheck': (
        'Could not check your selfie. Please try again.',
        'آپ کی سیلفی کی جانچ نہیں ہو سکی۔ براہِ کرم دوبارہ کوشش کریں۔',
    ),
}

PLACEHOLDERS2 = {
    'reviewEditTitle': {'field': 'String'},
}

# ---- face widgets -------------------------------------------------------------
T2.update({
    'faceProgressLabel': ('CURRENT PROGRESS', 'موجودہ پیش رفت'),
    'facePrivacyNote': (
        'Your CNIC photos and selfie are compressed on your device and sent over a secure connection for administrator review. They are never written to the blockchain.',
        'آپ کے شناختی کارڈ کی تصاویر اور سیلفی آپ کے فون پر چھوٹی کی جاتی ہیں اور ایڈمنسٹریٹر کے جائزے کے لیے محفوظ کنکشن کے ذریعے بھیجی جاتی ہیں۔ یہ کبھی بلاک چین پر درج نہیں کی جاتیں۔',
    ),
    'faceLivePreview': ('Live Preview', 'لائیو پریویو'),
    'faceLiveLink': ('Live Link Active', 'لائیو رابطہ فعال'),
})
