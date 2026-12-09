// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'QueueLess';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to continue to QueueLess.';

  @override
  String get registerTitle => 'Create your account';

  @override
  String get registerSubtitle =>
      'Join QueueLess as a customer or business owner.';

  @override
  String get emailLabel => 'Email address';

  @override
  String get passwordLabel => 'Password';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get phoneLabel => 'Phone (optional)';

  @override
  String get customerRole => 'Customer';

  @override
  String get businessOwnerRole => 'Business owner';

  @override
  String get chooseRole => 'Account type';

  @override
  String get loginButton => 'Sign in';

  @override
  String get registerButton => 'Create account';

  @override
  String get createAccountPrompt => 'New to QueueLess? Create an account';

  @override
  String get loginPrompt => 'Already have an account? Sign in';

  @override
  String get emailRequired => 'Enter your email address.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String get passwordTooShort => 'Use at least 8 characters.';

  @override
  String get passwordRequiresLetterAndNumber =>
      'Include at least one letter and one number.';

  @override
  String get fullNameRequired => 'Enter your full name.';

  @override
  String get invalidCredentials => 'The email or password is incorrect.';

  @override
  String get accountAlreadyExists =>
      'An account with this email already exists.';

  @override
  String get validationError => 'Please check the information and try again.';

  @override
  String get networkError =>
      'Could not connect. Check your connection and try again.';

  @override
  String get serverError =>
      'The service is temporarily unavailable. Try again.';

  @override
  String get registrationSuccess => 'Account created. You can now sign in.';

  @override
  String get sessionRestoreFailed => 'Could not restore your session.';

  @override
  String get languageUpdateFailed => 'Could not save your language preference.';

  @override
  String get logoutFailed => 'Could not sign out. Try again.';

  @override
  String get retry => 'Retry';

  @override
  String get loading => 'Loading';

  @override
  String get customerHomeTitle => 'Customer home';

  @override
  String get customerHomeBody =>
      'Business discovery and tickets will be available in the next phase.';

  @override
  String get ownerHomeTitle => 'Business owner home';

  @override
  String get ownerHomeBody =>
      'Business setup and queue tools will be available in the next phase.';

  @override
  String get logout => 'Sign out';

  @override
  String get notAuthorizedTitle => 'Account type not supported';

  @override
  String get notAuthorizedBody =>
      'This account cannot use the customer or owner app yet.';

  @override
  String get switchToUrdu => 'Switch to Urdu';

  @override
  String get switchToEnglish => 'Switch to English';

  @override
  String get emptyStateTitle => 'Nothing here yet';

  @override
  String get emptyStateBody =>
      'New information will appear here when it is available.';

  @override
  String get errorStateTitle => 'Something went wrong';

  @override
  String get serverInvalidResponse =>
      'The server returned an unexpected response.';
}
