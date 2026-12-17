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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('ur'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'QueueLess'**
  String get appTitle;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue to QueueLess.'**
  String get loginSubtitle;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join QueueLess as a customer or business owner.'**
  String get registerSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get phoneLabel;

  /// No description provided for @customerRole.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customerRole;

  /// No description provided for @businessOwnerRole.
  ///
  /// In en, this message translates to:
  /// **'Business owner'**
  String get businessOwnerRole;

  /// No description provided for @chooseRole.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get chooseRole;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginButton;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerButton;

  /// No description provided for @createAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'New to QueueLess? Create an account'**
  String get createAccountPrompt;

  /// No description provided for @loginPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get loginPrompt;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get passwordRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get passwordTooShort;

  /// No description provided for @passwordRequiresLetterAndNumber.
  ///
  /// In en, this message translates to:
  /// **'Include at least one letter and one number.'**
  String get passwordRequiresLetterAndNumber;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name.'**
  String get fullNameRequired;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'The email or password is incorrect.'**
  String get invalidCredentials;

  /// No description provided for @accountAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get accountAlreadyExists;

  /// No description provided for @requestConflict.
  ///
  /// In en, this message translates to:
  /// **'This action conflicts with the current state. Refresh and try again.'**
  String get requestConflict;

  /// No description provided for @validationError.
  ///
  /// In en, this message translates to:
  /// **'Please check the information and try again.'**
  String get validationError;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Could not connect. Check your connection and try again.'**
  String get networkError;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'The service is temporarily unavailable. Try again.'**
  String get serverError;

  /// No description provided for @registrationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account created. You can now sign in.'**
  String get registrationSuccess;

  /// No description provided for @sessionRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore your session.'**
  String get sessionRestoreFailed;

  /// No description provided for @languageUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your language preference.'**
  String get languageUpdateFailed;

  /// No description provided for @logoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign out. Try again.'**
  String get logoutFailed;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logout;

  /// No description provided for @notAuthorizedTitle.
  ///
  /// In en, this message translates to:
  /// **'Account type not supported'**
  String get notAuthorizedTitle;

  /// No description provided for @notAuthorizedBody.
  ///
  /// In en, this message translates to:
  /// **'This account cannot use the customer or owner app yet.'**
  String get notAuthorizedBody;

  /// No description provided for @switchToUrdu.
  ///
  /// In en, this message translates to:
  /// **'Switch to Urdu'**
  String get switchToUrdu;

  /// No description provided for @switchToEnglish.
  ///
  /// In en, this message translates to:
  /// **'Switch to English'**
  String get switchToEnglish;

  /// No description provided for @emptyStateTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get emptyStateTitle;

  /// No description provided for @emptyStateBody.
  ///
  /// In en, this message translates to:
  /// **'New information will appear here when it is available.'**
  String get emptyStateBody;

  /// No description provided for @errorStateTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorStateTitle;

  /// No description provided for @serverInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The server returned an unexpected response.'**
  String get serverInvalidResponse;

  /// No description provided for @discoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover businesses'**
  String get discoverTitle;

  /// No description provided for @discoverDescription.
  ///
  /// In en, this message translates to:
  /// **'Find nearby services and join a virtual queue.'**
  String get discoverDescription;

  /// No description provided for @businessesNearby.
  ///
  /// In en, this message translates to:
  /// **'{count} businesses nearby'**
  String businessesNearby(int count);

  /// No description provided for @nearYou.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get nearYou;

  /// No description provided for @categoryIconLabel.
  ///
  /// In en, this message translates to:
  /// **'{category} category'**
  String categoryIconLabel(String category);

  /// No description provided for @searchBusinesses.
  ///
  /// In en, this message translates to:
  /// **'Search by business name'**
  String get searchBusinesses;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get allCategories;

  /// No description provided for @categoryBarber.
  ///
  /// In en, this message translates to:
  /// **'Barber'**
  String get categoryBarber;

  /// No description provided for @categorySalon.
  ///
  /// In en, this message translates to:
  /// **'Salon'**
  String get categorySalon;

  /// No description provided for @categoryClinic.
  ///
  /// In en, this message translates to:
  /// **'Clinic'**
  String get categoryClinic;

  /// No description provided for @categoryRepair.
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get categoryRepair;

  /// No description provided for @categoryGovernment.
  ///
  /// In en, this message translates to:
  /// **'Government'**
  String get categoryGovernment;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @queueStatus.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get queueStatus;

  /// No description provided for @queueOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get queueOpen;

  /// No description provided for @queuePaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get queuePaused;

  /// No description provided for @queueClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get queueClosed;

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'{distance} km away'**
  String distanceKm(String distance);

  /// No description provided for @businessServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get businessServices;

  /// No description provided for @noServices.
  ///
  /// In en, this message translates to:
  /// **'No services are available right now.'**
  String get noServices;

  /// No description provided for @chooseService.
  ///
  /// In en, this message translates to:
  /// **'Choose a service'**
  String get chooseService;

  /// No description provided for @joinQueue.
  ///
  /// In en, this message translates to:
  /// **'Join queue'**
  String get joinQueue;

  /// No description provided for @queueNotOpen.
  ///
  /// In en, this message translates to:
  /// **'This queue is not accepting customers right now.'**
  String get queueNotOpen;

  /// No description provided for @joinFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not join this queue. Try again.'**
  String get joinFailed;

  /// No description provided for @myTicketsTitle.
  ///
  /// In en, this message translates to:
  /// **'My tickets'**
  String get myTicketsTitle;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @discoverTab.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get discoverTab;

  /// No description provided for @ticketsTab.
  ///
  /// In en, this message translates to:
  /// **'My tickets'**
  String get ticketsTab;

  /// No description provided for @profileTab.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTab;

  /// No description provided for @ticketNumber.
  ///
  /// In en, this message translates to:
  /// **'Ticket #{number}'**
  String ticketNumber(int number);

  /// No description provided for @ticketStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get ticketStatus;

  /// No description provided for @ticketPosition.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get ticketPosition;

  /// No description provided for @peopleAhead.
  ///
  /// In en, this message translates to:
  /// **'People ahead'**
  String get peopleAhead;

  /// No description provided for @etaEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated wait: {minutes} min'**
  String etaEstimate(String minutes);

  /// No description provided for @etaRange.
  ///
  /// In en, this message translates to:
  /// **'Likely range: {minimum}–{maximum} min'**
  String etaRange(String minimum, String maximum);

  /// No description provided for @confidenceLow.
  ///
  /// In en, this message translates to:
  /// **'Low confidence'**
  String get confidenceLow;

  /// No description provided for @confidenceMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium confidence'**
  String get confidenceMedium;

  /// No description provided for @confidenceHigh.
  ///
  /// In en, this message translates to:
  /// **'High confidence'**
  String get confidenceHigh;

  /// No description provided for @statusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get statusWaiting;

  /// No description provided for @statusCalled.
  ///
  /// In en, this message translates to:
  /// **'Called'**
  String get statusCalled;

  /// No description provided for @statusServing.
  ///
  /// In en, this message translates to:
  /// **'Being served'**
  String get statusServing;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusNoShow.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t arrive'**
  String get statusNoShow;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusExpired;

  /// No description provided for @cancelTicket.
  ///
  /// In en, this message translates to:
  /// **'Cancel ticket'**
  String get cancelTicket;

  /// No description provided for @cancelTicketTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this ticket?'**
  String get cancelTicketTitle;

  /// No description provided for @cancelTicketBody.
  ///
  /// In en, this message translates to:
  /// **'Your place in this queue will be released.'**
  String get cancelTicketBody;

  /// No description provided for @keepTicket.
  ///
  /// In en, this message translates to:
  /// **'Keep ticket'**
  String get keepTicket;

  /// No description provided for @ticketCancelled.
  ///
  /// In en, this message translates to:
  /// **'Ticket cancelled.'**
  String get ticketCancelled;

  /// No description provided for @ticketNotFound.
  ///
  /// In en, this message translates to:
  /// **'Ticket not found.'**
  String get ticketNotFound;

  /// No description provided for @noTicketsTitle.
  ///
  /// In en, this message translates to:
  /// **'No tickets yet'**
  String get noTicketsTitle;

  /// No description provided for @noTicketsBody.
  ///
  /// In en, this message translates to:
  /// **'Join a business queue to see your tickets here.'**
  String get noTicketsBody;

  /// No description provided for @businessNotFound.
  ///
  /// In en, this message translates to:
  /// **'This business is not available.'**
  String get businessNotFound;

  /// No description provided for @refreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh. Pull down to try again.'**
  String get refreshFailed;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileName;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @accessibilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get accessibilityTitle;

  /// No description provided for @accessibilityIntro.
  ///
  /// In en, this message translates to:
  /// **'Adjust text, contrast, controls, and spoken ticket updates.'**
  String get accessibilityIntro;

  /// No description provided for @accessibilitySettings.
  ///
  /// In en, this message translates to:
  /// **'Accessibility settings'**
  String get accessibilitySettings;

  /// No description provided for @accessibilitySettingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Accessibility settings saved.'**
  String get accessibilitySettingsSaved;

  /// No description provided for @textScaleLabel.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textScaleLabel;

  /// No description provided for @textScaleHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose a size from 100% to 200%.'**
  String get textScaleHelp;

  /// No description provided for @textScaleValue.
  ///
  /// In en, this message translates to:
  /// **'{percentage}%'**
  String textScaleValue(int percentage);

  /// No description provided for @highContrastLabel.
  ///
  /// In en, this message translates to:
  /// **'High contrast'**
  String get highContrastLabel;

  /// No description provided for @highContrastHelp.
  ///
  /// In en, this message translates to:
  /// **'Use stronger colors for clearer visual contrast.'**
  String get highContrastHelp;

  /// No description provided for @largeButtonsLabel.
  ///
  /// In en, this message translates to:
  /// **'Large buttons'**
  String get largeButtonsLabel;

  /// No description provided for @largeButtonsHelp.
  ///
  /// In en, this message translates to:
  /// **'Use taller buttons with larger touch targets.'**
  String get largeButtonsHelp;

  /// No description provided for @announcementFrequencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Spoken ticket announcement'**
  String get announcementFrequencyLabel;

  /// No description provided for @announcementsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get announcementsOff;

  /// No description provided for @announceOnceWhenCalled.
  ///
  /// In en, this message translates to:
  /// **'Once when I am called'**
  String get announceOnceWhenCalled;

  /// No description provided for @saveAccessibilitySettings.
  ///
  /// In en, this message translates to:
  /// **'Save accessibility settings'**
  String get saveAccessibilitySettings;

  /// No description provided for @yourTurnIsNext.
  ///
  /// In en, this message translates to:
  /// **'Your turn is next'**
  String get yourTurnIsNext;

  /// No description provided for @speechUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Speech announcement could not be played on this device.'**
  String get speechUnavailable;

  /// No description provided for @ticketFactSemantics.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String ticketFactSemantics(String label, String value);

  /// No description provided for @ticketSummarySemantics.
  ///
  /// In en, this message translates to:
  /// **'{ticket}, {status}'**
  String ticketSummarySemantics(String ticket, String status);

  /// No description provided for @queueStatusSemantics.
  ///
  /// In en, this message translates to:
  /// **'Queue status: {status}'**
  String queueStatusSemantics(String status);

  /// No description provided for @ownerQueueTab.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get ownerQueueTab;

  /// No description provided for @ownerBusinessTab.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get ownerBusinessTab;

  /// No description provided for @ownerQueueTitle.
  ///
  /// In en, this message translates to:
  /// **'Queue dashboard'**
  String get ownerQueueTitle;

  /// No description provided for @ownerCounterTitle.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get ownerCounterTitle;

  /// No description provided for @ownerCounterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{business} · live queue'**
  String ownerCounterSubtitle(String business);

  /// No description provided for @activeTickets.
  ///
  /// In en, this message translates to:
  /// **'Active tickets'**
  String get activeTickets;

  /// No description provided for @queueOptions.
  ///
  /// In en, this message translates to:
  /// **'Queue options'**
  String get queueOptions;

  /// No description provided for @callNextDisabledReason.
  ///
  /// In en, this message translates to:
  /// **'Finish or move the current ticket before calling the next customer.'**
  String get callNextDisabledReason;

  /// No description provided for @businessProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Business profile'**
  String get businessProfileTitle;

  /// No description provided for @businessCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your business'**
  String get businessCreateTitle;

  /// No description provided for @businessEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit business'**
  String get businessEditTitle;

  /// No description provided for @businessNameField.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get businessNameField;

  /// No description provided for @businessDescriptionField.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get businessDescriptionField;

  /// No description provided for @businessAddressField.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get businessAddressField;

  /// No description provided for @businessPhoneField.
  ///
  /// In en, this message translates to:
  /// **'Business phone'**
  String get businessPhoneField;

  /// No description provided for @businessCategoryField.
  ///
  /// In en, this message translates to:
  /// **'Business category'**
  String get businessCategoryField;

  /// No description provided for @saveBusiness.
  ///
  /// In en, this message translates to:
  /// **'Save business'**
  String get saveBusiness;

  /// No description provided for @createBusiness.
  ///
  /// In en, this message translates to:
  /// **'Create business'**
  String get createBusiness;

  /// No description provided for @businessSaved.
  ///
  /// In en, this message translates to:
  /// **'Business saved.'**
  String get businessSaved;

  /// No description provided for @businessCreated.
  ///
  /// In en, this message translates to:
  /// **'Business created.'**
  String get businessCreated;

  /// No description provided for @businessNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a business name.'**
  String get businessNameRequired;

  /// No description provided for @businessSetupHint.
  ///
  /// In en, this message translates to:
  /// **'Create a business profile before managing its queue.'**
  String get businessSetupHint;

  /// No description provided for @serviceNameField.
  ///
  /// In en, this message translates to:
  /// **'Service name'**
  String get serviceNameField;

  /// No description provided for @serviceDurationField.
  ///
  /// In en, this message translates to:
  /// **'Expected duration (minutes)'**
  String get serviceDurationField;

  /// No description provided for @addService.
  ///
  /// In en, this message translates to:
  /// **'Add service'**
  String get addService;

  /// No description provided for @editService.
  ///
  /// In en, this message translates to:
  /// **'Edit service'**
  String get editService;

  /// No description provided for @saveService.
  ///
  /// In en, this message translates to:
  /// **'Save service'**
  String get saveService;

  /// No description provided for @serviceNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a service name.'**
  String get serviceNameRequired;

  /// No description provided for @serviceDurationRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an expected duration.'**
  String get serviceDurationRequired;

  /// No description provided for @serviceDurationInvalid.
  ///
  /// In en, this message translates to:
  /// **'Duration must be a positive whole number.'**
  String get serviceDurationInvalid;

  /// No description provided for @serviceSaved.
  ///
  /// In en, this message translates to:
  /// **'Service saved.'**
  String get serviceSaved;

  /// No description provided for @serviceDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Service deactivated.'**
  String get serviceDeactivated;

  /// No description provided for @noManagedServices.
  ///
  /// In en, this message translates to:
  /// **'No services yet. Add one so customers can join.'**
  String get noManagedServices;

  /// No description provided for @serviceActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get serviceActive;

  /// No description provided for @deactivateServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate this service?'**
  String get deactivateServiceTitle;

  /// No description provided for @deactivateServiceBody.
  ///
  /// In en, this message translates to:
  /// **'Customers will no longer be able to select it. Existing tickets are kept.'**
  String get deactivateServiceBody;

  /// No description provided for @queueUpdated.
  ///
  /// In en, this message translates to:
  /// **'Queue updated.'**
  String get queueUpdated;

  /// No description provided for @ticketUpdated.
  ///
  /// In en, this message translates to:
  /// **'Ticket updated.'**
  String get ticketUpdated;

  /// No description provided for @connectionLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get connectionLive;

  /// No description provided for @connectionConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get connectionConnecting;

  /// No description provided for @connectionOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get connectionOffline;

  /// No description provided for @reconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get reconnecting;

  /// No description provided for @queueActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the queue. Refresh and try again.'**
  String get queueActionFailed;

  /// No description provided for @ticketActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the ticket. Refresh and try again.'**
  String get ticketActionFailed;

  /// No description provided for @nowServingTitle.
  ///
  /// In en, this message translates to:
  /// **'Now serving'**
  String get nowServingTitle;

  /// No description provided for @calledAtCounter.
  ///
  /// In en, this message translates to:
  /// **'Called to the counter'**
  String get calledAtCounter;

  /// No description provided for @nextUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Next up'**
  String get nextUpTitle;

  /// No description provided for @waitingListTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting list'**
  String get waitingListTitle;

  /// No description provided for @noActiveTicket.
  ///
  /// In en, this message translates to:
  /// **'No ticket is at the counter.'**
  String get noActiveTicket;

  /// No description provided for @noWaitingTickets.
  ///
  /// In en, this message translates to:
  /// **'No one is waiting.'**
  String get noWaitingTickets;

  /// No description provided for @waitingCount.
  ///
  /// In en, this message translates to:
  /// **'Waiting: {count}'**
  String waitingCount(int count);

  /// No description provided for @openQueueAction.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openQueueAction;

  /// No description provided for @pauseQueueAction.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseQueueAction;

  /// No description provided for @resumeQueueAction.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeQueueAction;

  /// No description provided for @closeQueueAction.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeQueueAction;

  /// No description provided for @callNextAction.
  ///
  /// In en, this message translates to:
  /// **'Call next'**
  String get callNextAction;

  /// No description provided for @startServingAction.
  ///
  /// In en, this message translates to:
  /// **'Start serving'**
  String get startServingAction;

  /// No description provided for @completeAction.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get completeAction;

  /// No description provided for @noShowAction.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t arrive'**
  String get noShowAction;

  /// No description provided for @addWalkInAction.
  ///
  /// In en, this message translates to:
  /// **'Add walk-in'**
  String get addWalkInAction;

  /// No description provided for @closeQueueConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Close this queue?'**
  String get closeQueueConfirmTitle;

  /// No description provided for @closeQueueConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Waiting and called tickets will expire. A serving ticket can still be completed.'**
  String get closeQueueConfirmBody;

  /// No description provided for @completeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete this service?'**
  String get completeConfirmTitle;

  /// No description provided for @completeConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This records the service duration and finishes the ticket.'**
  String get completeConfirmBody;

  /// No description provided for @noShowConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark this ticket as didn\'t arrive?'**
  String get noShowConfirmTitle;

  /// No description provided for @noShowConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This ticket will leave the active queue.'**
  String get noShowConfirmBody;

  /// No description provided for @confirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmAction;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @walkInDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a walk-in'**
  String get walkInDialogTitle;

  /// No description provided for @walkInNameField.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get walkInNameField;

  /// No description provided for @walkInNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a customer name.'**
  String get walkInNameRequired;

  /// No description provided for @selectService.
  ///
  /// In en, this message translates to:
  /// **'Select a service'**
  String get selectService;

  /// No description provided for @walkInAdded.
  ///
  /// In en, this message translates to:
  /// **'Walk-in added.'**
  String get walkInAdded;

  /// No description provided for @walkInNeedsService.
  ///
  /// In en, this message translates to:
  /// **'Add an active service before adding a walk-in.'**
  String get walkInNeedsService;

  /// No description provided for @serviceDuration.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String serviceDuration(int minutes);

  /// No description provided for @themeModeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeModeDark;

  /// No description provided for @themeModeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeModeSystem;

  /// No description provided for @themeModeMinimal.
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get themeModeMinimal;

  /// No description provided for @switchThemeToDark.
  ///
  /// In en, this message translates to:
  /// **'Switch to dark mode'**
  String get switchThemeToDark;

  /// No description provided for @switchThemeToLight.
  ///
  /// In en, this message translates to:
  /// **'Switch to light mode'**
  String get switchThemeToLight;

  /// No description provided for @devGalleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Design system gallery'**
  String get devGalleryTitle;

  /// No description provided for @positionCaps.
  ///
  /// In en, this message translates to:
  /// **'POSITION'**
  String get positionCaps;

  /// No description provided for @nowServingCaps.
  ///
  /// In en, this message translates to:
  /// **'NOW SERVING'**
  String get nowServingCaps;

  /// No description provided for @nextCaps.
  ///
  /// In en, this message translates to:
  /// **'NEXT'**
  String get nextCaps;

  /// No description provided for @ticketCaps.
  ///
  /// In en, this message translates to:
  /// **'TICKET'**
  String get ticketCaps;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @galleryTokensSection.
  ///
  /// In en, this message translates to:
  /// **'Tokens & modes'**
  String get galleryTokensSection;

  /// No description provided for @galleryButtonsSection.
  ///
  /// In en, this message translates to:
  /// **'Buttons & pills'**
  String get galleryButtonsSection;

  /// No description provided for @galleryInputsSection.
  ///
  /// In en, this message translates to:
  /// **'Search, chips & switches'**
  String get galleryInputsSection;

  /// No description provided for @galleryTicketSection.
  ///
  /// In en, this message translates to:
  /// **'Ticket plate, dial & LED'**
  String get galleryTicketSection;

  /// No description provided for @galleryNavSection.
  ///
  /// In en, this message translates to:
  /// **'Bottom navigation'**
  String get galleryNavSection;

  /// No description provided for @oneHourAlertArmed.
  ///
  /// In en, this message translates to:
  /// **'REMINDER ARMED'**
  String get oneHourAlertArmed;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersTitle;

  /// No description provided for @remindersExplanation.
  ///
  /// In en, this message translates to:
  /// **'We estimate your turn; the time can change.'**
  String get remindersExplanation;

  /// No description provided for @remindersEnabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Remind me before my turn'**
  String get remindersEnabledLabel;

  /// No description provided for @reminderMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String reminderMinutes(int minutes);

  /// No description provided for @reminderArmed.
  ///
  /// In en, this message translates to:
  /// **'Reminder armed: {minutes} before'**
  String reminderArmed(String minutes);

  /// No description provided for @notificationReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn reminder'**
  String get notificationReminderTitle;

  /// No description provided for @notificationReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Your turn is estimated in {reminder_minutes} minutes.'**
  String notificationReminderBody(int reminder_minutes);

  /// No description provided for @notificationNearTurnTitle.
  ///
  /// In en, this message translates to:
  /// **'Your turn is near'**
  String get notificationNearTurnTitle;

  /// No description provided for @notificationNearTurnBody.
  ///
  /// In en, this message translates to:
  /// **'Your turn is near. Please stay ready.'**
  String get notificationNearTurnBody;

  /// No description provided for @peopleAheadCaps.
  ///
  /// In en, this message translates to:
  /// **'PEOPLE AHEAD: {count}'**
  String peopleAheadCaps(int count);

  /// No description provided for @rangeCaps.
  ///
  /// In en, this message translates to:
  /// **'RANGE: {min}–{max} MIN'**
  String rangeCaps(String min, String max);

  /// No description provided for @leaveQueue.
  ///
  /// In en, this message translates to:
  /// **'Leave Queue'**
  String get leaveQueue;

  /// No description provided for @estimatedWaitShort.
  ///
  /// In en, this message translates to:
  /// **'Estimated wait: ~{minutes} min'**
  String estimatedWaitShort(String minutes);

  /// No description provided for @liveBadge.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get liveBadge;

  /// No description provided for @openWaitLabel.
  ///
  /// In en, this message translates to:
  /// **'OPEN · {minutes}m WAIT'**
  String openWaitLabel(String minutes);

  /// No description provided for @viewAction.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewAction;

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveProfile;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved.'**
  String get profileSaved;

  /// No description provided for @savingLabel.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get savingLabel;

  /// No description provided for @phoneFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneFieldLabel;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number (7–32 characters).'**
  String get phoneInvalid;

  /// No description provided for @fullNameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 2 characters.'**
  String get fullNameTooShort;

  /// No description provided for @appearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceSection;

  /// No description provided for @accessibilitySection.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get accessibilitySection;

  /// No description provided for @accountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSection;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @minimalModeLabel.
  ///
  /// In en, this message translates to:
  /// **'MINIMAL MODE'**
  String get minimalModeLabel;

  /// No description provided for @minimalModeHelp.
  ///
  /// In en, this message translates to:
  /// **'Flat high-contrast borders, 56dp targets, no animations.'**
  String get minimalModeHelp;

  /// No description provided for @reduceMotionLabel.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get reduceMotionLabel;

  /// No description provided for @reduceMotionHelp.
  ///
  /// In en, this message translates to:
  /// **'Disable transition and dial animations.'**
  String get reduceMotionHelp;

  /// No description provided for @urduNumeralsLabel.
  ///
  /// In en, this message translates to:
  /// **'Urdu numerals'**
  String get urduNumeralsLabel;

  /// No description provided for @urduNumeralsHelp.
  ///
  /// In en, this message translates to:
  /// **'Display Urdu digits (۰-۹) when Urdu is active.'**
  String get urduNumeralsHelp;

  /// No description provided for @voiceEnabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Voice announcements'**
  String get voiceEnabledLabel;

  /// No description provided for @voiceFrequencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Announcement frequency'**
  String get voiceFrequencyLabel;

  /// No description provided for @voiceEveryChange.
  ///
  /// In en, this message translates to:
  /// **'Every queue update'**
  String get voiceEveryChange;

  /// No description provided for @livePreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Live text preview'**
  String get livePreviewTitle;

  /// No description provided for @livePreviewBody.
  ///
  /// In en, this message translates to:
  /// **'Estimated wait 12 min — Your place in line is ready.'**
  String get livePreviewBody;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordTitle;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPasswordLabel;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// No description provided for @changePasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get changePasswordButton;

  /// No description provided for @passwordChangedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password updated.'**
  String get passwordChangedSuccess;

  /// No description provided for @wrongCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password is incorrect.'**
  String get wrongCurrentPassword;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of QueueLess?'**
  String get signOutConfirmTitle;

  /// No description provided for @signOutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again to view your tickets.'**
  String get signOutConfirmBody;

  /// No description provided for @preferencesSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved.'**
  String get preferencesSaved;

  /// No description provided for @preferencesSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save settings. Try again.'**
  String get preferencesSaveFailed;

  /// No description provided for @backLabel.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backLabel;

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get helpTitle;

  /// No description provided for @ticketHelpBody.
  ///
  /// In en, this message translates to:
  /// **'Your position is based on the people ahead of you. The estimated wait uses recent service times and can change as the queue moves.'**
  String get ticketHelpBody;

  /// No description provided for @closeAction.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeAction;

  /// No description provided for @undoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoAction;

  /// No description provided for @helpAndReports.
  ///
  /// In en, this message translates to:
  /// **'Help and reports'**
  String get helpAndReports;

  /// No description provided for @myReports.
  ///
  /// In en, this message translates to:
  /// **'My reports'**
  String get myReports;

  /// No description provided for @newReport.
  ///
  /// In en, this message translates to:
  /// **'New report'**
  String get newReport;

  /// No description provided for @noReports.
  ///
  /// In en, this message translates to:
  /// **'You have not sent any reports yet.'**
  String get noReports;

  /// No description provided for @reportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportProblem;

  /// No description provided for @reportCategory.
  ///
  /// In en, this message translates to:
  /// **'What is this about?'**
  String get reportCategory;

  /// No description provided for @reportCategoryComplaint.
  ///
  /// In en, this message translates to:
  /// **'Complaint'**
  String get reportCategoryComplaint;

  /// No description provided for @reportCategoryQuery.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get reportCategoryQuery;

  /// No description provided for @reportCategoryBug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get reportCategoryBug;

  /// No description provided for @reportCategorySuggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get reportCategorySuggestion;

  /// No description provided for @reportCategoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a report category.'**
  String get reportCategoryRequired;

  /// No description provided for @reportSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get reportSubject;

  /// No description provided for @reportDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get reportDescription;

  /// No description provided for @reportSubjectRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a subject.'**
  String get reportSubjectRequired;

  /// No description provided for @reportSubjectTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use 120 characters or fewer.'**
  String get reportSubjectTooLong;

  /// No description provided for @reportDescriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Describe the issue.'**
  String get reportDescriptionRequired;

  /// No description provided for @reportDescriptionTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use 2,000 characters or fewer.'**
  String get reportDescriptionTooLong;

  /// No description provided for @reportDescriptionCounter.
  ///
  /// In en, this message translates to:
  /// **'{count}/2000'**
  String reportDescriptionCounter(int count);

  /// No description provided for @submitReport.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get submitReport;

  /// No description provided for @reportSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Your report was submitted.'**
  String get reportSubmitted;

  /// No description provided for @reportRateLimit.
  ///
  /// In en, this message translates to:
  /// **'You have reached the limit of five reports per hour.'**
  String get reportRateLimit;

  /// No description provided for @reportStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get reportStatusOpen;

  /// No description provided for @reportStatusInReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get reportStatusInReview;

  /// No description provided for @reportStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get reportStatusResolved;

  /// No description provided for @reportStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get reportStatusRejected;

  /// No description provided for @reportRelatedBusiness.
  ///
  /// In en, this message translates to:
  /// **'About a business'**
  String get reportRelatedBusiness;

  /// No description provided for @reportRelatedTicket.
  ///
  /// In en, this message translates to:
  /// **'About a ticket'**
  String get reportRelatedTicket;

  /// No description provided for @reportNoMessages.
  ///
  /// In en, this message translates to:
  /// **'There are no replies yet.'**
  String get reportNoMessages;

  /// No description provided for @reportYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get reportYou;

  /// No description provided for @reportSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get reportSupport;

  /// No description provided for @reportReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reportReply;

  /// No description provided for @reportReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get reportReplyHint;

  /// No description provided for @reportReplyRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a message before sending.'**
  String get reportReplyRequired;

  /// No description provided for @sendReportReply.
  ///
  /// In en, this message translates to:
  /// **'Send reply'**
  String get sendReportReply;

  /// No description provided for @reportRepliesClosed.
  ///
  /// In en, this message translates to:
  /// **'Replies are closed for this report.'**
  String get reportRepliesClosed;

  /// No description provided for @notificationReportCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'New report received'**
  String get notificationReportCreatedTitle;

  /// No description provided for @notificationReportCreatedBody.
  ///
  /// In en, this message translates to:
  /// **'Report {subject} was submitted.'**
  String notificationReportCreatedBody(String subject);

  /// No description provided for @notificationReportMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'New report reply'**
  String get notificationReportMessageTitle;

  /// No description provided for @notificationReportMessageBody.
  ///
  /// In en, this message translates to:
  /// **'There is a new reply on {subject}.'**
  String notificationReportMessageBody(String subject);

  /// No description provided for @notificationReportStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Report status updated'**
  String get notificationReportStatusTitle;

  /// No description provided for @notificationReportStatusBody.
  ///
  /// In en, this message translates to:
  /// **'The status of {subject} has changed.'**
  String notificationReportStatusBody(String subject);

  /// No description provided for @adminOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get adminOverview;

  /// No description provided for @adminUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get adminUsers;

  /// No description provided for @adminBusinesses.
  ///
  /// In en, this message translates to:
  /// **'Businesses'**
  String get adminBusinesses;

  /// No description provided for @adminReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get adminReports;

  /// No description provided for @adminMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get adminMore;

  /// No description provided for @adminNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get adminNotifications;

  /// No description provided for @adminActiveQueues.
  ///
  /// In en, this message translates to:
  /// **'Active queues'**
  String get adminActiveQueues;

  /// No description provided for @adminOpenReports.
  ///
  /// In en, this message translates to:
  /// **'Open reports'**
  String get adminOpenReports;

  /// No description provided for @adminTicketsToday.
  ///
  /// In en, this message translates to:
  /// **'Tickets today'**
  String get adminTicketsToday;

  /// No description provided for @adminLatestAudit.
  ///
  /// In en, this message translates to:
  /// **'Latest audit activity'**
  String get adminLatestAudit;

  /// No description provided for @adminNoAudit.
  ///
  /// In en, this message translates to:
  /// **'No audit activity yet.'**
  String get adminNoAudit;

  /// No description provided for @adminSearchUsers.
  ///
  /// In en, this message translates to:
  /// **'Search users'**
  String get adminSearchUsers;

  /// No description provided for @adminSearchBusinesses.
  ///
  /// In en, this message translates to:
  /// **'Search businesses'**
  String get adminSearchBusinesses;

  /// No description provided for @adminSuspend.
  ///
  /// In en, this message translates to:
  /// **'Suspend'**
  String get adminSuspend;

  /// No description provided for @adminReactivate.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get adminReactivate;

  /// No description provided for @adminReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get adminReason;

  /// No description provided for @adminVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get adminVerified;

  /// No description provided for @adminUnverified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get adminUnverified;

  /// No description provided for @adminVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get adminVerify;

  /// No description provided for @adminUnverify.
  ///
  /// In en, this message translates to:
  /// **'Remove verification'**
  String get adminUnverify;

  /// No description provided for @adminVerificationChanged.
  ///
  /// In en, this message translates to:
  /// **'Business verification changed'**
  String get adminVerificationChanged;

  /// No description provided for @adminAuditLog.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get adminAuditLog;

  /// No description provided for @adminAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get adminAnnouncements;

  /// No description provided for @businessNameUrField.
  ///
  /// In en, this message translates to:
  /// **'Name (Urdu)'**
  String get businessNameUrField;

  /// No description provided for @businessDescriptionUrField.
  ///
  /// In en, this message translates to:
  /// **'Description (Urdu)'**
  String get businessDescriptionUrField;

  /// No description provided for @serviceNameUrField.
  ///
  /// In en, this message translates to:
  /// **'Service name (Urdu)'**
  String get serviceNameUrField;

  /// No description provided for @fallbackErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get fallbackErrorMessage;

  /// No description provided for @galleryRaised.
  ///
  /// In en, this message translates to:
  /// **'Raised'**
  String get galleryRaised;

  /// No description provided for @galleryInset.
  ///
  /// In en, this message translates to:
  /// **'Inset'**
  String get galleryInset;

  /// No description provided for @galleryFlat.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get galleryFlat;

  /// No description provided for @simplePosition.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get simplePosition;

  /// No description provided for @simpleEstimatedWait.
  ///
  /// In en, this message translates to:
  /// **'Estimated wait {value}'**
  String simpleEstimatedWait(Object value);

  /// No description provided for @accessibilityOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Make QueueLess easier to use'**
  String get accessibilityOfferTitle;

  /// No description provided for @accessibilityOfferBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on Simple mode or adjust text, contrast, controls, motion, and voice at any time.'**
  String get accessibilityOfferBody;

  /// No description provided for @openAccessibilitySettings.
  ///
  /// In en, this message translates to:
  /// **'Open accessibility settings'**
  String get openAccessibilitySettings;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;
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
    'that was used.',
  );
}
