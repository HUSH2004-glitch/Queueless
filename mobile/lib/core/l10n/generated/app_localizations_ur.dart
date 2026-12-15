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
  String get statusNoShow => 'حاضر نہیں ہوئے';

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
  String get ownerQueueTab => 'قطار';

  @override
  String get ownerBusinessTab => 'کاروبار';

  @override
  String get ownerQueueTitle => 'قطار کا ڈیش بورڈ';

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
  String get noShowAction => 'غیر حاضر';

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
  String get noShowConfirmTitle => 'کیا اس ٹکٹ کو غیر حاضر نشان زد کریں؟';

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
}
