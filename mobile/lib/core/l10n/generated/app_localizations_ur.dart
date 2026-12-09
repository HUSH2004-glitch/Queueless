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
  String get customerHomeTitle => 'کسٹمر ہوم';

  @override
  String get customerHomeBody =>
      'کاروبار تلاش کرنے اور ٹکٹ کی سہولت اگلے مرحلے میں دستیاب ہوگی۔';

  @override
  String get ownerHomeTitle => 'کاروباری مالک ہوم';

  @override
  String get ownerHomeBody =>
      'کاروبار کی ترتیب اور قطار کے ٹولز اگلے مرحلے میں دستیاب ہوں گے۔';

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
}
