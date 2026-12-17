// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'QueueLess';

  @override
  String get loginTitle => 'خوش آمدید';

  @override
  String get loginSubtitle => 'QueueLess جاری رکھنے کے لیے سائن اِن کریں۔';

  @override
  String get registerTitle => 'اپنا اکاؤنٹ بنائیں';

  @override
  String get registerSubtitle =>
      'کسٹمر یا کاروباری مالک کے طور پر QueueLess میں شامل ہوں۔';

  @override
  String get emailLabel => 'ای میل ایڈریس';

  @override
  String get passwordLabel => 'پاس ورڈ';

  @override
  String get fullNameLabel => 'پورا نام';

  @override
  String get phoneLabel => 'فون (اختیاری)';

  @override
  String get customerRole => 'کسٹمر';

  @override
  String get businessOwnerRole => 'کاروباری مالک';

  @override
  String get chooseRole => 'اکاؤنٹ کی قسم';

  @override
  String get loginButton => 'سائن اِن';

  @override
  String get registerButton => 'اکاؤنٹ بنائیں';

  @override
  String get createAccountPrompt => 'QueueLess پر نئے ہیں؟ اکاؤنٹ بنائیں';

  @override
  String get loginPrompt => 'پہلے سے اکاؤنٹ ہے؟ سائن اِن کریں';

  @override
  String get emailRequired => 'اپنا ای میل ایڈریس درج کریں۔';

  @override
  String get emailInvalid => 'درست ای میل ایڈریس درج کریں۔';

  @override
  String get passwordRequired => 'اپنا پاس ورڈ درج کریں۔';

  @override
  String get passwordTooShort => 'کم از کم 8 حروف استعمال کریں۔';

  @override
  String get passwordRequiresLetterAndNumber =>
      'کم از کم ایک حرف اور ایک عدد شامل کریں۔';

  @override
  String get fullNameRequired => 'اپنا پورا نام درج کریں۔';

  @override
  String get invalidCredentials => 'ای میل یا پاس ورڈ درست نہیں ہے۔';

  @override
  String get accountAlreadyExists =>
      'اس ای میل کے ساتھ اکاؤنٹ پہلے سے موجود ہے۔';

  @override
  String get requestConflict =>
      'یہ عمل موجودہ حالت سے مطابقت نہیں رکھتا۔ تازہ معلومات لے کر دوبارہ کوشش کریں۔';

  @override
  String get validationError => 'معلومات دیکھ کر دوبارہ کوشش کریں۔';

  @override
  String get networkError =>
      'کنکشن نہیں ہو سکا۔ اپنا کنکشن دیکھ کر دوبارہ کوشش کریں۔';

  @override
  String get serverError => 'سروس عارضی طور پر دستیاب نہیں۔ دوبارہ کوشش کریں۔';

  @override
  String get registrationSuccess =>
      'اکاؤنٹ بن گیا۔ اب آپ سائن اِن کر سکتے ہیں۔';

  @override
  String get sessionRestoreFailed => 'آپ کا سیشن بحال نہیں ہو سکا۔';

  @override
  String get languageUpdateFailed => 'زبان کی ترجیح محفوظ نہیں ہو سکی۔';

  @override
  String get logoutFailed => 'سائن آؤٹ نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get retry => 'دوبارہ کوشش';

  @override
  String get loading => 'لوڈ ہو رہا ہے';

  @override
  String get logout => 'سائن آؤٹ';

  @override
  String get notAuthorizedTitle => 'اکاؤنٹ کی قسم معاون نہیں';

  @override
  String get notAuthorizedBody =>
      'یہ اکاؤنٹ ابھی کسٹمر یا مالک ایپ استعمال نہیں کر سکتا۔';

  @override
  String get switchToUrdu => 'اردو میں تبدیل کریں';

  @override
  String get switchToEnglish => 'انگریزی میں تبدیل کریں';

  @override
  String get emptyStateTitle => 'ابھی یہاں کچھ نہیں';

  @override
  String get emptyStateBody => 'نئی معلومات دستیاب ہونے پر یہاں دکھائی دیں گی۔';

  @override
  String get errorStateTitle => 'کچھ غلط ہو گیا';

  @override
  String get serverInvalidResponse => 'سرور نے غیر متوقع جواب دیا۔';

  @override
  String get discoverTitle => 'کاروبار تلاش کریں';

  @override
  String get discoverDescription =>
      'قریب دستیاب خدمات دیکھیں اور قطار میں شامل ہوں۔';

  @override
  String businessesNearby(int count) {
    return 'قریب $count کاروبار';
  }

  @override
  String get nearYou => 'آپ کے قریب';

  @override
  String categoryIconLabel(String category) {
    return '$category کی قسم';
  }

  @override
  String get searchBusinesses => 'کاروبار کے نام سے تلاش کریں';

  @override
  String get categoryLabel => 'قسم';

  @override
  String get allCategories => 'تمام اقسام';

  @override
  String get categoryBarber => 'حجام';

  @override
  String get categorySalon => 'سیلون';

  @override
  String get categoryClinic => 'کلینک';

  @override
  String get categoryRepair => 'مرمت';

  @override
  String get categoryGovernment => 'سرکاری';

  @override
  String get categoryOther => 'دیگر';

  @override
  String get queueStatus => 'قطار';

  @override
  String get queueOpen => 'کھلی';

  @override
  String get queuePaused => 'عارضی طور پر رکی ہوئی';

  @override
  String get queueClosed => 'بند';

  @override
  String distanceKm(String distance) {
    return '$distance کلومیٹر دور';
  }

  @override
  String get businessServices => 'خدمات';

  @override
  String get noServices => 'اس وقت کوئی خدمت دستیاب نہیں۔';

  @override
  String get chooseService => 'خدمت منتخب کریں';

  @override
  String get joinQueue => 'قطار میں شامل ہوں';

  @override
  String get queueNotOpen => 'اس وقت یہ قطار صارفین کے لیے دستیاب نہیں۔';

  @override
  String get joinFailed => 'قطار میں شامل نہیں ہو سکے۔ دوبارہ کوشش کریں۔';

  @override
  String get myTicketsTitle => 'میرے ٹکٹ';

  @override
  String get profileTitle => 'پروفائل';

  @override
  String get discoverTab => 'تلاش';

  @override
  String get ticketsTab => 'میرے ٹکٹ';

  @override
  String get profileTab => 'پروفائل';

  @override
  String ticketNumber(int number) {
    return 'ٹکٹ نمبر $number';
  }

  @override
  String get ticketStatus => 'حالت';

  @override
  String get ticketPosition => 'قطار میں جگہ';

  @override
  String get peopleAhead => 'آپ سے آگے افراد';

  @override
  String etaEstimate(String minutes) {
    return 'متوقع انتظار: $minutes منٹ';
  }

  @override
  String etaRange(String minimum, String maximum) {
    return 'ممکنہ وقت: $minimum سے $maximum منٹ';
  }

  @override
  String get confidenceLow => 'اعتماد کم';

  @override
  String get confidenceMedium => 'اعتماد درمیانہ';

  @override
  String get confidenceHigh => 'اعتماد زیادہ';

  @override
  String get statusWaiting => 'انتظار میں';

  @override
  String get statusCalled => 'بلایا گیا';

  @override
  String get statusServing => 'خدمت جاری ہے';

  @override
  String get statusCompleted => 'مکمل';

  @override
  String get statusCancelled => 'منسوخ';

  @override
  String get statusNoShow => 'نہیں آئے';

  @override
  String get statusExpired => 'میعاد ختم';

  @override
  String get cancelTicket => 'ٹکٹ منسوخ کریں';

  @override
  String get cancelTicketTitle => 'کیا یہ ٹکٹ منسوخ کریں؟';

  @override
  String get cancelTicketBody => 'قطار میں آپ کی جگہ ختم ہو جائے گی۔';

  @override
  String get keepTicket => 'ٹکٹ برقرار رکھیں';

  @override
  String get ticketCancelled => 'ٹکٹ منسوخ ہو گیا۔';

  @override
  String get ticketNotFound => 'ٹکٹ نہیں ملا۔';

  @override
  String get noTicketsTitle => 'ابھی کوئی ٹکٹ نہیں';

  @override
  String get noTicketsBody =>
      'یہاں ٹکٹ دیکھنے کے لیے کسی کاروبار کی قطار میں شامل ہوں۔';

  @override
  String get businessNotFound => 'یہ کاروبار دستیاب نہیں۔';

  @override
  String get refreshFailed =>
      'تازہ معلومات نہیں مل سکیں۔ دوبارہ کوشش کے لیے نیچے کھینچیں۔';

  @override
  String get profileLanguage => 'زبان';

  @override
  String get profileName => 'نام';

  @override
  String get profileEmail => 'ای میل';

  @override
  String get accessibilityTitle => 'رسائی کی سہولتیں';

  @override
  String get accessibilityIntro =>
      'متن، تضاد، بٹن اور ٹکٹ کی آواز سے اطلاع اپنی ضرورت کے مطابق کریں۔';

  @override
  String get accessibilitySettings => 'رسائی کی ترتیبات';

  @override
  String get accessibilitySettingsSaved => 'رسائی کی ترتیبات محفوظ ہو گئیں۔';

  @override
  String get textScaleLabel => 'متن کا سائز';

  @override
  String get textScaleHelp => '100% سے 200% تک سائز منتخب کریں۔';

  @override
  String textScaleValue(int percentage) {
    return '$percentage%';
  }

  @override
  String get highContrastLabel => 'زیادہ واضح تضاد';

  @override
  String get highContrastHelp => 'واضح فرق کے لیے رنگوں کا تضاد بڑھائیں۔';

  @override
  String get largeButtonsLabel => 'بڑے بٹن';

  @override
  String get largeButtonsHelp =>
      'زیادہ اونچائی اور بڑے ٹچ ایریا والے بٹن استعمال کریں۔';

  @override
  String get announcementFrequencyLabel => 'ٹکٹ کی آواز سے اطلاع';

  @override
  String get announcementsOff => 'بند';

  @override
  String get announceOnceWhenCalled => 'بلائے جانے پر ایک بار';

  @override
  String get saveAccessibilitySettings => 'رسائی کی ترتیبات محفوظ کریں';

  @override
  String get yourTurnIsNext => 'اب آپ کی باری ہے';

  @override
  String get speechUnavailable => 'اس آلے پر آواز سے اطلاع نہیں چل سکی۔';

  @override
  String ticketFactSemantics(String label, String value) {
    return '$label: $value';
  }

  @override
  String ticketSummarySemantics(String ticket, String status) {
    return '$ticket، $status';
  }

  @override
  String queueStatusSemantics(String status) {
    return 'قطار کی حالت: $status';
  }

  @override
  String get ownerQueueTab => 'قطار';

  @override
  String get ownerBusinessTab => 'کاروبار';

  @override
  String get ownerQueueTitle => 'قطار کا ڈیش بورڈ';

  @override
  String get ownerCounterTitle => 'کاؤنٹر';

  @override
  String ownerCounterSubtitle(String business) {
    return '$business · براہِ راست قطار';
  }

  @override
  String get activeTickets => 'فعال ٹکٹ';

  @override
  String get queueOptions => 'قطار کے اختیارات';

  @override
  String get callNextDisabledReason =>
      'اگلے صارف کو بلانے سے پہلے موجودہ ٹکٹ مکمل کریں یا آگے بڑھائیں۔';

  @override
  String get businessProfileTitle => 'کاروباری پروفائل';

  @override
  String get businessCreateTitle => 'اپنا کاروبار ترتیب دیں';

  @override
  String get businessEditTitle => 'کاروبار میں ترمیم';

  @override
  String get businessNameField => 'کاروبار کا نام';

  @override
  String get businessDescriptionField => 'تفصیل';

  @override
  String get businessAddressField => 'پتہ';

  @override
  String get businessPhoneField => 'کاروباری فون';

  @override
  String get businessCategoryField => 'کاروبار کی قسم';

  @override
  String get saveBusiness => 'کاروبار محفوظ کریں';

  @override
  String get createBusiness => 'کاروبار بنائیں';

  @override
  String get businessSaved => 'کاروبار محفوظ ہو گیا۔';

  @override
  String get businessCreated => 'کاروبار بن گیا۔';

  @override
  String get businessNameRequired => 'کاروبار کا نام درج کریں۔';

  @override
  String get businessSetupHint =>
      'قطار سنبھالنے سے پہلے کاروباری پروفائل بنائیں۔';

  @override
  String get serviceNameField => 'سروس کا نام';

  @override
  String get serviceDurationField => 'متوقع دورانیہ (منٹ)';

  @override
  String get addService => 'سروس شامل کریں';

  @override
  String get editService => 'سروس میں ترمیم';

  @override
  String get saveService => 'سروس محفوظ کریں';

  @override
  String get serviceNameRequired => 'سروس کا نام درج کریں۔';

  @override
  String get serviceDurationRequired => 'متوقع دورانیہ درج کریں۔';

  @override
  String get serviceDurationInvalid => 'دورانیہ مثبت مکمل عدد ہونا چاہیے۔';

  @override
  String get serviceSaved => 'سروس محفوظ ہو گئی۔';

  @override
  String get serviceDeactivated => 'سروس غیر فعال ہو گئی۔';

  @override
  String get noManagedServices =>
      'ابھی کوئی سروس نہیں۔ صارفین کے شامل ہونے کے لیے سروس شامل کریں۔';

  @override
  String get serviceActive => 'فعال';

  @override
  String get deactivateServiceTitle => 'کیا یہ سروس غیر فعال کریں؟';

  @override
  String get deactivateServiceBody =>
      'صارفین اسے منتخب نہیں کر سکیں گے۔ موجودہ ٹکٹ محفوظ رہیں گے۔';

  @override
  String get queueUpdated => 'قطار اپ ڈیٹ ہو گئی۔';

  @override
  String get ticketUpdated => 'ٹکٹ اپ ڈیٹ ہو گیا۔';

  @override
  String get connectionLive => 'براہ راست';

  @override
  String get connectionConnecting => 'کنکشن ہو رہا ہے';

  @override
  String get connectionOffline => 'آف لائن';

  @override
  String get reconnecting => 'دوبارہ کنکشن ہو رہا ہے…';

  @override
  String get queueActionFailed =>
      'قطار اپ ڈیٹ نہیں ہو سکی۔ تازہ معلومات لے کر دوبارہ کوشش کریں۔';

  @override
  String get ticketActionFailed =>
      'ٹکٹ اپ ڈیٹ نہیں ہو سکا۔ تازہ معلومات لے کر دوبارہ کوشش کریں۔';

  @override
  String get nowServingTitle => 'اب خدمت جاری ہے';

  @override
  String get calledAtCounter => 'کاؤنٹر پر بلایا گیا';

  @override
  String get nextUpTitle => 'اگلا';

  @override
  String get waitingListTitle => 'انتظار کی فہرست';

  @override
  String get noActiveTicket => 'کاؤنٹر پر کوئی ٹکٹ نہیں۔';

  @override
  String get noWaitingTickets => 'کوئی انتظار نہیں کر رہا۔';

  @override
  String waitingCount(int count) {
    return 'انتظار میں: $count';
  }

  @override
  String get openQueueAction => 'کھولیں';

  @override
  String get pauseQueueAction => 'روکیں';

  @override
  String get resumeQueueAction => 'دوبارہ شروع';

  @override
  String get closeQueueAction => 'بند کریں';

  @override
  String get callNextAction => 'اگلے کو بلائیں';

  @override
  String get startServingAction => 'خدمت شروع کریں';

  @override
  String get completeAction => 'مکمل کریں';

  @override
  String get noShowAction => 'نہیں آئے';

  @override
  String get addWalkInAction => 'واک اِن شامل کریں';

  @override
  String get closeQueueConfirmTitle => 'کیا قطار بند کریں؟';

  @override
  String get closeQueueConfirmBody =>
      'انتظار اور بلائے گئے ٹکٹ ختم ہو جائیں گے۔ جاری خدمت مکمل کی جا سکتی ہے۔';

  @override
  String get completeConfirmTitle => 'کیا یہ خدمت مکمل کریں؟';

  @override
  String get completeConfirmBody =>
      'خدمت کا دورانیہ ریکارڈ ہو گا اور ٹکٹ مکمل ہو جائے گا۔';

  @override
  String get noShowConfirmTitle => 'کیا اس ٹکٹ کو نہیں آئے نشان زد کریں؟';

  @override
  String get noShowConfirmBody => 'یہ ٹکٹ فعال قطار سے نکل جائے گا۔';

  @override
  String get confirmAction => 'تصدیق کریں';

  @override
  String get cancelAction => 'منسوخ';

  @override
  String get walkInDialogTitle => 'واک اِن شامل کریں';

  @override
  String get walkInNameField => 'گاہک کا نام';

  @override
  String get walkInNameRequired => 'گاہک کا نام درج کریں۔';

  @override
  String get selectService => 'سروس منتخب کریں';

  @override
  String get walkInAdded => 'واک اِن شامل ہو گیا۔';

  @override
  String get walkInNeedsService =>
      'واک اِن شامل کرنے سے پہلے فعال سروس شامل کریں۔';

  @override
  String serviceDuration(int minutes) {
    return '$minutes منٹ';
  }

  @override
  String get themeModeLight => 'روشن';

  @override
  String get themeModeDark => 'تاریک';

  @override
  String get themeModeSystem => 'سسٹم';

  @override
  String get themeModeMinimal => 'سادہ';

  @override
  String get switchThemeToDark => 'تاریک موڈ پر جائیں';

  @override
  String get switchThemeToLight => 'روشن موڈ پر جائیں';

  @override
  String get devGalleryTitle => 'ڈیزائن سسٹم گیلری';

  @override
  String get positionCaps => 'پوزیشن';

  @override
  String get nowServingCaps => 'اب خدمت جاری';

  @override
  String get nextCaps => 'اگلا';

  @override
  String get ticketCaps => 'ٹکٹ';

  @override
  String get clearSearch => 'تلاش صاف کریں';

  @override
  String get galleryTokensSection => 'ٹوکنز اور موڈز';

  @override
  String get galleryButtonsSection => 'بٹن اور پلز';

  @override
  String get galleryInputsSection => 'تلاش، چپس اور سوئچ';

  @override
  String get galleryTicketSection => 'ٹکٹ پلیٹ، ڈائل اور ایل ای ڈی';

  @override
  String get galleryNavSection => 'نیچے نیویگیشن';

  @override
  String get oneHourAlertArmed => 'یاد دہانی فعال ہے';

  @override
  String get remindersTitle => 'یاد دہانیاں';

  @override
  String get remindersExplanation =>
      'ہم آپ کی باری کا اندازہ لگاتے ہیں؛ وقت بدل سکتا ہے۔';

  @override
  String get remindersEnabledLabel => 'میری باری سے پہلے یاد دلائیں';

  @override
  String reminderMinutes(int minutes) {
    return '$minutes منٹ';
  }

  @override
  String reminderArmed(String minutes) {
    return 'یاد دہانی فعال: $minutes پہلے';
  }

  @override
  String get notificationReminderTitle => 'باری کی یاد دہانی';

  @override
  String notificationReminderBody(int reminder_minutes) {
    return 'آپ کی باری کا اندازہ $reminder_minutes منٹ میں ہے۔';
  }

  @override
  String get notificationNearTurnTitle => 'آپ کی باری قریب ہے';

  @override
  String get notificationNearTurnBody => 'آپ کی باری قریب ہے۔ تیار رہیں۔';

  @override
  String peopleAheadCaps(int count) {
    return 'آگے افراد: $count';
  }

  @override
  String rangeCaps(String min, String max) {
    return 'ممکنہ وقت: $min–$max منٹ';
  }

  @override
  String get leaveQueue => 'قطار چھوڑیں';

  @override
  String estimatedWaitShort(String minutes) {
    return 'متوقع انتظار: ~$minutes منٹ';
  }

  @override
  String get liveBadge => 'براہ راست';

  @override
  String openWaitLabel(String minutes) {
    return 'کھلی · $minutes منٹ انتظار';
  }

  @override
  String get viewAction => 'دیکھیں';

  @override
  String get saveProfile => 'محفوظ کریں';

  @override
  String get profileSaved => 'پروفائل محفوظ ہو گیا۔';

  @override
  String get savingLabel => 'محفوظ ہو رہا ہے…';

  @override
  String get phoneFieldLabel => 'فون';

  @override
  String get phoneInvalid => 'درست فون نمبر درج کریں (7 سے 32 حروف)۔';

  @override
  String get fullNameTooShort => 'کم از کم 2 حروف درج کریں۔';

  @override
  String get appearanceSection => 'ظاہری شکل';

  @override
  String get accessibilitySection => 'رسائی کی سہولتیں';

  @override
  String get accountSection => 'اکاؤنٹ';

  @override
  String get themeLabel => 'تھیم';

  @override
  String get minimalModeLabel => 'سادہ موڈ';

  @override
  String get minimalModeHelp => 'واضح بارڈر، بڑے بٹن اور بغیر اینیمیشن کے۔';

  @override
  String get reduceMotionLabel => 'حرکت کم کریں';

  @override
  String get reduceMotionHelp => 'اسکرین اور ڈائل کی اینیمیشن بند کریں۔';

  @override
  String get urduNumeralsLabel => 'اردو اعداد';

  @override
  String get urduNumeralsHelp => 'اردو زبان میں اردو ہندسے (۰-۹) دکھائیں۔';

  @override
  String get voiceEnabledLabel => 'آواز سے اطلاع';

  @override
  String get voiceFrequencyLabel => 'اطلاع کی تعداد';

  @override
  String get voiceEveryChange => 'ہر تبدیلی پر';

  @override
  String get livePreviewTitle => 'متن کا پیش نظارہ';

  @override
  String get livePreviewBody =>
      'متوقع انتظار 12 منٹ — قطار میں آپ کی باری قریب ہے۔';

  @override
  String get changePasswordTitle => 'پاس ورڈ تبدیل کریں';

  @override
  String get currentPasswordLabel => 'موجودہ پاس ورڈ';

  @override
  String get newPasswordLabel => 'نیا پاس ورڈ';

  @override
  String get changePasswordButton => 'پاس ورڈ اپ ڈیٹ کریں';

  @override
  String get passwordChangedSuccess => 'پاس ورڈ اپ ڈیٹ ہو گیا۔';

  @override
  String get wrongCurrentPassword => 'موجودہ پاس ورڈ درست نہیں ہے۔';

  @override
  String get signOutConfirmTitle => 'QueueLess سے سائن آؤٹ کریں؟';

  @override
  String get signOutConfirmBody =>
      'ٹکٹ دیکھنے کے لیے دوبارہ سائن اِن کرنا ہوگا۔';

  @override
  String get preferencesSaved => 'ترتیبات محفوظ ہو گئیں۔';

  @override
  String get preferencesSaveFailed =>
      'ترتیبات محفوظ نہیں ہو سکیں۔ دوبارہ کوشش کریں۔';

  @override
  String get backLabel => 'واپس';

  @override
  String get helpTitle => 'مدد';

  @override
  String get ticketHelpBody =>
      'آپ کی جگہ آپ سے آگے موجود افراد کی بنیاد پر ہے۔ انتظار کا اندازہ حالیہ سروس کے اوقات سے بنتا ہے اور قطار کے ساتھ بدل سکتا ہے۔';

  @override
  String get closeAction => 'بند کریں';

  @override
  String get undoAction => 'واپس کریں';

  @override
  String get helpAndReports => 'مدد اور رپورٹس';

  @override
  String get myReports => 'میری رپورٹس';

  @override
  String get newReport => 'نئی رپورٹ';

  @override
  String get noReports => 'آپ نے ابھی کوئی رپورٹ نہیں بھیجی۔';

  @override
  String get reportProblem => 'مسئلے کی اطلاع دیں';

  @override
  String get reportCategory => 'یہ کس بارے میں ہے؟';

  @override
  String get reportCategoryComplaint => 'شکایت';

  @override
  String get reportCategoryQuery => 'سوال';

  @override
  String get reportCategoryBug => 'خرابی';

  @override
  String get reportCategorySuggestion => 'تجویز';

  @override
  String get reportCategoryRequired => 'رپورٹ کی قسم منتخب کریں۔';

  @override
  String get reportSubject => 'عنوان';

  @override
  String get reportDescription => 'تفصیل';

  @override
  String get reportSubjectRequired => 'عنوان درج کریں۔';

  @override
  String get reportSubjectTooLong => '120 حروف یا اس سے کم استعمال کریں۔';

  @override
  String get reportDescriptionRequired => 'مسئلے کی وضاحت کریں۔';

  @override
  String get reportDescriptionTooLong => '2,000 حروف یا اس سے کم استعمال کریں۔';

  @override
  String reportDescriptionCounter(int count) {
    return '$count/2000';
  }

  @override
  String get submitReport => 'رپورٹ بھیجیں';

  @override
  String get reportSubmitted => 'آپ کی رپورٹ بھیج دی گئی۔';

  @override
  String get reportRateLimit =>
      'آپ فی گھنٹہ پانچ رپورٹس بھیجنے کی حد تک پہنچ گئے ہیں۔';

  @override
  String get reportStatusOpen => 'کھلی';

  @override
  String get reportStatusInReview => 'جائزے میں';

  @override
  String get reportStatusResolved => 'حل شدہ';

  @override
  String get reportStatusRejected => 'مسترد';

  @override
  String get reportRelatedBusiness => 'کاروبار کے بارے میں';

  @override
  String get reportRelatedTicket => 'ٹکٹ کے بارے میں';

  @override
  String get reportNoMessages => 'ابھی کوئی جواب نہیں آیا۔';

  @override
  String get reportYou => 'آپ';

  @override
  String get reportSupport => 'معاونت';

  @override
  String get reportReply => 'جواب';

  @override
  String get reportReplyHint => 'پیغام لکھیں';

  @override
  String get reportReplyRequired => 'بھیجنے سے پہلے پیغام درج کریں۔';

  @override
  String get sendReportReply => 'جواب بھیجیں';

  @override
  String get reportRepliesClosed => 'اس رپورٹ پر جوابات بند ہیں۔';

  @override
  String get notificationReportCreatedTitle => 'نئی رپورٹ موصول ہوئی';

  @override
  String notificationReportCreatedBody(String subject) {
    return 'رپورٹ $subject بھیجی گئی۔';
  }

  @override
  String get notificationReportMessageTitle => 'رپورٹ کا نیا جواب';

  @override
  String notificationReportMessageBody(String subject) {
    return '$subject پر نیا جواب آیا ہے۔';
  }

  @override
  String get notificationReportStatusTitle => 'رپورٹ کی حالت تبدیل ہوئی';

  @override
  String notificationReportStatusBody(String subject) {
    return '$subject کی حالت تبدیل ہو گئی ہے۔';
  }

  @override
  String get adminOverview => 'جائزہ';

  @override
  String get adminUsers => 'صارفین';

  @override
  String get adminBusinesses => 'کاروبار';

  @override
  String get adminReports => 'رپورٹس';

  @override
  String get adminMore => 'مزید';

  @override
  String get adminNotifications => 'اطلاعات';

  @override
  String get adminActiveQueues => 'فعال قطاریں';

  @override
  String get adminOpenReports => 'کھلی رپورٹس';

  @override
  String get adminTicketsToday => 'آج کے ٹکٹ';

  @override
  String get adminLatestAudit => 'حالیہ آڈٹ سرگرمی';

  @override
  String get adminNoAudit => 'ابھی کوئی آڈٹ سرگرمی نہیں۔';

  @override
  String get adminSearchUsers => 'صارفین تلاش کریں';

  @override
  String get adminSearchBusinesses => 'کاروبار تلاش کریں';

  @override
  String get adminSuspend => 'معطل کریں';

  @override
  String get adminReactivate => 'دوبارہ فعال کریں';

  @override
  String get adminReason => 'وجہ';

  @override
  String get adminVerified => 'تصدیق شدہ';

  @override
  String get adminUnverified => 'غیر مصدقہ';

  @override
  String get adminVerify => 'تصدیق کریں';

  @override
  String get adminUnverify => 'تصدیق ختم کریں';

  @override
  String get adminVerificationChanged => 'کاروبار کی تصدیق تبدیل ہو گئی';

  @override
  String get adminAuditLog => 'آڈٹ لاگ';

  @override
  String get adminAnnouncements => 'اعلانات';

  @override
  String get businessNameUrField => 'نام (اردو)';

  @override
  String get businessDescriptionUrField => 'تفصیل (اردو)';

  @override
  String get serviceNameUrField => 'سروس کا نام (اردو)';

  @override
  String get fallbackErrorMessage => 'کچھ غلطی ہو گئی۔ دوبارہ کوشش کریں۔';

  @override
  String get galleryRaised => 'ابھرا ہوا';

  @override
  String get galleryInset => 'اندر دھسا ہوا';

  @override
  String get galleryFlat => 'ہموار';

  @override
  String get simplePosition => 'قطار میں جگہ';

  @override
  String simpleEstimatedWait(Object value) {
    return 'متوقع انتظار $value';
  }

  @override
  String get accessibilityOfferTitle => 'QueueLess کو آسان بنائیں';

  @override
  String get accessibilityOfferBody =>
      'سادہ موڈ یا متن، تضاد، کنٹرول، حرکت اور آواز کی ترتیبات کسی بھی وقت تبدیل کریں۔';

  @override
  String get openAccessibilitySettings => 'رسائی کی ترتیبات کھولیں';

  @override
  String get notNow => 'ابھی نہیں';
}
