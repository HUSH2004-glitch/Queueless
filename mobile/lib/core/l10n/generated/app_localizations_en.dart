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
  String get requestConflict =>
      'This action conflicts with the current state. Refresh and try again.';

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

  @override
  String get discoverTitle => 'Discover businesses';

  @override
  String get discoverDescription =>
      'Find nearby services and join a virtual queue.';

  @override
  String businessesNearby(int count) {
    return '$count businesses nearby';
  }

  @override
  String get nearYou => 'Near you';

  @override
  String categoryIconLabel(String category) {
    return '$category category';
  }

  @override
  String get searchBusinesses => 'Search by business name';

  @override
  String get categoryLabel => 'Category';

  @override
  String get allCategories => 'All categories';

  @override
  String get categoryBarber => 'Barber';

  @override
  String get categorySalon => 'Salon';

  @override
  String get categoryClinic => 'Clinic';

  @override
  String get categoryRepair => 'Repair';

  @override
  String get categoryGovernment => 'Government';

  @override
  String get categoryOther => 'Other';

  @override
  String get queueStatus => 'Queue';

  @override
  String get queueOpen => 'Open';

  @override
  String get queuePaused => 'Paused';

  @override
  String get queueClosed => 'Closed';

  @override
  String distanceKm(String distance) {
    return '$distance km away';
  }

  @override
  String get businessServices => 'Services';

  @override
  String get noServices => 'No services are available right now.';

  @override
  String get chooseService => 'Choose a service';

  @override
  String get joinQueue => 'Join queue';

  @override
  String get queueNotOpen => 'This queue is not accepting customers right now.';

  @override
  String get joinFailed => 'Could not join this queue. Try again.';

  @override
  String get myTicketsTitle => 'My tickets';

  @override
  String get profileTitle => 'Profile';

  @override
  String get discoverTab => 'Discover';

  @override
  String get ticketsTab => 'My tickets';

  @override
  String get profileTab => 'Profile';

  @override
  String ticketNumber(int number) {
    return 'Ticket #$number';
  }

  @override
  String get ticketStatus => 'Status';

  @override
  String get ticketPosition => 'Position';

  @override
  String get peopleAhead => 'People ahead';

  @override
  String etaEstimate(String minutes) {
    return 'Estimated wait: $minutes min';
  }

  @override
  String etaRange(String minimum, String maximum) {
    return 'Likely range: $minimum–$maximum min';
  }

  @override
  String get confidenceLow => 'Low confidence';

  @override
  String get confidenceMedium => 'Medium confidence';

  @override
  String get confidenceHigh => 'High confidence';

  @override
  String get statusWaiting => 'Waiting';

  @override
  String get statusCalled => 'Called';

  @override
  String get statusServing => 'Being served';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusNoShow => 'Didn\'t arrive';

  @override
  String get statusExpired => 'Expired';

  @override
  String get cancelTicket => 'Cancel ticket';

  @override
  String get cancelTicketTitle => 'Cancel this ticket?';

  @override
  String get cancelTicketBody => 'Your place in this queue will be released.';

  @override
  String get keepTicket => 'Keep ticket';

  @override
  String get ticketCancelled => 'Ticket cancelled.';

  @override
  String get ticketNotFound => 'Ticket not found.';

  @override
  String get noTicketsTitle => 'No tickets yet';

  @override
  String get noTicketsBody => 'Join a business queue to see your tickets here.';

  @override
  String get businessNotFound => 'This business is not available.';

  @override
  String get refreshFailed => 'Could not refresh. Pull down to try again.';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileName => 'Name';

  @override
  String get profileEmail => 'Email';

  @override
  String get accessibilityTitle => 'Accessibility';

  @override
  String get accessibilityIntro =>
      'Adjust text, contrast, controls, and spoken ticket updates.';

  @override
  String get accessibilitySettings => 'Accessibility settings';

  @override
  String get accessibilitySettingsSaved => 'Accessibility settings saved.';

  @override
  String get textScaleLabel => 'Text size';

  @override
  String get textScaleHelp => 'Choose a size from 100% to 200%.';

  @override
  String textScaleValue(int percentage) {
    return '$percentage%';
  }

  @override
  String get highContrastLabel => 'High contrast';

  @override
  String get highContrastHelp =>
      'Use stronger colors for clearer visual contrast.';

  @override
  String get largeButtonsLabel => 'Large buttons';

  @override
  String get largeButtonsHelp =>
      'Use taller buttons with larger touch targets.';

  @override
  String get announcementFrequencyLabel => 'Spoken ticket announcement';

  @override
  String get announcementsOff => 'Off';

  @override
  String get announceOnceWhenCalled => 'Once when I am called';

  @override
  String get saveAccessibilitySettings => 'Save accessibility settings';

  @override
  String get yourTurnIsNext => 'Your turn is next';

  @override
  String get speechUnavailable =>
      'Speech announcement could not be played on this device.';

  @override
  String ticketFactSemantics(String label, String value) {
    return '$label: $value';
  }

  @override
  String ticketSummarySemantics(String ticket, String status) {
    return '$ticket, $status';
  }

  @override
  String queueStatusSemantics(String status) {
    return 'Queue status: $status';
  }

  @override
  String get ownerQueueTab => 'Queue';

  @override
  String get ownerBusinessTab => 'Business';

  @override
  String get ownerQueueTitle => 'Queue dashboard';

  @override
  String get ownerCounterTitle => 'Counter';

  @override
  String ownerCounterSubtitle(String business) {
    return '$business · live queue';
  }

  @override
  String get activeTickets => 'Active tickets';

  @override
  String get queueOptions => 'Queue options';

  @override
  String get callNextDisabledReason =>
      'Finish or move the current ticket before calling the next customer.';

  @override
  String get businessProfileTitle => 'Business profile';

  @override
  String get businessCreateTitle => 'Set up your business';

  @override
  String get businessEditTitle => 'Edit business';

  @override
  String get businessNameField => 'Business name';

  @override
  String get businessDescriptionField => 'Description';

  @override
  String get businessAddressField => 'Address';

  @override
  String get businessPhoneField => 'Business phone';

  @override
  String get businessCategoryField => 'Business category';

  @override
  String get saveBusiness => 'Save business';

  @override
  String get createBusiness => 'Create business';

  @override
  String get businessSaved => 'Business saved.';

  @override
  String get businessCreated => 'Business created.';

  @override
  String get businessNameRequired => 'Enter a business name.';

  @override
  String get businessSetupHint =>
      'Create a business profile before managing its queue.';

  @override
  String get serviceNameField => 'Service name';

  @override
  String get serviceDurationField => 'Expected duration (minutes)';

  @override
  String get addService => 'Add service';

  @override
  String get editService => 'Edit service';

  @override
  String get saveService => 'Save service';

  @override
  String get serviceNameRequired => 'Enter a service name.';

  @override
  String get serviceDurationRequired => 'Enter an expected duration.';

  @override
  String get serviceDurationInvalid =>
      'Duration must be a positive whole number.';

  @override
  String get serviceSaved => 'Service saved.';

  @override
  String get serviceDeactivated => 'Service deactivated.';

  @override
  String get noManagedServices =>
      'No services yet. Add one so customers can join.';

  @override
  String get serviceActive => 'Active';

  @override
  String get deactivateServiceTitle => 'Deactivate this service?';

  @override
  String get deactivateServiceBody =>
      'Customers will no longer be able to select it. Existing tickets are kept.';

  @override
  String get queueUpdated => 'Queue updated.';

  @override
  String get ticketUpdated => 'Ticket updated.';

  @override
  String get connectionLive => 'Live';

  @override
  String get connectionConnecting => 'Connecting';

  @override
  String get connectionOffline => 'Offline';

  @override
  String get reconnecting => 'Reconnecting…';

  @override
  String get queueActionFailed =>
      'Could not update the queue. Refresh and try again.';

  @override
  String get ticketActionFailed =>
      'Could not update the ticket. Refresh and try again.';

  @override
  String get nowServingTitle => 'Now serving';

  @override
  String get calledAtCounter => 'Called to the counter';

  @override
  String get nextUpTitle => 'Next up';

  @override
  String get waitingListTitle => 'Waiting list';

  @override
  String get noActiveTicket => 'No ticket is at the counter.';

  @override
  String get noWaitingTickets => 'No one is waiting.';

  @override
  String waitingCount(int count) {
    return 'Waiting: $count';
  }

  @override
  String get openQueueAction => 'Open';

  @override
  String get pauseQueueAction => 'Pause';

  @override
  String get resumeQueueAction => 'Resume';

  @override
  String get closeQueueAction => 'Close';

  @override
  String get callNextAction => 'Call next';

  @override
  String get startServingAction => 'Start serving';

  @override
  String get completeAction => 'Complete';

  @override
  String get noShowAction => 'Didn\'t arrive';

  @override
  String get addWalkInAction => 'Add walk-in';

  @override
  String get closeQueueConfirmTitle => 'Close this queue?';

  @override
  String get closeQueueConfirmBody =>
      'Waiting and called tickets will expire. A serving ticket can still be completed.';

  @override
  String get completeConfirmTitle => 'Complete this service?';

  @override
  String get completeConfirmBody =>
      'This records the service duration and finishes the ticket.';

  @override
  String get noShowConfirmTitle => 'Mark this ticket as didn\'t arrive?';

  @override
  String get noShowConfirmBody => 'This ticket will leave the active queue.';

  @override
  String get confirmAction => 'Confirm';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get walkInDialogTitle => 'Add a walk-in';

  @override
  String get walkInNameField => 'Customer name';

  @override
  String get walkInNameRequired => 'Enter a customer name.';

  @override
  String get selectService => 'Select a service';

  @override
  String get walkInAdded => 'Walk-in added.';

  @override
  String get walkInNeedsService =>
      'Add an active service before adding a walk-in.';

  @override
  String serviceDuration(int minutes) {
    return '$minutes min';
  }

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get themeModeSystem => 'System';

  @override
  String get themeModeMinimal => 'Minimal';

  @override
  String get switchThemeToDark => 'Switch to dark mode';

  @override
  String get switchThemeToLight => 'Switch to light mode';

  @override
  String get devGalleryTitle => 'Design system gallery';

  @override
  String get positionCaps => 'POSITION';

  @override
  String get nowServingCaps => 'NOW SERVING';

  @override
  String get nextCaps => 'NEXT';

  @override
  String get ticketCaps => 'TICKET';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get galleryTokensSection => 'Tokens & modes';

  @override
  String get galleryButtonsSection => 'Buttons & pills';

  @override
  String get galleryInputsSection => 'Search, chips & switches';

  @override
  String get galleryTicketSection => 'Ticket plate, dial & LED';

  @override
  String get galleryNavSection => 'Bottom navigation';

  @override
  String get oneHourAlertArmed => 'REMINDER ARMED';

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get remindersExplanation =>
      'We estimate your turn; the time can change.';

  @override
  String get remindersEnabledLabel => 'Remind me before my turn';

  @override
  String reminderMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String reminderArmed(String minutes) {
    return 'Reminder armed: $minutes before';
  }

  @override
  String get notificationReminderTitle => 'Turn reminder';

  @override
  String notificationReminderBody(int reminder_minutes) {
    return 'Your turn is estimated in $reminder_minutes minutes.';
  }

  @override
  String get notificationNearTurnTitle => 'Your turn is near';

  @override
  String get notificationNearTurnBody =>
      'Your turn is near. Please stay ready.';

  @override
  String peopleAheadCaps(int count) {
    return 'PEOPLE AHEAD: $count';
  }

  @override
  String rangeCaps(String min, String max) {
    return 'RANGE: $min–$max MIN';
  }

  @override
  String get leaveQueue => 'Leave Queue';

  @override
  String estimatedWaitShort(String minutes) {
    return 'Estimated wait: ~$minutes min';
  }

  @override
  String get liveBadge => 'LIVE';

  @override
  String openWaitLabel(String minutes) {
    return 'OPEN · ${minutes}m WAIT';
  }

  @override
  String get viewAction => 'View';

  @override
  String get saveProfile => 'Save';

  @override
  String get profileSaved => 'Profile saved.';

  @override
  String get savingLabel => 'Saving…';

  @override
  String get phoneFieldLabel => 'Phone';

  @override
  String get phoneInvalid => 'Enter a valid phone number (7–32 characters).';

  @override
  String get fullNameTooShort => 'Use at least 2 characters.';

  @override
  String get appearanceSection => 'Appearance';

  @override
  String get accessibilitySection => 'Accessibility';

  @override
  String get accountSection => 'Account';

  @override
  String get themeLabel => 'Theme';

  @override
  String get minimalModeLabel => 'MINIMAL MODE';

  @override
  String get minimalModeHelp =>
      'Flat high-contrast borders, 56dp targets, no animations.';

  @override
  String get reduceMotionLabel => 'Reduce motion';

  @override
  String get reduceMotionHelp => 'Disable transition and dial animations.';

  @override
  String get urduNumeralsLabel => 'Urdu numerals';

  @override
  String get urduNumeralsHelp =>
      'Display Urdu digits (۰-۹) when Urdu is active.';

  @override
  String get voiceEnabledLabel => 'Voice announcements';

  @override
  String get voiceFrequencyLabel => 'Announcement frequency';

  @override
  String get voiceEveryChange => 'Every queue update';

  @override
  String get livePreviewTitle => 'Live text preview';

  @override
  String get livePreviewBody =>
      'Estimated wait 12 min — Your place in line is ready.';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get currentPasswordLabel => 'Current password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get changePasswordButton => 'Update password';

  @override
  String get passwordChangedSuccess => 'Password updated.';

  @override
  String get wrongCurrentPassword => 'Current password is incorrect.';

  @override
  String get signOutConfirmTitle => 'Sign out of QueueLess?';

  @override
  String get signOutConfirmBody =>
      'You will need to sign in again to view your tickets.';

  @override
  String get preferencesSaved => 'Settings saved.';

  @override
  String get preferencesSaveFailed => 'Could not save settings. Try again.';

  @override
  String get backLabel => 'Back';

  @override
  String get helpTitle => 'Help';

  @override
  String get ticketHelpBody =>
      'Your position is based on the people ahead of you. The estimated wait uses recent service times and can change as the queue moves.';

  @override
  String get closeAction => 'Close';

  @override
  String get undoAction => 'Undo';

  @override
  String get helpAndReports => 'Help and reports';

  @override
  String get myReports => 'My reports';

  @override
  String get newReport => 'New report';

  @override
  String get noReports => 'You have not sent any reports yet.';

  @override
  String get reportProblem => 'Report a problem';

  @override
  String get reportCategory => 'What is this about?';

  @override
  String get reportCategoryComplaint => 'Complaint';

  @override
  String get reportCategoryQuery => 'Question';

  @override
  String get reportCategoryBug => 'Bug';

  @override
  String get reportCategorySuggestion => 'Suggestion';

  @override
  String get reportCategoryRequired => 'Choose a report category.';

  @override
  String get reportSubject => 'Subject';

  @override
  String get reportDescription => 'Description';

  @override
  String get reportSubjectRequired => 'Enter a subject.';

  @override
  String get reportSubjectTooLong => 'Use 120 characters or fewer.';

  @override
  String get reportDescriptionRequired => 'Describe the issue.';

  @override
  String get reportDescriptionTooLong => 'Use 2,000 characters or fewer.';

  @override
  String reportDescriptionCounter(int count) {
    return '$count/2000';
  }

  @override
  String get submitReport => 'Submit report';

  @override
  String get reportSubmitted => 'Your report was submitted.';

  @override
  String get reportRateLimit =>
      'You have reached the limit of five reports per hour.';

  @override
  String get reportStatusOpen => 'Open';

  @override
  String get reportStatusInReview => 'In review';

  @override
  String get reportStatusResolved => 'Resolved';

  @override
  String get reportStatusRejected => 'Rejected';

  @override
  String get reportRelatedBusiness => 'About a business';

  @override
  String get reportRelatedTicket => 'About a ticket';

  @override
  String get reportNoMessages => 'There are no replies yet.';

  @override
  String get reportYou => 'You';

  @override
  String get reportSupport => 'Support';

  @override
  String get reportReply => 'Reply';

  @override
  String get reportReplyHint => 'Write a message';

  @override
  String get reportReplyRequired => 'Enter a message before sending.';

  @override
  String get sendReportReply => 'Send reply';

  @override
  String get reportRepliesClosed => 'Replies are closed for this report.';

  @override
  String get notificationReportCreatedTitle => 'New report received';

  @override
  String notificationReportCreatedBody(String subject) {
    return 'Report $subject was submitted.';
  }

  @override
  String get notificationReportMessageTitle => 'New report reply';

  @override
  String notificationReportMessageBody(String subject) {
    return 'There is a new reply on $subject.';
  }

  @override
  String get notificationReportStatusTitle => 'Report status updated';

  @override
  String notificationReportStatusBody(String subject) {
    return 'The status of $subject has changed.';
  }

  @override
  String get adminOverview => 'Overview';

  @override
  String get adminUsers => 'Users';

  @override
  String get adminBusinesses => 'Businesses';

  @override
  String get adminReports => 'Reports';

  @override
  String get adminMore => 'More';

  @override
  String get adminNotifications => 'Notifications';

  @override
  String get adminActiveQueues => 'Active queues';

  @override
  String get adminOpenReports => 'Open reports';

  @override
  String get adminTicketsToday => 'Tickets today';

  @override
  String get adminLatestAudit => 'Latest audit activity';

  @override
  String get adminNoAudit => 'No audit activity yet.';

  @override
  String get adminSearchUsers => 'Search users';

  @override
  String get adminSearchBusinesses => 'Search businesses';

  @override
  String get adminSuspend => 'Suspend';

  @override
  String get adminReactivate => 'Reactivate';

  @override
  String get adminReason => 'Reason';

  @override
  String get adminVerified => 'Verified';

  @override
  String get adminUnverified => 'Not verified';

  @override
  String get adminVerify => 'Verify';

  @override
  String get adminUnverify => 'Remove verification';

  @override
  String get adminVerificationChanged => 'Business verification changed';

  @override
  String get adminAuditLog => 'Audit log';

  @override
  String get adminAnnouncements => 'Announcements';

  @override
  String get businessNameUrField => 'Name (Urdu)';

  @override
  String get businessDescriptionUrField => 'Description (Urdu)';

  @override
  String get serviceNameUrField => 'Service name (Urdu)';

  @override
  String get fallbackErrorMessage => 'Something went wrong. Please try again.';

  @override
  String get galleryRaised => 'Raised';

  @override
  String get galleryInset => 'Inset';

  @override
  String get galleryFlat => 'Flat';

  @override
  String get simplePosition => 'Position';

  @override
  String simpleEstimatedWait(Object value) {
    return 'Estimated wait $value';
  }

  @override
  String get accessibilityOfferTitle => 'Make QueueLess easier to use';

  @override
  String get accessibilityOfferBody =>
      'Turn on Simple mode or adjust text, contrast, controls, motion, and voice at any time.';

  @override
  String get openAccessibilitySettings => 'Open accessibility settings';

  @override
  String get notNow => 'Not now';
}
