// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get localModelFound => 'On this computer';

  @override
  String get localModelPick => 'Choose GGUF file…';

  @override
  String get localModelRefresh => 'Refresh list';

  @override
  String get localModelFolder => 'Allow access to folder…';

  @override
  String get localModelFile => 'Local file';

  @override
  String get localModelRemove => 'Remove from list';

  @override
  String get localModelApple => 'Apple Dictation';

  @override
  String get localModelChecking => 'Checking models…';

  @override
  String get localModelInvalid =>
      'Choose a compatible GGUF speech recognition model.';

  @override
  String get localModelUnavailable =>
      'Model unavailable. Choose the file again in Settings.';

  @override
  String get localModelEngineError =>
      'The local speech engine could not run. Try again.';

  @override
  String get localModelActivate => 'Select Built-in to use this model.';

  @override
  String get whisperDefault => 'Default (Tiny)';

  @override
  String get whisperFast => 'Fast';

  @override
  String get whisperBalanced => 'Balanced speed and accuracy';

  @override
  String get whisperAccuracy => 'Higher accuracy';

  @override
  String get whisperReady => 'Ready to record';

  @override
  String get whisperNeedsDownload => 'Download required';

  @override
  String whisperDownloadTitle(String model) {
    return 'Download $model?';
  }

  @override
  String whisperDownloadBody(int size) {
    return 'On-device recognition needs a $size MB download. Once downloaded, you can dictate offline.';
  }

  @override
  String whisperDownloadButton(int size) {
    return 'Download $size MB';
  }

  @override
  String get whisperNotNow => 'Not now';

  @override
  String whisperSize(int size) {
    return '$size MB';
  }

  @override
  String get voiceRecorderTitle => 'Voice input';

  @override
  String get voiceRecorderTap => 'Tap to record';

  @override
  String voiceRecorderStep(int step) {
    return 'Step $step of 3';
  }

  @override
  String get voiceRecorderStop => 'Stop recording';

  @override
  String get voiceRecorderActive => 'Recording';

  @override
  String get voiceReviewTitle => 'Review tasks';

  @override
  String voiceReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks in dictation order',
      one: '1 task in dictation order',
    );
    return '$_temp0';
  }

  @override
  String voiceReviewAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count tasks',
      one: 'Add 1 task',
    );
    return '$_temp0';
  }

  @override
  String get voiceReviewDate => 'Date';

  @override
  String get voiceReviewNote => 'Note';

  @override
  String get settingsTimeFormatTitle => 'Time format';

  @override
  String get settingsWeekStartTitle => 'First day of week';

  @override
  String get settingsDateFormatTitle => 'Date format';

  @override
  String get settingsDateFormatSubtitle =>
      'Automatic follows the app language.';

  @override
  String get settingsDateFormatAutomatic => 'Automatic';

  @override
  String get settingsDateFormatDayMonthYear => 'Day.month.year';

  @override
  String get settingsDateFormatMonthDayYear => 'Month/day/year';

  @override
  String get settingsDateFormatYearMonthDay => 'Year-month-day';

  @override
  String get settingsDateFormatLong => 'Month in words';

  @override
  String get settingsSectionGeneral => 'General';

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsSectionTasksFocus => 'Tasks and Focus';

  @override
  String get settingsSectionPomo => 'Pomo';

  @override
  String get settingsSectionIntegrations => 'Integrations and data';

  @override
  String get settingsSectionAccount => 'Account and Pro';

  @override
  String get settingsThemeColorsTab => 'Colors';

  @override
  String get settingsThemeBackgroundsTab => 'Backgrounds';

  @override
  String get settingsRefreshAccount => 'Refresh account';

  @override
  String get settingsSubscriptionActions => 'Subscription options';

  @override
  String get settingsSubscriptionError =>
      'Could not refresh your subscription. Previously confirmed access is retained.';

  @override
  String get settingsVersionError => 'Could not load the version.';

  @override
  String get appTitle => 'pomodoist';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonUndo => 'Undo';

  @override
  String get commonOpen => 'Open';

  @override
  String get commonBack => 'Back';

  @override
  String get commonClose => 'Close';

  @override
  String get commonCreate => 'Create';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonStop => 'Stop';

  @override
  String get skip => 'Skip';

  @override
  String get onboardingLanguageTitle => 'Choose language';

  @override
  String get onboardingLanguageSubtitle =>
      'Pick the language Pomodoist should use.';

  @override
  String get onboardingTimerTitle => 'Set up your focus';

  @override
  String get onboardingTimerSubtitle =>
      'Choose your timer style and session display.';

  @override
  String get onboardingPaywallTitle => 'Unlock Pomodoist';

  @override
  String get onboardingPaywallSubtitle =>
      'The Lifetime offer is available for 24 hours every week.';

  @override
  String get onboardingAccountTitle => 'Create an account';

  @override
  String get onboardingAccountSubtitle =>
      'Sign in to sync tasks, focus history, and settings between devices.';

  @override
  String get startupPreparingTasks => 'Preparing your tasks';

  @override
  String get operationTakingLonger =>
      'This is taking longer than usual. The operation is still running.';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingMaybeLater => 'Maybe later';

  @override
  String get onboardingFinish => 'Finish';

  @override
  String get billingTitle => 'Pomodoist Pro';

  @override
  String get billingSubtitle =>
      'Dictate tasks in natural language, and Pomodoist turns your words into tasks. Task history is saved forever.';

  @override
  String get billingSubtitleHighlight => 'natural language';

  @override
  String get billingCancelAnytime => 'Cancel anytime.';

  @override
  String get billingMonthlyTitle => 'Monthly';

  @override
  String get billingAnnualTitle => 'Annual';

  @override
  String billingPricePerMonth(String price) {
    return '$price/month';
  }

  @override
  String billingPricePerYear(String price) {
    return '$price/year';
  }

  @override
  String billingMonthlyIntroSubtitle(String price) {
    return 'First 3 months, then $price.';
  }

  @override
  String billingAnnualIntroSubtitle(String price) {
    return 'Then $price.';
  }

  @override
  String get billingLifetimeTitle => 'Lifetime';

  @override
  String get billingLifetimeSubtitle => 'One payment forever.';

  @override
  String get billingBestValue => 'Best value';

  @override
  String get billingChoose => 'Choose';

  @override
  String get billingActive => 'Pomodoist Pro is active on this device.';

  @override
  String get billingActiveShort => 'Active';

  @override
  String get billingRestore => 'Restore purchases';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfUse => 'Terms of Use';

  @override
  String get support => 'Support';

  @override
  String get billingManageLink => 'Manage through Link';

  @override
  String get billingExternalBrowserTitle => 'Payment opens in your browser';

  @override
  String get billingExternalBrowserMessage =>
      'Pomodoist will open Stripe Checkout in Safari or your default browser. Allow the browser window to continue.';

  @override
  String get billingAppleOnly =>
      'Purchases are available on iPhone, iPad, and Mac.';

  @override
  String get billingStoreUnavailable =>
      'The App Store is not available right now.';

  @override
  String get billingStoreConnectionFailed => 'Turn off your VPN and try again.';

  @override
  String billingPurchaseError(String error) {
    return 'Purchase error: $error';
  }

  @override
  String get billingStripeAuthenticationRequired =>
      'Sign in to Pomodoist and try again.';

  @override
  String get billingStripeDisabled =>
      'Payments are not available yet. Try again later.';

  @override
  String get billingStripeAlreadyEntitled =>
      'Pomodoist Pro is already active. Refresh your account status.';

  @override
  String get billingStripeOfferExpired =>
      'This offer has expired. Choose another available plan.';

  @override
  String get billingStripeManagedPaymentsUnavailable =>
      'Stripe payments are temporarily unavailable. Try again later or contact support.';

  @override
  String get billingStripeCheckoutFailed =>
      'Could not start payment. Try again.';

  @override
  String get billingStripeCheckoutPending =>
      'A payment is being prepared or confirmed. Try again shortly.';

  @override
  String get purchaseSuccessTitle => 'Pro is active';

  @override
  String get purchaseSuccessMessage =>
      'Thanks for supporting Pomodoist. All Pro features are ready to use.';

  @override
  String get purchaseSuccessContinue => 'Continue';

  @override
  String get purchaseProcessingTitle => 'Payment is processing';

  @override
  String get purchaseProcessingMessage =>
      'Your payment is being confirmed. If Pro does not appear shortly, refresh again later.';

  @override
  String get purchaseOpenApp => 'Open Pomodoist';

  @override
  String launchOfferEndsIn(String time) {
    return '$time left on Lifetime offer';
  }

  @override
  String get accountApple => 'Apple';

  @override
  String get accountGoogle => 'Google';

  @override
  String get accountEmail => 'Email';

  @override
  String get loginWelcomeBack => 'Welcome back!';

  @override
  String get loginGuestTimer => 'Timer without signing in';

  @override
  String get loginGreetPomo => 'Say hello to Pomo';

  @override
  String loginContinueWith(String provider) {
    return 'Continue with $provider';
  }

  @override
  String get loginTitle => 'Sign in to Pomodoist';

  @override
  String get accountChecking => 'Checking your account';

  @override
  String get oauthConsentTitle => 'Connect an agent';

  @override
  String get oauthConsentLoading => 'Checking the connection request';

  @override
  String get oauthConsentInvalidAuthorization =>
      'This connection request is missing or invalid.';

  @override
  String get oauthConsentLoadError => 'Could not load the connection request.';

  @override
  String get oauthConsentActionError =>
      'Could not complete the request. Try again.';

  @override
  String get oauthConsentRedirectError =>
      'Pomodoist received an unsafe or missing return address. Access was not handed off.';

  @override
  String get oauthConsentClientFallback => 'Agent';

  @override
  String oauthConsentClientRequest(String clientName) {
    return '$clientName wants to access Pomodoist';
  }

  @override
  String get oauthConsentRedirectOrigin => 'Return address';

  @override
  String get oauthConsentCapabilitiesTitle => 'This agent can';

  @override
  String get oauthConsentManagePlanning =>
      'Read and manage tasks, habits, projects, user labels, and Kanban. Read and change shortcuts and appearance on a selected online device.';

  @override
  String get oauthConsentReadInsights =>
      'Read completed focus history, productivity reports, and achievements.';

  @override
  String get oauthConsentUnavailableTitle => 'This agent cannot';

  @override
  String get oauthConsentUnavailable =>
      'Access your account or billing, Google Calendar, or the live focus timer.';

  @override
  String get oauthConsentUnsupportedScopes =>
      'This request asks for unsupported account access and cannot be approved.';

  @override
  String get oauthConsentApprove => 'Allow';

  @override
  String get oauthConsentDeny => 'Deny';

  @override
  String get oauthConsentApproving => 'Allowing access…';

  @override
  String get oauthConsentDenying => 'Denying access…';

  @override
  String get oauthConsentRedirecting => 'Returning to the agent…';

  @override
  String get loginCreateAccountPrompt => 'No account yet?';

  @override
  String get loginCreateAccountAction => 'Create account';

  @override
  String get registerTitle => 'Create an account';

  @override
  String get registerSubtitle =>
      'Sync tasks, focus history, and settings between devices.';

  @override
  String get registerPassword => 'Password';

  @override
  String get registerSubmit => 'Create account';

  @override
  String get registerSignInPrompt => 'Already have an account?';

  @override
  String get registerSignInAction => 'Sign in';

  @override
  String get registerCheckEmailTitle => 'Check your email';

  @override
  String get registerCheckEmailMessage =>
      'If this address needs confirmation, you will receive an email with a link. If you already have an account, sign in or reset your password.';

  @override
  String registerError(Object error) {
    return 'Could not create account: $error';
  }

  @override
  String get authEmailSignInTitle => 'Sign in with email';

  @override
  String get authWelcomeTitle => 'Sign in to Pomodoist';

  @override
  String get authWelcomeDescription => 'Your tasks and focus, on every device.';

  @override
  String get authSignInWithLink => 'Sign in with a link';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authBackToSignIn => 'Back to sign in';

  @override
  String get authNoAccount => 'No account yet?';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authResetTitle => 'Reset your password';

  @override
  String get authResetDescription =>
      'Enter your account email. We will send a link to change your password.';

  @override
  String get authResetEmailSentTitle => 'Check your email';

  @override
  String get authResetEmailSent =>
      'If an account exists for this email, you will receive a password reset link.';

  @override
  String get authResetSendAgain => 'Send again';

  @override
  String get authResetEditEmail => 'Change email';

  @override
  String get authNewPasswordTitle => 'Choose a new password';

  @override
  String get authNewPasswordDescription =>
      'Use a password you do not use for other accounts.';

  @override
  String get authNewPassword => 'New password';

  @override
  String get authConfirmPassword => 'Repeat password';

  @override
  String get authSavePassword => 'Save password';

  @override
  String get authPasswordMismatch => 'The passwords do not match.';

  @override
  String get authPasswordUnchanged =>
      'Choose a different password from your current one.';

  @override
  String get authPasswordUpdatedTitle => 'Password updated';

  @override
  String get authPasswordUpdatedMessage =>
      'Your new password is saved. You can continue using Pomodoist.';

  @override
  String get authResetLinkExpired =>
      'This password reset link is invalid or expired. Request a new link.';

  @override
  String get authUnexpectedReset =>
      'Could not send the password reset email. Try again.';

  @override
  String get authUnexpectedPasswordUpdate =>
      'Could not save your new password. Try again.';

  @override
  String get authCheckingResetLink => 'Checking your password reset link…';

  @override
  String get authSignInAction => 'Sign in';

  @override
  String get authSendLink => 'Send link';

  @override
  String get authMagicLinkSent =>
      'If an account exists for this address, you will receive a sign-in link. Check your inbox and spam folder.';

  @override
  String get authAccountCreated => 'Account created.';

  @override
  String get authSignedIn => 'Signed in.';

  @override
  String get authEmailRequired => 'Enter your email.';

  @override
  String get authEmailInvalid =>
      'Check the email address, for example name@example.com.';

  @override
  String get authPasswordRequired => 'Enter your password.';

  @override
  String get authInvalidCredentials =>
      'The email or password is incorrect. Check the address, reset your password, or create an account.';

  @override
  String get authEmailUnconfirmed =>
      'Confirm your email using the link we sent, then sign in again.';

  @override
  String get authWeakPassword =>
      'This password is too easy to guess. Use a longer, less predictable password.';

  @override
  String get authAccountMayExist =>
      'An account may already use this email. Sign in or reset your password.';

  @override
  String get authRateLimited =>
      'Too many attempts. Wait a few minutes and try again.';

  @override
  String get authEmailRateLimited =>
      'Too many emails were requested. Wait a few minutes before requesting another.';

  @override
  String get authOffline =>
      'Could not reach the account service. Check your internet connection and try again.';

  @override
  String get authTimeout =>
      'The account service is taking too long to respond. Try again.';

  @override
  String get authServiceUnavailable =>
      'The account service is temporarily unavailable. Try again later.';

  @override
  String get authCaptchaRequired => 'Complete the security check to continue.';

  @override
  String get authCaptchaExpired =>
      'The security check expired. Complete it again.';

  @override
  String get authCaptchaFailed =>
      'The security check failed. Try the verification again.';

  @override
  String get authCaptchaCancelled =>
      'The security check was cancelled. Start it again to continue.';

  @override
  String get authCaptchaUnavailable =>
      'The security check is unavailable right now. Check your connection and try again.';

  @override
  String get authCaptchaOpenFailed =>
      'Pomodoist could not open the security check in your browser. Check your default browser and try again.';

  @override
  String get authProviderFallback => 'this provider';

  @override
  String authProviderUnavailable(String provider) {
    return 'Sign-in with $provider is unavailable right now. Try again or use another method.';
  }

  @override
  String authProviderUnavailableHere(String provider) {
    return 'Sign-in with $provider is unavailable here. Use another sign-in method.';
  }

  @override
  String get authSignUpDisabled =>
      'Account creation with email is temporarily unavailable. Try another sign-in method.';

  @override
  String get authAccountRestricted =>
      'This account cannot sign in right now. Contact support if you think this is a mistake.';

  @override
  String get authLinkExpired =>
      'This sign-in link is invalid or expired. Request a new link.';

  @override
  String get authUnexpectedSignIn => 'Could not sign in. Try again.';

  @override
  String get authUnexpectedSignUp => 'Could not create the account. Try again.';

  @override
  String get authUnexpectedMagicLink =>
      'Could not send the sign-in link. Try again.';

  @override
  String get authResendConfirmation => 'Resend confirmation';

  @override
  String get authConfirmationSendFailed =>
      'Could not send the confirmation email. Try again later.';

  @override
  String get authRetryVerification => 'Try verification again';

  @override
  String get captchaSecurityLabel => 'Security verification';

  @override
  String get captchaChallengeTitle => 'Pomodoist security check';

  @override
  String get captchaChallengePrompt =>
      'Confirm you are human to continue in Pomodoist.';

  @override
  String get captchaChallengeInvalid =>
      'This security verification link is invalid. Return to Pomodoist and try again.';

  @override
  String get captchaChallengeHandoffHelp =>
      'If Pomodoist did not open, use the button below. If the app is not installed, close this page and return to the device where you started.';

  @override
  String get captchaReturnToApp => 'Return to Pomodoist';

  @override
  String get navSearch => 'Search';

  @override
  String get navInbox => 'Inbox';

  @override
  String get navPriorityMatrix => 'Priority Matrix';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get calendarSubtitle => 'Plan your day. Leave room for life.';

  @override
  String get calendarDay => 'Day';

  @override
  String get calendarWeek => 'Week';

  @override
  String get calendarMonth => 'Month';

  @override
  String get calendarRoutine => 'Routine';

  @override
  String get calendarRhythm => 'Rhythm';

  @override
  String get calendarCollapseMonth => 'Collapse month';

  @override
  String get calendarExpandMonth => 'Show month';

  @override
  String get calendarOverview => 'Day overview';

  @override
  String get calendarOpenMonth => 'Open month';

  @override
  String get calendarUnscheduled => 'Unscheduled';

  @override
  String get calendarAllProjects => 'All projects';

  @override
  String get calendarRoutineDefault => 'My usual day';

  @override
  String get calendarRoutineDescription =>
      'Tasks are grouped by start time. Customize periods to suit your day.';

  @override
  String get calendarEditRoutine => 'Configure periods';

  @override
  String get calendarRoutineTitle => 'Your daily routine';

  @override
  String get calendarRoutineName => 'Routine name';

  @override
  String get calendarPeriodName => 'Period name';

  @override
  String get calendarAddPeriod => 'Add period';

  @override
  String get calendarRemovePeriod => 'Remove period';

  @override
  String get calendarPeriodStart => 'From';

  @override
  String get calendarPeriodEnd => 'Until';

  @override
  String get calendarRoutineInvalid =>
      'Name the routine and its periods. End times must follow start times, and periods cannot overlap.';

  @override
  String get calendarOutsideRoutine => 'Outside routine periods';

  @override
  String get calendarFreeTime => 'Free time';

  @override
  String get calendarMorning => 'Morning';

  @override
  String get calendarAfternoon => 'Afternoon';

  @override
  String get calendarEvening => 'Evening';

  @override
  String get calendarNewPeriod => 'New period';

  @override
  String get calendarResize => 'Resize task';

  @override
  String get calendarPreviousPeriod => 'Previous period';

  @override
  String get calendarNextPeriod => 'Next period';

  @override
  String get calendarSaveFailed => 'Could not save calendar settings';

  @override
  String get calendarNoActiveFocus => 'No active focus session';

  @override
  String get calendarCurrentTask => 'Current task';

  @override
  String get navTimeline => 'Timeline';

  @override
  String get navKanban => 'Kanban';

  @override
  String get kanbanTitle => 'Kanban';

  @override
  String get kanbanSubtitle =>
      'Visualize your workflow and focus on what matters now.';

  @override
  String get kanbanDefaultBacklog => 'Backlog';

  @override
  String get kanbanDefaultTodo => 'To do';

  @override
  String get kanbanDefaultInProgress => 'In progress';

  @override
  String get kanbanDefaultDone => 'Done';

  @override
  String get kanbanSearchTooltip => 'Search Kanban';

  @override
  String get kanbanSearchHint => 'Search tasks or projects';

  @override
  String get kanbanHideDone => 'Hide Done';

  @override
  String get kanbanShowDone => 'Show Done';

  @override
  String get kanbanProjectsTitle => 'Projects on this board';

  @override
  String kanbanAddToStatus(String status) {
    return 'Add to $status';
  }

  @override
  String get kanbanTaskField => 'Task';

  @override
  String get kanbanProjectField => 'Project';

  @override
  String get kanbanChooseProject => 'Choose a project.';

  @override
  String get kanbanTaskActions => 'Task actions';

  @override
  String get kanbanDragTask => 'Drag task';

  @override
  String kanbanMoveTo(String status) {
    return 'Move to $status';
  }

  @override
  String get kanbanRestoreBeforeFocus =>
      'Restore the task before starting Focus.';

  @override
  String kanbanCouldNotStartFocus(Object error) {
    return 'Could not start Focus: $error';
  }

  @override
  String kanbanCouldNotLoad(Object error) {
    return 'Could not load Kanban: $error';
  }

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonContinueWaiting => 'Continue waiting';

  @override
  String kanbanTasksCount(int count) {
    return '$count tasks';
  }

  @override
  String kanbanSubtasksProgress(int completed, int total) {
    return '$completed of $total subtasks';
  }

  @override
  String kanbanFocusIntervalsProgress(int completed, int total) {
    return '$completed of $total focus intervals';
  }

  @override
  String get kanbanActive => 'Active';

  @override
  String kanbanPriority(int priority) {
    return 'Priority $priority';
  }

  @override
  String kanbanMoveAnnouncement(String status) {
    return 'Moved to $status';
  }

  @override
  String kanbanFocusStartedAnnouncement(String task) {
    return 'Focus started for $task';
  }

  @override
  String get kanbanNoTasks => 'No tasks yet';

  @override
  String get navToday => 'Today';

  @override
  String get navUpcoming => 'Upcoming';

  @override
  String get navBrowse => 'Browse';

  @override
  String get navIntegrations => 'Integrations';

  @override
  String get navReports => 'Reports';

  @override
  String get navFocus => 'Focus';

  @override
  String get navProjects => 'Projects';

  @override
  String get navSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAboutTitle => 'About';

  @override
  String get settingsFocusCompletionCelebrationTitle =>
      'Focus completion celebration';

  @override
  String get settingsFocusCompletionCelebrationSubtitle =>
      'Show a full-screen celebration after the final break.';

  @override
  String get settingsVersionLabel => 'Version';

  @override
  String get settingsPlanLabel => 'Plan';

  @override
  String get settingsPlanFree => 'Free';

  @override
  String get settingsPlanPro => 'Pomodoist Pro';

  @override
  String get settingsShortcutsTitle => 'Keyboard shortcuts';

  @override
  String get settingsShortcutsSubtitle =>
      'Customize commands available from a hardware keyboard.';

  @override
  String get settingsShortcutsModifier => 'Modifier';

  @override
  String get settingsShortcutsAllCommands => 'All commands';

  @override
  String settingsShortcutsByModifier(String modifier) {
    return '$modifier shortcuts';
  }

  @override
  String get settingsShortcutsEdit => 'Edit shortcut';

  @override
  String get settingsShortcutsOr => 'or';

  @override
  String get settingsShortcutsToggleSidebar => 'Toggle sidebar';

  @override
  String get settingsShortcutsToggleTaskDetails => 'Toggle task details';

  @override
  String get settingsShortcutsToggleTaskDetailsAlternate =>
      'Toggle task details (second shortcut)';

  @override
  String get settingsShortcutsFocusAlternate => 'Focus (second shortcut)';

  @override
  String get settingsShortcutsGlobalQuickAdd => 'Global quick add';

  @override
  String get settingsShortcutsGlobalQuickAddSubtitle =>
      'Works even when Pomodoist is not active.';

  @override
  String get settingsShortcutsRecordTitle => 'Press a shortcut';

  @override
  String get settingsShortcutsRecordPrompt =>
      'Use a key with Command, Control, or Alt. Press Esc to cancel.';

  @override
  String get settingsShortcutsInvalid => 'Include Command, Control, or Alt.';

  @override
  String get settingsShortcutsConflict => 'This shortcut is already in use.';

  @override
  String get settingsShortcutsGlobalError =>
      'That global shortcut is unavailable. The previous shortcut is still active.';

  @override
  String get settingsShortcutsResetAll => 'Reset all';

  @override
  String get settingsShortcutsResetDone => 'Keyboard shortcuts reset.';

  @override
  String get csvExportTitle => 'Export all tasks to CSV';

  @override
  String get csvExportSubtitle =>
      'Local personal and shared tasks, including completed tasks. This format is for viewing, not re-importing.';

  @override
  String get csvExportButton => 'Export CSV';

  @override
  String get csvExportSuccess => 'CSV file is ready.';

  @override
  String get csvExportError => 'Could not export CSV. Please try again.';

  @override
  String get csvImportTitle => 'Import tasks from CSV';

  @override
  String get csvImportSubtitle =>
      'Review a CSV file before creating tasks, projects, labels, and workflow statuses.';

  @override
  String get csvImportSelectFile => 'Choose CSV file';

  @override
  String get csvImportHumanGuideButton => 'Guide for people';

  @override
  String get csvImportAgentGuideButton => 'Guide for agents';

  @override
  String get csvImportHumanGuideTitle => 'How to prepare a CSV file';

  @override
  String get csvImportAgentGuideTitle => 'CSV contract for an agent';

  @override
  String get csvImportCopy => 'Copy';

  @override
  String get csvImportCopied => 'Copied to clipboard.';

  @override
  String get csvImportPreviewTitle => 'Review import';

  @override
  String get csvImportPreviewTasks => 'Tasks';

  @override
  String get csvImportPreviewSubtasks => 'Subtasks';

  @override
  String get csvImportPreviewNewProjects => 'New projects';

  @override
  String get csvImportPreviewNewLabels => 'New labels';

  @override
  String get csvImportPreviewNewStatuses => 'New workflow statuses';

  @override
  String get csvImportNone => 'None';

  @override
  String get csvImportDuplicateWarning =>
      'Importing the same file again will create duplicate tasks.';

  @override
  String get csvImportConfirm => 'Import';

  @override
  String get csvImportSuccess => 'Tasks imported';

  @override
  String get csvImportErrorTitle => 'CSV import failed';

  @override
  String get csvImportUnexpectedError => 'The file could not be imported.';

  @override
  String get csvImportHumanGuide =>
      '1. Save the file as UTF-8 CSV. Use a comma (recommended) or semicolon as the separator.\n\n2. The content column is required. You may also use: key, description, project, labels, priority, due_date, start_at, end_at, time_zone, recurrence, recurrence_interval, deadline, estimate, kanban_status, parent_key.\n\n3. Put one open task on each row. Separate labels with |. Priority is 1–4; an empty value means 4. An empty project means Inbox and an empty workflow status means Backlog. Missing projects, labels, and open statuses are created automatically.\n\n4. For an all-day task, use due_date in YYYY-MM-DD format. For a timed task, fill start_at and end_at as RFC3339 values with a UTC offset and provide an IANA time_zone, for example Europe/Moscow.\n\n5. To create subtasks, give the parent row a unique key and put that value in the child\'s parent_key. Parents may appear later in the file. A child must use the same project as its parent.\n\n6. Pomodoist validates the whole file and shows a preview before importing. Nothing is saved if any row is invalid. Re-importing creates duplicate tasks.';

  @override
  String get settingsConnectedAgentsTitle => 'Connected agents';

  @override
  String get settingsConnectedAgentsLoading => 'Loading connected agents…';

  @override
  String get settingsConnectedAgentsEmpty => 'No agents are connected.';

  @override
  String get settingsConnectedAgentsLoadError =>
      'Could not load connected agents.';

  @override
  String get settingsConnectedAgentsUnknownClient => 'Agent';

  @override
  String settingsConnectedAgentsConnectedOn(String date) {
    return 'Connected on $date';
  }

  @override
  String get settingsConnectedAgentsRevoke => 'Revoke access';

  @override
  String get settingsConnectedAgentsRevokeConfirmTitle =>
      'Revoke agent access?';

  @override
  String settingsConnectedAgentsRevokeConfirmMessage(String clientName) {
    return 'Revoke Pomodoist access for $clientName?';
  }

  @override
  String get settingsConnectedAgentsRevokeError =>
      'Could not revoke access. Try again.';

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String get settingsLanguageSubtitle => 'Choose the app language.';

  @override
  String get settingsLanguageSystem => 'System default';

  @override
  String get settingsVoiceTranscriptionTitle => 'Voice transcription';

  @override
  String get settingsVoiceTranscriptionSubtitle =>
      'Choose how recordings are converted to text on this device.';

  @override
  String get settingsVoiceTranscriptionSystem => 'Built-in';

  @override
  String get settingsVoiceTranscriptionCloud => 'Cloud';

  @override
  String get settingsVoiceTranscriptionCloudDescription =>
      'Pomodoist sends audio to OpenRouter for transcription. An internet connection is required.';

  @override
  String get settingsVoiceTranscriptionCloudRequiresSignIn =>
      'Cloud transcription requires signing in with an active Pro plan.';

  @override
  String get settingsThemeTitle => 'Theme';

  @override
  String get settingsThemeSubtitle => 'Choose the app appearance.';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsTimerVisualTitle => 'Pomodoro timer';

  @override
  String get settingsTimerVisualSubtitle =>
      'Choose how progress is shown on the focus screen.';

  @override
  String get settingsTimerVisualBar => 'Bar';

  @override
  String get settingsTimerVisualCircle => 'Circle';

  @override
  String get settingsReturnRemindersTitle => 'Return reminders';

  @override
  String get settingsReturnRemindersSubtitle =>
      'An evening reminder at 20:30 if you have not completed any tasks today.';

  @override
  String get settingsDefaultTimedBlockTitle =>
      'Default calendar block duration';

  @override
  String get settingsDefaultTimedBlockSubtitle =>
      'When only a time is entered, new tasks use this calendar duration.';

  @override
  String get settingsDefaultTimedBlockCustomLabel => 'Custom duration';

  @override
  String get settingsDefaultTimedBlockError => 'Enter 1 to 480 minutes.';

  @override
  String get settingsTaskTimeDisplayTitle => 'Task time display';

  @override
  String get settingsTaskTimeDisplaySubtitle =>
      'Choose how timed task schedules are shown.';

  @override
  String get settingsTaskTimeDisplaySmart => 'Smart';

  @override
  String get settingsTaskTimeDisplayRange => 'Start and end time';

  @override
  String get settingsTaskTimeDisplayStartOnly => 'Start time only';

  @override
  String get taskTimeStatusFuture => 'Upcoming';

  @override
  String get taskTimeStatusFocused => 'In focus';

  @override
  String get taskTimeStatusCurrent => 'In progress';

  @override
  String get taskTimeStatusOverdue => 'Overdue';

  @override
  String get taskTimeStatusCompleted => 'Completed';

  @override
  String get menuTooltip => 'Menu';

  @override
  String get localUser => 'Local User';

  @override
  String get addTask => 'Add task';

  @override
  String get quickAddHint => 'Task name tomorrow p2 #Project @label 2p';

  @override
  String couldNotAddTask(Object error) {
    return 'Could not add task: $error';
  }

  @override
  String get taskCreateFailed => 'Could not create the task. Try again.';

  @override
  String couldNotAddProject(Object error) {
    return 'Could not add project: $error';
  }

  @override
  String tasksCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count tasks',
      one: 'Added 1 task',
    );
    return '$_temp0';
  }

  @override
  String get voiceQuickAdd => 'Voice quick add';

  @override
  String get voiceTitle => 'Voice add';

  @override
  String get voiceRecord => 'Record';

  @override
  String get voiceAgain => 'Again';

  @override
  String get voiceStop => 'Stop';

  @override
  String voiceAddCount(int count) {
    return 'Add $count';
  }

  @override
  String voiceTaskLabel(int index) {
    return 'Task $index';
  }

  @override
  String get voiceRemoveTask => 'Remove';

  @override
  String get voiceInstruction => 'Tap record and dictate tasks.';

  @override
  String get voiceStatusIdle => 'Built-in microphone input only';

  @override
  String get voiceStatusRequestingPermission => 'Requesting access';

  @override
  String get voiceStatusRecording => 'Listening to the built-in microphone';

  @override
  String get voiceStatusTranscribing => 'Transcribing recording';

  @override
  String get voiceStatusCanceled => 'Recording canceled';

  @override
  String get voiceStatusUnsupported => 'Platform is not supported';

  @override
  String get voiceStatusError => 'Could not recognize speech';

  @override
  String get voiceStatusAnalyzing => 'Splitting into tasks';

  @override
  String get voiceStatusReview => 'Review tasks before adding';

  @override
  String get voiceStepRecord => 'Record';

  @override
  String get voiceStepText => 'Text';

  @override
  String get voiceStepAnalyze => 'Analyze';

  @override
  String get voiceStepReview => 'Review';

  @override
  String get voiceAnalyzing => 'Pomodoist is splitting speech into tasks';

  @override
  String get voiceFallbackError =>
      'Pomodoist could not process speech; kept a draft for manual editing.';

  @override
  String get voiceMicrophoneUnavailable =>
      'The microphone is currently unavailable. End any active call or voice chat, then try again.';

  @override
  String get voiceSmartMode => 'Smart mode';

  @override
  String get voiceRetryTranscription => 'Retry transcription';

  @override
  String get voiceRecordingSaved =>
      'Recording saved on this device. You can retry without recording again.';

  @override
  String get voiceAllowAccess => 'Allow access';

  @override
  String get voiceOpenMicrophoneSettings => 'Open microphone settings';

  @override
  String get voiceOpenSpeechSettings => 'Open speech recognition settings';

  @override
  String get voiceEnableDictation => 'Enable Dictation';

  @override
  String get voiceUseCloudTranscription => 'Use cloud transcription';

  @override
  String get voiceMicrophoneDenied =>
      'Allow microphone access in system settings.';

  @override
  String get voiceSpeechDenied =>
      'Allow speech recognition in system settings.';

  @override
  String get voiceAccessRestricted =>
      'Access is restricted by your administrator or Screen Time settings.';

  @override
  String get voiceDictationDisabled =>
      'Enable Dictation in System Settings → Keyboard → Dictation and select your language. Then retry.';

  @override
  String get voiceServiceUnavailable =>
      'Speech recognition is unavailable. Check your connection. On Mac, also check System Settings → Keyboard → Dictation and your language.';

  @override
  String get voiceSystemRecognitionUnavailable =>
      'System speech recognition is unavailable on this device.';

  @override
  String get voiceModelDownloadFailed =>
      'Could not download the speech model. Check your connection and try again.';

  @override
  String get voiceNoSpeechRecognized =>
      'No speech recognized. Try recording again.';

  @override
  String get voiceCloudServiceUnavailable =>
      'Cloud transcription failed. Check your internet connection and retry the saved recording.';

  @override
  String get voiceLocaleUnsupported =>
      'System speech recognition does not support the selected language on this device.';

  @override
  String get voiceNetworkUnavailable =>
      'Speech recognition needs an internet connection for this language. Reconnect and retry.';

  @override
  String get voiceSettingsFailed =>
      'Could not open settings. Open system settings manually and check microphone and speech recognition access. On Mac, check Keyboard → Dictation too.';

  @override
  String get voiceRetryAnalysis => 'Retry analysis';

  @override
  String get screenInboxSubtitle => 'Capture tasks before organizing them.';

  @override
  String get priorityMatrixSubtitle =>
      'Drag tasks between priorities. Dates only sort tasks inside a priority.';

  @override
  String get priorityMatrixP1Title => 'Do now';

  @override
  String get priorityMatrixP2Title => 'Schedule';

  @override
  String get priorityMatrixP3Title => 'Delegate';

  @override
  String get priorityMatrixP4Title => 'Drop';

  @override
  String get priorityMatrixAxisUrgent => 'Urgent';

  @override
  String get priorityMatrixAxisNotUrgent => 'Not urgent';

  @override
  String get priorityMatrixAxisImportant => 'Important';

  @override
  String get priorityMatrixAxisNotImportant => 'Not important';

  @override
  String priorityMatrixShowAll(int count) {
    return 'Show all $count';
  }

  @override
  String get priorityMatrixCollapse => 'Collapse';

  @override
  String get timelineSubtitle => 'Plan one day on a time grid.';

  @override
  String get timelineAllDay => 'All-day';

  @override
  String get timelineBeforeHours => 'Before visible hours';

  @override
  String get timelineAfterHours => 'After visible hours';

  @override
  String get timelineVisibleHours => 'Visible hours';

  @override
  String get timelineStartHour => 'Start';

  @override
  String get timelineEndHour => 'End';

  @override
  String get timelineZoomOut => 'Zoom out';

  @override
  String get timelineZoomIn => 'Zoom in';

  @override
  String timelineAddTimedHint(String time) {
    return 'Task for $time';
  }

  @override
  String get timelineAddAllDayHint => 'All-day task';

  @override
  String get timelineNoAllDayTasks => 'No all-day tasks';

  @override
  String get timelineNoTimedTasks => 'No timed tasks';

  @override
  String get timelinePreviousDay => 'Previous day';

  @override
  String get timelineNextDay => 'Next day';

  @override
  String get timelinePickDate => 'Pick date';

  @override
  String get upcomingPreviousPeriod => 'Previous period';

  @override
  String get upcomingNextPeriod => 'Next period';

  @override
  String get upcomingOpenDatePicker => 'Open date picker';

  @override
  String upcomingTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
      zero: 'No tasks',
    );
    return '$_temp0';
  }

  @override
  String screenTodayFocusSummary(int planned, int completed, String focus) {
    return 'Focus load: $planned intervals - Done: $completed - Focus: $focus';
  }

  @override
  String get screenUpcomingSubtitle => 'Planned tasks after today.';

  @override
  String screenUpcomingSelectedSubtitle(String date) {
    return 'Tasks scheduled for $date.';
  }

  @override
  String get noTasksHere => 'No tasks here';

  @override
  String get noUpcomingTasks => 'No dated tasks';

  @override
  String get noTasksForDay => 'No tasks scheduled for this day';

  @override
  String failedToLoadTasks(Object error) {
    return 'Failed to load tasks: $error';
  }

  @override
  String get searchTasks => 'Search tasks';

  @override
  String get searchStartTyping => 'Start typing to search tasks';

  @override
  String get searchNoMatches => 'No matching tasks';

  @override
  String failedToSearchTasks(Object error) {
    return 'Failed to search tasks: $error';
  }

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get clearDateFilter => 'Clear date filter';

  @override
  String get weekMon => 'Mon';

  @override
  String get weekTue => 'Tue';

  @override
  String get weekWed => 'Wed';

  @override
  String get weekThu => 'Thu';

  @override
  String get weekFri => 'Fri';

  @override
  String get weekSat => 'Sat';

  @override
  String get weekSun => 'Sun';

  @override
  String get browseTitle => 'Browse';

  @override
  String get unifiedAccount => 'Unified Account';

  @override
  String accountUnavailable(Object error) {
    return 'Account unavailable: $error';
  }

  @override
  String get signOut => 'Sign out';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountConfirmation =>
      'This permanently deletes your account, cloud data, and local tasks, projects, and focus history. This cannot be undone. Store subscriptions are not canceled automatically. If you used Sign in with Apple, revoke Pomodoist access separately in your Apple Account settings.';

  @override
  String get manageSignInWithApple => 'Manage Sign in with Apple';

  @override
  String get deleteAccountFinalConfirmation =>
      'Are you absolutely sure? This is your final confirmation.';

  @override
  String deleteAccountError(Object error) {
    return 'Could not delete account: $error';
  }

  @override
  String get accountDeleted => 'Account deleted.';

  @override
  String get accountDeletedLocalCleanupError =>
      'Your account was deleted, but local data could not be cleared. Clear the app\'s data before using this device again.';

  @override
  String get browseSevenDays => '7 days';

  @override
  String get browseOpenNow => 'Open now';

  @override
  String get browseQueueLoading => 'Loading pending changes…';

  @override
  String get browseQueueUnavailable => 'Could not load pending changes.';

  @override
  String get browseQueueExplanation =>
      'This shows local changes waiting to be sent. An empty queue does not confirm that all devices are up to date.';

  @override
  String get productivityTitle => 'Productivity';

  @override
  String get achievementsTitle => 'Achievements';

  @override
  String get allTimeLabel => 'All time';

  @override
  String get lastSevenDaysLabel => 'Last 7 days';

  @override
  String get noWeeklyStatsLabel => 'No focus or task data yet';

  @override
  String get completedFocuses => 'Completed focuses';

  @override
  String get completedTasks => 'Completed tasks';

  @override
  String get unlocked => 'Unlocked';

  @override
  String get locked => 'Locked';

  @override
  String get progressLabel => 'Progress';

  @override
  String get focusAchievements => 'Focus achievements';

  @override
  String get taskAchievements => 'Task achievements';

  @override
  String get comboAchievements => 'Combo achievements';

  @override
  String get focusIntervals => 'Focus intervals';

  @override
  String get focusTime => 'Focus time';

  @override
  String get openTasks => 'Open tasks';

  @override
  String get plannedIntervals => 'Planned intervals';

  @override
  String get labelsTitle => 'Labels';

  @override
  String get newProject => 'New project';

  @override
  String get newLabel => 'New label';

  @override
  String get syncReadyQueue => 'Sync-ready queue';

  @override
  String pendingLocalCommands(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending local commands',
      one: '1 pending local command',
      zero: 'No pending local commands',
    );
    return '$_temp0';
  }

  @override
  String failedToLoadProjects(Object error) {
    return 'Failed to load projects: $error';
  }

  @override
  String failedToLoadLabels(Object error) {
    return 'Failed to load labels: $error';
  }

  @override
  String get addProject => 'Add project';

  @override
  String get projectName => 'Project name';

  @override
  String get addLabel => 'Add label';

  @override
  String get labelName => 'Label name';

  @override
  String couldNotAddLabel(Object error) {
    return 'Could not add label: $error';
  }

  @override
  String projectsUnavailable(Object error) {
    return 'Projects unavailable: $error';
  }

  @override
  String get projectsUnavailableShort => 'Projects unavailable';

  @override
  String get noProjects => 'No projects';

  @override
  String get searchProjects => 'Search projects';

  @override
  String get searchLabels => 'Search labels';

  @override
  String get archivedProjectsOnly => 'Archived projects only';

  @override
  String projectsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projects',
      one: '1 project',
    );
    return '$_temp0';
  }

  @override
  String get noLabels => 'No labels';

  @override
  String labelsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count labels',
      one: '1 label',
    );
    return '$_temp0';
  }

  @override
  String get renameProject => 'Rename project';

  @override
  String get archiveProject => 'Archive project';

  @override
  String get restoreProject => 'Restore from archive';

  @override
  String get deleteProject => 'Delete project';

  @override
  String get deleteLabel => 'Delete label';

  @override
  String deleteProjectConfirmation(String name) {
    return 'Delete \"$name\"? Tasks in this project will move to Inbox.';
  }

  @override
  String deleteLabelConfirmation(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String couldNotDeleteProject(Object error) {
    return 'Could not delete project: $error';
  }

  @override
  String couldNotDeleteLabel(Object error) {
    return 'Could not delete label: $error';
  }

  @override
  String projectsCountCompact(int count) {
    return 'Projects: $count';
  }

  @override
  String get collapseProjects => 'Collapse projects';

  @override
  String get expandProjects => 'Expand projects';

  @override
  String get projectFallbackTitle => 'Project';

  @override
  String get projectSubtitle =>
      'List view - board and calendar are roadmap items.';

  @override
  String get reportsTitle => 'Reports';

  @override
  String get reportsFocusedDay => 'A focused day so far';

  @override
  String get reportsThisWeek => 'Your week in focus';

  @override
  String get reportsNextAchievement => 'Next achievement';

  @override
  String get viewAllAchievements => 'View all achievements';

  @override
  String viewAllAchievementsCount(int count) {
    return 'View all $count';
  }

  @override
  String get allAchievementsUnlocked => 'All achievements unlocked';

  @override
  String get noAchievementsYet => 'No achievements yet';

  @override
  String failedToLoadAchievements(Object error) {
    return 'Failed to load achievements: $error';
  }

  @override
  String get backToReports => 'Back to reports';

  @override
  String reportsIntervalProgressSemantics(int completed, int target) {
    return '$completed of $target focus intervals completed';
  }

  @override
  String reportsIntervalCountSemantics(int completed) {
    return '$completed focus intervals completed; no task estimates';
  }

  @override
  String reportsWeeklyChartSemantics(String summary) {
    return 'Focus time for the last 7 days: $summary';
  }

  @override
  String failedToLoadReports(Object error) {
    return 'Failed to load reports: $error';
  }

  @override
  String get taskNotFound => 'Task not found';

  @override
  String get taskTitleHint => 'Task title';

  @override
  String get taskComment => 'Comment';

  @override
  String get taskCommentHint => 'Add a comment';

  @override
  String get subtasks => 'Sub-tasks';

  @override
  String get addSubtask => 'Add sub-task';

  @override
  String get addSubtaskHint => 'Add a sub-task';

  @override
  String get noSubtasks => 'No sub-tasks yet.';

  @override
  String get makeParentTask => 'Make parent task';

  @override
  String couldNotMoveTask(Object error) {
    return 'Could not move task: $error';
  }

  @override
  String get scheduleTitle => 'Schedule';

  @override
  String get allDay => 'All-day';

  @override
  String get timedBlock => 'Timed block';

  @override
  String get recurrenceWorkdays => 'Weekdays';

  @override
  String get recurrenceWeekends => 'Weekends';

  @override
  String get recurrenceAllDays => 'All days';

  @override
  String get recurrenceFirstDate => 'First date';

  @override
  String get recurrenceNextDate => 'Next repeat';

  @override
  String get recurrenceTitle => 'Repeat';

  @override
  String get recurrenceNeedsSchedule => 'Add a date or time before repeating.';

  @override
  String get recurrenceIntervalLabel => 'Interval';

  @override
  String get recurrenceUnitDay => 'Days';

  @override
  String get recurrenceUnitWeek => 'Weeks';

  @override
  String get recurrenceUnitMonth => 'Months';

  @override
  String get recurrenceInvalidInterval => 'Enter 1 to 999.';

  @override
  String recurrenceEveryDays(int interval) {
    String _temp0 = intl.Intl.pluralLogic(
      interval,
      locale: localeName,
      other: 'every $interval days',
      one: 'every day',
    );
    return '$_temp0';
  }

  @override
  String recurrenceEveryWeeks(int interval) {
    String _temp0 = intl.Intl.pluralLogic(
      interval,
      locale: localeName,
      other: 'every $interval weeks',
      one: 'every week',
    );
    return '$_temp0';
  }

  @override
  String recurrenceEveryMonths(int interval) {
    String _temp0 = intl.Intl.pluralLogic(
      interval,
      locale: localeName,
      other: 'every $interval months',
      one: 'every month',
    );
    return '$_temp0';
  }

  @override
  String get noDate => 'No date';

  @override
  String get calendarNotLinked => 'Calendar not linked';

  @override
  String get calendarLinked => 'Calendar linked';

  @override
  String focusProgress(int completed, int total) {
    return '$completed/$total focus';
  }

  @override
  String get startFocus => 'Start focus';

  @override
  String get focusStarted => 'Focus started';

  @override
  String get taskReopened => 'Task reopened';

  @override
  String get taskCompleted => 'Task completed';

  @override
  String get taskDeleted => 'Task deleted';

  @override
  String get recurringDeleteTitle => 'Delete recurring task?';

  @override
  String get recurringDeleteMessage =>
      'This task belongs to a recurring series.';

  @override
  String get recurringDeleteThis => 'Delete this task';

  @override
  String get recurringDeleteThisAndFollowing => 'Delete this and following';

  @override
  String get markOpen => 'Mark open';

  @override
  String get markComplete => 'Mark complete';

  @override
  String get focusHistory => 'Focus history';

  @override
  String failedToLoadTask(Object error) {
    return 'Failed to load task: $error';
  }

  @override
  String get noFocusIntervals => 'No focus intervals yet.';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get clearDate => 'Clear date';

  @override
  String priority(int priority) {
    return 'Priority $priority';
  }

  @override
  String get focusTitle => 'Focus';

  @override
  String focusLoadError(Object error) {
    return 'Could not load focus: $error';
  }

  @override
  String get focusViewFull => 'Full';

  @override
  String get focusViewMinimal => 'Minimal';

  @override
  String get focusSwitchToFullView => 'Switch to Full';

  @override
  String get focusSwitchToMinimalView => 'Switch to Minimal';

  @override
  String get focusActionFailed => 'Could not update Focus. Try again.';

  @override
  String get noActiveSession => 'No active session';

  @override
  String get focusIdleSubtitle =>
      'Start a standalone focus interval or launch focus from a task.';

  @override
  String get noPreset => 'No preset';

  @override
  String get preparingFocus => 'Preparing focus';

  @override
  String get moreFocusOptions => 'More focus options';

  @override
  String get moreFocusActions => 'More focus actions';

  @override
  String get preset => 'Preset';

  @override
  String get newPreset => 'New preset';

  @override
  String get customize => 'Customize';

  @override
  String get customizePreset => 'Customize preset';

  @override
  String get startInterval => 'Start interval';

  @override
  String get intervalStarted => 'Interval started';

  @override
  String get intervalCompleted => 'Interval completed';

  @override
  String get focusStopped => 'Focus stopped';

  @override
  String get focusCompletionTitle => 'Beautiful work!';

  @override
  String get focusCompletionLinkedSubtitle =>
      'All planned focus intervals for this task are complete.';

  @override
  String get focusCompletionStandaloneSubtitle =>
      'Your focus cycle is complete.';

  @override
  String get focusCompletionQuestion => 'Ready to complete this task?';

  @override
  String get focusCompletionCompleteTask => 'Complete task';

  @override
  String get focusCompletionKeepOpen => 'Keep task open';

  @override
  String get focusCompletionDone => 'Done';

  @override
  String get focusCompletionNextTask => 'Next scheduled task';

  @override
  String focusCompletionTaskError(Object error) {
    return 'Could not complete task: $error';
  }

  @override
  String get completeInterval => 'Complete interval';

  @override
  String get logDistraction => 'Log distraction';

  @override
  String get workInterval => 'Work interval';

  @override
  String get work => 'Work';

  @override
  String get shortBreak => 'Short break';

  @override
  String get breakLabel => 'Break';

  @override
  String get longBreak => 'Long break';

  @override
  String readyLabel(String label) {
    return 'Ready: $label';
  }

  @override
  String get readyShort => 'Ready';

  @override
  String focusTimerTotal(String duration) {
    return 'of $duration';
  }

  @override
  String focusSessionProgress(int current, int total) {
    return 'Session $current of $total';
  }

  @override
  String focusRhythmPreviewSummary(int count) {
    return 'Focus rhythm preview, $count steps';
  }

  @override
  String focusRhythmSummary(
    int current,
    int total,
    String phase,
    String status,
  ) {
    return 'Focus rhythm, step $current of $total: $phase, $status';
  }

  @override
  String focusTimerSummary(
    String phase,
    String status,
    String remaining,
    String total,
  ) {
    return '$phase, $status, $remaining remaining, $total total';
  }

  @override
  String get focusStatusRunning => 'Running';

  @override
  String get focusStatusPaused => 'Paused';

  @override
  String focusWorkProgress(int completed, int total) {
    return '$completed/$total work';
  }

  @override
  String intervalNumber(int number) {
    return 'Interval $number';
  }

  @override
  String focusIntervalSummary(int completed, int total, int number) {
    return '$completed/$total work - Interval $number';
  }

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get presetForNextIntervals => 'Preset for next intervals';

  @override
  String usePreset(String name) {
    return 'Use $name';
  }

  @override
  String minutesWork(int minutes) {
    return '${minutes}m work';
  }

  @override
  String minutesShort(int minutes) {
    return '${minutes}m short';
  }

  @override
  String minutesLong(int minutes) {
    return '${minutes}m long';
  }

  @override
  String longEvery(int count) {
    return 'Long every $count';
  }

  @override
  String get autoBreaks => 'Auto breaks';

  @override
  String get autoWork => 'Auto work';

  @override
  String get noPause => 'No pause';

  @override
  String get focusPauseUnavailable => 'Pause unavailable for this preset';

  @override
  String get strict => 'Strict';

  @override
  String get flexible => 'Flexible';

  @override
  String get name => 'Name';

  @override
  String get workField => 'Work';

  @override
  String get shortField => 'Short';

  @override
  String get longField => 'Long';

  @override
  String get every => 'Every';

  @override
  String get minutesSuffix => 'min';

  @override
  String get makeDefault => 'Make default';

  @override
  String get autoStartBreaks => 'Auto-start breaks';

  @override
  String get autoStartWork => 'Auto-start work';

  @override
  String get allowPause => 'Allow pause';

  @override
  String get strictMode => 'Strict mode';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get nameMustBeUnique => 'Name must be unique';

  @override
  String get googleCalendarTitle => 'Google Calendar';

  @override
  String get googleCalendarConnectedSubtitle =>
      'Two-way sync is active for the Pomodoist calendar.';

  @override
  String get googleCalendarDisconnectedSubtitle =>
      'Connect a Google account to sync scheduled tasks.';

  @override
  String get googleCalendarConnectedOnAnotherDeviceSubtitle =>
      'Google Calendar sync is running on another device. Pomodoist data still syncs here.';

  @override
  String get syncNow => 'Sync now';

  @override
  String get useThisDevice => 'Use this device';

  @override
  String get connect => 'Connect';

  @override
  String get disconnect => 'Disconnect';

  @override
  String failedToLoadIntegration(Object error) {
    return 'Failed to load integration: $error';
  }

  @override
  String googleCalendarFailed(String message) {
    return 'Google Calendar failed: $message';
  }

  @override
  String get googleAuthRequired =>
      'Google Calendar authorization is required. Sign in again and run Sync now.';

  @override
  String get googleCalendarRateLimited =>
      'Google Calendar request limit reached. Wait a few minutes before syncing again.';

  @override
  String get googleCalendarSyncFailed =>
      'Google Calendar sync failed. Try again later.';

  @override
  String get googleSignInNotConfigured =>
      'Google Sign-In is not configured. Set GOOGLE_CLIENT_ID and GOOGLE_REVERSED_CLIENT_ID for this iOS target.';

  @override
  String get googleCallbackNotConfigured =>
      'Google Sign-In callback is not configured. Set GOOGLE_REVERSED_CLIENT_ID in ios/Flutter/GoogleOAuth.xcconfig.';

  @override
  String get googleWebButtonFirst =>
      'On web, click the Google sign-in button first, then Connect.';

  @override
  String get googleAccessDenied =>
      'Google access is denied. Add this Google account as an OAuth test user, or publish and verify the OAuth app.';

  @override
  String get status => 'Status';

  @override
  String get account => 'Account';

  @override
  String get calendar => 'Calendar';

  @override
  String get calendarId => 'Calendar ID';

  @override
  String get lastSync => 'Last sync';

  @override
  String get notConnected => 'Not connected';

  @override
  String get notCreated => 'Not created';

  @override
  String get never => 'Never';

  @override
  String durationMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get projectIcon => 'Project icon';

  @override
  String projectIconOption(int number) {
    return 'Icon $number';
  }

  @override
  String get projectColor => 'Project color';

  @override
  String projectColorOption(int number) {
    return 'Color $number';
  }

  @override
  String get addProjectToFavorites => 'Add project to favorites';

  @override
  String get removeProjectFromFavorites => 'Remove project from favorites';

  @override
  String get timelineProjectsMenu => 'Manage Timeline projects';

  @override
  String get timelineShowProject => 'Show project in Timeline';

  @override
  String get timelineHideProject => 'Hide temporary project';

  @override
  String get timelineCollapseProject => 'Collapse project branch';

  @override
  String get timelineExpandProject => 'Expand project branch';

  @override
  String get timelineCurrentTime => 'Current time';

  @override
  String couldNotUpdateProject(Object error) {
    return 'Could not update project: $error';
  }

  @override
  String get commonDone => 'Done';

  @override
  String get taskSelect => 'Select';

  @override
  String taskSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
      zero: '0 selected',
    );
    return '$_temp0';
  }

  @override
  String get taskSelectAll => 'Select all';

  @override
  String get taskDeselectAll => 'Deselect all';

  @override
  String get taskDue => 'Due';

  @override
  String get taskProject => 'Project';

  @override
  String get taskLabels => 'Labels';

  @override
  String get taskPriority => 'Priority';

  @override
  String get taskMore => 'More';

  @override
  String get taskSchedule => 'Schedule';

  @override
  String get taskMove => 'Move';

  @override
  String get taskChangeProject => 'Change project';

  @override
  String get taskDuplicate => 'Duplicate';

  @override
  String get taskDuplicateTitle => 'Duplicate tasks';

  @override
  String get taskDuplicateSelectedOnly => 'Selected only';

  @override
  String get taskDuplicateWithSubtasks => 'With subtasks';

  @override
  String get taskWeekend => 'This weekend';

  @override
  String get taskNextWeek => 'Next week';

  @override
  String get taskEnterDue => 'Enter due date or time';

  @override
  String get taskInvalidDue => 'Enter a valid date or time';

  @override
  String get taskClearDue => 'Clear due';

  @override
  String get taskDeleteSelectedTitle => 'Delete selected tasks?';

  @override
  String get taskDeleteSelectedMessage =>
      'You can undo this action for 7 seconds.';

  @override
  String get taskCompleteSelected => 'Complete selected';

  @override
  String get taskReopenSelected => 'Reopen selected';

  @override
  String taskActionFailedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks could not be updated',
      one: '1 task could not be updated',
    );
    return '$_temp0';
  }

  @override
  String get voiceCollapse => 'Collapse voice panel';

  @override
  String get voiceExpand => 'Expand voice panel';

  @override
  String get voiceMovePanel => 'Move voice panel';

  @override
  String get themeClassic => 'Classic';

  @override
  String get themeOcean => 'Ocean';

  @override
  String get themeForest => 'Forest';

  @override
  String get themeCustomize => 'Customize';

  @override
  String get themeEditorTitle => 'Edit theme';

  @override
  String get themeLivePreview =>
      'Changes appear throughout the app. Cancel restores your previous theme.';

  @override
  String get themeSaveError =>
      'Could not save the theme. Your changes are still here; try again.';

  @override
  String get themeLoadError => 'Could not load your themes.';

  @override
  String get themeColorsSurfaces => 'Background and surfaces';

  @override
  String get themeColorsText => 'Text';

  @override
  String get themeColorsAccent => 'Accent';

  @override
  String get themeColorsStatus => 'Status colors';

  @override
  String get themeInvalidHex =>
      'Enter a six-digit HEX color, for example #2563EB.';

  @override
  String get themeLowContrast =>
      'Low contrast: some text may be difficult to read.';

  @override
  String get themePreviewTask => 'Plan your day';

  @override
  String get themePreviewSecondary => 'A little focus, every day.';

  @override
  String get themeColorCanvas => 'Background';

  @override
  String get themeColorSurface => 'Surface';

  @override
  String get themeColorSurfaceTint => 'Secondary surface';

  @override
  String get themeColorSurfaceHover => 'Hover surface';

  @override
  String get themeColorPrimaryText => 'Primary text';

  @override
  String get themeColorSecondaryText => 'Secondary text';

  @override
  String get themeColorMutedText => 'Muted text';

  @override
  String get themeColorBorder => 'Border';

  @override
  String get themeColorAccent => 'Accent text and icons';

  @override
  String get themeColorAccentFill => 'Accent fill';

  @override
  String get themeColorAccentTint => 'Soft accent fill';

  @override
  String get themeColorWarning => 'Warning';

  @override
  String get themeColorInfo => 'Information';

  @override
  String get themeColorSuccess => 'Success';

  @override
  String get themeColorError => 'Error';

  @override
  String get themeColorOverdue => 'Overdue';

  @override
  String get themeColorOnAccent => 'Text on accent fill';

  @override
  String get themeColorOnError => 'Text on error fill';

  @override
  String get todayShowTaskDetails => 'Show task details';

  @override
  String todayTaskSummary(int tasks, int planned, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      tasks,
      locale: localeName,
      other: '$tasks tasks',
      one: '1 task',
    );
    String _temp1 = intl.Intl.pluralLogic(
      planned,
      locale: localeName,
      other: '$planned planned sessions',
      one: '1 planned session',
    );
    return '$_temp0 · $_temp1 · $time focused';
  }

  @override
  String get todayFocusingOn => 'Focusing on';

  @override
  String get openFocus => 'Open Focus';

  @override
  String todayCompletedTasks(int count) {
    return 'Completed today · $count';
  }

  @override
  String get sidebarDaily => 'Daily';

  @override
  String get sidebarViews => 'Views';

  @override
  String get quickAddResetDetails => 'Use default';

  @override
  String get quickAddChangeTime => 'Change time';

  @override
  String get quickAddProjectNameUnsupported =>
      'This project name cannot be inserted without changing it.';

  @override
  String get themeSepia => 'Sepia';

  @override
  String get themeGraphite => 'Graphite';

  @override
  String get themeCustom => 'Custom';

  @override
  String get themeResetToClassic => 'Reset to Classic';

  @override
  String get themeBackgroundKindTitle => 'Background';

  @override
  String get themeBackgroundColor => 'Color';

  @override
  String get themeBackgroundPhoto => 'Photo';

  @override
  String get themeBackgroundGlass => 'macOS glass';

  @override
  String get themeBackgroundGlassHint =>
      'Applies to the entire app and Quick Add. macOS controls the blur; the slider adjusts the palette tint.';

  @override
  String get themeBackgroundGlassUnavailable =>
      'Available in the macOS app. A solid background is used on this platform.';

  @override
  String get themeBackgroundTitle => 'Background image';

  @override
  String get themeBackgroundMainOnly => 'Main area only';

  @override
  String get themeBackgroundWholeApp => 'Entire app';

  @override
  String get themeBackgroundSeparate => 'Separate backgrounds';

  @override
  String get themeBackgroundMain => 'Main area';

  @override
  String get themeBackgroundSidebar => 'Sidebar';

  @override
  String get themeBackgroundQuickAdd => 'Quick Add';

  @override
  String get themeBackgroundChoose => 'Choose photo';

  @override
  String get themeBackgroundReplace => 'Replace photo';

  @override
  String get themeBackgroundRemove => 'Remove photo';

  @override
  String get themeBackgroundDim => 'Dimming';

  @override
  String get themeBackgroundBlur => 'Blur';

  @override
  String get themeBackgroundEmpty => 'No photo';

  @override
  String get themeBackgroundImageError =>
      'Could not open this image. Choose another photo.';

  @override
  String get themeBackgroundTooLarge => 'Choose an image no larger than 50 MB.';

  @override
  String get themeBackgroundLoading => 'Preparing image…';

  @override
  String get settingsTaskListStyle => 'Task row style';

  @override
  String get settingsTaskListStyleDescription =>
      'Choose the new layout or keep the familiar classic rows.';

  @override
  String get settingsTaskListModern => 'Modern';

  @override
  String get settingsTaskListClassic => 'Classic';

  @override
  String get settingsTaskRowSpacing => 'Task spacing';

  @override
  String get settingsTaskRowSpacingCompact => 'Compact';

  @override
  String get settingsTaskRowSpacingComfortable => 'Comfortable';

  @override
  String get settingsTaskRowSpacingSpacious => 'Spacious';

  @override
  String get settingsSaveError =>
      'Could not save the setting. Please try again.';

  @override
  String get focusCompletionCompleteAndNext => 'Complete and start next';

  @override
  String get focusCompletionStartNext => 'Start next task';

  @override
  String get focusCompletionRetry => 'Retry';

  @override
  String get searchAllProjects => 'All projects';

  @override
  String get searchStatusOpen => 'Open';

  @override
  String get searchStatusCompleted => 'Completed';

  @override
  String get searchStatusAll => 'All statuses';

  @override
  String get searchClearFilters => 'Clear filters';

  @override
  String get searchEmptyDescription =>
      'Find a task by its title or description, then narrow it by project or status.';

  @override
  String get searchNoMatchesDescription =>
      'Try a different phrase or clear filters. You can also turn this text into a new task.';

  @override
  String get searchCreateTask => 'Create task from text';

  @override
  String get taskListLoadError => 'Could not load tasks. Please try again.';

  @override
  String get inboxEmptyTitle => 'Your inbox is clear';

  @override
  String get inboxEmptyDescription =>
      'Capture an idea here and decide when to work on it later.';

  @override
  String get todayEmptyTitle => 'Nothing scheduled for today';

  @override
  String get todayEmptyDescription =>
      'Add a task to give today a starting point.';

  @override
  String get todayEmptyCompletedTitle => 'Today’s list is clear';

  @override
  String get todayEmptyCompletedDescription =>
      'Your completed tasks are saved below. Add another task when you are ready.';

  @override
  String get projectEmptyTitle => 'No tasks in this project yet';

  @override
  String get projectEmptyDescription =>
      'Add the first step toward your project’s goal.';

  @override
  String get commandSearchPlaceholder => 'Search tasks, projects, and actions';

  @override
  String get commandSearchTasks => 'Tasks';

  @override
  String get commandSearchActions => 'Actions';

  @override
  String get commandSearchDictateTask => 'Dictate task';

  @override
  String get commandSearchAllResults => 'See all results';

  @override
  String get commandSearchEnablePomo => 'Enable Pomo';

  @override
  String get commandSearchDisablePomo => 'Disable Pomo';

  @override
  String get commandSearchHint => '↑ ↓ Navigate · Enter Open · Esc Close';

  @override
  String get commandSearchNoMatches => 'No matching tasks or projects.';

  @override
  String get overdueTitle => 'Overdue';

  @override
  String overdueTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count overdue tasks',
      one: '$count overdue task',
    );
    return '$_temp0';
  }

  @override
  String get overdueReview => 'Review';

  @override
  String get overdueEmpty => 'No overdue tasks';

  @override
  String get taskFocusSwitchTitle => 'Switch Focus?';

  @override
  String taskFocusSwitchMessage(String task) {
    return 'The current session will stop. Start Focus on “$task”?';
  }

  @override
  String get taskFocusSwitchConfirm => 'Switch';

  @override
  String get labelIcon => 'Label icon';

  @override
  String get labelUpdateFailed => 'Could not update label. Try again.';

  @override
  String get labelNotFound => 'Label not found';

  @override
  String get labelTasksSubtitle => 'Tasks with this label from all projects';

  @override
  String labelIconOption(String icon) {
    String _temp0 = intl.Intl.selectLogic(icon, {
      'tag': 'Tag',
      'bookmark': 'Bookmark',
      'flag': 'Flag',
      'bolt': 'Bolt',
      'lightbulb': 'Light bulb',
      'clock': 'Clock',
      'bell': 'Bell',
      'pin': 'Pin',
      'phone': 'Phone',
      'mail': 'Mail',
      'link': 'Link',
      'wrench': 'Wrench',
      'other': 'Tag',
    });
    return '$_temp0';
  }

  @override
  String get addSubproject => 'Create subproject';

  @override
  String get moveProject => 'Move project';

  @override
  String get projectTopLevel => 'Top level';

  @override
  String get projectMoveUp => 'Move up';

  @override
  String get projectMoveDown => 'Move down';

  @override
  String projectParentName(String name) {
    return 'Parent project: $name';
  }

  @override
  String deleteProjectWithChildrenConfirmation(String name) {
    return 'Delete \"$name\"? Its subprojects will move up one level. Only tasks in this project will move to Inbox.';
  }

  @override
  String get accountNickname => 'Nickname';

  @override
  String get accountChangeNickname => 'Change nickname';

  @override
  String get accountNicknameSaveError =>
      'Could not save your nickname. Please try again.';

  @override
  String get notificationTaskStarting => 'Task starting';

  @override
  String get notificationReturnTitle => 'Pomo misses you';

  @override
  String get notificationReturnBody =>
      'If you have the energy, finish one small task.';

  @override
  String get notificationReturnTitle2 => 'Pomo checking in';

  @override
  String get notificationReturnBody2 =>
      'Choose the easiest item on your list — one is enough.';

  @override
  String get notificationReturnTitle3 => 'Pomo is here';

  @override
  String get notificationReturnBody3 =>
      'You can start with a task you can finish today.';

  @override
  String get notificationReturnTitle4 => 'An evening with Pomo';

  @override
  String get notificationReturnBody4 =>
      'One finished task is already a good step.';

  @override
  String get notificationReturnTitle5 => 'A reminder from Pomo';

  @override
  String get notificationReturnBody5 =>
      'Check your list and pick one manageable thing for tonight.';

  @override
  String get notificationFocusChannel => 'Focus';

  @override
  String get notificationFocusDescription =>
      'Focus interval completion notifications';

  @override
  String get notificationReturnChannel => 'Return reminders';

  @override
  String get notificationReturnDescription =>
      'Gentle reminders to return to Pomodoist';

  @override
  String get notificationTaskChannel => 'Task start';

  @override
  String get notificationTaskDescription => 'Task start notifications';

  @override
  String get notificationOpenApp => 'Open Pomodoist';

  @override
  String get notificationFocusCompleted => 'Focus interval completed';

  @override
  String get notificationLongBreakCompleted => 'Long break completed';

  @override
  String get notificationBreakCompleted => 'Break completed';

  @override
  String get updateTitle => 'Pomodoist update';

  @override
  String get updateAction => 'Update';

  @override
  String get updateCheck => 'Check for updates';

  @override
  String get updateSettings => 'Updates';

  @override
  String get updateReceiveRc => 'Receive release candidates (RC)';

  @override
  String get updateStableChannel => 'Channel: stable releases';

  @override
  String get updateRcChannel => 'Channel: stable releases and RC';

  @override
  String get updateRcHelp =>
      'RC releases may contain bugs. Alpha and beta versions are excluded.';

  @override
  String get updateRestart =>
      'The app will restart. Your data will be preserved.';

  @override
  String get updateNotes => 'Release notes';

  @override
  String get updateOwnerManaged =>
      'This build is updated by its owner to preserve its server configuration. Ask them for the latest version.';

  @override
  String get updateUnsupported =>
      'Automatic updates are available in the official Linux AppImage. Use your package manager for other builds.';

  @override
  String updateVersion(String value) {
    return 'Version $value';
  }

  @override
  String get updatePhaseIdle => 'You can check at any time.';

  @override
  String get updatePhaseChecking => 'Checking releases…';

  @override
  String get updatePhaseAvailable => 'A new version is available';

  @override
  String get updatePhaseDownloading => 'Downloading update…';

  @override
  String get updatePhaseVerifying => 'Verifying integrity…';

  @override
  String get updatePhaseInstalling => 'Preparing installation and restart…';

  @override
  String get updatePhaseUpToDate => 'You have the latest compatible version.';

  @override
  String get updatePhaseFailed => 'The update could not be completed';

  @override
  String achievementFocusSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Complete $count work focuses',
      one: 'Complete 1 work focus',
    );
    return '$_temp0';
  }

  @override
  String achievementTaskSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Complete $count tasks',
      one: 'Complete 1 task',
    );
    return '$_temp0';
  }

  @override
  String get achievementDayNotWastedSubtitle =>
      'Finish a focus and a task in one day';

  @override
  String get achievementFocusPlusCheckSubtitle =>
      'Finish 3 focuses and 3 tasks in one day';

  @override
  String get achievementNoFussSubtitle =>
      'Finish 5 focuses in a day without stops';

  @override
  String get achievementCleanEntrySubtitle =>
      'Complete a task after its linked focus';

  @override
  String get achievementTomatoClosedSubtitle =>
      'Complete a task on the day of its work focus';

  @override
  String achievementTitle(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'focus_1': 'First tomato',
      'focus_5': 'Warm-up',
      'focus_10': 'Focus caught',
      'focus_25': 'Tomato shift',
      'focus_50': 'Mode on',
      'focus_100': 'Red belt',
      'focus_250': 'Deep roots',
      'focus_500': 'Timer authority',
      'focus_1000': 'Thousandth tomato',
      'focus_5000': 'Focus farmer',
      'focus_10000': 'Attention plantation',
      'focus_50000': 'Tomato empire',
      'focus_100000': 'Red supermind',
      'focus_1000000': 'Tomato singularity',
      'task_1': 'First check',
      'task_5': 'The list flinched',
      'task_10': 'Happy checkbox',
      'task_25': 'Clearing the pile',
      'task_50': 'Checkmark master',
      'task_100': 'Tail closer',
      'task_250': 'List under control',
      'task_500': 'Office knockout',
      'task_1000': 'Thousand checks',
      'task_5000': 'Victory archivist',
      'task_10000': 'Checkbox machine',
      'task_50000': 'Bureau of closed questions',
      'task_100000': 'List ruler',
      'task_1000000': 'Final check',
      'combo_day_not_wasted': 'Day not wasted',
      'combo_focus_plus_check': 'Focus + check',
      'combo_no_fuss': 'No fuss',
      'combo_clean_entry': 'Clean entry',
      'combo_tomato_closed_question': 'Tomato closed it',
      'other': 'Achievement',
    });
    return '$_temp0';
  }

  @override
  String get focusPresetDeepWork => 'Deep Work';

  @override
  String get focusPresetShortSprint => 'Short Sprint';

  @override
  String csvImportIssueRow(int row, String message) {
    return 'Row $row: $message';
  }

  @override
  String csvImportIssueMessage(String code, String value) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'fileTooLarge': 'CSV file exceeds 16 MiB.',
      'invalidUtf8': 'CSV must be valid UTF-8.',
      'missingHeader': 'CSV header is missing.',
      'malformed': 'Malformed CSV.',
      'unknownHeader': 'Unknown header \"$value\".',
      'duplicateHeader': 'Duplicate header \"$value\".',
      'contentHeaderRequired': 'content header is required.',
      'tooManyTasks': 'CSV cannot contain more than 1000 tasks.',
      'tooManyFields': 'Row has more fields than the header.',
      'contentRequired': 'content is required.',
      'invalidPriority': 'priority must be an integer from 1 to 4.',
      'invalidDate': '$value must use YYYY-MM-DD.',
      'mixedSchedule': 'Due date cannot be combined with a timed schedule.',
      'timedFieldsRequired':
          'A timed schedule requires start_at, end_at and time_zone.',
      'invalidTimestamp': '$value must be RFC3339 with an explicit UTC offset.',
      'invalidTimeZone': 'time_zone must be a valid IANA name.',
      'endBeforeStart': 'end_at must be after start_at.',
      'invalidWeekdays':
          'recurrence_weekdays — Use week with unique days from 1 to 7 separated by |.',
      'invalidRecurrence': 'recurrence must be day, week or month.',
      'invalidInteger': '$value must be an integer from 1 to 999.',
      'intervalWithoutRecurrence': 'recurrence_interval requires recurrence.',
      'recurrenceWithoutSchedule': 'recurrence requires a schedule.',
      'doneTask': 'Done tasks cannot be imported.',
      'invalidKey': '$value has an invalid format.',
      'empty': 'CSV contains no tasks.',
      'duplicateKey': 'Duplicate key \"$value\".',
      'parentCycle': 'parent_key references form a cycle.',
      'missingParent': 'parent_key \"$value\" does not exist.',
      'childProject': 'A child task must use the same project as its parent.',
      'other': 'The file could not be imported.',
    });
    return '$_temp0';
  }

  @override
  String billingOfferDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String billingOfferMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String billingOfferYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String billingTrialFree(String duration) {
    return 'Free for $duration';
  }

  @override
  String billingTrialRenewal(String price) {
    return 'Then $price. Renews automatically unless cancelled.';
  }

  @override
  String get billingReturnBadge => 'Return to Pro';

  @override
  String billingReturnSubtitle(String duration, String price) {
    return 'For $duration, then $price. Renews automatically unless cancelled.';
  }

  @override
  String billingReturnPending(String date) {
    return 'Your discount is reserved until $date. If the purchase was cancelled, you can retry after that time.';
  }

  @override
  String get billingReturnFailed =>
      'Could not verify your return offer. Retry to check the discount.';

  @override
  String get billingTryFree => 'Try free';

  @override
  String get collaborationShareProject => 'Share project';

  @override
  String get collaborationShareIntro =>
      'Invite people to work on this project together. Members can edit, observers can view.';

  @override
  String get collaborationShareStart => 'Share';

  @override
  String get collaborationShareInProgress =>
      'Sharing… syncing your latest changes';

  @override
  String get collaborationMembers => 'Members';

  @override
  String get collaborationPendingInvitations => 'Pending invitations';

  @override
  String get collaborationRevoke => 'Revoke';

  @override
  String get collaborationPublicLink => 'Public link';

  @override
  String get collaborationPublicLinkHint =>
      'Anyone with the link can view this project';

  @override
  String get collaborationCopyLink => 'Copy link';

  @override
  String get collaborationLeaveProject => 'Leave project';

  @override
  String get collaborationDeleteSharedProject => 'Delete for everyone';

  @override
  String get collaborationMakePrivate => 'Make private';

  @override
  String get collaborationOwner => 'Owner';

  @override
  String get collaborationTransferOwnership => 'Transfer ownership';

  @override
  String get collaborationRemoveMember => 'Remove member';

  @override
  String get collaborationEmail => 'Email';

  @override
  String get collaborationInvite => 'Invite';

  @override
  String get collaborationProjectShared => 'Project shared';

  @override
  String get collaborationInviteEmailFailed =>
      'Invitation saved, but the email could not be sent';

  @override
  String collaborationInviteSent(String email) {
    return 'Invitation sent to $email';
  }

  @override
  String get collaborationInvitationRevoked => 'Invitation revoked';

  @override
  String get collaborationRoleUpdated => 'Role updated';

  @override
  String collaborationRemoveConfirm(String name) {
    return 'Remove $name from this project?';
  }

  @override
  String get collaborationMemberRemoved => 'Member removed';

  @override
  String collaborationTransferConfirm(String name) {
    return 'Make $name the owner of this project?';
  }

  @override
  String get collaborationOwnershipTransferred => 'Ownership transferred';

  @override
  String get collaborationLeaveConfirm => 'Leave this shared project?';

  @override
  String get collaborationLeftProject => 'You left the project';

  @override
  String get collaborationDeleteSharedConfirm =>
      'Delete this shared project for all members? This cannot be undone.';

  @override
  String get collaborationSharedProjectDeleted => 'Shared project deleted';

  @override
  String get collaborationMakePrivateConfirm => 'Stop sharing this project?';

  @override
  String get collaborationMakePrivateDescription =>
      'The project and its content return to your personal account. Other participants lose access immediately.';

  @override
  String get collaborationProjectMadePrivate => 'Project is private again';

  @override
  String get collaborationLinkCopied => 'Link copied';

  @override
  String get collaborationRoleAdministrator => 'Administrator';

  @override
  String get collaborationRoleMember => 'Member';

  @override
  String get collaborationRoleObserver => 'Observer';

  @override
  String get collaborationForbidden => 'You don\'t have permission to do that';

  @override
  String get collaborationSignedOut => 'Sign in to use shared projects';

  @override
  String get collaborationUnavailable =>
      'Shared projects are unavailable right now';

  @override
  String get collaborationError => 'Something went wrong. Try again';

  @override
  String get collaborationSyncPending =>
      'Finish synchronizing this project before sharing';

  @override
  String get collaborationMemberFallback => 'Member';

  @override
  String get collaborationInboxTitle => 'Shared projects & invitations';

  @override
  String get collaborationInboxSubtitle =>
      'Accept invitations and review shared project activity';

  @override
  String get collaborationInvitations => 'Invitations';

  @override
  String get collaborationNoInvitations => 'No pending invitations';

  @override
  String get collaborationAccept => 'Accept';

  @override
  String get collaborationNotifications => 'Notifications';

  @override
  String get collaborationMarkAllRead => 'Mark all as read';

  @override
  String get collaborationNoNotifications => 'No notifications';

  @override
  String get collaborationNotificationInvitation =>
      'Invitation to a shared project';

  @override
  String get collaborationNotificationDiscussion =>
      'New comment in a shared project';

  @override
  String get collaborationNotificationAssignment => 'You were assigned a task';

  @override
  String get collaborationNotificationGeneric => 'Shared project activity';

  @override
  String get collaborationInvitationAccepted => 'Invitation accepted';

  @override
  String get collaborationAssignees => 'Assignees';

  @override
  String get collaborationEditAssignees => 'Edit assignees';

  @override
  String get collaborationNoAssignees => 'No assignees';

  @override
  String get collaborationComments => 'Comments';

  @override
  String get collaborationCommentHint => 'Write a comment';

  @override
  String get collaborationCommentSend => 'Send';

  @override
  String get collaborationCommentDelete => 'Delete comment';

  @override
  String get collaborationSharedBadge => 'Shared project';

  @override
  String get collaborationJoinTitle => 'Project invitation';

  @override
  String get collaborationJoinDescription =>
      'You have been invited to join a shared project. Accept the invitation to add it to your projects.';

  @override
  String get collaborationJoinRole => 'Your role';

  @override
  String get collaborationJoinAccept => 'Accept invitation';

  @override
  String get collaborationJoinOpenProject => 'Open project';

  @override
  String get collaborationJoinInvalid => 'This invitation link is not valid';

  @override
  String get collaborationJoinUnavailable =>
      'This invitation is no longer available for your account';

  @override
  String get collaborationPublicNotice =>
      'Read-only view shared by a Pomodoist member';

  @override
  String get collaborationPublicUnavailable =>
      'This shared link is no longer available';

  @override
  String get collaborationPublicEmpty => 'Nothing has been shared yet';

  @override
  String get collaborationPublicOpen => 'Open Pomodoist';

  @override
  String get collaborationPublicTasks => 'Tasks';

  @override
  String get projectInfoTitle => 'About project';

  @override
  String get projectInfoPersonal => 'Personal project';

  @override
  String get projectInfoYou => 'You';

  @override
  String get focusSessionDisplay => 'Session display';

  @override
  String get focusSessionCompact => 'Compact';

  @override
  String get focusSessionIcons => 'Icons';

  @override
  String focusNextInterval(String phase, String duration) {
    return 'Next: $phase · $duration';
  }

  @override
  String get bottomNavigationEditingTitle => 'Panel edit mode';

  @override
  String get bottomNavigationEditingHelp =>
      'Drag the icons below or use the arrows. Tap an icon to replace it.';

  @override
  String get bottomNavigationReplace => 'Replace with';

  @override
  String get bottomNavigationEditHint => 'Hold to customize the bottom panel.';

  @override
  String get settingsBottomNavigation => 'Bottom navigation';

  @override
  String get settingsBottomNavigationDescription =>
      'Choose up to five sections, their order, and the navigation style. Saved on this device.';

  @override
  String get settingsBottomNavigationSoft => 'Soft accent';

  @override
  String get settingsBottomNavigationLabels => 'With labels';

  @override
  String get settingsBottomNavigationPreview => 'Preview';

  @override
  String get settingsBottomNavigationEmpty =>
      'The bottom panel is hidden. All sections and these settings remain available from the top menu.';

  @override
  String settingsBottomNavigationCount(int count, int max) {
    return '$count of $max sections';
  }

  @override
  String get settingsBottomNavigationEarlier => 'Move earlier';

  @override
  String get settingsBottomNavigationLater => 'Move later';

  @override
  String get settingsBottomNavigationAdd => 'Add a section';

  @override
  String get settingsBottomNavigationClear => 'Remove all';

  @override
  String get settingsBottomNavigationDefaults => 'Use defaults';

  @override
  String get settingsBottomNavigationLoadError =>
      'Could not load navigation settings. Please try again.';

  @override
  String get settingsBottomNavigationEdit => 'Customize';

  @override
  String get settingsBottomNavigationRemove => 'Remove';

  @override
  String get editLabel => 'Edit label';

  @override
  String get labelNameTaken => 'A label with this name already exists';

  @override
  String get labelBulkAdd => 'Add to tasks';

  @override
  String get labelBulkRemove => 'Remove from tasks';

  @override
  String get labelColor => 'Label color';

  @override
  String get taskParentUnavailable => 'Subtask · parent unavailable';

  @override
  String get taskExpandSubtasks => 'Expand subtasks';

  @override
  String get taskCollapseSubtasks => 'Collapse subtasks';

  @override
  String taskAllSubtasksProgress(int completed, int total) {
    return 'All descendants: $completed of $total complete';
  }

  @override
  String get taskOpenParent => 'Open parent task';

  @override
  String get taskOpenFullBranch => 'Open all subtasks';

  @override
  String taskParentPath(String path) {
    return 'Part of: $path';
  }

  @override
  String get projectViewList => 'List';

  @override
  String get projectViewMap => 'Map';

  @override
  String get projectShowCompleted => 'Show completed';

  @override
  String get projectExpandBranch => 'Expand branch';

  @override
  String get projectCollapseBranch => 'Collapse branch';

  @override
  String get projectPlaceInside => 'Move inside';

  @override
  String get projectPlaceBefore => 'Move before';

  @override
  String get projectPlaceAfter => 'Move after';

  @override
  String get projectCatalogSearch => 'Search projects and tasks';

  @override
  String get settingsTaskBranchStyle => 'Subtask appearance';

  @override
  String get settingsTaskBranchConnected => 'Connecting lines';

  @override
  String get settingsTaskBranchGrouped => 'Grouped branch';

  @override
  String get onboardingTasksTitle => 'Your list. Your rhythm.';

  @override
  String get onboardingTasksSubtitle =>
      'Choose the look and spacing of your tasks.';

  @override
  String get onboardingThemeTitle => 'What color is your day?';

  @override
  String get onboardingThemeSubtitle =>
      'Choose a palette you enjoy working in.';

  @override
  String get onboardingModernDescription => 'Emphasized titles';

  @override
  String get onboardingClassicDescription => 'Understated rows';

  @override
  String get onboardingAppearanceHint =>
      'You can change all of this later in Settings.';

  @override
  String get onboardingClassicThemeDescription => 'The familiar red accent';

  @override
  String get onboardingOceanDescription => 'Cool blue';

  @override
  String get onboardingForestDescription => 'Calm green';

  @override
  String get onboardingSepiaDescription => 'Warm paper';

  @override
  String get onboardingGraphiteDescription => 'Just the essentials';

  @override
  String get onboardingThemeHint =>
      'You can create your own palette and background later in Settings.';

  @override
  String get onboardingPreviewSubtask => 'Write down your first ideas';

  @override
  String get learningTourInvitationTitle =>
      'Take a quick look around Pomodoist?';

  @override
  String get learningTourInvitationBody =>
      'See how to add tasks, use Focus, and organize projects. About a minute.';

  @override
  String get learningTourStart => 'Start';

  @override
  String get learningTourLater => 'Later';

  @override
  String get learningTourClose => 'Close tour';

  @override
  String get learningTourSettings => 'Take the app tour';

  @override
  String get learningTourAddTask =>
      'Tap Add task to see where new tasks begin. You do not need to save a test task.';

  @override
  String get learningTourFocusNavigation =>
      'Open Focus to see where a work session starts.';

  @override
  String get learningTourFocusReady =>
      'Choose a task and work in intervals. You do not need to start the timer now.';

  @override
  String get learningTourProjectsNavigation =>
      'Open Projects to see where related tasks belong.';

  @override
  String get learningTourProjectsReady =>
      'Projects keep tasks for one goal together.';

  @override
  String get learningTourSkipStep => 'Skip step';

  @override
  String get learningTourOpenAddTask => 'Open Add task';

  @override
  String get learningTourOpenFocus => 'Open Focus';

  @override
  String get learningTourOpenProjects => 'Open Projects';

  @override
  String get filesTitle => 'Files';

  @override
  String get filesAdd => 'Add file';

  @override
  String get filesEmpty => 'No files yet';

  @override
  String get filesSearch => 'Search files';

  @override
  String get filesList => 'List';

  @override
  String get filesGallery => 'Gallery';

  @override
  String get filesAllTogether => 'All together';

  @override
  String get filesByTask => 'By tasks';

  @override
  String get filesProjectGroup => 'Project files';

  @override
  String get filesAllTypes => 'All types';

  @override
  String get filesImages => 'Images';

  @override
  String get filesDocuments => 'Documents';

  @override
  String get filesOther => 'Other files';

  @override
  String get filesDownload => 'Download';

  @override
  String get filesDelete => 'Delete file';

  @override
  String get filesDeleteConfirm => 'Permanently delete this file?';

  @override
  String get filesUploadFailed => 'Upload failed. Try again.';

  @override
  String get filesRetry => 'Retry';

  @override
  String get filesProRequired => 'Uploading files requires Pro.';

  @override
  String get filesReadOnly => 'You have read-only access.';

  @override
  String get filesUnavailable =>
      'File storage is unavailable. Check your connection and try again.';

  @override
  String get filesSignIn => 'Sign in to access files.';

  @override
  String get filesTooLarge => 'Files must be 20 MB or smaller.';

  @override
  String get filesQuotaExceeded =>
      'Your file upload allowance has been reached.';

  @override
  String get filesDeleteProjectWarning =>
      'Files attached directly to this project will be permanently deleted.';

  @override
  String get filesUpload => 'Uploading';

  @override
  String get filesFinish => 'Finishing upload';

  @override
  String get filesLoadError => 'Could not load files.';

  @override
  String get filesPreview => 'Preview';

  @override
  String get settingsTaskCard => 'Task card';

  @override
  String get settingsTaskCardTabs => 'Tabs';

  @override
  String get settingsTaskCardDescriptionFirst => 'Description first';

  @override
  String get taskDetailsTab => 'Details';

  @override
  String get taskDiscussionTab => 'Discussion';

  @override
  String get taskProperties => 'Properties';

  @override
  String get filesGrouping => 'Grouping';

  @override
  String get taskDescriptionHint => 'Add a description';

  @override
  String get projectMapExpand => 'Expand map to full screen';

  @override
  String get projectMapCollapse => 'Exit full-screen map';

  @override
  String get navHabits => 'Habits';

  @override
  String get habitsSubtitle => 'Small steps, every day';

  @override
  String get habitHistory => 'Last 5 days';

  @override
  String get habitNotScheduled => 'Not scheduled';

  @override
  String get habitsCompletedLabel => 'Habits completed';

  @override
  String get habitNew => 'New habit';

  @override
  String get habitEdit => 'Edit habit';

  @override
  String get habitsActive => 'Active';

  @override
  String get habitsFinished => 'Finished';

  @override
  String get habitsEmpty => 'Your habits start here. Add your first habit.';

  @override
  String get habitsFinishedEmpty => 'No finished habits yet.';

  @override
  String get habitsFuture => 'Future days are view only.';

  @override
  String get habitName => 'Habit name';

  @override
  String get habitDaily => 'Every day';

  @override
  String get habitWeekdays => 'Selected weekdays';

  @override
  String get habitFrequency => 'Schedule';

  @override
  String get habitTarget => 'Times per day';

  @override
  String get habitStart => 'Start date';

  @override
  String get habitEnd => 'End date';

  @override
  String get habitForever => 'Forever';

  @override
  String get habitCustom => 'Choose date';

  @override
  String get habitProject => 'Project';

  @override
  String get habitNoProject => 'No project';

  @override
  String get habitReminder => 'Reminder';

  @override
  String get habitReminderTime => 'Reminder time';

  @override
  String get habitReminderDenied =>
      'Notifications are disabled. Allow them in system settings.';

  @override
  String get habitReminderUnavailable =>
      'Background reminders are unavailable on this platform.';

  @override
  String get habitReminderFailed => 'Could not update reminders. Try again.';

  @override
  String get habitDeleteConfirm => 'Delete this habit and its history?';

  @override
  String get habitLoadError => 'Could not load habits.';

  @override
  String get habitSaveError =>
      'Could not save changes. Check the fields and try again.';

  @override
  String get habitAddCheckIn => 'Add one completion';

  @override
  String get habitUndoCheckIn => 'Undo last completion';

  @override
  String get habitPreviousWeek => 'Previous week';

  @override
  String get habitNextWeek => 'Next week';

  @override
  String get notificationHabitChannel => 'Habits';

  @override
  String get notificationHabitDescription => 'Reminders for unfinished habits';

  @override
  String get notificationHabitTitle => 'Time for your habit';

  @override
  String habitsSummary(int completed, int planned) {
    return '$completed of $planned habits completed';
  }

  @override
  String habitDurationDays(int days) {
    return '$days days';
  }

  @override
  String get settingsAppearancePreview => 'Preview';

  @override
  String get settingsPreviewProject => 'Personal';

  @override
  String get settingsPreviewLongTask =>
      'Prepare materials and plan the next steps';

  @override
  String get settingsPreviewCompletedTask => 'Review notes';

  @override
  String get habitsRemaining => 'Remaining';

  @override
  String get habitsDone => 'Done';

  @override
  String get habitsPlanned => 'Planned';

  @override
  String get habitDayPeriod => 'Part of day';

  @override
  String get habitPeriodAutomatic => 'Automatic';

  @override
  String get habitPeriodAnytime => 'Throughout the day';

  @override
  String get habitPeriodNight => 'Night';

  @override
  String get habitPeriodMultipleReason =>
      'The goal has multiple repetitions across the day.';

  @override
  String get habitPeriodNoTimeReason => 'No reminder time is set.';

  @override
  String get habitPeriodReminderReason => 'Based on the reminder time.';

  @override
  String habitPeriodExplanation(String period, String reason) {
    return '$period: $reason';
  }

  @override
  String get habitPeriodCustom => 'By parts of day';

  @override
  String get habitPeriodTargetsHint =>
      'Choose one or more parts of day and set a goal for each. Daily total: 1–99.';

  @override
  String get accountAvatar => 'Avatar';

  @override
  String get accountChangeAvatar => 'Change avatar';

  @override
  String get accountAvatarInput => 'Enter or paste an emoji';

  @override
  String get accountAvatarHint =>
      'Choose an emoji below or paste one from your keyboard.';

  @override
  String get accountAvatarInvalid => 'Enter one emoji.';

  @override
  String get accountAvatarSaveError =>
      'Could not save your avatar. Please try again.';

  @override
  String get accountAvatarReset => 'Reset avatar';

  @override
  String get accountAvatarSkinTone => 'Skin tone';

  @override
  String get accountAvatarSmileys => 'Smileys and people';

  @override
  String get accountAvatarAnimals => 'Animals and nature';

  @override
  String get accountAvatarFood => 'Food and drink';

  @override
  String get accountAvatarActivities => 'Activities';

  @override
  String get accountAvatarTravel => 'Travel and places';

  @override
  String get accountAvatarObjects => 'Objects';

  @override
  String get accountAvatarSymbols => 'Symbols';

  @override
  String get accountAvatarFlags => 'Flags';

  @override
  String get reportsPlanEstimates =>
      'Estimates for open tasks due today or earlier';

  @override
  String get reportsDayInProgress => 'Today is still in progress';

  @override
  String get reportsFocusStats => 'Focus statistics';

  @override
  String get reportsYear => 'Year';

  @override
  String get reportsDailyAverage => 'Daily average';

  @override
  String get reportsWeekMap => 'Week map';

  @override
  String get reportsHourHint => 'Average focus time by starting hour';

  @override
  String get reportsTwoHourHint =>
      'Average focus time by two-hour start window';

  @override
  String get reportsPeak => 'Peak';

  @override
  String get reportsHours => 'By hour';

  @override
  String get reportsDays => 'By day';

  @override
  String get reportsWeeks => 'By week';

  @override
  String get reportsMonths => 'By month';

  @override
  String get reportsSessions => 'Sessions';

  @override
  String get reportsFilterProject => 'Filter by project';

  @override
  String get reportsTimeByProject => 'Where your time went';

  @override
  String get reportsNoProject => 'No project';

  @override
  String get reportsNoTask => 'No linked task';

  @override
  String reportsUnavailableName(String name) {
    return '$name (unavailable)';
  }

  @override
  String get reportsUnknownProject => 'Unavailable project';

  @override
  String get reportsUnknownTask => 'Unavailable task';

  @override
  String get reportsNoProjectFocus =>
      'No completed focus sessions in this period';

  @override
  String reportsProjectShare(String percent) {
    return '$percent% of focus time';
  }

  @override
  String get habitIcon => 'Habit icon';

  @override
  String get habitIconEmoji => 'Emoji';

  @override
  String get habitIconIcons => 'Icons';

  @override
  String get habitIconReset => 'Reset icon';

  @override
  String habitIconOption(String icon) {
    String _temp0 = intl.Intl.selectLogic(icon, {
      'bookOpen': 'Reading',
      'dumbbell': 'Exercise',
      'footprints': 'Walking',
      'glassWater': 'Water',
      'moon': 'Sleep',
      'sun': 'Sun',
      'heart': 'Health',
      'brain': 'Learning',
      'apple': 'Nutrition',
      'coffee': 'Coffee',
      'music': 'Music',
      'pencil': 'Writing',
      'code': 'Coding',
      'leaf': 'Nature',
      'target': 'Goal',
      'bike': 'Cycling',
      'other': 'Habit icon',
    });
    return '$_temp0';
  }

  @override
  String get settingsSynchronization => 'Synchronization';

  @override
  String get settingsRestartSync => 'Restart synchronization';

  @override
  String get settingsSyncRunning => 'Checking and syncing your data…';

  @override
  String get settingsSyncComplete => 'Synchronization completed.';

  @override
  String get settingsSyncPending =>
      'Some changes are still pending or need recovery.';

  @override
  String get settingsSyncFailed =>
      'Synchronization is incomplete. We will retry automatically.';

  @override
  String syncUnresolvedChanges(int rejected, int repair) {
    return 'Rejected: $rejected. Awaiting recovery: $repair.';
  }

  @override
  String get externalCalendars => 'External calendars';

  @override
  String get externalCalendarHint =>
      'Show events in Calendar. Read-only, on this device only.';

  @override
  String get externalCalendarWeb =>
      'Read-only for this tab. The server must allow browser access (CORS).';

  @override
  String get externalName => 'Calendar name';

  @override
  String get externalUsername => 'Username';

  @override
  String get externalPassword => 'App password';

  @override
  String get externalDeviceError =>
      'Check calendar permission and available Android calendars.';

  @override
  String get externalReadError =>
      'Could not read the calendar. Check the direct HTTPS link, credentials and access.';

  @override
  String get externalEvent => 'Untitled event';

  @override
  String get outlookCalendarTitle => 'Outlook Calendar';

  @override
  String get calendarDisconnectedSubtitle =>
      'Connect an account to sync scheduled tasks.';

  @override
  String calendarFailed(String message) {
    return 'Calendar error: $message';
  }

  @override
  String get calendarAuthRequired =>
      'Reconnect this calendar to continue syncing.';

  @override
  String get calendarRateLimited =>
      'Calendar request limit reached. Wait a few minutes before syncing again.';

  @override
  String get calendarSyncFailed => 'Calendar sync failed. Try again later.';

  @override
  String get calendarUnsupportedEvent =>
      'Some linked events are recurring or were moved. Resolve them in the calendar to resume syncing.';

  @override
  String get settingsFocusSoundTitle => 'Focus sounds';

  @override
  String get settingsFocusSoundSubtitle =>
      'Choose the sounds for starting, pausing, resuming, and completing a focus interval.';

  @override
  String get settingsFocusSoundPreview => 'Listen';

  @override
  String get settingsFocusSoundPreviewError =>
      'Could not play the sample. Try again.';

  @override
  String get pomoTitle => 'Pomo companion';

  @override
  String get pomoDescription => 'A little companion for your desktop.';

  @override
  String get pomoFocusOnly => 'Only during Focus';

  @override
  String get pomoQuiet => 'Quiet mode';

  @override
  String get pomoQuietDescription =>
      'Static reactions without background animation.';

  @override
  String get pomoReduceMotion => 'Reduce companion motion';

  @override
  String get pomoShow => 'Show Pomo';

  @override
  String get pomoOpenApp => 'Open application';

  @override
  String get pomoHide => 'Hide Pomo';

  @override
  String get pomoResetPosition => 'Reset position';

  @override
  String get pomoInteract => 'Pomo: react and toggle controls. Drag to move.';

  @override
  String get pomoQuickAdd => 'Add a task';

  @override
  String get pomoError =>
      'Pomo could not finish this action. Try showing Pomo again in Settings.';

  @override
  String get pomoShowTimer => 'Show timer';

  @override
  String get pomoSettings => 'Pomo settings';

  @override
  String get pomoSize => 'Size';

  @override
  String get pomoSizeDecrease => 'Make Pomo smaller';

  @override
  String get pomoSizeIncrease => 'Make Pomo larger';

  @override
  String get pomoSizeReset => 'Reset to 100%';

  @override
  String pomoSizeEffective(int percent) {
    return 'Shown at $percent% to fit this screen';
  }

  @override
  String get appIconTitle => 'App icon';

  @override
  String get appIconPomo => 'Pomo';

  @override
  String get appIconClassic => 'Classic';

  @override
  String get appIconError =>
      'Could not apply or save the app icon. Please try again.';

  @override
  String get appIconMacosHint =>
      'Changes the Dock icon while Pomodoist is running. Finder uses Pomo.';

  @override
  String get appIconDesktopHint =>
      'Changes the app icon and Pomodoist shortcuts. Pinned copies may update later.';

  @override
  String get appIconWebHint =>
      'Changes the browser tab icon. Installed web app icons are managed by your browser.';

  @override
  String get quickAddFocusEstimate => 'Pomodoro estimate';

  @override
  String quickAddEstimatedPomodoros(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pomodoros',
      one: '1 Pomodoro',
    );
    return '$_temp0';
  }

  @override
  String get quickAddDecreaseEstimate => 'Decrease estimate';

  @override
  String get quickAddIncreaseEstimate => 'Increase estimate';

  @override
  String get quickAddEstimateRange => 'Enter a whole number from 1 to 999.';

  @override
  String quickAddEstimateFocusTime(
    String count,
    String workMinutes,
    String totalMinutes,
  ) {
    return '$count × $workMinutes min = $totalMinutes min focus';
  }

  @override
  String get quickAddEstimateAutomatic => 'Based on task duration';

  @override
  String get quickAddClearEstimate => 'Clear estimate';

  @override
  String get pomoLinuxChecking => 'Checking your desktop environment…';

  @override
  String pomoLinuxUnavailable(String environment) {
    return 'Pomo is not yet available in your desktop environment: $environment. Email support@pomodoist.com and include your environment.';
  }

  @override
  String get pomoLinuxWrite => 'Write';

  @override
  String get pomoLinuxCopyDetails => 'Copy environment details';

  @override
  String get pomoLinuxCopied => 'Environment details copied.';

  @override
  String get pomoLinuxMailError =>
      'Could not open your email app. Copy the environment details and email support@pomodoist.com.';

  @override
  String get pomoLinuxDisplayMode => 'Pomo display';

  @override
  String get pomoLinuxFollowUser => 'Follow my screen';

  @override
  String get pomoLinuxPinned => 'Choose a monitor';

  @override
  String get pomoLinuxMonitor => 'Monitor';

  @override
  String get pomoLinuxSelectMonitor => 'Select a monitor';

  @override
  String pomoLinuxMonitorUnavailable(String monitor) {
    return '$monitor (disconnected)';
  }

  @override
  String get pomoLinuxCrossDisplayDrag => 'Allow dragging between monitors';

  @override
  String get pomoLinuxCrossDisplayDragDescription =>
      'Drag Pomo to another monitor without changing its display mode.';

  @override
  String get pomoLinuxCrossDisplayDragPinned =>
      'Pomo stays on the chosen monitor. Your drag preference is kept for automatic mode.';

  @override
  String get pomoLinuxWorkspaceFollow =>
      'On Sway, Pomo follows the active workspace.';

  @override
  String get pomoLinuxFollowUnavailable =>
      'Automatic following is unavailable in this environment. Choose a monitor to keep Pomo on a fixed display.';

  @override
  String get pomoLinuxUnknownEnvironment => 'Unknown desktop environment';

  @override
  String get pomoGnomeInstallDescription =>
      'Pomo needs its GNOME Shell extension to appear on your desktop. Install the bundled extension for your user account.';

  @override
  String get pomoGnomeEnableDescription =>
      'Enable the Pomo extension in GNOME Shell. If user extensions are disabled globally, turn them on in the Extensions app first.';

  @override
  String get pomoGnomeReloginDescription =>
      'The extension is installed. Sign out and sign in again to let GNOME Shell load this version, then check again.';

  @override
  String get pomoGnomeUpdateDescription =>
      'Update the Pomo GNOME Shell extension to use this version of Pomo.';

  @override
  String get pomoGnomeIncompatibleDescription =>
      'This GNOME Shell version is not supported by the bundled Pomo extension.';

  @override
  String get pomoGnomeErrorDescription =>
      'The Pomo GNOME Shell extension could not start. Check its status or copy the environment details for support.';

  @override
  String get pomoGnomePausedDescription =>
      'Pomo is temporarily unavailable in GNOME Shell. It will return when the desktop connection is ready.';

  @override
  String get pomoGnomeInstall => 'Install extension';

  @override
  String get pomoGnomeEnable => 'Enable extension';

  @override
  String get pomoGnomeUpdate => 'Update extension';

  @override
  String get pomoGnomeCheckAgain => 'Check again';

  @override
  String get pomoGnomeXWaylandDescription =>
      'XWayland is unavailable in this GNOME session. Pomo needs XWayland together with its Shell extension. Enable XWayland and restart Pomodoist, then check again.';

  @override
  String get pomoGnomeUserExtensionsDisabledDescription =>
      'GNOME user extensions are turned off for this session. Open the Extensions app and turn on user extensions, then check again. Pomodoist will keep this system setting unchanged.';

  @override
  String get settingsSyncRecoveryTitle => 'Recover local data';

  @override
  String settingsSyncRecoveryBody(int count, String account) {
    return 'Found $count personal records in an older local archive. Confirm that this data belongs to $account before merging it with this account. Newer cloud changes and confirmed deletions will be preserved. The archive will remain as a backup.';
  }

  @override
  String get settingsSyncRecoveryConfirm => 'Recover my data';

  @override
  String get settingsSyncRecoveryFailed =>
      'Local data recovery is incomplete. The archive has been preserved. Try restarting synchronization again.';

  @override
  String get aiQuotaTitle => 'AI usage';

  @override
  String get aiQuotaUnavailable => 'Could not load the AI limit.';

  @override
  String aiQuotaUsage(int used, int limit, int remaining) {
    return '$used of $limit requests used · $remaining remaining';
  }

  @override
  String aiQuotaReset(String date) {
    return 'Resets $date';
  }

  @override
  String get aiQuotaExplanation =>
      'Task analysis and new automatic categories share this monthly limit. Cached categories and manual corrections are free.';

  @override
  String get distractionTitle => 'Distraction blocking';

  @override
  String get distractionDescription =>
      'Choose what to block during Focus. Unknown resources stay allowed until you assign a category.';

  @override
  String get distractionProfile => 'Protection profile';

  @override
  String get distractionBeforeStart =>
      'Profile selection applies to the next Focus. Categories and exceptions can be corrected at any time.';

  @override
  String get distractionNone => 'No blocking profile';

  @override
  String get distractionAddProfile => 'Add profile';

  @override
  String get distractionEditProfile => 'Edit profile';

  @override
  String get distractionProfileName => 'Profile name';

  @override
  String get distractionStrictExit => 'Strict Focus exit';

  @override
  String get distractionStrictDescription =>
      'Used when the selected Focus preset has strict mode enabled.';

  @override
  String get distractionWait60 => 'Wait 60 seconds';

  @override
  String get distractionConfirmImmediately => 'Confirm immediately';

  @override
  String get distractionDiscovery => 'Discover used apps';

  @override
  String get distractionDiscoveryPrivacy =>
      'Only foreground app identities and product names are stored locally. No disk scan, document names or window titles.';

  @override
  String get distractionAttempts => 'Save distraction attempts';

  @override
  String get distractionAttemptsPrivacy =>
      'Optional local events, with repeated attempts combined. Usage time and page content are not recorded.';

  @override
  String get distractionAutomatic => 'Automatic categories';

  @override
  String get distractionAutomaticDescription =>
      'Search determines the category. Manual choices take priority.';

  @override
  String get distractionLocal => 'Local Focus · this computer';

  @override
  String get distractionShared => 'Shared Focus · connected';

  @override
  String get distractionOffline =>
      'Offline · protection ends at the confirmed deadline';

  @override
  String get distractionNativeApplied => 'Application protection applied';

  @override
  String get distractionNativeReady => 'Application protection available';

  @override
  String get distractionNativeUnavailable =>
      'Application protection unavailable';

  @override
  String get distractionChrome => 'Chrome extension';

  @override
  String get distractionPairDescription =>
      'Enable protection in Chrome and pair this desktop using a one-time code. The code expires after two minutes.';

  @override
  String get distractionPair => 'Show pairing code';

  @override
  String distractionPairCode(String code, int port) {
    return 'Code $code · port $port';
  }

  @override
  String get distractionConflict =>
      'A shared Focus is already running on another device. Choose which session to continue.';

  @override
  String get distractionJoinShared => 'Join shared Focus';

  @override
  String get distractionFinishLocal => 'Finish local Focus';

  @override
  String get distractionStopEverywhere => 'End Focus on all devices';

  @override
  String get distractionResources => 'Resources and exceptions';

  @override
  String get distractionAddSite => 'Add site';

  @override
  String get distractionNoResources =>
      'Enable app discovery or add a site. Chrome discovers domains only after you grant permission.';

  @override
  String get distractionCategory => 'Category';

  @override
  String get distractionException => 'Profile exception';

  @override
  String get distractionUseCategory => 'Use category';

  @override
  String get distractionAllow => 'Always allow';

  @override
  String get distractionBlock => 'Always block';

  @override
  String get distractionClassify => 'Find category · Pro';

  @override
  String get distractionAutomaticSource =>
      'Automatic category · manual corrections take priority';

  @override
  String get distractionDetached => 'Protection disabled here';

  @override
  String distractionLastSeen(String date) {
    return 'Last confirmation: $date';
  }

  @override
  String get distractionInvalidDomain =>
      'Enter a public domain, such as youtube.com.';

  @override
  String get distractionOnPause => 'Block during pauses';

  @override
  String get distractionOnShortBreak => 'Block during short breaks';

  @override
  String get distractionOnLongBreak => 'Block during long breaks';

  @override
  String get distractionExitTitle => 'End strict Focus?';

  @override
  String distractionExitCountdown(int seconds) {
    return 'Exit available in $seconds seconds. You can cancel and return to Focus.';
  }

  @override
  String get distractionExitConfirm =>
      'The interval will be interrupted without a completion reward.';

  @override
  String get distractionExitConfirmButton => 'Confirm exit';

  @override
  String get distractionExitCancel => 'Keep focusing';

  @override
  String get distractionSocial => 'Social media';

  @override
  String get distractionMessaging => 'Messaging';

  @override
  String get distractionVideo => 'Video';

  @override
  String get distractionMusic => 'Music';

  @override
  String get distractionGames => 'Games';

  @override
  String get distractionNews => 'News';

  @override
  String get distractionShopping => 'Shopping';

  @override
  String get distractionEducation => 'Education';

  @override
  String get distractionDevelopment => 'Development';

  @override
  String get distractionProductivity => 'Work tools';

  @override
  String get distractionOther => 'Other';

  @override
  String get distractionUnclassified => 'Unclassified';

  @override
  String get distractionConnected => 'Connected';

  @override
  String get distractionDisconnected => 'Disconnected';

  @override
  String get distractionProtected => 'Protected · rules confirmed';

  @override
  String get distractionNotConfirmed => 'Rules not confirmed';

  @override
  String distractionIncognito(String status) {
    return 'Incognito access: $status';
  }

  @override
  String get blockingTitle => 'Blocking';

  @override
  String get blockingDescription =>
      'Choose a profile to block sites and apps during Focus.';

  @override
  String blockingRhythm(int work, int short, int long, int count) {
    return '$work min focus · $short min break · $long min long break after $count intervals';
  }

  @override
  String blockingSharedPresets(String presets) {
    return 'Rules apply to $presets';
  }

  @override
  String get blockingProfileMissing =>
      'The assigned profile is unavailable. Reload or choose another profile.';

  @override
  String get blockingWhatToClose => 'Block';

  @override
  String get blockingWhatToKeep => 'Always allow';

  @override
  String get blockingBehavior => 'When to block';

  @override
  String blockingProfileName(String name) {
    return 'Profile “$name”';
  }

  @override
  String get blockingChooseProfile => 'Choose profile';

  @override
  String get blockingCategories => 'Categories';

  @override
  String get blockingSites => 'Sites and apps';

  @override
  String get blockingRuleRemoved => 'Rule removed';

  @override
  String get blockingOnDevice => 'Blocking on this device';

  @override
  String get blockingMobile =>
      'Edit profiles here for use on a computer. Sites and apps are not blocked on this device.';

  @override
  String get blockingApps => 'Apps';

  @override
  String get blockingEnabled => 'Enabled';

  @override
  String get blockingDisabled => 'Disabled';

  @override
  String get blockingDevices => 'This computer and Chrome';

  @override
  String get blockingDeviceDetails => 'Devices and privacy';

  @override
  String get blockingSaving => 'Saving…';

  @override
  String get blockingCurrentFocus => 'Go to current Focus';

  @override
  String get blockingReady => 'Ready to focus';

  @override
  String get shortcutHintsTitle => 'Keyboard hints';

  @override
  String get shortcutHintsNavigation => 'Navigation';

  @override
  String shortcutHintsHeld(String key) {
    return '$key held · Release to hide';
  }

  @override
  String shortcutHintsRelease(String key) {
    return 'Release $key first to use these keys';
  }

  @override
  String get shortcutHintsSwitchFocusView => 'Switch Focus view';

  @override
  String get shortcutHintsNavigate => 'Navigate';

  @override
  String get shortcutHintsAcceptSuggestion => 'Accept suggestion';

  @override
  String get blockingShowAllPresets => 'Show all';

  @override
  String get blockingCollapsePresets => 'Collapse';

  @override
  String get taskNew => 'New task';

  @override
  String get taskCreateAction => 'Create task';

  @override
  String get taskDescription => 'Description';

  @override
  String get taskExpandEditor => 'Expand editor';

  @override
  String get taskCollapseEditor => 'Collapse editor';

  @override
  String get taskVisibleToYou => 'Visible only to you';

  @override
  String get taskVisibleToTeam => 'Visible to team members';

  @override
  String get taskCreatedFilesPending =>
      'Task created. Retry uploading the remaining files, or remove them to finish.';

  @override
  String get taskFormatBold => 'Bold (Markdown)';

  @override
  String get taskFormatItalic => 'Italic (Markdown)';

  @override
  String get taskFormatList => 'Bulleted list';

  @override
  String get taskFormatLink => 'Link (Markdown)';

  @override
  String get settingsShortcutsTogglePomo => 'Enable / disable Pomo';

  @override
  String get settingsMenuBarTimerTitle => 'Menu bar timer';

  @override
  String get settingsMenuBarTimerClassic => 'Old';

  @override
  String get settingsMenuBarTimerModern => 'New';

  @override
  String get settingsMenuBarTimerError =>
      'Could not update the menu bar timer. Please try again.';

  @override
  String get quickAddEnterEstimate => 'Enter number';

  @override
  String quickAddEstimateTotalTime(String minutes) {
    return '$minutes min focus';
  }

  @override
  String quickAddEstimateInterval(String minutes) {
    return '$minutes min each';
  }

  @override
  String get habitCheckIn => 'Check in';

  @override
  String get habitWeekHistory => 'This week';

  @override
  String habitProgressOn(String date) {
    return '$date progress';
  }

  @override
  String get habitsDayRhythm => 'Day rhythm';

  @override
  String get habitsProgressCircle => 'Progress circle';

  @override
  String get habitsPresentationError => 'Could not remember this view.';

  @override
  String get habitsRemainingToday => 'Remaining today';

  @override
  String get habitsCompletedToday => 'Completed today';

  @override
  String habitsRemainingOn(String date) {
    return 'Remaining on $date';
  }

  @override
  String habitsCompletedOn(String date) {
    return 'Completed on $date';
  }

  @override
  String get habitsProgressCaption => 'habits completed';

  @override
  String get priorityUrgent => 'Urgent';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityNormal => 'Normal';

  @override
  String get priorityLow => 'Low';

  @override
  String get pickerDateAndTime => 'Date and time';

  @override
  String get pickerInOneWeek => 'In one week';

  @override
  String get pickerEnterTime => 'Enter time';

  @override
  String get pickerTimeWheels => 'Time wheels';

  @override
  String pickerMinuteOffset(String offset) {
    return '$offset min';
  }

  @override
  String get pickerIncrease => 'Increase';

  @override
  String get pickerDecrease => 'Decrease';

  @override
  String get taskStatusBlocked => 'Blocked';

  @override
  String get taskStatusUrgent => 'Urgent';

  @override
  String get blockingControls => 'Dependencies and urgency';

  @override
  String get blockingUrgent => 'Urgent for me';

  @override
  String get blockingRepeat => 'Keep future occurrences urgent';

  @override
  String get blockingCascade => 'Priority order';

  @override
  String get blockingSearch => 'Find a prerequisite';

  @override
  String get blockingDependency => 'Waiting for prerequisites';

  @override
  String get blockingPriority => 'Higher-priority tasks first';

  @override
  String get blockingUrgentReason => 'An urgent task comes first';

  @override
  String get blockingUnavailable =>
      'This action is unavailable. Refresh and try again.';

  @override
  String get blockingDeleteWarning =>
      'Deleting this task releases dependent tasks.';

  @override
  String get blockingNoMatches => 'No available prerequisites';

  @override
  String get blockingSyncConflictDetails =>
      'The server rejected completion because this task was blocked. Its status has been restored; accumulated Focus is preserved.';

  @override
  String get blockingSyncConflict => 'Sync conflict';

  @override
  String get focusDuration => 'Duration';

  @override
  String focusPlannedDuration(String duration) {
    return 'Plan · $duration';
  }

  @override
  String get focusShortenDuration => '−5 min';

  @override
  String get focusExtendDuration => '+5 min';

  @override
  String get focusFinish => 'Finish';

  @override
  String get customAnalysisTitle => 'Model for task analysis';

  @override
  String get customAnalysisSubtitle =>
      'Choose which model turns the transcript into task drafts. You can also ask a connected MCP agent to set up your model on this device.';

  @override
  String get customDefault => 'Default · Pomodoist';

  @override
  String get customEndpoint => 'Custom API or server';

  @override
  String get customBaseUrl => 'OpenAI-compatible API base URL';

  @override
  String get customInvalidUrl =>
      'Use HTTPS, or HTTP on localhost. Omit credentials, query and fragment.';

  @override
  String get customLocalhost =>
      'On a phone, localhost means the phone itself. For a computer on your network, enter its HTTPS address.';

  @override
  String get customNormalModel => 'Standard model ID';

  @override
  String get customRequiredModel => 'Enter a model ID.';

  @override
  String get customSmartModel => 'Smart model ID (optional)';

  @override
  String get customSmartFallback =>
      'Leave this blank to use the standard model in Smart mode.';

  @override
  String get customApiKey => 'API key (optional)';

  @override
  String get customRemoveKey => 'Remove saved key';

  @override
  String get customBrowserKey =>
      'This tab keeps the key in memory. Enter it again after reloading.';

  @override
  String get customTest => 'Test connection';

  @override
  String get customTestOk => 'Test task received';

  @override
  String get customSaved => 'Settings saved';

  @override
  String get customAccessInfo =>
      'Available during a paid monthly plan, or permanently after a paid annual or lifetime purchase.';

  @override
  String get customDenied => 'Access denied. Check the key and model ID.';

  @override
  String get customRateLimit => 'The provider’s rate limit was reached.';

  @override
  String get customProviderError =>
      'The provider returned an error. Check the URL and model ID.';

  @override
  String get customBrowserNetwork =>
      'Cannot connect. Check the URL, browser permissions and the server’s CORS settings.';

  @override
  String get customNetwork => 'Cannot connect to the server.';

  @override
  String get customTimeout => 'The request timed out.';

  @override
  String get customInvalidResponse => 'The model returned an unreadable task.';

  @override
  String customRouteLocal(String host) {
    return 'Audio stays on this device. The transcript goes to $host for task creation.';
  }

  @override
  String customRouteCloud(String host) {
    return 'Pomodoist sends the audio to OpenRouter for transcription. The transcript goes to $host for task creation.';
  }

  @override
  String customRouteApple(String host) {
    return 'Apple’s speech service processes the audio. The transcript goes to $host for task creation.';
  }

  @override
  String get customUseText => 'Use text as a task';

  @override
  String get customAnalysisFailed =>
      'Your model could not turn this text into tasks.';

  @override
  String get customAccessExpired =>
      'Access to your custom model is unavailable.';

  @override
  String get customSetupRequired =>
      'To continue, connect your model in voice input settings.';

  @override
  String get focusBlockDistractingSites => 'Block distracting sites';

  @override
  String get focusWebsiteSettings => 'Website settings';

  @override
  String get focusWebsiteConnectBrowser => 'Connect browser';

  @override
  String get focusWebsiteBrowserRequired =>
      'Connect a browser to apply website blocking.';

  @override
  String get focusWebsiteStrictLocked =>
      'Finish strict Focus to turn off website blocking.';

  @override
  String get focusWebsiteLocalDescription =>
      'Choose sites to block during Focus. The list stays on this computer and works without an account.';

  @override
  String get focusWebsiteDomainInstructions =>
      'Enter one domain per line. Subdomains are included.';

  @override
  String get focusWebsiteInvalidDomain =>
      'Enter a valid website address on each line.';

  @override
  String get focusWebsiteSaveError =>
      'Couldn’t save website settings. Try again.';

  @override
  String get focusWebsiteSetupError =>
      'Couldn’t open browser setup. Try again.';

  @override
  String get focusWebsiteSafariSettings => 'Open Safari settings';

  @override
  String focusWebsiteApplied(String browser) {
    return 'Blocking in $browser';
  }

  @override
  String focusWebsiteConnected(String browser) {
    return '$browser connected';
  }

  @override
  String get focusBlockingTitle => 'Blocking';

  @override
  String get focusBlockingSites => 'Sites';

  @override
  String get focusBlockingNoAccess => 'No access';

  @override
  String get focusBlockingAllow => 'Allow';

  @override
  String get focusBlockDistractingApps => 'Block distracting apps';

  @override
  String get focusChooseBlockedApps => 'Choose apps';

  @override
  String get focusBlockedAppsDescription =>
      'Selected apps are covered by Pomodoist while Focus protects work.';

  @override
  String get focusNoInstalledApps => 'No launchable apps were found.';

  @override
  String get focusAndroidSaveError => 'Couldn’t save app blocking. Try again.';

  @override
  String get focusAccessibilityRequired =>
      'Allow accessibility access so Pomodoist can cover blocked apps and sites.';

  @override
  String get focusAccessibilityEnable => 'Allow access';

  @override
  String get focusAccessibilityReady =>
      'App and site blocking is active on this device.';

  @override
  String get focusAccessibilityError =>
      'Couldn’t open accessibility settings. Try again.';
}
