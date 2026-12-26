// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get localModelFound => 'Sur cet ordinateur';

  @override
  String get localModelPick => 'Choisir un fichier GGUF…';

  @override
  String get localModelRefresh => 'Actualiser la liste';

  @override
  String get localModelFolder => 'Autoriser un dossier…';

  @override
  String get localModelFile => 'Fichier local';

  @override
  String get localModelRemove => 'Retirer de la liste';

  @override
  String get localModelApple => 'Dictée Apple';

  @override
  String get localModelChecking => 'Vérification des modèles…';

  @override
  String get localModelInvalid =>
      'Choisissez un modèle GGUF de reconnaissance vocale compatible.';

  @override
  String get localModelUnavailable =>
      'Modèle indisponible. Sélectionnez à nouveau le fichier dans les paramètres.';

  @override
  String get localModelEngineError =>
      'La reconnaissance locale a échoué. Réessayez.';

  @override
  String get localModelActivate =>
      'Choisissez la reconnaissance intégrée pour utiliser ce modèle.';

  @override
  String get whisperDefault => 'Par défaut (Tiny)';

  @override
  String get whisperFast => 'Rapide';

  @override
  String get whisperBalanced => 'Équilibre entre vitesse et précision';

  @override
  String get whisperAccuracy => 'Précision accrue';

  @override
  String get whisperReady => 'Prêt à enregistrer';

  @override
  String get whisperNeedsDownload => 'Téléchargement requis';

  @override
  String whisperDownloadTitle(String model) {
    return 'Télécharger $model ?';
  }

  @override
  String whisperDownloadBody(int size) {
    return 'La reconnaissance sur cet appareil nécessite un téléchargement de $size Mo. Vous pourrez ensuite dicter hors ligne.';
  }

  @override
  String whisperDownloadButton(int size) {
    return 'Télécharger $size Mo';
  }

  @override
  String get whisperNotNow => 'Pas maintenant';

  @override
  String whisperSize(int size) {
    return '$size Mo';
  }

  @override
  String get voiceRecorderTitle => 'Saisie vocale';

  @override
  String get voiceRecorderTap => 'Appuyez pour enregistrer';

  @override
  String voiceRecorderStep(int step) {
    return 'Étape $step sur 3';
  }

  @override
  String get voiceRecorderStop => 'Arrêter';

  @override
  String get voiceRecorderActive => 'Enregistrement en cours';

  @override
  String get voiceReviewTitle => 'Vérifier les tâches';

  @override
  String voiceReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches dans l’ordre de dictée',
      one: '$count tâche dans l’ordre de dictée',
    );
    return '$_temp0';
  }

  @override
  String voiceReviewAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ajouter $count tâches',
      one: 'Ajouter $count tâche',
    );
    return '$_temp0';
  }

  @override
  String get voiceReviewDate => 'Date';

  @override
  String get voiceReviewNote => 'Note';

  @override
  String get settingsTimeFormatTitle => 'Format de l’heure';

  @override
  String get settingsWeekStartTitle => 'Premier jour de la semaine';

  @override
  String get settingsDateFormatTitle => 'Format de date';

  @override
  String get settingsDateFormatSubtitle =>
      'Le format automatique suit la langue de l’application.';

  @override
  String get settingsDateFormatAutomatic => 'Automatique';

  @override
  String get settingsDateFormatDayMonthYear => 'Jour.mois.année';

  @override
  String get settingsDateFormatMonthDayYear => 'Mois/jour/année';

  @override
  String get settingsDateFormatYearMonthDay => 'Année-mois-jour';

  @override
  String get settingsDateFormatLong => 'Mois en toutes lettres';

  @override
  String get settingsSectionGeneral => 'Général';

  @override
  String get settingsSectionAppearance => 'Apparence';

  @override
  String get settingsSectionTasksFocus => 'Tâches et Focus';

  @override
  String get settingsSectionPomo => 'Pomo';

  @override
  String get settingsSectionIntegrations => 'Intégrations et données';

  @override
  String get settingsSectionAccount => 'Compte et Pro';

  @override
  String get settingsThemeColorsTab => 'Couleurs';

  @override
  String get settingsThemeBackgroundsTab => 'Arrière-plans';

  @override
  String get settingsRefreshAccount => 'Actualiser le compte';

  @override
  String get settingsSubscriptionActions => 'Gérer l’abonnement';

  @override
  String get settingsSubscriptionError =>
      'Impossible d’actualiser l’abonnement. Les accès déjà confirmés sont conservés.';

  @override
  String get settingsVersionError => 'Impossible de charger la version.';

  @override
  String get appTitle => 'pomodoist';

  @override
  String get commonAdd => 'Ajouter';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonUndo => 'Annuler';

  @override
  String get commonOpen => 'Ouvrir';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonCreate => 'Créer';

  @override
  String get commonClear => 'Effacer';

  @override
  String get commonStop => 'Arrêter';

  @override
  String get skip => 'Ignorer';

  @override
  String get onboardingLanguageTitle => 'Choisir la langue';

  @override
  String get onboardingLanguageSubtitle =>
      'Choisissez la langue que Pomodoist doit utiliser.';

  @override
  String get onboardingTimerTitle => 'Configurez votre concentration';

  @override
  String get onboardingTimerSubtitle =>
      'Choisissez le style du minuteur et l’affichage des sessions.';

  @override
  String get onboardingPaywallTitle => 'Débloquer Pomodoist';

  @override
  String get onboardingPaywallSubtitle =>
      'L’offre à vie est disponible pendant 24 heures chaque semaine.';

  @override
  String get onboardingAccountTitle => 'Créer un compte';

  @override
  String get onboardingAccountSubtitle =>
      'Connectez-vous pour synchroniser tâches, historique de focus et réglages entre vos appareils.';

  @override
  String get startupPreparingTasks => 'Préparation de vos tâches';

  @override
  String get operationTakingLonger =>
      'L’opération prend plus de temps que prévu, mais elle est toujours en cours.';

  @override
  String get onboardingContinue => 'Continuer';

  @override
  String get onboardingMaybeLater => 'Peut-être plus tard';

  @override
  String get onboardingFinish => 'Terminer';

  @override
  String get billingTitle => 'Pomodoist Pro';

  @override
  String get billingSubtitle =>
      'Dictez vos tâches en langage naturel et Pomodoist transforme vos mots en tâches. L\'historique des tâches est conservé pour toujours.';

  @override
  String get billingSubtitleHighlight => 'langage naturel';

  @override
  String get billingCancelAnytime => 'Annulez à tout moment.';

  @override
  String get billingMonthlyTitle => 'Mensuel';

  @override
  String get billingAnnualTitle => 'Annuel';

  @override
  String billingPricePerMonth(String price) {
    return '$price/mois';
  }

  @override
  String billingPricePerYear(String price) {
    return '$price/an';
  }

  @override
  String billingMonthlyIntroSubtitle(String price) {
    return 'Les 3 premiers mois, puis $price.';
  }

  @override
  String billingAnnualIntroSubtitle(String price) {
    return 'Puis $price.';
  }

  @override
  String get billingLifetimeTitle => 'À vie';

  @override
  String get billingLifetimeSubtitle => 'Un paiement pour toujours.';

  @override
  String get billingBestValue => 'Meilleur prix';

  @override
  String get billingChoose => 'Choisir';

  @override
  String get billingActive => 'Pomodoist Pro est actif sur cet appareil.';

  @override
  String get billingActiveShort => 'Actif';

  @override
  String get billingRestore => 'Restaurer les achats';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get termsOfUse => 'Conditions d’utilisation';

  @override
  String get support => 'Assistance';

  @override
  String get billingManageLink => 'Gérer via Link';

  @override
  String get billingExternalBrowserTitle =>
      'Le paiement s’ouvrira dans le navigateur';

  @override
  String get billingExternalBrowserMessage =>
      'Pomodoist ouvrira Stripe Checkout dans Safari ou votre navigateur par défaut. Autorisez l’ouverture de la fenêtre pour continuer.';

  @override
  String get billingAppleOnly =>
      'Les achats sont disponibles sur iPhone, iPad et Mac.';

  @override
  String get billingStoreUnavailable =>
      'L\'App Store n\'est pas disponible pour le moment.';

  @override
  String get billingStoreConnectionFailed =>
      'Désactivez votre VPN et réessayez.';

  @override
  String billingPurchaseError(String error) {
    return 'Erreur d\'achat : $error';
  }

  @override
  String get billingStripeAuthenticationRequired =>
      'Connectez-vous à Pomodoist et réessayez.';

  @override
  String get billingStripeDisabled =>
      'Les paiements ne sont pas encore disponibles. Réessayez plus tard.';

  @override
  String get billingStripeAlreadyEntitled =>
      'Pomodoist Pro est déjà actif. Actualisez l\'état de votre compte.';

  @override
  String get billingStripeOfferExpired =>
      'Cette offre a expiré. Choisissez une autre formule disponible.';

  @override
  String get billingStripeManagedPaymentsUnavailable =>
      'Les paiements Stripe sont temporairement indisponibles. Réessayez plus tard ou contactez l\'assistance.';

  @override
  String get billingStripeCheckoutFailed =>
      'Impossible de démarrer le paiement. Réessayez.';

  @override
  String get billingStripeCheckoutPending =>
      'Un paiement est en cours de préparation ou de confirmation. Réessayez dans quelques instants.';

  @override
  String get purchaseSuccessTitle => 'Pro est actif';

  @override
  String get purchaseSuccessMessage =>
      'Merci de soutenir Pomodoist. Toutes les fonctionnalités Pro sont déjà disponibles.';

  @override
  String get purchaseSuccessContinue => 'Continuer';

  @override
  String get purchaseProcessingTitle => 'Paiement en cours';

  @override
  String get purchaseProcessingMessage =>
      'Le paiement est en cours de confirmation. Si Pro n’apparaît pas bientôt, actualisez plus tard.';

  @override
  String get purchaseOpenApp => 'Ouvrir Pomodoist';

  @override
  String launchOfferEndsIn(String time) {
    return '$time avant la fin de l’offre à vie';
  }

  @override
  String get accountApple => 'Apple';

  @override
  String get accountGoogle => 'Google';

  @override
  String get accountEmail => 'Email';

  @override
  String get loginWelcomeBack => 'Bon retour !';

  @override
  String get loginGuestTimer => 'Minuteur sans connexion';

  @override
  String get loginGreetPomo => 'Dire bonjour à Pomo';

  @override
  String loginContinueWith(String provider) {
    return 'Continuer avec $provider';
  }

  @override
  String get loginTitle => 'Se connecter à Pomodoist';

  @override
  String get accountChecking => 'Vérification de votre compte';

  @override
  String get oauthConsentTitle => 'Connecter un agent';

  @override
  String get oauthConsentLoading => 'Vérification de la demande de connexion';

  @override
  String get oauthConsentInvalidAuthorization =>
      'Cette demande de connexion est absente ou invalide.';

  @override
  String get oauthConsentLoadError =>
      'Impossible de charger la demande de connexion.';

  @override
  String get oauthConsentActionError =>
      'Impossible de terminer la demande. Réessayez.';

  @override
  String get oauthConsentRedirectError =>
      'Pomodoist a reçu une adresse de retour absente ou non sécurisée. L’accès n’a pas été transmis.';

  @override
  String get oauthConsentClientFallback => 'Agent';

  @override
  String oauthConsentClientRequest(String clientName) {
    return '$clientName souhaite accéder à Pomodoist';
  }

  @override
  String get oauthConsentRedirectOrigin => 'Adresse de retour';

  @override
  String get oauthConsentCapabilitiesTitle => 'Cet agent peut';

  @override
  String get oauthConsentManagePlanning =>
      'Lire et gérer les tâches, habitudes, projets, libellés personnels et Kanban. Lire et modifier les raccourcis et l’apparence sur un appareil sélectionné en ligne.';

  @override
  String get oauthConsentReadInsights =>
      'Lire l’historique de focus terminé, les rapports de productivité et les succès.';

  @override
  String get oauthConsentUnavailableTitle => 'Cet agent ne peut pas';

  @override
  String get oauthConsentUnavailable =>
      'Accéder à votre compte ou facturation, Google Agenda ou au minuteur de focus actif.';

  @override
  String get oauthConsentUnsupportedScopes =>
      'Cette demande exige un accès au compte non pris en charge et ne peut pas être approuvée.';

  @override
  String get oauthConsentApprove => 'Autoriser';

  @override
  String get oauthConsentDeny => 'Refuser';

  @override
  String get oauthConsentApproving => 'Autorisation de l’accès…';

  @override
  String get oauthConsentDenying => 'Refus de la demande…';

  @override
  String get oauthConsentRedirecting => 'Retour vers l’agent…';

  @override
  String get loginCreateAccountPrompt => 'Pas encore de compte ?';

  @override
  String get loginCreateAccountAction => 'Créer un compte';

  @override
  String get registerTitle => 'Créer un compte';

  @override
  String get registerSubtitle =>
      'Synchronisez tâches, historique de focus et réglages entre vos appareils.';

  @override
  String get registerPassword => 'Mot de passe';

  @override
  String get registerSubmit => 'Créer un compte';

  @override
  String get registerSignInPrompt => 'Vous avez déjà un compte ?';

  @override
  String get registerSignInAction => 'Se connecter';

  @override
  String get registerCheckEmailTitle => 'Vérifiez votre email';

  @override
  String get registerCheckEmailMessage =>
      'Si cette adresse doit être confirmée, vous recevrez un email contenant un lien. Si vous avez déjà un compte, connectez-vous ou réinitialisez votre mot de passe.';

  @override
  String registerError(Object error) {
    return 'Impossible de créer le compte : $error';
  }

  @override
  String get authEmailSignInTitle => 'Se connecter par email';

  @override
  String get authWelcomeTitle => 'Se connecter à Pomodoist';

  @override
  String get authWelcomeDescription =>
      'Vos tâches et votre concentration, sur tous vos appareils.';

  @override
  String get authSignInWithLink => 'Se connecter avec un lien';

  @override
  String get authForgotPassword => 'Mot de passe oublié ?';

  @override
  String get authBackToSignIn => 'Retour à la connexion';

  @override
  String get authNoAccount => 'Pas encore de compte ?';

  @override
  String get authHaveAccount => 'Vous avez déjà un compte ?';

  @override
  String get authShowPassword => 'Afficher le mot de passe';

  @override
  String get authHidePassword => 'Masquer le mot de passe';

  @override
  String get authResetTitle => 'Réinitialiser votre mot de passe';

  @override
  String get authResetDescription =>
      'Saisissez l’email de votre compte. Nous vous enverrons un lien pour modifier votre mot de passe.';

  @override
  String get authResetEmailSentTitle => 'Vérifiez votre email';

  @override
  String get authResetEmailSent =>
      'Si un compte existe pour cet email, vous recevrez un lien de réinitialisation du mot de passe.';

  @override
  String get authResetSendAgain => 'Renvoyer';

  @override
  String get authResetEditEmail => 'Modifier l’email';

  @override
  String get authNewPasswordTitle => 'Choisir un nouveau mot de passe';

  @override
  String get authNewPasswordDescription =>
      'Utilisez un mot de passe que vous n’utilisez pas pour d’autres comptes.';

  @override
  String get authNewPassword => 'Nouveau mot de passe';

  @override
  String get authConfirmPassword => 'Répéter le mot de passe';

  @override
  String get authSavePassword => 'Enregistrer le mot de passe';

  @override
  String get authPasswordMismatch => 'Les mots de passe ne correspondent pas.';

  @override
  String get authPasswordUnchanged =>
      'Choisissez un mot de passe différent de votre mot de passe actuel.';

  @override
  String get authPasswordUpdatedTitle => 'Mot de passe mis à jour';

  @override
  String get authPasswordUpdatedMessage =>
      'Votre nouveau mot de passe est enregistré. Vous pouvez continuer à utiliser Pomodoist.';

  @override
  String get authResetLinkExpired =>
      'Ce lien de réinitialisation du mot de passe est invalide ou expiré. Demandez un nouveau lien.';

  @override
  String get authUnexpectedReset =>
      'Impossible d’envoyer l’email de réinitialisation du mot de passe. Réessayez.';

  @override
  String get authUnexpectedPasswordUpdate =>
      'Impossible d’enregistrer votre nouveau mot de passe. Réessayez.';

  @override
  String get authCheckingResetLink =>
      'Vérification du lien de réinitialisation du mot de passe…';

  @override
  String get authSignInAction => 'Se connecter';

  @override
  String get authSendLink => 'Envoyer le lien';

  @override
  String get authMagicLinkSent =>
      'Si un compte existe pour cette adresse, vous recevrez un lien de connexion. Vérifiez votre boîte de réception et les courriers indésirables.';

  @override
  String get authAccountCreated => 'Compte créé.';

  @override
  String get authSignedIn => 'Connexion réussie.';

  @override
  String get authEmailRequired => 'Saisissez votre email.';

  @override
  String get authEmailInvalid =>
      'Vérifiez l’adresse email, par exemple name@example.com.';

  @override
  String get authPasswordRequired => 'Saisissez votre mot de passe.';

  @override
  String get authInvalidCredentials =>
      'L’adresse email ou le mot de passe est incorrect. Vérifiez l’adresse, réinitialisez votre mot de passe ou créez un compte.';

  @override
  String get authEmailUnconfirmed =>
      'Confirmez votre email avec le lien envoyé, puis reconnectez-vous.';

  @override
  String get authWeakPassword =>
      'Ce mot de passe est trop facile à deviner. Utilisez un mot de passe plus long et moins prévisible.';

  @override
  String get authAccountMayExist =>
      'Un compte utilise peut-être déjà cette adresse email. Connectez-vous ou réinitialisez votre mot de passe.';

  @override
  String get authRateLimited =>
      'Trop de tentatives. Attendez quelques minutes et réessayez.';

  @override
  String get authEmailRateLimited =>
      'Trop d’emails ont été demandés. Attendez quelques minutes avant d’en demander un autre.';

  @override
  String get authOffline =>
      'Impossible de joindre le service de comptes. Vérifiez votre connexion Internet et réessayez.';

  @override
  String get authTimeout =>
      'Le service de comptes met trop de temps à répondre. Réessayez.';

  @override
  String get authServiceUnavailable =>
      'Le service de comptes est temporairement indisponible. Réessayez plus tard.';

  @override
  String get authCaptchaRequired =>
      'Effectuez la vérification de sécurité pour continuer.';

  @override
  String get authCaptchaExpired =>
      'La vérification de sécurité a expiré. Effectuez-la à nouveau.';

  @override
  String get authCaptchaFailed =>
      'La vérification de sécurité a échoué. Réessayez.';

  @override
  String get authCaptchaCancelled =>
      'La vérification de sécurité a été annulée. Relancez-la pour continuer.';

  @override
  String get authCaptchaUnavailable =>
      'La vérification de sécurité est indisponible. Vérifiez votre connexion et réessayez.';

  @override
  String get authCaptchaOpenFailed =>
      'Pomodoist n’a pas pu ouvrir la vérification dans le navigateur. Vérifiez le navigateur par défaut et réessayez.';

  @override
  String get authProviderFallback => 'ce fournisseur';

  @override
  String authProviderUnavailable(String provider) {
    return 'La connexion avec $provider est indisponible. Réessayez ou utilisez une autre méthode.';
  }

  @override
  String authProviderUnavailableHere(String provider) {
    return 'La connexion avec $provider n\'est pas disponible ici. Utilisez une autre méthode de connexion.';
  }

  @override
  String get authSignUpDisabled =>
      'La création de compte par email est temporairement indisponible. Utilisez une autre méthode.';

  @override
  String get authAccountRestricted =>
      'Ce compte ne peut pas se connecter actuellement. Contactez l’assistance si vous pensez qu’il s’agit d’une erreur.';

  @override
  String get authLinkExpired =>
      'Ce lien de connexion est invalide ou expiré. Demandez un nouveau lien.';

  @override
  String get authUnexpectedSignIn => 'Impossible de se connecter. Réessayez.';

  @override
  String get authUnexpectedSignUp =>
      'Impossible de créer le compte. Réessayez.';

  @override
  String get authUnexpectedMagicLink =>
      'Impossible d’envoyer le lien de connexion. Réessayez.';

  @override
  String get authResendConfirmation => 'Renvoyer la confirmation';

  @override
  String get authConfirmationSendFailed =>
      'Impossible d’envoyer l’email de confirmation. Réessayez plus tard.';

  @override
  String get authRetryVerification => 'Réessayer la vérification';

  @override
  String get captchaSecurityLabel => 'Vérification de sécurité';

  @override
  String get captchaChallengeTitle => 'Vérification de sécurité Pomodoist';

  @override
  String get captchaChallengePrompt =>
      'Confirmez que vous êtes une personne pour continuer dans Pomodoist.';

  @override
  String get captchaChallengeInvalid =>
      'Ce lien de vérification est invalide. Revenez dans Pomodoist et réessayez.';

  @override
  String get captchaChallengeHandoffHelp =>
      'Si Pomodoist ne s’est pas ouvert, utilisez le bouton ci-dessous. Si l’application n’est pas installée, fermez cette page et revenez à l’appareil utilisé au départ.';

  @override
  String get captchaReturnToApp => 'Revenir à Pomodoist';

  @override
  String get navSearch => 'Recherche';

  @override
  String get navInbox => 'Boîte';

  @override
  String get navPriorityMatrix => 'Matrice des priorités';

  @override
  String get navCalendar => 'Calendrier';

  @override
  String get calendarSubtitle =>
      'Planifiez votre journée. Gardez du temps pour vivre.';

  @override
  String get calendarDay => 'Jour';

  @override
  String get calendarWeek => 'Semaine';

  @override
  String get calendarMonth => 'Mois';

  @override
  String get calendarRoutine => 'Routine';

  @override
  String get calendarRhythm => 'Rythme';

  @override
  String get calendarCollapseMonth => 'Réduire le mois';

  @override
  String get calendarExpandMonth => 'Afficher le mois';

  @override
  String get calendarOverview => 'Aperçu du jour';

  @override
  String get calendarOpenMonth => 'Ouvrir le mois';

  @override
  String get calendarUnscheduled => 'Non planifié';

  @override
  String get calendarAllProjects => 'Tous les projets';

  @override
  String get calendarRoutineDefault => 'Ma journée habituelle';

  @override
  String get calendarRoutineDescription =>
      'Les tâches sont regroupées par heure de début. Adaptez les périodes à votre journée.';

  @override
  String get calendarEditRoutine => 'Configurer les périodes';

  @override
  String get calendarRoutineTitle => 'Votre routine quotidienne';

  @override
  String get calendarRoutineName => 'Nom de la routine';

  @override
  String get calendarPeriodName => 'Nom de la période';

  @override
  String get calendarAddPeriod => 'Ajouter une période';

  @override
  String get calendarRemovePeriod => 'Supprimer la période';

  @override
  String get calendarPeriodStart => 'De';

  @override
  String get calendarPeriodEnd => 'À';

  @override
  String get calendarRoutineInvalid =>
      'Nommez la routine et ses périodes. Chaque fin doit suivre le début, et les périodes ne doivent pas se chevaucher.';

  @override
  String get calendarOutsideRoutine => 'Hors des périodes de routine';

  @override
  String get calendarFreeTime => 'Temps libre';

  @override
  String get calendarMorning => 'Matin';

  @override
  String get calendarAfternoon => 'Après-midi';

  @override
  String get calendarEvening => 'Soir';

  @override
  String get calendarNewPeriod => 'Nouvelle période';

  @override
  String get calendarResize => 'Modifier la durée de la tâche';

  @override
  String get calendarPreviousPeriod => 'Période précédente';

  @override
  String get calendarNextPeriod => 'Période suivante';

  @override
  String get calendarSaveFailed =>
      'Impossible d’enregistrer les paramètres du calendrier';

  @override
  String get calendarNoActiveFocus => 'Aucune session de concentration active';

  @override
  String get calendarCurrentTask => 'Tâche en cours';

  @override
  String get navTimeline => 'Timeline';

  @override
  String get navKanban => 'Kanban';

  @override
  String get kanbanTitle => 'Kanban';

  @override
  String get kanbanSubtitle =>
      'Visualisez votre flux et concentrez-vous sur l’essentiel.';

  @override
  String get kanbanDefaultBacklog => 'Backlog';

  @override
  String get kanbanDefaultTodo => 'À faire';

  @override
  String get kanbanDefaultInProgress => 'En cours';

  @override
  String get kanbanDefaultDone => 'Terminé';

  @override
  String get kanbanSearchTooltip => 'Rechercher dans Kanban';

  @override
  String get kanbanSearchHint => 'Rechercher des tâches ou projets';

  @override
  String get kanbanHideDone => 'Masquer Terminé';

  @override
  String get kanbanShowDone => 'Afficher Terminé';

  @override
  String get kanbanProjectsTitle => 'Projets de ce tableau';

  @override
  String kanbanAddToStatus(String status) {
    return 'Ajouter à $status';
  }

  @override
  String get kanbanTaskField => 'Tâche';

  @override
  String get kanbanProjectField => 'Projet';

  @override
  String get kanbanChooseProject => 'Choisissez un projet.';

  @override
  String get kanbanTaskActions => 'Actions de la tâche';

  @override
  String get kanbanDragTask => 'Faire glisser la tâche';

  @override
  String kanbanMoveTo(String status) {
    return 'Déplacer vers $status';
  }

  @override
  String get kanbanRestoreBeforeFocus =>
      'Restaurez la tâche avant de lancer le focus.';

  @override
  String kanbanCouldNotStartFocus(Object error) {
    return 'Impossible de lancer le focus : $error';
  }

  @override
  String kanbanCouldNotLoad(Object error) {
    return 'Impossible de charger Kanban : $error';
  }

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonContinueWaiting => 'Continuer à attendre';

  @override
  String kanbanTasksCount(int count) {
    return '$count tâches';
  }

  @override
  String kanbanSubtasksProgress(int completed, int total) {
    return '$completed sur $total sous-tâches';
  }

  @override
  String kanbanFocusIntervalsProgress(int completed, int total) {
    return '$completed sur $total intervalles de focus';
  }

  @override
  String get kanbanActive => 'Actif';

  @override
  String kanbanPriority(int priority) {
    return 'Priorité $priority';
  }

  @override
  String kanbanMoveAnnouncement(String status) {
    return 'Déplacée vers $status';
  }

  @override
  String kanbanFocusStartedAnnouncement(String task) {
    return 'Focus lancé pour $task';
  }

  @override
  String get kanbanNoTasks => 'Aucune tâche pour le moment';

  @override
  String get navToday => 'Aujourd\'hui';

  @override
  String get navUpcoming => 'À venir';

  @override
  String get navBrowse => 'Explorer';

  @override
  String get navIntegrations => 'Intégrations';

  @override
  String get navReports => 'Rapports';

  @override
  String get navFocus => 'Focus';

  @override
  String get navProjects => 'Projets';

  @override
  String get navSettings => 'Réglages';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsAboutTitle => 'À propos';

  @override
  String get settingsFocusCompletionCelebrationTitle =>
      'Célébration de fin de concentration';

  @override
  String get settingsFocusCompletionCelebrationSubtitle =>
      'Afficher une célébration en plein écran après la dernière pause.';

  @override
  String get settingsVersionLabel => 'Version';

  @override
  String get settingsPlanLabel => 'Formule';

  @override
  String get settingsPlanFree => 'Gratuit';

  @override
  String get settingsPlanPro => 'Pomodoist Pro';

  @override
  String get settingsShortcutsTitle => 'Raccourcis clavier';

  @override
  String get settingsShortcutsSubtitle =>
      'Personnalisez les commandes disponibles avec un clavier physique.';

  @override
  String get settingsShortcutsModifier => 'Modificateur';

  @override
  String get settingsShortcutsAllCommands => 'Toutes les commandes';

  @override
  String settingsShortcutsByModifier(String modifier) {
    return 'Raccourcis avec $modifier';
  }

  @override
  String get settingsShortcutsEdit => 'Modifier le raccourci';

  @override
  String get settingsShortcutsOr => 'ou';

  @override
  String get settingsShortcutsToggleSidebar =>
      'Afficher ou masquer la barre latérale';

  @override
  String get settingsShortcutsToggleTaskDetails =>
      'Afficher ou masquer les détails de la tâche';

  @override
  String get settingsShortcutsToggleTaskDetailsAlternate =>
      'Détails de la tâche (deuxième raccourci)';

  @override
  String get settingsShortcutsFocusAlternate =>
      'Concentration (deuxième raccourci)';

  @override
  String get settingsShortcutsGlobalQuickAdd => 'Ajout rapide global';

  @override
  String get settingsShortcutsGlobalQuickAddSubtitle =>
      'Fonctionne même lorsque Pomodoist n’est pas actif.';

  @override
  String get settingsShortcutsRecordTitle => 'Appuyez sur un raccourci';

  @override
  String get settingsShortcutsRecordPrompt =>
      'Utilisez une touche avec Command, Control ou Alt. Appuyez sur Échap pour annuler.';

  @override
  String get settingsShortcutsInvalid => 'Ajoutez Command, Control ou Alt.';

  @override
  String get settingsShortcutsConflict => 'Ce raccourci est déjà utilisé.';

  @override
  String get settingsShortcutsGlobalError =>
      'Ce raccourci global est indisponible. Le raccourci précédent reste actif.';

  @override
  String get settingsShortcutsResetAll => 'Tout réinitialiser';

  @override
  String get settingsShortcutsResetDone => 'Raccourcis clavier réinitialisés.';

  @override
  String get csvExportTitle => 'Exporter toutes les tâches en CSV';

  @override
  String get csvExportSubtitle =>
      'Tâches personnelles et partagées disponibles localement, y compris les tâches terminées. Ce format sert à la consultation, pas à la réimportation.';

  @override
  String get csvExportButton => 'Exporter en CSV';

  @override
  String get csvExportSuccess => 'Le fichier CSV est prêt.';

  @override
  String get csvExportError =>
      'Impossible d’exporter le CSV. Veuillez réessayer.';

  @override
  String get csvImportTitle => 'Importer des tâches depuis un CSV';

  @override
  String get csvImportSubtitle =>
      'Vérifiez un fichier CSV avant de créer des tâches, projets, étiquettes et statuts.';

  @override
  String get csvImportSelectFile => 'Choisir un fichier CSV';

  @override
  String get csvImportHumanGuideButton => 'Guide pour les personnes';

  @override
  String get csvImportAgentGuideButton => 'Guide pour les agents';

  @override
  String get csvImportHumanGuideTitle => 'Préparer un fichier CSV';

  @override
  String get csvImportAgentGuideTitle => 'Contrat CSV pour un agent';

  @override
  String get csvImportCopy => 'Copier';

  @override
  String get csvImportCopied => 'Copié dans le presse-papiers.';

  @override
  String get csvImportPreviewTitle => 'Vérifier l’import';

  @override
  String get csvImportPreviewTasks => 'Tâches';

  @override
  String get csvImportPreviewSubtasks => 'Sous-tâches';

  @override
  String get csvImportPreviewNewProjects => 'Nouveaux projets';

  @override
  String get csvImportPreviewNewLabels => 'Nouvelles étiquettes';

  @override
  String get csvImportPreviewNewStatuses => 'Nouveaux statuts';

  @override
  String get csvImportNone => 'Aucun';

  @override
  String get csvImportDuplicateWarning =>
      'Réimporter le même fichier créera des tâches en double.';

  @override
  String get csvImportConfirm => 'Importer';

  @override
  String get csvImportSuccess => 'Tâches importées';

  @override
  String get csvImportErrorTitle => 'Échec de l’import CSV';

  @override
  String get csvImportUnexpectedError => 'Le fichier n’a pas pu être importé.';

  @override
  String get csvImportHumanGuide =>
      '1. Enregistrez le fichier au format CSV UTF-8. Utilisez une virgule (recommandé) ou un point-virgule comme séparateur.\n\n2. La colonne content est obligatoire. Vous pouvez aussi utiliser : key, description, project, labels, priority, due_date, start_at, end_at, time_zone, recurrence, recurrence_interval, deadline, estimate, kanban_status, parent_key.\n\n3. Chaque ligne crée une tâche ouverte. Séparez les étiquettes avec |. La priorité va de 1 à 4 ; une valeur vide signifie 4. Un projet vide signifie Inbox et un statut vide Backlog. Les projets, étiquettes et statuts ouverts manquants sont créés automatiquement.\n\n4. Pour une tâche sur la journée, utilisez due_date au format YYYY-MM-DD. Pour une tâche horaire, renseignez start_at et end_at au format RFC3339 avec décalage UTC et une time_zone IANA, par exemple Europe/Paris.\n\n5. Pour créer des sous-tâches, donnez un key unique à la ligne parente et placez cette valeur dans parent_key de l’enfant. Le parent peut apparaître plus bas. L’enfant doit utiliser le même projet.\n\n6. Pomodoist valide tout le fichier et affiche un aperçu. Si une ligne est invalide, rien n’est enregistré. Une nouvelle importation crée des doublons.';

  @override
  String get settingsConnectedAgentsTitle => 'Agents connectés';

  @override
  String get settingsConnectedAgentsLoading =>
      'Chargement des agents connectés…';

  @override
  String get settingsConnectedAgentsEmpty => 'Aucun agent n’est connecté.';

  @override
  String get settingsConnectedAgentsLoadError =>
      'Impossible de charger les agents connectés.';

  @override
  String get settingsConnectedAgentsUnknownClient => 'Agent';

  @override
  String settingsConnectedAgentsConnectedOn(String date) {
    return 'Connecté le $date';
  }

  @override
  String get settingsConnectedAgentsRevoke => 'Révoquer l’accès';

  @override
  String get settingsConnectedAgentsRevokeConfirmTitle =>
      'Révoquer l’accès de l’agent ?';

  @override
  String settingsConnectedAgentsRevokeConfirmMessage(String clientName) {
    return 'Révoquer l’accès de $clientName à Pomodoist ?';
  }

  @override
  String get settingsConnectedAgentsRevokeError =>
      'Impossible de révoquer l’accès. Réessayez.';

  @override
  String get settingsLanguageTitle => 'Langue';

  @override
  String get settingsLanguageSubtitle =>
      'Choisissez la langue de l\'application.';

  @override
  String get settingsLanguageSystem => 'Par défaut du système';

  @override
  String get settingsVoiceTranscriptionTitle => 'Transcription vocale';

  @override
  String get settingsVoiceTranscriptionSubtitle =>
      'Choisissez comment convertir les enregistrements en texte sur cet appareil.';

  @override
  String get settingsVoiceTranscriptionSystem => 'Intégrée';

  @override
  String get settingsVoiceTranscriptionCloud => 'Cloud';

  @override
  String get settingsVoiceTranscriptionCloudDescription =>
      'Pomodoist envoie l’audio à OpenRouter pour la transcription. Une connexion Internet est nécessaire.';

  @override
  String get settingsVoiceTranscriptionCloudRequiresSignIn =>
      'La transcription dans le cloud nécessite une connexion à un compte Pro actif.';

  @override
  String get settingsThemeTitle => 'Thème';

  @override
  String get settingsThemeSubtitle => 'Choisissez l\'apparence de l\'app.';

  @override
  String get settingsThemeSystem => 'Système';

  @override
  String get settingsThemeLight => 'Clair';

  @override
  String get settingsThemeDark => 'Sombre';

  @override
  String get settingsTimerVisualTitle => 'Minuteur Pomodoro';

  @override
  String get settingsTimerVisualSubtitle =>
      'Choisissez l’affichage de la progression sur l’écran de focus.';

  @override
  String get settingsTimerVisualBar => 'Barre';

  @override
  String get settingsTimerVisualCircle => 'Cercle';

  @override
  String get settingsReturnRemindersTitle => 'Rappels de retour';

  @override
  String get settingsReturnRemindersSubtitle =>
      'Un rappel à 20 h 30 si vous n’avez terminé aucune tâche aujourd’hui.';

  @override
  String get settingsDefaultTimedBlockTitle =>
      'Durée par défaut du bloc calendrier';

  @override
  String get settingsDefaultTimedBlockSubtitle =>
      'Quand seule une heure est saisie, les nouvelles tâches utilisent cette durée dans le calendrier.';

  @override
  String get settingsDefaultTimedBlockCustomLabel => 'Durée personnalisée';

  @override
  String get settingsDefaultTimedBlockError =>
      'Saisissez entre 1 et 480 minutes.';

  @override
  String get settingsTaskTimeDisplayTitle => 'Affichage de l\'heure des tâches';

  @override
  String get settingsTaskTimeDisplaySubtitle =>
      'Choisissez comment afficher les tâches planifiées.';

  @override
  String get settingsTaskTimeDisplaySmart => 'Intelligent';

  @override
  String get settingsTaskTimeDisplayRange => 'Heure de début et de fin';

  @override
  String get settingsTaskTimeDisplayStartOnly => 'Heure de début uniquement';

  @override
  String get taskTimeStatusFuture => 'À venir';

  @override
  String get taskTimeStatusFocused => 'En focus';

  @override
  String get taskTimeStatusCurrent => 'En cours';

  @override
  String get taskTimeStatusOverdue => 'En retard';

  @override
  String get taskTimeStatusCompleted => 'Terminée';

  @override
  String get menuTooltip => 'Menu';

  @override
  String get localUser => 'Utilisateur local';

  @override
  String get addTask => 'Ajouter une tâche';

  @override
  String get quickAddHint => 'Nom de la tâche demain p2 #Projet @étiquette 2p';

  @override
  String couldNotAddTask(Object error) {
    return 'Impossible d\'ajouter la tâche : $error';
  }

  @override
  String get taskCreateFailed => 'Impossible de créer la tâche. Réessayez.';

  @override
  String couldNotAddProject(Object error) {
    return 'Impossible d\'ajouter le projet : $error';
  }

  @override
  String tasksCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches ajoutées',
      one: '1 tâche ajoutée',
    );
    return '$_temp0';
  }

  @override
  String get voiceQuickAdd => 'Ajout vocal';

  @override
  String get voiceTitle => 'Ajout vocal';

  @override
  String get voiceRecord => 'Enregistrer';

  @override
  String get voiceAgain => 'Recommencer';

  @override
  String get voiceStop => 'Arrêter';

  @override
  String voiceAddCount(int count) {
    return 'Ajouter $count';
  }

  @override
  String voiceTaskLabel(int index) {
    return 'Tâche $index';
  }

  @override
  String get voiceRemoveTask => 'Supprimer';

  @override
  String get voiceInstruction => 'Touchez enregistrer et dictez des tâches.';

  @override
  String get voiceStatusIdle => 'Entrée uniquement avec le micro intégré';

  @override
  String get voiceStatusRequestingPermission => 'Demande d\'accès';

  @override
  String get voiceStatusRecording => 'Écoute du micro intégré';

  @override
  String get voiceStatusTranscribing => 'Transcription de l\'enregistrement';

  @override
  String get voiceStatusCanceled => 'Enregistrement annulé';

  @override
  String get voiceStatusUnsupported => 'Plateforme non prise en charge';

  @override
  String get voiceStatusError => 'Impossible de reconnaître la voix';

  @override
  String get voiceStatusAnalyzing => 'Découpage en tâches';

  @override
  String get voiceStatusReview => 'Vérifiez les tâches avant de les ajouter';

  @override
  String get voiceStepRecord => 'Voix';

  @override
  String get voiceStepText => 'Texte';

  @override
  String get voiceStepAnalyze => 'Analyse';

  @override
  String get voiceStepReview => 'Vérifier';

  @override
  String get voiceAnalyzing => 'Pomodoist découpe la parole en tâches';

  @override
  String get voiceFallbackError =>
      'Pomodoist n\'a pas pu traiter la parole; un brouillon a été conservé pour modification.';

  @override
  String get voiceMicrophoneUnavailable =>
      'Le microphone est indisponible. Terminez l’appel ou le chat vocal en cours, puis réessayez.';

  @override
  String get voiceSmartMode => 'Mode intelligent';

  @override
  String get voiceRetryTranscription => 'Réessayer la transcription';

  @override
  String get voiceRecordingSaved =>
      'L’enregistrement est conservé sur cet appareil. Vous pouvez réessayer sans enregistrer à nouveau.';

  @override
  String get voiceAllowAccess => 'Autoriser l’accès';

  @override
  String get voiceOpenMicrophoneSettings => 'Ouvrir les réglages du microphone';

  @override
  String get voiceOpenSpeechSettings =>
      'Ouvrir les réglages de reconnaissance vocale';

  @override
  String get voiceEnableDictation => 'Activer Dictée';

  @override
  String get voiceUseCloudTranscription => 'Utiliser la transcription cloud';

  @override
  String get voiceMicrophoneDenied =>
      'Autorisez l’accès au microphone dans les réglages système.';

  @override
  String get voiceSpeechDenied =>
      'Autorisez la reconnaissance vocale dans les réglages système.';

  @override
  String get voiceAccessRestricted =>
      'L’accès est limité par votre administrateur ou Temps d’écran.';

  @override
  String get voiceDictationDisabled =>
      'Activez Dictée dans Réglages Système → Clavier → Dictée et choisissez votre langue. Réessayez ensuite.';

  @override
  String get voiceServiceUnavailable =>
      'La reconnaissance vocale est indisponible. Vérifiez votre connexion. Sur Mac, vérifiez aussi Réglages Système → Clavier → Dictée et votre langue.';

  @override
  String get voiceSystemRecognitionUnavailable =>
      'La reconnaissance vocale du système est indisponible sur cet appareil.';

  @override
  String get voiceModelDownloadFailed =>
      'Impossible de télécharger le modèle vocal. Vérifiez votre connexion et réessayez.';

  @override
  String get voiceNoSpeechRecognized =>
      'Aucune parole reconnue. Essayez de réenregistrer.';

  @override
  String get voiceCloudServiceUnavailable =>
      'La transcription dans le cloud a échoué. Vérifiez votre connexion Internet et réessayez avec l’enregistrement sauvegardé.';

  @override
  String get voiceLocaleUnsupported =>
      'La reconnaissance vocale du système ne prend pas en charge la langue sélectionnée sur cet appareil.';

  @override
  String get voiceNetworkUnavailable =>
      'La reconnaissance de cette langue nécessite une connexion internet. Reconnectez-vous et réessayez.';

  @override
  String get voiceSettingsFailed =>
      'Impossible d’ouvrir les réglages. Vérifiez manuellement les accès au microphone et à la reconnaissance vocale dans les réglages système. Sur Mac, vérifiez aussi Clavier → Dictée.';

  @override
  String get voiceRetryAnalysis => 'Relancer l’analyse';

  @override
  String get screenInboxSubtitle =>
      'Capturez les tâches avant de les organiser.';

  @override
  String get priorityMatrixSubtitle =>
      'Déplacez les tâches entre priorités. Les dates servent seulement à trier dans une priorité.';

  @override
  String get priorityMatrixP1Title => 'Faire maintenant';

  @override
  String get priorityMatrixP2Title => 'Planifier';

  @override
  String get priorityMatrixP3Title => 'Déléguer';

  @override
  String get priorityMatrixP4Title => 'Retirer';

  @override
  String get priorityMatrixAxisUrgent => 'Urgent';

  @override
  String get priorityMatrixAxisNotUrgent => 'Non urgent';

  @override
  String get priorityMatrixAxisImportant => 'Important';

  @override
  String get priorityMatrixAxisNotImportant => 'Non important';

  @override
  String priorityMatrixShowAll(int count) {
    return 'Afficher les $count tâches';
  }

  @override
  String get priorityMatrixCollapse => 'Réduire';

  @override
  String get timelineSubtitle =>
      'Planifiez une journée sur une grille horaire.';

  @override
  String get timelineAllDay => 'Toute la journée';

  @override
  String get timelineBeforeHours => 'Avant les heures visibles';

  @override
  String get timelineAfterHours => 'Après les heures visibles';

  @override
  String get timelineVisibleHours => 'Heures visibles';

  @override
  String get timelineStartHour => 'Début';

  @override
  String get timelineEndHour => 'Fin';

  @override
  String get timelineZoomOut => 'Dézoomer';

  @override
  String get timelineZoomIn => 'Zoomer';

  @override
  String timelineAddTimedHint(String time) {
    return 'Tâche à $time';
  }

  @override
  String get timelineAddAllDayHint => 'Tâche toute la journée';

  @override
  String get timelineNoAllDayTasks => 'Aucune tâche toute la journée';

  @override
  String get timelineNoTimedTasks => 'Aucune tâche horaire';

  @override
  String get timelinePreviousDay => 'Jour précédent';

  @override
  String get timelineNextDay => 'Jour suivant';

  @override
  String get timelinePickDate => 'Choisir une date';

  @override
  String get upcomingPreviousPeriod => 'Période précédente';

  @override
  String get upcomingNextPeriod => 'Période suivante';

  @override
  String get upcomingOpenDatePicker => 'Ouvrir le sélecteur de date';

  @override
  String upcomingTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches',
      one: '1 tâche',
      zero: 'Aucune tâche',
    );
    return '$_temp0';
  }

  @override
  String screenTodayFocusSummary(int planned, int completed, String focus) {
    return 'Charge de focus : $planned intervalles - Terminé : $completed - Focus : $focus';
  }

  @override
  String get screenUpcomingSubtitle => 'Tâches planifiées après aujourd\'hui.';

  @override
  String screenUpcomingSelectedSubtitle(String date) {
    return 'Tâches prévues pour $date.';
  }

  @override
  String get noTasksHere => 'Aucune tâche ici';

  @override
  String get noUpcomingTasks => 'Aucune tâche datée';

  @override
  String get noTasksForDay => 'Aucune tâche prévue ce jour';

  @override
  String failedToLoadTasks(Object error) {
    return 'Impossible de charger les tâches : $error';
  }

  @override
  String get searchTasks => 'Rechercher des tâches';

  @override
  String get searchStartTyping =>
      'Commencez à taper pour rechercher des tâches';

  @override
  String get searchNoMatches => 'Aucune tâche correspondante';

  @override
  String failedToSearchTasks(Object error) {
    return 'Impossible de rechercher les tâches : $error';
  }

  @override
  String get previousMonth => 'Mois précédent';

  @override
  String get nextMonth => 'Mois suivant';

  @override
  String get clearDateFilter => 'Effacer le filtre de date';

  @override
  String get weekMon => 'Lun';

  @override
  String get weekTue => 'Mar';

  @override
  String get weekWed => 'Mer';

  @override
  String get weekThu => 'Jeu';

  @override
  String get weekFri => 'Ven';

  @override
  String get weekSat => 'Sam';

  @override
  String get weekSun => 'Dim';

  @override
  String get browseTitle => 'Explorer';

  @override
  String get unifiedAccount => 'Compte unifié';

  @override
  String accountUnavailable(Object error) {
    return 'Compte indisponible : $error';
  }

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get deleteAccountConfirmation =>
      'Cela supprimera définitivement votre compte, vos données cloud ainsi que vos tâches, projets et historique de concentration locaux. Cette action est irréversible. Les abonnements souscrits dans la boutique ne sont pas annulés automatiquement. Si vous avez utilisé Se connecter avec Apple, révoquez séparément l’accès de Pomodoist dans les réglages de votre compte Apple.';

  @override
  String get manageSignInWithApple => 'Gérer Se connecter avec Apple';

  @override
  String get deleteAccountFinalConfirmation =>
      'Êtes-vous absolument sûr ? Ceci est la confirmation finale.';

  @override
  String deleteAccountError(Object error) {
    return 'Impossible de supprimer le compte : $error';
  }

  @override
  String get accountDeleted => 'Compte supprimé.';

  @override
  String get accountDeletedLocalCleanupError =>
      'Votre compte a été supprimé, mais les données locales n’ont pas pu être effacées. Effacez les données de l’application avant de réutiliser cet appareil.';

  @override
  String get browseSevenDays => '7 jours';

  @override
  String get browseOpenNow => 'Ouvertes maintenant';

  @override
  String get browseQueueLoading => 'Chargement des modifications en attente…';

  @override
  String get browseQueueUnavailable =>
      'Impossible de charger les modifications en attente.';

  @override
  String get browseQueueExplanation =>
      'Les modifications locales en attente d’envoi sont affichées ici. Une file vide ne confirme pas que tous les appareils sont à jour.';

  @override
  String get productivityTitle => 'Productivité';

  @override
  String get achievementsTitle => 'Réussites';

  @override
  String get allTimeLabel => 'Depuis le début';

  @override
  String get lastSevenDaysLabel => '7 derniers jours';

  @override
  String get noWeeklyStatsLabel =>
      'Aucune donnée de focus ou de tâches pour l’instant';

  @override
  String get completedFocuses => 'Focus terminés';

  @override
  String get completedTasks => 'Tâches terminées';

  @override
  String get unlocked => 'Déverrouillé';

  @override
  String get locked => 'Verrouillé';

  @override
  String get progressLabel => 'Progression';

  @override
  String get focusAchievements => 'Réussites de focus';

  @override
  String get taskAchievements => 'Réussites de tâches';

  @override
  String get comboAchievements => 'Réussites combo';

  @override
  String get focusIntervals => 'Intervalles de focus';

  @override
  String get focusTime => 'Temps de focus';

  @override
  String get openTasks => 'Tâches ouvertes';

  @override
  String get plannedIntervals => 'Intervalles planifiés';

  @override
  String get labelsTitle => 'Étiquettes';

  @override
  String get newProject => 'Nouveau projet';

  @override
  String get newLabel => 'Nouvelle étiquette';

  @override
  String get syncReadyQueue => 'File prête à synchroniser';

  @override
  String pendingLocalCommands(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commandes locales en attente',
      one: '1 commande locale en attente',
      zero: 'Aucune commande locale en attente',
    );
    return '$_temp0';
  }

  @override
  String failedToLoadProjects(Object error) {
    return 'Impossible de charger les projets : $error';
  }

  @override
  String failedToLoadLabels(Object error) {
    return 'Impossible de charger les étiquettes : $error';
  }

  @override
  String get addProject => 'Ajouter un projet';

  @override
  String get projectName => 'Nom du projet';

  @override
  String get addLabel => 'Ajouter une étiquette';

  @override
  String get labelName => 'Nom de l\'étiquette';

  @override
  String couldNotAddLabel(Object error) {
    return 'Impossible d\'ajouter l\'étiquette : $error';
  }

  @override
  String projectsUnavailable(Object error) {
    return 'Projets indisponibles : $error';
  }

  @override
  String get projectsUnavailableShort => 'Projets indisponibles';

  @override
  String get noProjects => 'Aucun projet';

  @override
  String get searchProjects => 'Rechercher des projets';

  @override
  String get searchLabels => 'Rechercher des étiquettes';

  @override
  String get archivedProjectsOnly => 'Projets archivés uniquement';

  @override
  String projectsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projets',
      one: '1 projet',
    );
    return '$_temp0';
  }

  @override
  String get noLabels => 'Aucune étiquette';

  @override
  String labelsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count étiquettes',
      one: '1 étiquette',
    );
    return '$_temp0';
  }

  @override
  String get renameProject => 'Renommer le projet';

  @override
  String get archiveProject => 'Archiver le projet';

  @override
  String get restoreProject => 'Restaurer depuis les archives';

  @override
  String get deleteProject => 'Supprimer le projet';

  @override
  String get deleteLabel => 'Supprimer l\'étiquette';

  @override
  String deleteProjectConfirmation(String name) {
    return 'Supprimer \"$name\" ? Les tâches de ce projet seront déplacées vers Inbox.';
  }

  @override
  String deleteLabelConfirmation(String name) {
    return 'Supprimer \"$name\" ?';
  }

  @override
  String couldNotDeleteProject(Object error) {
    return 'Impossible de supprimer le projet : $error';
  }

  @override
  String couldNotDeleteLabel(Object error) {
    return 'Impossible de supprimer l\'étiquette : $error';
  }

  @override
  String projectsCountCompact(int count) {
    return 'Projets : $count';
  }

  @override
  String get collapseProjects => 'Réduire les projets';

  @override
  String get expandProjects => 'Développer les projets';

  @override
  String get projectFallbackTitle => 'Projet';

  @override
  String get projectSubtitle =>
      'Vue liste - tableau et calendrier sont prévus.';

  @override
  String get reportsTitle => 'Rapports';

  @override
  String get reportsFocusedDay => 'Une journée concentrée jusqu\'ici';

  @override
  String get reportsThisWeek => 'Votre semaine de concentration';

  @override
  String get reportsNextAchievement => 'Prochain succès';

  @override
  String get viewAllAchievements => 'Voir tous les succès';

  @override
  String viewAllAchievementsCount(int count) {
    return 'Voir les $count';
  }

  @override
  String get allAchievementsUnlocked => 'Tous les succès sont débloqués';

  @override
  String get noAchievementsYet => 'Aucun succès pour le moment';

  @override
  String failedToLoadAchievements(Object error) {
    return 'Impossible de charger les succès : $error';
  }

  @override
  String get backToReports => 'Retour aux rapports';

  @override
  String reportsIntervalProgressSemantics(int completed, int target) {
    return '$completed intervalles de concentration sur $target terminés';
  }

  @override
  String reportsIntervalCountSemantics(int completed) {
    return '$completed intervalles de concentration terminés ; aucune estimation des tâches';
  }

  @override
  String reportsWeeklyChartSemantics(String summary) {
    return 'Temps de concentration des 7 derniers jours : $summary';
  }

  @override
  String failedToLoadReports(Object error) {
    return 'Impossible de charger les rapports : $error';
  }

  @override
  String get taskNotFound => 'Tâche introuvable';

  @override
  String get taskTitleHint => 'Titre de la tâche';

  @override
  String get taskComment => 'Commentaire';

  @override
  String get taskCommentHint => 'Ajouter un commentaire';

  @override
  String get subtasks => 'Sous-tâches';

  @override
  String get addSubtask => 'Ajouter une sous-tâche';

  @override
  String get addSubtaskHint => 'Ajouter une sous-tâche';

  @override
  String get noSubtasks => 'Aucune sous-tâche pour le moment.';

  @override
  String get makeParentTask => 'Transformer en tâche parente';

  @override
  String couldNotMoveTask(Object error) {
    return 'Impossible de déplacer la tâche : $error';
  }

  @override
  String get scheduleTitle => 'Planification';

  @override
  String get allDay => 'Toute la journée';

  @override
  String get timedBlock => 'Bloc horaire';

  @override
  String get recurrenceWorkdays => 'En semaine';

  @override
  String get recurrenceWeekends => 'Week-end';

  @override
  String get recurrenceAllDays => 'Tous les jours';

  @override
  String get recurrenceFirstDate => 'Première date';

  @override
  String get recurrenceNextDate => 'Prochaine répétition';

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
  String get noDate => 'Sans date';

  @override
  String get calendarNotLinked => 'Calendrier non lié';

  @override
  String get calendarLinked => 'Calendar lié';

  @override
  String focusProgress(int completed, int total) {
    return '$completed/$total focus';
  }

  @override
  String get startFocus => 'Démarrer le focus';

  @override
  String get focusStarted => 'Focus démarré';

  @override
  String get taskReopened => 'Tâche rouverte';

  @override
  String get taskCompleted => 'Tâche terminée';

  @override
  String get taskDeleted => 'Tâche supprimée';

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
  String get markOpen => 'Marquer ouverte';

  @override
  String get markComplete => 'Marquer terminée';

  @override
  String get focusHistory => 'Historique de focus';

  @override
  String failedToLoadTask(Object error) {
    return 'Impossible de charger la tâche : $error';
  }

  @override
  String get noFocusIntervals => 'Aucun intervalle de focus pour le moment.';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get tomorrow => 'Demain';

  @override
  String get yesterday => 'Hier';

  @override
  String get clearDate => 'Effacer la date';

  @override
  String priority(int priority) {
    return 'Priorité $priority';
  }

  @override
  String get focusTitle => 'Focus';

  @override
  String focusLoadError(Object error) {
    return 'Impossible de charger la concentration : $error';
  }

  @override
  String get focusViewFull => 'Complet';

  @override
  String get focusViewMinimal => 'Minimal';

  @override
  String get focusSwitchToFullView => 'Passer en mode Complet';

  @override
  String get focusSwitchToMinimalView => 'Passer en mode Minimal';

  @override
  String get focusActionFailed =>
      'Impossible de mettre à jour Focus. Réessayez.';

  @override
  String get noActiveSession => 'Aucune session active';

  @override
  String get focusIdleSubtitle =>
      'Démarrez un intervalle de focus autonome ou depuis une tâche.';

  @override
  String get noPreset => 'Aucun preset';

  @override
  String get preparingFocus => 'Préparation du focus';

  @override
  String get moreFocusOptions => 'Plus d\'options de focus';

  @override
  String get moreFocusActions => 'Plus d\'actions de focus';

  @override
  String get preset => 'Preset';

  @override
  String get newPreset => 'Nouveau preset';

  @override
  String get customize => 'Personnaliser';

  @override
  String get customizePreset => 'Personnaliser le preset';

  @override
  String get startInterval => 'Démarrer l\'intervalle';

  @override
  String get intervalStarted => 'Intervalle démarré';

  @override
  String get intervalCompleted => 'Intervalle terminé';

  @override
  String get focusStopped => 'Focus arrêté';

  @override
  String get focusCompletionTitle => 'Excellent travail !';

  @override
  String get focusCompletionLinkedSubtitle =>
      'Tous les intervalles de concentration prévus pour cette tâche sont terminés.';

  @override
  String get focusCompletionStandaloneSubtitle =>
      'Votre cycle de concentration est terminé.';

  @override
  String get focusCompletionQuestion => 'Voulez-vous terminer cette tâche ?';

  @override
  String get focusCompletionCompleteTask => 'Terminer la tâche';

  @override
  String get focusCompletionKeepOpen => 'Garder la tâche ouverte';

  @override
  String get focusCompletionDone => 'Terminé';

  @override
  String get focusCompletionNextTask => 'Prochaine tâche planifiée';

  @override
  String focusCompletionTaskError(Object error) {
    return 'Impossible de terminer la tâche : $error';
  }

  @override
  String get completeInterval => 'Terminer l\'intervalle';

  @override
  String get logDistraction => 'Noter une distraction';

  @override
  String get workInterval => 'Intervalle de travail';

  @override
  String get work => 'Travail';

  @override
  String get shortBreak => 'Pause courte';

  @override
  String get breakLabel => 'Pause';

  @override
  String get longBreak => 'Pause longue';

  @override
  String readyLabel(String label) {
    return 'Prêt : $label';
  }

  @override
  String get readyShort => 'Prêt';

  @override
  String focusTimerTotal(String duration) {
    return 'sur $duration';
  }

  @override
  String focusSessionProgress(int current, int total) {
    return 'Session $current sur $total';
  }

  @override
  String focusRhythmPreviewSummary(int count) {
    return 'Aperçu du rythme de concentration, $count étapes';
  }

  @override
  String focusRhythmSummary(
    int current,
    int total,
    String phase,
    String status,
  ) {
    return 'Rythme de concentration, étape $current sur $total : $phase, $status';
  }

  @override
  String focusTimerSummary(
    String phase,
    String status,
    String remaining,
    String total,
  ) {
    return '$phase, $status, $remaining restantes, $total au total';
  }

  @override
  String get focusStatusRunning => 'En cours';

  @override
  String get focusStatusPaused => 'En pause';

  @override
  String focusWorkProgress(int completed, int total) {
    return '$completed/$total travail';
  }

  @override
  String intervalNumber(int number) {
    return 'Intervalle $number';
  }

  @override
  String focusIntervalSummary(int completed, int total, int number) {
    return '$completed/$total travail - Intervalle $number';
  }

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Reprendre';

  @override
  String get presetForNextIntervals => 'Preset pour les prochains intervalles';

  @override
  String usePreset(String name) {
    return 'Utiliser $name';
  }

  @override
  String minutesWork(int minutes) {
    return '${minutes}m travail';
  }

  @override
  String minutesShort(int minutes) {
    return '${minutes}m court';
  }

  @override
  String minutesLong(int minutes) {
    return '${minutes}m long';
  }

  @override
  String longEvery(int count) {
    return 'Long tous les $count';
  }

  @override
  String get autoBreaks => 'Pauses auto';

  @override
  String get autoWork => 'Travail auto';

  @override
  String get noPause => 'Sans pause';

  @override
  String get focusPauseUnavailable =>
      'La pause n’est pas disponible pour ce preset';

  @override
  String get strict => 'Strict';

  @override
  String get flexible => 'Flexible';

  @override
  String get name => 'Nom';

  @override
  String get workField => 'Travail';

  @override
  String get shortField => 'Court';

  @override
  String get longField => 'Long';

  @override
  String get every => 'Tous';

  @override
  String get minutesSuffix => 'min';

  @override
  String get makeDefault => 'Par défaut';

  @override
  String get autoStartBreaks => 'Démarrer les pauses automatiquement';

  @override
  String get autoStartWork => 'Démarrer le travail automatiquement';

  @override
  String get allowPause => 'Autoriser la pause';

  @override
  String get strictMode => 'Mode strict';

  @override
  String get nameRequired => 'Le nom est requis';

  @override
  String get nameMustBeUnique => 'Le nom doit être unique';

  @override
  String get googleCalendarTitle => 'Google Calendar';

  @override
  String get googleCalendarConnectedSubtitle =>
      'La synchronisation bidirectionnelle est active pour le calendrier Pomodoist.';

  @override
  String get googleCalendarDisconnectedSubtitle =>
      'Connectez un compte Google pour synchroniser les tâches planifiées.';

  @override
  String get googleCalendarConnectedOnAnotherDeviceSubtitle =>
      'La synchronisation Google Calendar s’exécute sur un autre appareil. Les données Pomodoist continuent de se synchroniser ici.';

  @override
  String get syncNow => 'Synchroniser';

  @override
  String get useThisDevice => 'Utiliser cet appareil';

  @override
  String get connect => 'Connecter';

  @override
  String get disconnect => 'Déconnecter';

  @override
  String failedToLoadIntegration(Object error) {
    return 'Impossible de charger l\'intégration : $error';
  }

  @override
  String googleCalendarFailed(String message) {
    return 'Google Calendar a échoué : $message';
  }

  @override
  String get googleAuthRequired =>
      'L\'autorisation Google Calendar est requise. Connectez-vous à nouveau puis lancez la synchronisation.';

  @override
  String get googleCalendarRateLimited =>
      'La limite de requêtes de Google Calendar est atteinte. Attendez quelques minutes avant de relancer la synchronisation.';

  @override
  String get googleCalendarSyncFailed =>
      'La synchronisation de Google Calendar a échoué. Réessayez plus tard.';

  @override
  String get googleSignInNotConfigured =>
      'Google Sign-In n\'est pas configuré. Définissez GOOGLE_CLIENT_ID et GOOGLE_REVERSED_CLIENT_ID pour cette cible iOS.';

  @override
  String get googleCallbackNotConfigured =>
      'Le callback Google Sign-In n\'est pas configuré. Définissez GOOGLE_REVERSED_CLIENT_ID dans ios/Flutter/GoogleOAuth.xcconfig.';

  @override
  String get googleWebButtonFirst =>
      'Sur le web, cliquez d\'abord sur le bouton de connexion Google, puis sur Connecter.';

  @override
  String get googleAccessDenied =>
      'L\'accès Google est refusé. Ajoutez ce compte comme utilisateur de test OAuth ou publiez et vérifiez l\'app OAuth.';

  @override
  String get status => 'Statut';

  @override
  String get account => 'Compte';

  @override
  String get calendar => 'Calendrier';

  @override
  String get calendarId => 'ID du calendrier';

  @override
  String get lastSync => 'Dernière sync';

  @override
  String get notConnected => 'Non connecté';

  @override
  String get notCreated => 'Non créé';

  @override
  String get never => 'Jamais';

  @override
  String durationMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get projectIcon => 'Icône du projet';

  @override
  String projectIconOption(int number) {
    return 'Icône $number';
  }

  @override
  String get projectColor => 'Couleur du projet';

  @override
  String projectColorOption(int number) {
    return 'Couleur $number';
  }

  @override
  String get addProjectToFavorites => 'Ajouter le projet aux favoris';

  @override
  String get removeProjectFromFavorites => 'Retirer le projet des favoris';

  @override
  String get timelineProjectsMenu => 'Gérer les projets de la chronologie';

  @override
  String get timelineShowProject => 'Afficher le projet dans la chronologie';

  @override
  String get timelineHideProject => 'Masquer le projet temporaire';

  @override
  String get timelineCollapseProject => 'Réduire la branche du projet';

  @override
  String get timelineExpandProject => 'Développer la branche du projet';

  @override
  String get timelineCurrentTime => 'Heure actuelle';

  @override
  String couldNotUpdateProject(Object error) {
    return 'Impossible de mettre à jour le projet : $error';
  }

  @override
  String get commonDone => 'Terminé';

  @override
  String get taskSelect => 'Sélectionner';

  @override
  String taskSelectedCount(int count) {
    return '$count sélectionnées';
  }

  @override
  String get taskSelectAll => 'Tout sélectionner';

  @override
  String get taskDeselectAll => 'Tout désélectionner';

  @override
  String get taskDue => 'Échéance';

  @override
  String get taskProject => 'Projet';

  @override
  String get taskLabels => 'Étiquettes';

  @override
  String get taskPriority => 'Priorité';

  @override
  String get taskMore => 'Plus';

  @override
  String get taskSchedule => 'Planifier';

  @override
  String get taskMove => 'Déplacer';

  @override
  String get taskChangeProject => 'Changer de projet';

  @override
  String get taskDuplicate => 'Dupliquer';

  @override
  String get taskDuplicateTitle => 'Dupliquer les tâches';

  @override
  String get taskDuplicateSelectedOnly => 'Sélectionnées uniquement';

  @override
  String get taskDuplicateWithSubtasks => 'Avec les sous-tâches';

  @override
  String get taskWeekend => 'Ce week-end';

  @override
  String get taskNextWeek => 'La semaine prochaine';

  @override
  String get taskEnterDue => 'Saisir une échéance ou une heure';

  @override
  String get taskInvalidDue => 'Saisissez une date ou une heure valide';

  @override
  String get taskClearDue => 'Effacer l’échéance';

  @override
  String get taskDeleteSelectedTitle => 'Supprimer les tâches sélectionnées ?';

  @override
  String get taskDeleteSelectedMessage =>
      'Vous pouvez annuler cette action pendant 7 secondes.';

  @override
  String get taskCompleteSelected => 'Terminer la sélection';

  @override
  String get taskReopenSelected => 'Rouvrir la sélection';

  @override
  String taskActionFailedCount(int count) {
    return '$count tâches n’ont pas pu être modifiées';
  }

  @override
  String get voiceCollapse => 'Réduire le panneau vocal';

  @override
  String get voiceExpand => 'Développer le panneau vocal';

  @override
  String get voiceMovePanel => 'Déplacer le panneau vocal';

  @override
  String get themeClassic => 'Classique';

  @override
  String get themeOcean => 'Océan';

  @override
  String get themeForest => 'Forêt';

  @override
  String get themeCustomize => 'Personnaliser';

  @override
  String get themeEditorTitle => 'Modifier le thème';

  @override
  String get themeLivePreview =>
      'Les modifications apparaissent dans toute l’application. Annuler rétablit votre thème précédent.';

  @override
  String get themeSaveError =>
      'Impossible d’enregistrer le thème. Vos modifications sont conservées dans l’éditeur ; réessayez.';

  @override
  String get themeLoadError => 'Impossible de charger vos thèmes.';

  @override
  String get themeColorsSurfaces => 'Fond et surfaces';

  @override
  String get themeColorsText => 'Texte';

  @override
  String get themeColorsAccent => 'Accent';

  @override
  String get themeColorsStatus => 'Couleurs d’état';

  @override
  String get themeInvalidHex =>
      'Saisissez une couleur HEX à six chiffres, par exemple #2563EB.';

  @override
  String get themeLowContrast =>
      'Contraste faible : certains textes risquent d’être difficiles à lire.';

  @override
  String get themePreviewTask => 'Planifiez votre journée';

  @override
  String get themePreviewSecondary => 'Un peu de concentration chaque jour.';

  @override
  String get themeColorCanvas => 'Fond';

  @override
  String get themeColorSurface => 'Surface';

  @override
  String get themeColorSurfaceTint => 'Surface secondaire';

  @override
  String get themeColorSurfaceHover => 'Surface au survol';

  @override
  String get themeColorPrimaryText => 'Texte principal';

  @override
  String get themeColorSecondaryText => 'Texte secondaire';

  @override
  String get themeColorMutedText => 'Texte atténué';

  @override
  String get themeColorBorder => 'Bordure';

  @override
  String get themeColorAccent => 'Texte et icônes d’accent';

  @override
  String get themeColorAccentFill => 'Remplissage d’accent';

  @override
  String get themeColorAccentTint => 'Remplissage d’accent doux';

  @override
  String get themeColorWarning => 'Avertissement';

  @override
  String get themeColorInfo => 'Information';

  @override
  String get themeColorSuccess => 'Réussite';

  @override
  String get themeColorError => 'Erreur';

  @override
  String get themeColorOverdue => 'En retard';

  @override
  String get themeColorOnAccent => 'Texte sur remplissage d’accent';

  @override
  String get themeColorOnError => 'Texte sur remplissage d’erreur';

  @override
  String get todayShowTaskDetails => 'Afficher les détails des tâches';

  @override
  String todayTaskSummary(int tasks, int planned, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      tasks,
      locale: localeName,
      other: '$tasks tâches',
      one: '$tasks tâche',
    );
    return '$_temp0 · Sessions prévues : $planned · Concentration : $time';
  }

  @override
  String get todayFocusingOn => 'Concentration sur';

  @override
  String get openFocus => 'Ouvrir Focus';

  @override
  String todayCompletedTasks(int count) {
    return 'Terminées aujourd’hui · $count';
  }

  @override
  String get sidebarDaily => 'Au quotidien';

  @override
  String get sidebarViews => 'Vues';

  @override
  String get quickAddResetDetails => 'Utiliser la valeur par défaut';

  @override
  String get quickAddChangeTime => 'Modifier l’heure';

  @override
  String get quickAddProjectNameUnsupported =>
      'Ce nom de projet ne peut pas être inséré sans modification.';

  @override
  String get themeSepia => 'Sépia';

  @override
  String get themeGraphite => 'Graphite';

  @override
  String get themeCustom => 'Custom';

  @override
  String get themeResetToClassic => 'Rétablir Classique';

  @override
  String get themeBackgroundKindTitle => 'Arrière-plan';

  @override
  String get themeBackgroundColor => 'Couleur';

  @override
  String get themeBackgroundPhoto => 'Photo';

  @override
  String get themeBackgroundGlass => 'Verre macOS';

  @override
  String get themeBackgroundGlassHint =>
      'S’applique à toute l’application et à l’ajout rapide. macOS contrôle le flou ; le curseur ajuste la teinte de la palette.';

  @override
  String get themeBackgroundGlassUnavailable =>
      'Disponible dans l’application macOS. Un arrière-plan uni est utilisé sur cette plateforme.';

  @override
  String get themeBackgroundTitle => 'Image de fond';

  @override
  String get themeBackgroundMainOnly => 'Zone principale uniquement';

  @override
  String get themeBackgroundWholeApp => 'Toute l’application';

  @override
  String get themeBackgroundSeparate => 'Fonds distincts';

  @override
  String get themeBackgroundMain => 'Zone principale';

  @override
  String get themeBackgroundSidebar => 'Barre latérale';

  @override
  String get themeBackgroundQuickAdd => 'Ajout rapide';

  @override
  String get themeBackgroundChoose => 'Choisir une photo';

  @override
  String get themeBackgroundReplace => 'Remplacer la photo';

  @override
  String get themeBackgroundRemove => 'Supprimer la photo';

  @override
  String get themeBackgroundDim => 'Assombrissement';

  @override
  String get themeBackgroundBlur => 'Flou';

  @override
  String get themeBackgroundEmpty => 'Aucune photo';

  @override
  String get themeBackgroundImageError =>
      'Impossible d’ouvrir cette image. Choisissez une autre photo.';

  @override
  String get themeBackgroundTooLarge =>
      'Choisissez une image de 50 Mo maximum.';

  @override
  String get themeBackgroundLoading => 'Préparation de l’image…';

  @override
  String get settingsTaskListStyle => 'Style des lignes de tâches';

  @override
  String get settingsTaskListStyleDescription =>
      'Choisissez la nouvelle présentation ou les lignes classiques.';

  @override
  String get settingsTaskListModern => 'Moderne';

  @override
  String get settingsTaskListClassic => 'Classique';

  @override
  String get settingsTaskRowSpacing => 'Espacement des tâches';

  @override
  String get settingsTaskRowSpacingCompact => 'Compact';

  @override
  String get settingsTaskRowSpacingComfortable => 'Confortable';

  @override
  String get settingsTaskRowSpacingSpacious => 'Aéré';

  @override
  String get settingsSaveError =>
      'Impossible d’enregistrer le réglage. Réessayez.';

  @override
  String get focusCompletionCompleteAndNext =>
      'Terminer et commencer la suivante';

  @override
  String get focusCompletionStartNext => 'Commencer la tâche suivante';

  @override
  String get focusCompletionRetry => 'Réessayer';

  @override
  String get searchAllProjects => 'Tous les projets';

  @override
  String get searchStatusOpen => 'En cours';

  @override
  String get searchStatusCompleted => 'Terminées';

  @override
  String get searchStatusAll => 'Tous les statuts';

  @override
  String get searchClearFilters => 'Effacer les filtres';

  @override
  String get searchEmptyDescription =>
      'Recherchez par titre ou description, puis filtrez par projet ou statut.';

  @override
  String get searchNoMatchesDescription =>
      'Essayez une autre expression ou effacez les filtres. Vous pouvez aussi créer une tâche avec ce texte.';

  @override
  String get searchCreateTask => 'Créer une tâche avec ce texte';

  @override
  String get taskListLoadError =>
      'Impossible de charger les tâches. Réessayez.';

  @override
  String get inboxEmptyTitle => 'Votre boîte de réception est vide';

  @override
  String get inboxEmptyDescription =>
      'Notez une idée ici et décidez plus tard quand y travailler.';

  @override
  String get todayEmptyTitle => 'Rien de prévu pour aujourd’hui';

  @override
  String get todayEmptyDescription =>
      'Ajoutez une tâche pour commencer la journée.';

  @override
  String get todayEmptyCompletedTitle => 'La liste du jour est vide';

  @override
  String get todayEmptyCompletedDescription =>
      'Vos tâches terminées sont conservées ci-dessous. Ajoutez-en une autre quand vous le souhaitez.';

  @override
  String get projectEmptyTitle => 'Ce projet ne contient pas encore de tâches';

  @override
  String get projectEmptyDescription =>
      'Ajoutez la première étape vers l’objectif du projet.';

  @override
  String get commandSearchPlaceholder =>
      'Rechercher des tâches, projets et actions';

  @override
  String get commandSearchTasks => 'Tâches';

  @override
  String get commandSearchActions => 'Actions';

  @override
  String get commandSearchDictateTask => 'Dicter une tâche';

  @override
  String get commandSearchAllResults => 'Voir tous les résultats';

  @override
  String get commandSearchEnablePomo => 'Activer Pomo';

  @override
  String get commandSearchDisablePomo => 'Désactiver Pomo';

  @override
  String get commandSearchHint =>
      '↑ ↓ Parcourir · Entrée Ouvrir · Échap Fermer';

  @override
  String get commandSearchNoMatches =>
      'Aucune tâche ni aucun projet correspondant.';

  @override
  String get overdueTitle => 'En retard';

  @override
  String overdueTaskCount(int count) {
    return '$count tâches en retard';
  }

  @override
  String get overdueReview => 'Examiner';

  @override
  String get overdueEmpty => 'Aucune tâche en retard';

  @override
  String get taskFocusSwitchTitle => 'Changer de tâche de concentration ?';

  @override
  String taskFocusSwitchMessage(String task) {
    return 'La session actuelle sera arrêtée. Commencer une session pour « $task » ?';
  }

  @override
  String get taskFocusSwitchConfirm => 'Changer';

  @override
  String get labelIcon => 'Icône de l’étiquette';

  @override
  String get labelUpdateFailed =>
      'Impossible de modifier l’étiquette. Réessayez.';

  @override
  String get labelNotFound => 'Étiquette introuvable';

  @override
  String get labelTasksSubtitle =>
      'Tâches portant cette étiquette dans tous les projets';

  @override
  String labelIconOption(String icon) {
    String _temp0 = intl.Intl.selectLogic(icon, {
      'tag': 'Étiquette',
      'bookmark': 'Signet',
      'flag': 'Drapeau',
      'bolt': 'Boulon',
      'lightbulb': 'Ampoule',
      'clock': 'Horloge',
      'bell': 'Cloche',
      'pin': 'Épingle',
      'phone': 'Téléphone',
      'mail': 'Courrier',
      'link': 'Lien',
      'wrench': 'Clé',
      'other': 'Étiquette',
    });
    return '$_temp0';
  }

  @override
  String get addSubproject => 'Créer un sous-projet';

  @override
  String get moveProject => 'Déplacer le projet';

  @override
  String get projectTopLevel => 'Premier niveau';

  @override
  String get projectMoveUp => 'Monter';

  @override
  String get projectMoveDown => 'Descendre';

  @override
  String projectParentName(String name) {
    return 'Projet parent : $name';
  }

  @override
  String deleteProjectWithChildrenConfirmation(String name) {
    return 'Supprimer « $name » ? Ses sous-projets remonteront d’un niveau. Seules les tâches de ce projet seront déplacées vers Inbox.';
  }

  @override
  String get accountNickname => 'Pseudo';

  @override
  String get accountChangeNickname => 'Modifier le pseudo';

  @override
  String get accountNicknameSaveError =>
      'Impossible d’enregistrer votre pseudo. Réessayez.';

  @override
  String get notificationTaskStarting => 'La tâche commence';

  @override
  String get notificationReturnTitle => 'Pomo pense à toi';

  @override
  String get notificationReturnBody =>
      'Si tu en as l’énergie, termine une petite tâche.';

  @override
  String get notificationReturnTitle2 => 'Pomo prend de tes nouvelles';

  @override
  String get notificationReturnBody2 =>
      'Choisis la tâche la plus simple de ta liste : une seule suffit.';

  @override
  String get notificationReturnTitle3 => 'Pomo est là';

  @override
  String get notificationReturnBody3 =>
      'Tu peux commencer par une tâche que tu peux finir aujourd’hui.';

  @override
  String get notificationReturnTitle4 => 'Une soirée avec Pomo';

  @override
  String get notificationReturnBody4 =>
      'Une tâche terminée, c’est déjà un beau pas.';

  @override
  String get notificationReturnTitle5 => 'Un rappel de Pomo';

  @override
  String get notificationReturnBody5 =>
      'Regarde ta liste et choisis quelque chose de faisable ce soir.';

  @override
  String get notificationFocusChannel => 'Concentration';

  @override
  String get notificationFocusDescription =>
      'Notifications de fin des intervalles de concentration';

  @override
  String get notificationReturnChannel => 'Rappels de retour';

  @override
  String get notificationReturnDescription =>
      'Rappels discrets pour revenir à Pomodoist';

  @override
  String get notificationTaskChannel => 'Début de tâche';

  @override
  String get notificationTaskDescription => 'Notifications de début des tâches';

  @override
  String get notificationOpenApp => 'Ouvrir Pomodoist';

  @override
  String get notificationFocusCompleted =>
      'Intervalle de concentration terminé';

  @override
  String get notificationLongBreakCompleted => 'Longue pause terminée';

  @override
  String get notificationBreakCompleted => 'Pause terminée';

  @override
  String get updateTitle => 'Mise à jour de Pomodoist';

  @override
  String get updateAction => 'Mettre à jour';

  @override
  String get updateCheck => 'Rechercher des mises à jour';

  @override
  String get updateSettings => 'Mises à jour';

  @override
  String get updateReceiveRc => 'Recevoir les versions candidates (RC)';

  @override
  String get updateStableChannel => 'Canal : versions stables';

  @override
  String get updateRcChannel => 'Canal : versions stables et RC';

  @override
  String get updateRcHelp =>
      'Les versions RC peuvent contenir des bugs. Les versions alpha et bêta sont exclues.';

  @override
  String get updateRestart =>
      'L’application va redémarrer. Vos données seront conservées.';

  @override
  String get updateNotes => 'Notes de version';

  @override
  String get updateOwnerManaged =>
      'Cette version est mise à jour par son propriétaire pour préserver sa configuration serveur. Demandez-lui la dernière version.';

  @override
  String get updateUnsupported =>
      'Les mises à jour automatiques sont disponibles dans l’AppImage Linux officielle. Utilisez votre gestionnaire de paquets pour les autres versions.';

  @override
  String updateVersion(String value) {
    return 'Version $value';
  }

  @override
  String get updatePhaseIdle => 'Vous pouvez vérifier à tout moment.';

  @override
  String get updatePhaseChecking => 'Vérification des versions…';

  @override
  String get updatePhaseAvailable => 'Une nouvelle version est disponible';

  @override
  String get updatePhaseDownloading => 'Téléchargement de la mise à jour…';

  @override
  String get updatePhaseVerifying => 'Vérification de l’intégrité…';

  @override
  String get updatePhaseInstalling =>
      'Préparation de l’installation et du redémarrage…';

  @override
  String get updatePhaseUpToDate =>
      'Vous disposez de la dernière version compatible.';

  @override
  String get updatePhaseFailed => 'La mise à jour n’a pas pu être terminée';

  @override
  String achievementFocusSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Terminer $count séances de concentration',
      one: 'Terminer 1 séance de concentration',
    );
    return '$_temp0';
  }

  @override
  String achievementTaskSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Terminer $count tâches',
      one: 'Terminer 1 tâche',
    );
    return '$_temp0';
  }

  @override
  String get achievementDayNotWastedSubtitle =>
      'Terminer une séance de concentration et une tâche en une journée';

  @override
  String get achievementFocusPlusCheckSubtitle =>
      'Terminer 3 séances de concentration et 3 tâches en une journée';

  @override
  String get achievementNoFussSubtitle =>
      'Terminer 5 séances de concentration en une journée sans arrêt';

  @override
  String get achievementCleanEntrySubtitle =>
      'Terminer une tâche après sa séance de concentration associée';

  @override
  String get achievementTomatoClosedSubtitle =>
      'Terminer une tâche le jour de sa séance de concentration';

  @override
  String achievementTitle(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'focus_1': 'Première tomate',
      'focus_5': 'Échauffement',
      'focus_10': 'Concentration trouvée',
      'focus_25': 'Service de tomates',
      'focus_50': 'Mode activé',
      'focus_100': 'Ceinture rouge',
      'focus_250': 'Racines profondes',
      'focus_500': 'Maître du minuteur',
      'focus_1000': 'Millième tomate',
      'focus_5000': 'Cultivateur de concentration',
      'focus_10000': 'Plantation d’attention',
      'focus_50000': 'Empire de la tomate',
      'focus_100000': 'Superesprit rouge',
      'focus_1000000': 'Singularité de la tomate',
      'task_1': 'Première coche',
      'task_5': 'La liste a tremblé',
      'task_10': 'Case heureuse',
      'task_25': 'La pile diminue',
      'task_50': 'Maître des coches',
      'task_100': 'Derniers détails réglés',
      'task_250': 'Liste sous contrôle',
      'task_500': 'K.-O. au bureau',
      'task_1000': 'Mille coches',
      'task_5000': 'Archiviste des victoires',
      'task_10000': 'Machine à cocher',
      'task_50000': 'Bureau des affaires résolues',
      'task_100000': 'Souverain des listes',
      'task_1000000': 'Dernière coche',
      'combo_day_not_wasted': 'Journée bien remplie',
      'combo_focus_plus_check': 'Concentration + coche',
      'combo_no_fuss': 'Sans agitation',
      'combo_clean_entry': 'Entrée parfaite',
      'combo_tomato_closed_question': 'La tomate a réglé l’affaire',
      'other': 'Succès',
    });
    return '$_temp0';
  }

  @override
  String get focusPresetDeepWork => 'Travail en profondeur';

  @override
  String get focusPresetShortSprint => 'Sprint court';

  @override
  String csvImportIssueRow(int row, String message) {
    return 'Ligne $row : $message';
  }

  @override
  String csvImportIssueMessage(String code, String value) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'fileTooLarge': 'Le fichier CSV dépasse 16 Mio.',
      'invalidUtf8': 'Le CSV doit être encodé en UTF-8 valide.',
      'missingHeader': 'L’en-tête CSV est manquant.',
      'malformed': 'Format CSV incorrect.',
      'unknownHeader': 'En-tête inconnu « $value ».',
      'duplicateHeader': 'En-tête en double « $value ».',
      'contentHeaderRequired': 'L’en-tête content est obligatoire.',
      'tooManyTasks': 'Le CSV ne peut pas contenir plus de 1000 tâches.',
      'tooManyFields': 'La ligne contient plus de champs que l’en-tête.',
      'contentRequired': 'content est obligatoire.',
      'invalidPriority': 'priority doit être un entier de 1 à 4.',
      'invalidDate': '$value doit utiliser YYYY-MM-DD.',
      'mixedSchedule':
          'La date d’échéance ne peut pas être combinée à un horaire.',
      'timedFieldsRequired':
          'Un horaire nécessite start_at, end_at et time_zone.',
      'invalidTimestamp':
          '$value doit être en RFC3339 avec un décalage UTC explicite.',
      'invalidTimeZone': 'time_zone doit être un nom IANA valide.',
      'endBeforeStart': 'end_at doit être après start_at.',
      'invalidWeekdays':
          'recurrence_weekdays — Pour week, indiquez des jours distincts de 1 à 7 séparés par |.',
      'invalidRecurrence': 'recurrence doit être day, week ou month.',
      'invalidInteger': '$value doit être un entier de 1 à 999.',
      'intervalWithoutRecurrence': 'recurrence_interval nécessite recurrence.',
      'recurrenceWithoutSchedule':
          'recurrence nécessite une date ou un horaire.',
      'doneTask': 'Les tâches terminées ne peuvent pas être importées.',
      'invalidKey': 'Le format de $value est incorrect.',
      'empty': 'Le CSV ne contient aucune tâche.',
      'duplicateKey': 'Clé en double « $value ».',
      'parentCycle': 'Les références parent_key forment un cycle.',
      'missingParent': 'parent_key « $value » n’existe pas.',
      'childProject':
          'Une sous-tâche doit utiliser le même projet que sa tâche parente.',
      'other': 'Le fichier n’a pas pu être importé.',
    });
    return '$_temp0';
  }

  @override
  String billingOfferDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String billingOfferMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois',
      one: '1 mois',
    );
    return '$_temp0';
  }

  @override
  String billingOfferYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '1 an',
    );
    return '$_temp0';
  }

  @override
  String billingTrialFree(String duration) {
    return 'Gratuit pendant $duration';
  }

  @override
  String billingTrialRenewal(String price) {
    return 'Puis $price. Renouvellement automatique sauf résiliation.';
  }

  @override
  String get billingReturnBadge => 'Revenir à Pro';

  @override
  String billingReturnSubtitle(String duration, String price) {
    return 'Pendant $duration, puis $price. Renouvellement automatique sauf résiliation.';
  }

  @override
  String billingReturnPending(String date) {
    return 'Votre réduction est réservée jusqu’au $date. Si l’achat a été annulé, vous pourrez réessayer ensuite.';
  }

  @override
  String get billingReturnFailed =>
      'Impossible de vérifier votre offre de retour. Réessayez.';

  @override
  String get billingTryFree => 'Essai gratuit';

  @override
  String get collaborationShareProject => 'Partager le projet';

  @override
  String get collaborationShareIntro =>
      'Invitez des personnes à travailler ensemble sur ce projet. Les membres peuvent modifier, les observateurs peuvent consulter.';

  @override
  String get collaborationShareStart => 'Partager';

  @override
  String get collaborationShareInProgress =>
      'Partage… synchronisation des derniers changements';

  @override
  String get collaborationMembers => 'Membres';

  @override
  String get collaborationPendingInvitations => 'Invitations en attente';

  @override
  String get collaborationRevoke => 'Révoquer';

  @override
  String get collaborationPublicLink => 'Lien public';

  @override
  String get collaborationPublicLinkHint =>
      'Toute personne disposant du lien peut consulter ce projet';

  @override
  String get collaborationCopyLink => 'Copier le lien';

  @override
  String get collaborationLeaveProject => 'Quitter le projet';

  @override
  String get collaborationDeleteSharedProject => 'Supprimer pour tous';

  @override
  String get collaborationMakePrivate => 'Rendre privé';

  @override
  String get collaborationOwner => 'Propriétaire';

  @override
  String get collaborationTransferOwnership => 'Transférer la propriété';

  @override
  String get collaborationRemoveMember => 'Retirer le membre';

  @override
  String get collaborationEmail => 'E-mail';

  @override
  String get collaborationInvite => 'Inviter';

  @override
  String get collaborationProjectShared => 'Projet partagé';

  @override
  String get collaborationInviteEmailFailed =>
      'Invitation enregistrée, mais l\'e-mail n\'a pas pu être envoyé';

  @override
  String collaborationInviteSent(String email) {
    return 'Invitation envoyée à $email';
  }

  @override
  String get collaborationInvitationRevoked => 'Invitation révoquée';

  @override
  String get collaborationRoleUpdated => 'Rôle mis à jour';

  @override
  String collaborationRemoveConfirm(String name) {
    return 'Retirer $name de ce projet ?';
  }

  @override
  String get collaborationMemberRemoved => 'Membre retiré';

  @override
  String collaborationTransferConfirm(String name) {
    return 'Faire de $name le propriétaire de ce projet ?';
  }

  @override
  String get collaborationOwnershipTransferred => 'Propriété transférée';

  @override
  String get collaborationLeaveConfirm => 'Quitter ce projet partagé ?';

  @override
  String get collaborationLeftProject => 'Vous avez quitté le projet';

  @override
  String get collaborationDeleteSharedConfirm =>
      'Supprimer ce projet partagé pour tous les membres ? Action irréversible.';

  @override
  String get collaborationSharedProjectDeleted => 'Projet partagé supprimé';

  @override
  String get collaborationMakePrivateConfirm =>
      'Arrêter de partager ce projet ?';

  @override
  String get collaborationMakePrivateDescription =>
      'Le projet et son contenu reviennent dans votre compte personnel. Les autres participants perdent immédiatement l\'accès.';

  @override
  String get collaborationProjectMadePrivate =>
      'Le projet est de nouveau privé';

  @override
  String get collaborationLinkCopied => 'Lien copié';

  @override
  String get collaborationRoleAdministrator => 'Administrateur';

  @override
  String get collaborationRoleMember => 'Membre';

  @override
  String get collaborationRoleObserver => 'Observateur';

  @override
  String get collaborationForbidden => 'Vous n\'avez pas la permission';

  @override
  String get collaborationSignedOut =>
      'Connectez-vous pour utiliser les projets partagés';

  @override
  String get collaborationUnavailable =>
      'Les projets partagés sont indisponibles pour le moment';

  @override
  String get collaborationError => 'Une erreur est survenue. Réessayez';

  @override
  String get collaborationSyncPending =>
      'Terminez la synchronisation de ce projet avant de le partager';

  @override
  String get collaborationMemberFallback => 'Membre';

  @override
  String get collaborationInboxTitle => 'Projets partagés et invitations';

  @override
  String get collaborationInboxSubtitle =>
      'Acceptez les invitations et suivez l\'activité des projets partagés';

  @override
  String get collaborationInvitations => 'Invitations';

  @override
  String get collaborationNoInvitations => 'Aucune invitation en attente';

  @override
  String get collaborationAccept => 'Accepter';

  @override
  String get collaborationNotifications => 'Notifications';

  @override
  String get collaborationMarkAllRead => 'Tout marquer comme lu';

  @override
  String get collaborationNoNotifications => 'Aucune notification';

  @override
  String get collaborationNotificationInvitation =>
      'Invitation à un projet partagé';

  @override
  String get collaborationNotificationDiscussion =>
      'Nouveau commentaire dans un projet partagé';

  @override
  String get collaborationNotificationAssignment =>
      'Une tâche vous a été assignée';

  @override
  String get collaborationNotificationGeneric =>
      'Activité d\'un projet partagé';

  @override
  String get collaborationInvitationAccepted => 'Invitation acceptée';

  @override
  String get collaborationAssignees => 'Assignés';

  @override
  String get collaborationEditAssignees => 'Modifier les assignés';

  @override
  String get collaborationNoAssignees => 'Aucun assigné';

  @override
  String get collaborationComments => 'Commentaires';

  @override
  String get collaborationCommentHint => 'Écrire un commentaire';

  @override
  String get collaborationCommentSend => 'Envoyer';

  @override
  String get collaborationCommentDelete => 'Supprimer le commentaire';

  @override
  String get collaborationSharedBadge => 'Projet partagé';

  @override
  String get collaborationJoinTitle => 'Invitation à un projet';

  @override
  String get collaborationJoinDescription =>
      'Vous avez été invité à rejoindre un projet partagé. Acceptez l\'invitation pour l\'ajouter à vos projets.';

  @override
  String get collaborationJoinRole => 'Votre rôle';

  @override
  String get collaborationJoinAccept => 'Accepter l\'invitation';

  @override
  String get collaborationJoinOpenProject => 'Ouvrir le projet';

  @override
  String get collaborationJoinInvalid =>
      'Ce lien d\'invitation n\'est pas valide';

  @override
  String get collaborationJoinUnavailable =>
      'Cette invitation n\'est plus disponible pour votre compte';

  @override
  String get collaborationPublicNotice =>
      'Vue en lecture seule partagée par un membre Pomodoist';

  @override
  String get collaborationPublicUnavailable =>
      'Ce lien partagé n\'est plus disponible';

  @override
  String get collaborationPublicEmpty => 'Rien n\'a encore été partagé';

  @override
  String get collaborationPublicOpen => 'Ouvrir Pomodoist';

  @override
  String get collaborationPublicTasks => 'Tâches';

  @override
  String get projectInfoTitle => 'À propos du projet';

  @override
  String get projectInfoPersonal => 'Projet personnel';

  @override
  String get projectInfoYou => 'Vous';

  @override
  String get focusSessionDisplay => 'Affichage des sessions';

  @override
  String get focusSessionCompact => 'Compact';

  @override
  String get focusSessionIcons => 'Icônes';

  @override
  String focusNextInterval(String phase, String duration) {
    return 'Ensuite : $phase · $duration';
  }

  @override
  String get bottomNavigationEditingTitle => 'Modifier la barre inférieure';

  @override
  String get bottomNavigationEditingHelp =>
      'Faites glisser les icônes ci-dessous ou utilisez les flèches. Touchez une icône pour la remplacer.';

  @override
  String get bottomNavigationReplace => 'Remplacer par';

  @override
  String get bottomNavigationEditHint =>
      'Maintenez appuyé pour personnaliser la barre inférieure.';

  @override
  String get settingsBottomNavigation => 'Navigation inférieure';

  @override
  String get settingsBottomNavigationDescription =>
      'Choisissez jusqu’à cinq sections, leur ordre et le style de navigation. Enregistré sur cet appareil.';

  @override
  String get settingsBottomNavigationSoft => 'Accent doux';

  @override
  String get settingsBottomNavigationLabels => 'Avec libellés';

  @override
  String get settingsBottomNavigationPreview => 'Aperçu';

  @override
  String get settingsBottomNavigationEmpty =>
      'La barre inférieure est masquée. Toutes les sections et ces réglages restent accessibles depuis le menu supérieur.';

  @override
  String settingsBottomNavigationCount(int count, int max) {
    return '$count sections sur $max';
  }

  @override
  String get settingsBottomNavigationEarlier => 'Déplacer avant';

  @override
  String get settingsBottomNavigationLater => 'Déplacer après';

  @override
  String get settingsBottomNavigationAdd => 'Ajouter une section';

  @override
  String get settingsBottomNavigationClear => 'Tout retirer';

  @override
  String get settingsBottomNavigationDefaults => 'Valeurs par défaut';

  @override
  String get settingsBottomNavigationLoadError =>
      'Impossible de charger les réglages de navigation. Réessayez.';

  @override
  String get settingsBottomNavigationEdit => 'Personnaliser';

  @override
  String get settingsBottomNavigationRemove => 'Retirer';

  @override
  String get editLabel => 'Modifier l’étiquette';

  @override
  String get labelNameTaken => 'Une étiquette portant ce nom existe déjà';

  @override
  String get labelBulkAdd => 'Ajouter aux tâches';

  @override
  String get labelBulkRemove => 'Retirer des tâches';

  @override
  String get labelColor => 'Couleur de l’étiquette';

  @override
  String get taskParentUnavailable => 'Sous-tâche · tâche parente indisponible';

  @override
  String get taskExpandSubtasks => 'Développer les sous-tâches';

  @override
  String get taskCollapseSubtasks => 'Réduire les sous-tâches';

  @override
  String taskAllSubtasksProgress(int completed, int total) {
    return 'Toutes les sous-tâches : $completed sur $total terminées';
  }

  @override
  String get taskOpenParent => 'Ouvrir la tâche parente';

  @override
  String get taskOpenFullBranch => 'Ouvrir toutes les sous-tâches';

  @override
  String taskParentPath(String path) {
    return 'Fait partie de : $path';
  }

  @override
  String get projectViewList => 'Liste';

  @override
  String get projectViewMap => 'Carte';

  @override
  String get projectShowCompleted => 'Afficher les tâches terminées';

  @override
  String get projectExpandBranch => 'Déplier la branche';

  @override
  String get projectCollapseBranch => 'Replier la branche';

  @override
  String get projectPlaceInside => 'Déplacer à l’intérieur';

  @override
  String get projectPlaceBefore => 'Déplacer avant';

  @override
  String get projectPlaceAfter => 'Déplacer après';

  @override
  String get projectCatalogSearch => 'Rechercher des projets et des tâches';

  @override
  String get settingsTaskBranchStyle => 'Apparence des sous-tâches';

  @override
  String get settingsTaskBranchConnected => 'Lignes de liaison';

  @override
  String get settingsTaskBranchGrouped => 'Bloc groupé';

  @override
  String get onboardingTasksTitle => 'Votre liste. Votre rythme.';

  @override
  String get onboardingTasksSubtitle =>
      'Choisissez le style et l’espacement de vos tâches.';

  @override
  String get onboardingThemeTitle => 'Quelle couleur pour votre journée ?';

  @override
  String get onboardingThemeSubtitle =>
      'Choisissez une palette agréable pour travailler.';

  @override
  String get onboardingModernDescription => 'Titres mis en valeur';

  @override
  String get onboardingClassicDescription => 'Liste discrète';

  @override
  String get onboardingAppearanceHint =>
      'Vous pourrez tout modifier plus tard dans les réglages.';

  @override
  String get onboardingClassicThemeDescription => 'L’accent rouge familier';

  @override
  String get onboardingOceanDescription => 'Bleu frais';

  @override
  String get onboardingForestDescription => 'Vert apaisant';

  @override
  String get onboardingSepiaDescription => 'Papier chaleureux';

  @override
  String get onboardingGraphiteDescription => 'Juste l’essentiel';

  @override
  String get onboardingThemeHint =>
      'Vous pourrez créer votre palette et votre fond dans les réglages.';

  @override
  String get onboardingPreviewSubtask => 'Noter les premières idées';

  @override
  String get learningTourInvitationTitle => 'Découvrir rapidement Pomodoist ?';

  @override
  String get learningTourInvitationBody =>
      'Découvrez comment ajouter des tâches, utiliser Focus et organiser vos projets. Cela prend environ une minute.';

  @override
  String get learningTourStart => 'Commencer';

  @override
  String get learningTourLater => 'Plus tard';

  @override
  String get learningTourClose => 'Fermer la visite';

  @override
  String get learningTourSettings => 'Faire la visite de l’application';

  @override
  String get learningTourAddTask =>
      'Touchez Ajouter une tâche pour voir où commencent les tâches. Inutile d’enregistrer une tâche d’essai.';

  @override
  String get learningTourFocusNavigation =>
      'Ouvrez Focus pour voir comment commence une session de travail.';

  @override
  String get learningTourFocusReady =>
      'Choisissez une tâche et travaillez par intervalles. Inutile de démarrer le minuteur maintenant.';

  @override
  String get learningTourProjectsNavigation =>
      'Ouvrez Projets pour voir où regrouper les tâches liées.';

  @override
  String get learningTourProjectsReady =>
      'Les projets rassemblent les tâches d’un même objectif.';

  @override
  String get learningTourSkipStep => 'Ignorer l’étape';

  @override
  String get learningTourOpenAddTask => 'Ouvrir Ajouter une tâche';

  @override
  String get learningTourOpenFocus => 'Ouvrir Focus';

  @override
  String get learningTourOpenProjects => 'Ouvrir Projets';

  @override
  String get filesTitle => 'Fichiers';

  @override
  String get filesAdd => 'Ajouter un fichier';

  @override
  String get filesEmpty => 'Aucun fichier pour le moment';

  @override
  String get filesSearch => 'Rechercher des fichiers';

  @override
  String get filesList => 'Liste';

  @override
  String get filesGallery => 'Galerie';

  @override
  String get filesAllTogether => 'Tous ensemble';

  @override
  String get filesByTask => 'Par tâches';

  @override
  String get filesProjectGroup => 'Fichiers du projet';

  @override
  String get filesAllTypes => 'Tous les types';

  @override
  String get filesImages => 'Images';

  @override
  String get filesDocuments => 'Documents';

  @override
  String get filesOther => 'Autres fichiers';

  @override
  String get filesDownload => 'Télécharger';

  @override
  String get filesDelete => 'Supprimer le fichier';

  @override
  String get filesDeleteConfirm => 'Supprimer définitivement ce fichier ?';

  @override
  String get filesUploadFailed => 'Échec de l’envoi. Réessayez.';

  @override
  String get filesRetry => 'Réessayer';

  @override
  String get filesProRequired => 'L’envoi de fichiers nécessite Pro.';

  @override
  String get filesReadOnly => 'Vous avez un accès en lecture seule.';

  @override
  String get filesUnavailable =>
      'Le stockage de fichiers est indisponible. Vérifiez votre connexion et réessayez.';

  @override
  String get filesSignIn => 'Connectez-vous pour accéder aux fichiers.';

  @override
  String get filesTooLarge => 'Les fichiers ne doivent pas dépasser 20 Mo.';

  @override
  String get filesQuotaExceeded =>
      'Votre limite d’envoi de fichiers est atteinte.';

  @override
  String get filesDeleteProjectWarning =>
      'Les fichiers joints directement à ce projet seront définitivement supprimés.';

  @override
  String get filesUpload => 'Envoi en cours';

  @override
  String get filesFinish => 'Finalisation de l’envoi';

  @override
  String get filesLoadError => 'Impossible de charger les fichiers.';

  @override
  String get filesPreview => 'Aperçu';

  @override
  String get settingsTaskCard => 'Fiche de tâche';

  @override
  String get settingsTaskCardTabs => 'Onglets';

  @override
  String get settingsTaskCardDescriptionFirst => 'Description d’abord';

  @override
  String get taskDetailsTab => 'Détails';

  @override
  String get taskDiscussionTab => 'Discussion';

  @override
  String get taskProperties => 'Propriétés';

  @override
  String get filesGrouping => 'Regroupement';

  @override
  String get taskDescriptionHint => 'Ajouter une description';

  @override
  String get projectMapExpand => 'Afficher la carte en plein écran';

  @override
  String get projectMapCollapse => 'Quitter la carte en plein écran';

  @override
  String get navHabits => 'Habitudes';

  @override
  String get habitsSubtitle => 'De petits pas, chaque jour';

  @override
  String get habitHistory => 'Les 5 derniers jours';

  @override
  String get habitNotScheduled => 'Non prévu';

  @override
  String get habitsCompletedLabel => 'Habitudes accomplies';

  @override
  String get habitNew => 'Nouvelle habitude';

  @override
  String get habitEdit => 'Modifier l’habitude';

  @override
  String get habitsActive => 'Actives';

  @override
  String get habitsFinished => 'Terminées';

  @override
  String get habitsEmpty => 'Ajoutez votre première habitude.';

  @override
  String get habitsFinishedEmpty => 'Aucune habitude terminée pour le moment.';

  @override
  String get habitsFuture => 'Les jours à venir sont en lecture seule.';

  @override
  String get habitName => 'Nom de l’habitude';

  @override
  String get habitDaily => 'Tous les jours';

  @override
  String get habitWeekdays => 'Jours de la semaine choisis';

  @override
  String get habitFrequency => 'Planning';

  @override
  String get habitTarget => 'Fois par jour';

  @override
  String get habitStart => 'Date de début';

  @override
  String get habitEnd => 'Date de fin';

  @override
  String get habitForever => 'Sans fin';

  @override
  String get habitCustom => 'Choisir une date';

  @override
  String get habitProject => 'Projet';

  @override
  String get habitNoProject => 'Aucun projet';

  @override
  String get habitReminder => 'Rappel';

  @override
  String get habitReminderTime => 'Heure du rappel';

  @override
  String get habitReminderDenied =>
      'Les notifications sont désactivées. Autorisez-les dans les réglages système.';

  @override
  String get habitReminderUnavailable =>
      'Les rappels en arrière-plan ne sont pas disponibles sur cette plateforme.';

  @override
  String get habitReminderFailed =>
      'Impossible de mettre à jour les rappels. Réessayez.';

  @override
  String get habitDeleteConfirm =>
      'Supprimer cette habitude et son historique ?';

  @override
  String get habitLoadError => 'Impossible de charger les habitudes.';

  @override
  String get habitSaveError =>
      'Impossible d’enregistrer. Vérifiez les champs et réessayez.';

  @override
  String get habitAddCheckIn => 'Ajouter une réalisation';

  @override
  String get habitUndoCheckIn => 'Annuler la dernière réalisation';

  @override
  String get habitPreviousWeek => 'Semaine précédente';

  @override
  String get habitNextWeek => 'Semaine suivante';

  @override
  String get notificationHabitChannel => 'Habitudes';

  @override
  String get notificationHabitDescription =>
      'Rappels pour les habitudes inachevées';

  @override
  String get notificationHabitTitle => 'C’est l’heure de votre habitude';

  @override
  String habitsSummary(int completed, int planned) {
    return '$completed habitudes terminées sur $planned';
  }

  @override
  String habitDurationDays(int days) {
    return '$days jours';
  }

  @override
  String get settingsAppearancePreview => 'Aperçu';

  @override
  String get settingsPreviewProject => 'Personnel';

  @override
  String get settingsPreviewLongTask =>
      'Préparer les documents et planifier les prochaines étapes';

  @override
  String get settingsPreviewCompletedTask => 'Relire les notes';

  @override
  String get habitsRemaining => 'Restantes';

  @override
  String get habitsDone => 'Terminées';

  @override
  String get habitsPlanned => 'Prévues';

  @override
  String get habitDayPeriod => 'Moment de la journée';

  @override
  String get habitPeriodAutomatic => 'Automatique';

  @override
  String get habitPeriodAnytime => 'Au fil de la journée';

  @override
  String get habitPeriodNight => 'Nuit';

  @override
  String get habitPeriodMultipleReason =>
      'L’objectif comprend plusieurs répétitions dans la journée.';

  @override
  String get habitPeriodNoTimeReason => 'Aucune heure de rappel définie.';

  @override
  String get habitPeriodReminderReason => 'Selon l’heure du rappel.';

  @override
  String habitPeriodExplanation(String period, String reason) {
    return '$period : $reason';
  }

  @override
  String get habitPeriodCustom => 'Par moments de la journée';

  @override
  String get habitPeriodTargetsHint =>
      'Choisissez un ou plusieurs moments et un objectif pour chacun. Total quotidien : 1–99.';

  @override
  String get accountAvatar => 'Avatar';

  @override
  String get accountChangeAvatar => 'Modifier l’avatar';

  @override
  String get accountAvatarInput => 'Saisissez ou collez un emoji';

  @override
  String get accountAvatarHint =>
      'Choisissez un emoji ci-dessous ou collez-en un avec le clavier.';

  @override
  String get accountAvatarInvalid => 'Saisissez un seul emoji.';

  @override
  String get accountAvatarSaveError =>
      'Impossible d’enregistrer votre avatar. Réessayez.';

  @override
  String get accountAvatarReset => 'Réinitialiser l’avatar';

  @override
  String get accountAvatarSkinTone => 'Teinte de peau';

  @override
  String get accountAvatarSmileys => 'Visages et personnes';

  @override
  String get accountAvatarAnimals => 'Animaux et nature';

  @override
  String get accountAvatarFood => 'Nourriture et boissons';

  @override
  String get accountAvatarActivities => 'Activités';

  @override
  String get accountAvatarTravel => 'Voyages et lieux';

  @override
  String get accountAvatarObjects => 'Objets';

  @override
  String get accountAvatarSymbols => 'Symboles';

  @override
  String get accountAvatarFlags => 'Drapeaux';

  @override
  String get reportsPlanEstimates =>
      'Estimations des tâches ouvertes prévues pour aujourd’hui ou avant';

  @override
  String get reportsDayInProgress => 'La journée est encore en cours';

  @override
  String get reportsFocusStats => 'Statistiques de concentration';

  @override
  String get reportsYear => 'An';

  @override
  String get reportsDailyAverage => 'Moyenne quotidienne';

  @override
  String get reportsWeekMap => 'Carte de la semaine';

  @override
  String get reportsHourHint =>
      'Durée moyenne de concentration par heure de début';

  @override
  String get reportsTwoHourHint =>
      'Durée moyenne de concentration par tranche de deux heures de début';

  @override
  String get reportsPeak => 'Pic';

  @override
  String get reportsHours => 'Par heure';

  @override
  String get reportsDays => 'Par jour';

  @override
  String get reportsWeeks => 'Par semaine';

  @override
  String get reportsMonths => 'Par mois';

  @override
  String get reportsSessions => 'Sessions';

  @override
  String get reportsFilterProject => 'Filtrer par projet';

  @override
  String get reportsTimeByProject => 'Où est passé votre temps';

  @override
  String get reportsNoProject => 'Sans projet';

  @override
  String get reportsNoTask => 'Sans tâche liée';

  @override
  String reportsUnavailableName(String name) {
    return '$name (indisponible)';
  }

  @override
  String get reportsUnknownProject => 'Projet indisponible';

  @override
  String get reportsUnknownTask => 'Tâche indisponible';

  @override
  String get reportsNoProjectFocus =>
      'Aucune session de concentration terminée sur cette période';

  @override
  String reportsProjectShare(String percent) {
    return '$percent% du temps de concentration';
  }

  @override
  String get habitIcon => 'Icône de l’habitude';

  @override
  String get habitIconEmoji => 'Émojis';

  @override
  String get habitIconIcons => 'Icônes';

  @override
  String get habitIconReset => 'Réinitialiser l’icône';

  @override
  String habitIconOption(String icon) {
    String _temp0 = intl.Intl.selectLogic(icon, {
      'bookOpen': 'Lecture',
      'dumbbell': 'Exercice',
      'footprints': 'Marche',
      'glassWater': 'Eau',
      'moon': 'Sommeil',
      'sun': 'Soleil',
      'heart': 'Santé',
      'brain': 'Apprentissage',
      'apple': 'Nutrition',
      'coffee': 'Café',
      'music': 'Musique',
      'pencil': 'Écriture',
      'code': 'Programmation',
      'leaf': 'Nature',
      'target': 'Objectif',
      'bike': 'Vélo',
      'other': 'Icône de l’habitude',
    });
    return '$_temp0';
  }

  @override
  String get settingsSynchronization => 'Synchronisation';

  @override
  String get settingsRestartSync => 'Relancer la synchronisation';

  @override
  String get settingsSyncRunning =>
      'Vérification et synchronisation des données…';

  @override
  String get settingsSyncComplete => 'Synchronisation terminée.';

  @override
  String get settingsSyncPending =>
      'Certaines modifications attendent un envoi ou une récupération.';

  @override
  String get settingsSyncFailed =>
      'Synchronisation incomplète. Une nouvelle tentative sera automatique.';

  @override
  String syncUnresolvedChanges(int rejected, int repair) {
    return 'Rejetés : $rejected. En attente de récupération : $repair.';
  }

  @override
  String get externalCalendars => 'Calendriers externes';

  @override
  String get externalCalendarHint =>
      'Afficher les événements dans le calendrier en lecture seule sur cet appareil.';

  @override
  String get externalCalendarWeb =>
      'Lecture seule dans cet onglet. Le serveur doit autoriser l’accès du navigateur (CORS).';

  @override
  String get externalName => 'Nom du calendrier';

  @override
  String get externalUsername => 'Identifiant';

  @override
  String get externalPassword => 'Mot de passe d’application';

  @override
  String get externalDeviceError =>
      'Vérifiez les autorisations et les calendriers Android disponibles.';

  @override
  String get externalReadError =>
      'Lecture impossible. Vérifiez le lien HTTPS direct, les identifiants et les droits d’accès.';

  @override
  String get externalEvent => 'Événement sans titre';

  @override
  String get outlookCalendarTitle => 'Outlook Calendar';

  @override
  String get calendarDisconnectedSubtitle =>
      'Connectez un compte pour synchroniser les tâches planifiées.';

  @override
  String calendarFailed(String message) {
    return 'Calendar a échoué : $message';
  }

  @override
  String get calendarAuthRequired =>
      'L\'autorisation Calendar est requise. Connectez-vous à nouveau puis lancez la synchronisation.';

  @override
  String get calendarRateLimited =>
      'La limite de requêtes de Calendar est atteinte. Attendez quelques minutes avant de relancer la synchronisation.';

  @override
  String get calendarSyncFailed =>
      'La synchronisation de Calendar a échoué. Réessayez plus tard.';

  @override
  String get calendarUnsupportedEvent =>
      'Certains événements liés sont récurrents ou ont été déplacés. Corrigez-les dans le calendrier pour reprendre la synchronisation.';

  @override
  String get settingsFocusSoundTitle => 'Sons de concentration';

  @override
  String get settingsFocusSoundSubtitle =>
      'Choisissez les sons de début, de pause, de reprise et de fin d’un intervalle de concentration.';

  @override
  String get settingsFocusSoundPreview => 'Écouter';

  @override
  String get settingsFocusSoundPreviewError =>
      'Impossible de lire l’extrait. Réessayez.';

  @override
  String get pomoTitle => 'Compagnon Pomo';

  @override
  String get pomoDescription => 'Un petit compagnon pour votre bureau.';

  @override
  String get pomoFocusOnly => 'Uniquement pendant la concentration';

  @override
  String get pomoQuiet => 'Mode calme';

  @override
  String get pomoQuietDescription =>
      'Réactions statiques sans animation de fond.';

  @override
  String get pomoReduceMotion => 'Réduire les mouvements de Pomo';

  @override
  String get pomoShow => 'Afficher Pomo';

  @override
  String get pomoOpenApp => 'Ouvrir l’application';

  @override
  String get pomoHide => 'Masquer Pomo';

  @override
  String get pomoResetPosition => 'Réinitialiser la position';

  @override
  String get pomoInteract =>
      'Pomo : réagir et afficher les commandes. Faites glisser pour déplacer.';

  @override
  String get pomoQuickAdd => 'Ajouter une tâche';

  @override
  String get pomoError =>
      'Pomo n’a pas pu terminer cette action. Essayez de l’afficher à nouveau dans les paramètres.';

  @override
  String get pomoShowTimer => 'Afficher le minuteur';

  @override
  String get pomoSettings => 'Réglages de Pomo';

  @override
  String get pomoSize => 'Taille';

  @override
  String get pomoSizeDecrease => 'Réduire Pomo';

  @override
  String get pomoSizeIncrease => 'Agrandir Pomo';

  @override
  String get pomoSizeReset => 'Rétablir à 100%';

  @override
  String pomoSizeEffective(int percent) {
    return 'Affiché à $percent% pour tenir sur cet écran';
  }

  @override
  String get appIconTitle => 'Icône de l’application';

  @override
  String get appIconPomo => 'Pomo';

  @override
  String get appIconClassic => 'Classique';

  @override
  String get appIconError =>
      'Impossible d’appliquer ou d’enregistrer l’icône. Réessayez.';

  @override
  String get appIconMacosHint =>
      'Modifie l’icône du Dock lorsque Pomodoist est ouvert. Finder utilise Pomo.';

  @override
  String get appIconDesktopHint =>
      'Modifie l’icône et les raccourcis Pomodoist. Les copies épinglées peuvent se mettre à jour plus tard.';

  @override
  String get appIconWebHint =>
      'Modifie l’icône de l’onglet. Le navigateur gère les icônes des applications web installées.';

  @override
  String get quickAddFocusEstimate => 'Estimation en pomodoros';

  @override
  String quickAddEstimatedPomodoros(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pomodoros',
      one: '$count pomodoro',
    );
    return '$_temp0';
  }

  @override
  String get quickAddDecreaseEstimate => 'Réduire l’estimation';

  @override
  String get quickAddIncreaseEstimate => 'Augmenter l’estimation';

  @override
  String get quickAddEstimateRange => 'Saisissez un entier de 1 à 999.';

  @override
  String quickAddEstimateFocusTime(
    String count,
    String workMinutes,
    String totalMinutes,
  ) {
    return '$count × $workMinutes min = $totalMinutes min de concentration';
  }

  @override
  String get quickAddEstimateAutomatic => 'Selon la durée de la tâche';

  @override
  String get quickAddClearEstimate => 'Effacer l’estimation';

  @override
  String get pomoLinuxChecking =>
      'Vérification de votre environnement de bureau…';

  @override
  String pomoLinuxUnavailable(String environment) {
    return 'Pomo n’est pas encore disponible dans votre environnement de bureau : $environment. Écrivez à support@pomodoist.com en précisant votre environnement.';
  }

  @override
  String get pomoLinuxWrite => 'Écrire';

  @override
  String get pomoLinuxCopyDetails => 'Copier les détails de l’environnement';

  @override
  String get pomoLinuxCopied => 'Détails de l’environnement copiés.';

  @override
  String get pomoLinuxMailError =>
      'Impossible d’ouvrir votre application de messagerie. Copiez les détails de l’environnement et envoyez-les à support@pomodoist.com.';

  @override
  String get pomoLinuxDisplayMode => 'Écran de Pomo';

  @override
  String get pomoLinuxFollowUser => 'Suivre mon écran';

  @override
  String get pomoLinuxPinned => 'Choisir un moniteur';

  @override
  String get pomoLinuxMonitor => 'Moniteur';

  @override
  String get pomoLinuxSelectMonitor => 'Sélectionner un moniteur';

  @override
  String pomoLinuxMonitorUnavailable(String monitor) {
    return '$monitor (déconnecté)';
  }

  @override
  String get pomoLinuxCrossDisplayDrag =>
      'Autoriser le déplacement entre moniteurs';

  @override
  String get pomoLinuxCrossDisplayDragDescription =>
      'Déplacez Pomo vers un autre moniteur sans changer son mode d’affichage.';

  @override
  String get pomoLinuxCrossDisplayDragPinned =>
      'Pomo reste sur le moniteur choisi. Votre préférence de déplacement est conservée pour le mode automatique.';

  @override
  String get pomoLinuxWorkspaceFollow =>
      'Sous Sway, Pomo suit l’espace de travail actif.';

  @override
  String get pomoLinuxFollowUnavailable =>
      'Le suivi automatique n’est pas disponible dans cet environnement. Choisissez un moniteur pour y maintenir Pomo.';

  @override
  String get pomoLinuxUnknownEnvironment => 'Environnement de bureau inconnu';

  @override
  String get pomoGnomeInstallDescription =>
      'Pomo a besoin de son extension GNOME Shell pour apparaître sur le bureau. Installez l’extension fournie pour votre compte utilisateur.';

  @override
  String get pomoGnomeEnableDescription =>
      'Activez l’extension Pomo dans GNOME Shell. Si les extensions utilisateur sont désactivées globalement, activez-les d’abord dans l’application Extensions.';

  @override
  String get pomoGnomeReloginDescription =>
      'L’extension est installée. Déconnectez-vous puis reconnectez-vous pour que GNOME Shell charge cette version, puis vérifiez à nouveau.';

  @override
  String get pomoGnomeUpdateDescription =>
      'Mettez à jour l’extension Pomo pour GNOME Shell afin d’utiliser cette version de Pomo.';

  @override
  String get pomoGnomeIncompatibleDescription =>
      'Cette version de GNOME Shell n’est pas prise en charge par l’extension Pomo fournie.';

  @override
  String get pomoGnomeErrorDescription =>
      'L’extension Pomo pour GNOME Shell n’a pas pu démarrer. Vérifiez son état ou copiez les détails de l’environnement pour l’assistance.';

  @override
  String get pomoGnomePausedDescription =>
      'Pomo est temporairement indisponible dans GNOME Shell. Il réapparaîtra lorsque la connexion au bureau sera prête.';

  @override
  String get pomoGnomeInstall => 'Installer l’extension';

  @override
  String get pomoGnomeEnable => 'Activer l’extension';

  @override
  String get pomoGnomeUpdate => 'Mettre à jour l’extension';

  @override
  String get pomoGnomeCheckAgain => 'Vérifier à nouveau';

  @override
  String get pomoGnomeXWaylandDescription =>
      'XWayland n’est pas disponible dans cette session GNOME. Pomo a besoin de XWayland et de son extension Shell. Activez XWayland, redémarrez Pomodoist, puis vérifiez à nouveau.';

  @override
  String get pomoGnomeUserExtensionsDisabledDescription =>
      'Les extensions utilisateur GNOME sont désactivées pour cette session. Ouvrez l’application Extensions, activez les extensions utilisateur, puis vérifiez à nouveau. Pomodoist ne modifie pas ce réglage système.';

  @override
  String get settingsSyncRecoveryTitle => 'Récupérer les données locales';

  @override
  String settingsSyncRecoveryBody(int count, String account) {
    return '$count entrées personnelles ont été trouvées dans une ancienne archive locale. Confirmez que ces données appartiennent à $account avant de les fusionner avec ce compte. Les modifications plus récentes du cloud et les suppressions confirmées seront conservées. L’archive restera disponible comme sauvegarde.';
  }

  @override
  String get settingsSyncRecoveryConfirm => 'Récupérer mes données';

  @override
  String get settingsSyncRecoveryFailed =>
      'La récupération des données locales est incomplète. L’archive a été conservée. Essayez de relancer la synchronisation.';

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
      'Le profil sélectionné s’applique au prochain Focus. Les catégories et exceptions peuvent être modifiées à tout moment.';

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
  String get distractionAutomatic => 'Catégories automatiques';

  @override
  String get distractionAutomaticDescription =>
      'La recherche détermine la catégorie. Le choix manuel est prioritaire.';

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
  String get blockingTitle => 'Blocages';

  @override
  String get blockingDescription =>
      'Choisissez un profil pour bloquer des sites et des applications pendant la concentration.';

  @override
  String blockingRhythm(int work, int short, int long, int count) {
    return '$work min de concentration · $short min de pause · $long min de pause longue après $count intervalles';
  }

  @override
  String blockingSharedPresets(String presets) {
    return 'Règles pour $presets';
  }

  @override
  String get blockingProfileMissing =>
      'Le profil attribué est indisponible. Rechargez-le ou choisissez-en un autre.';

  @override
  String get blockingWhatToClose => 'Bloquer';

  @override
  String get blockingWhatToKeep => 'Always allow';

  @override
  String get blockingBehavior => 'Quand bloquer';

  @override
  String blockingProfileName(String name) {
    return 'Profil « $name »';
  }

  @override
  String get blockingChooseProfile => 'Choisir un profil';

  @override
  String get blockingCategories => 'Catégories';

  @override
  String get blockingSites => 'Sites et applications';

  @override
  String get blockingRuleRemoved => 'Règle supprimée';

  @override
  String get blockingOnDevice => 'Blocage sur cet appareil';

  @override
  String get blockingMobile =>
      'Modifiez les profils pour votre ordinateur ici. Aucun site ni aucune application ne sont bloqués sur cet appareil.';

  @override
  String get blockingApps => 'Applications';

  @override
  String get blockingEnabled => 'Activée';

  @override
  String get blockingDisabled => 'Désactivée';

  @override
  String get blockingDevices => 'Cet ordinateur et Chrome';

  @override
  String get blockingDeviceDetails => 'Appareils et confidentialité';

  @override
  String get blockingSaving => 'Enregistrement…';

  @override
  String get blockingCurrentFocus => 'Ouvrir le Focus en cours';

  @override
  String get blockingReady => 'Prêt à démarrer';

  @override
  String get shortcutHintsTitle => 'Raccourcis clavier';

  @override
  String get shortcutHintsNavigation => 'Navigation';

  @override
  String shortcutHintsHeld(String key) {
    return '$key maintenue · Relâchez pour masquer';
  }

  @override
  String shortcutHintsRelease(String key) {
    return 'Relâchez d’abord $key pour utiliser ces touches';
  }

  @override
  String get shortcutHintsSwitchFocusView => 'Changer la vue Concentration';

  @override
  String get shortcutHintsNavigate => 'Naviguer';

  @override
  String get shortcutHintsAcceptSuggestion => 'Accepter la suggestion';

  @override
  String get blockingShowAllPresets => 'Tout afficher';

  @override
  String get blockingCollapsePresets => 'Réduire';

  @override
  String get taskNew => 'Nouvelle tâche';

  @override
  String get taskCreateAction => 'Créer la tâche';

  @override
  String get taskDescription => 'Description';

  @override
  String get taskExpandEditor => 'Agrandir l’éditeur';

  @override
  String get taskCollapseEditor => 'Réduire l’éditeur';

  @override
  String get taskVisibleToYou => 'Visible uniquement par vous';

  @override
  String get taskVisibleToTeam => 'Visible par l’équipe';

  @override
  String get taskCreatedFilesPending =>
      'Tâche créée. Réessayez d’envoyer les fichiers restants ou retirez-les pour terminer.';

  @override
  String get taskFormatBold => 'Gras (Markdown)';

  @override
  String get taskFormatItalic => 'Italique (Markdown)';

  @override
  String get taskFormatList => 'Liste à puces';

  @override
  String get taskFormatLink => 'Lien (Markdown)';

  @override
  String get settingsShortcutsTogglePomo => 'Activer / désactiver Pomo';

  @override
  String get settingsMenuBarTimerTitle => 'Minuteur dans la barre des menus';

  @override
  String get settingsMenuBarTimerClassic => 'Ancien';

  @override
  String get settingsMenuBarTimerModern => 'Nouveau';

  @override
  String get settingsMenuBarTimerError =>
      'Impossible de mettre à jour le minuteur de la barre des menus. Réessayez.';

  @override
  String get quickAddEnterEstimate => 'Saisir un nombre';

  @override
  String quickAddEstimateTotalTime(String minutes) {
    return '$minutes min de concentration';
  }

  @override
  String quickAddEstimateInterval(String minutes) {
    return '$minutes min chacun';
  }

  @override
  String get habitCheckIn => 'Valider';

  @override
  String get habitWeekHistory => 'Cette semaine';

  @override
  String habitProgressOn(String date) {
    return 'Progrès du $date';
  }

  @override
  String get habitsDayRhythm => 'Rythme du jour';

  @override
  String get habitsProgressCircle => 'Cercle de progression';

  @override
  String get habitsPresentationError => 'Impossible de mémoriser cette vue.';

  @override
  String get habitsRemainingToday => 'Restant aujourd’hui';

  @override
  String get habitsCompletedToday => 'Terminé aujourd’hui';

  @override
  String habitsRemainingOn(String date) {
    return 'Restant le $date';
  }

  @override
  String habitsCompletedOn(String date) {
    return 'Terminé le $date';
  }

  @override
  String get habitsProgressCaption => 'habitudes terminées';

  @override
  String get priorityUrgent => 'Urgente';

  @override
  String get priorityHigh => 'Élevée';

  @override
  String get priorityNormal => 'Normale';

  @override
  String get priorityLow => 'Faible';

  @override
  String get pickerDateAndTime => 'Date et heure';

  @override
  String get pickerInOneWeek => 'Dans une semaine';

  @override
  String get pickerEnterTime => 'Saisir l’heure';

  @override
  String get pickerTimeWheels => 'Sélecteurs d’heure';

  @override
  String pickerMinuteOffset(String offset) {
    return '$offset min';
  }

  @override
  String get pickerIncrease => 'Augmenter';

  @override
  String get pickerDecrease => 'Diminuer';

  @override
  String get taskStatusBlocked => 'Bloquée';

  @override
  String get taskStatusUrgent => 'Urgente';

  @override
  String get blockingControls => 'Dépendances et urgence';

  @override
  String get blockingUrgent => 'Urgente pour moi';

  @override
  String get blockingRepeat => 'Garder les prochaines occurrences urgentes';

  @override
  String get blockingCascade => 'Ordre de priorité';

  @override
  String get blockingSearch => 'Rechercher un prérequis';

  @override
  String get blockingDependency => 'En attente de prérequis';

  @override
  String get blockingPriority => 'Les tâches les plus prioritaires d’abord';

  @override
  String get blockingUrgentReason => 'Une tâche urgente passe en premier';

  @override
  String get blockingUnavailable =>
      'Cette action est indisponible. Actualisez les données et réessayez.';

  @override
  String get blockingDeleteWarning =>
      'Supprimer cette tâche débloque les tâches qui en dépendent.';

  @override
  String get blockingNoMatches => 'Aucun prérequis disponible';

  @override
  String get blockingSyncConflictDetails =>
      'Le serveur a refusé la finalisation car cette tâche était bloquée. Son état a été rétabli et le temps de concentration cumulé est conservé.';

  @override
  String get blockingSyncConflict => 'Conflit de synchronisation';

  @override
  String get focusDuration => 'Durée';

  @override
  String focusPlannedDuration(String duration) {
    return 'Prévu · $duration';
  }

  @override
  String get focusShortenDuration => '−5 min';

  @override
  String get focusExtendDuration => '+5 min';

  @override
  String get focusFinish => 'Terminer';

  @override
  String get customAnalysisTitle => 'Modèle d’analyse des tâches';

  @override
  String get customAnalysisSubtitle =>
      'Choisissez le modèle qui transforme la transcription en brouillons de tâches. Vous pouvez aussi demander à un agent MCP connecté de configurer votre modèle sur cet appareil.';

  @override
  String get customDefault => 'Par défaut · Pomodoist';

  @override
  String get customEndpoint => 'API ou serveur personnel';

  @override
  String get customBaseUrl => 'URL de base de l’API compatible OpenAI';

  @override
  String get customInvalidUrl =>
      'Utilisez HTTPS ou HTTP sur localhost. Retirez les identifiants, les paramètres et le fragment.';

  @override
  String get customLocalhost =>
      'Sur un téléphone, localhost désigne le téléphone lui-même. Pour un ordinateur du réseau, saisissez son adresse HTTPS.';

  @override
  String get customNormalModel => 'Identifiant du modèle standard';

  @override
  String get customRequiredModel => 'Saisissez un identifiant de modèle.';

  @override
  String get customSmartModel =>
      'Identifiant du modèle intelligent (facultatif)';

  @override
  String get customSmartFallback =>
      'Laissez ce champ vide pour utiliser le modèle standard en mode intelligent.';

  @override
  String get customApiKey => 'Clé API (facultative)';

  @override
  String get customRemoveKey => 'Supprimer la clé enregistrée';

  @override
  String get customBrowserKey =>
      'La clé reste en mémoire dans cet onglet. Saisissez-la à nouveau après le rechargement.';

  @override
  String get customTest => 'Tester la connexion';

  @override
  String get customTestOk => 'Tâche de test reçue';

  @override
  String get customSaved => 'Paramètres enregistrés';

  @override
  String get customAccessInfo =>
      'Disponible pendant un mois payé ou de façon permanente après l’achat d’un abonnement annuel ou d’un accès à vie.';

  @override
  String get customDenied =>
      'Accès refusé. Vérifiez la clé et l’identifiant du modèle.';

  @override
  String get customRateLimit =>
      'La limite de requêtes du fournisseur a été atteinte.';

  @override
  String get customProviderError =>
      'Le fournisseur a renvoyé une erreur. Vérifiez l’URL et l’identifiant du modèle.';

  @override
  String get customBrowserNetwork =>
      'Connexion impossible. Vérifiez l’URL, les autorisations du navigateur et les paramètres CORS du serveur.';

  @override
  String get customNetwork => 'Connexion au serveur impossible.';

  @override
  String get customTimeout => 'La requête a expiré.';

  @override
  String get customInvalidResponse =>
      'La tâche renvoyée par le modèle est illisible.';

  @override
  String customRouteLocal(String host) {
    return 'L’audio reste sur cet appareil. La transcription est envoyée à $host pour créer les tâches.';
  }

  @override
  String customRouteCloud(String host) {
    return 'Pomodoist envoie l’audio à OpenRouter pour la transcription. La transcription est envoyée à $host pour créer les tâches.';
  }

  @override
  String customRouteApple(String host) {
    return 'Le service de reconnaissance vocale d’Apple traite l’audio. La transcription est envoyée à $host pour créer les tâches.';
  }

  @override
  String get customUseText => 'Utiliser le texte comme tâche';

  @override
  String get customAnalysisFailed =>
      'Votre modèle n’a pas pu transformer ce texte en tâches.';

  @override
  String get customAccessExpired =>
      'L’accès à votre modèle personnel est indisponible.';

  @override
  String get customSetupRequired =>
      'Pour continuer, connectez votre modèle dans les paramètres de saisie vocale.';

  @override
  String get focusBlockDistractingSites => 'Bloquer les sites distrayants';

  @override
  String get focusWebsiteSettings => 'Réglages des sites web';

  @override
  String get focusWebsiteConnectBrowser => 'Connecter un navigateur';

  @override
  String get focusWebsiteBrowserRequired =>
      'Connectez un navigateur pour bloquer les sites web.';

  @override
  String get focusWebsiteStrictLocked =>
      'Terminez la session Focus stricte pour désactiver le blocage des sites.';

  @override
  String get focusWebsiteLocalDescription =>
      'Choisissez les sites à bloquer pendant Focus. La liste reste sur cet ordinateur et fonctionne sans compte.';

  @override
  String get focusWebsiteDomainInstructions =>
      'Saisissez un domaine par ligne. Les sous-domaines sont inclus.';

  @override
  String get focusWebsiteInvalidDomain =>
      'Saisissez une adresse de site valide sur chaque ligne.';

  @override
  String get focusWebsiteSaveError =>
      'Impossible d’enregistrer les réglages des sites web. Réessayez.';

  @override
  String get focusWebsiteSetupError =>
      'Impossible d’ouvrir la configuration du navigateur. Réessayez.';

  @override
  String get focusWebsiteSafariSettings => 'Ouvrir les réglages de Safari';

  @override
  String focusWebsiteApplied(String browser) {
    return 'Blocage dans $browser';
  }

  @override
  String focusWebsiteConnected(String browser) {
    return '$browser connecté';
  }

  @override
  String get focusBlockingTitle => 'Blocage';

  @override
  String get focusBlockingSites => 'Sites';

  @override
  String get focusBlockingNoAccess => 'Accès refusé';

  @override
  String get focusBlockingAllow => 'Autoriser';

  @override
  String get focusBlockDistractingApps => 'Bloquer les applis distrayantes';

  @override
  String get focusChooseBlockedApps => 'Choisir des applis';

  @override
  String get focusBlockedAppsDescription =>
      'Les applis sélectionnées sont masquées par Pomodoist pendant que Focus protège le travail.';

  @override
  String get focusNoInstalledApps => 'Aucune appli lançable trouvée.';

  @override
  String get focusAndroidSaveError =>
      'Impossible d’enregistrer le blocage des applis. Réessaie.';

  @override
  String get focusAccessibilityRequired =>
      'Autorise l’accès à l’accessibilité pour que Pomodoist puisse masquer les applis et sites bloqués.';

  @override
  String get focusAccessibilityEnable => 'Autoriser l’accès';

  @override
  String get focusAccessibilityReady =>
      'Le blocage des applis et des sites est actif sur cet appareil.';

  @override
  String get focusAccessibilityError =>
      'Impossible d’ouvrir les réglages d’accessibilité. Réessaie.';
}
