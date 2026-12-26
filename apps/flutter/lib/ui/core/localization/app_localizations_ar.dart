// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get localModelFound => 'على هذا الكمبيوتر';

  @override
  String get localModelPick => 'اختيار ملف GGUF…';

  @override
  String get localModelRefresh => 'تحديث القائمة';

  @override
  String get localModelFolder => 'السماح بالوصول إلى مجلد…';

  @override
  String get localModelFile => 'ملف محلي';

  @override
  String get localModelRemove => 'إزالة من القائمة';

  @override
  String get localModelApple => 'إملاء Apple';

  @override
  String get localModelChecking => 'جارٍ فحص النماذج…';

  @override
  String get localModelInvalid =>
      'اختر نموذج GGUF متوافقًا للتعرّف على الكلام.';

  @override
  String get localModelUnavailable =>
      'النموذج غير متاح. اختر الملف مجددًا في الإعدادات.';

  @override
  String get localModelEngineError =>
      'تعذر تشغيل التعرّف المحلي على الكلام. حاول مجددًا.';

  @override
  String get localModelActivate => 'اختر التعرّف المدمج لاستخدام هذا النموذج.';

  @override
  String get whisperDefault => 'الافتراضي (Tiny)';

  @override
  String get whisperFast => 'سريع';

  @override
  String get whisperBalanced => 'توازن بين السرعة والدقة';

  @override
  String get whisperAccuracy => 'دقة أعلى';

  @override
  String get whisperReady => 'جاهز للتسجيل';

  @override
  String get whisperNeedsDownload => 'يلزم التنزيل';

  @override
  String whisperDownloadTitle(String model) {
    return 'تنزيل $model؟';
  }

  @override
  String whisperDownloadBody(int size) {
    return 'يتطلب التعرف على الكلام على جهازك تنزيل $size ميغابايت. يمكنك بعد ذلك الإملاء دون اتصال بالإنترنت.';
  }

  @override
  String whisperDownloadButton(int size) {
    return 'تنزيل $size ميغابايت';
  }

  @override
  String get whisperNotNow => 'ليس الآن';

  @override
  String whisperSize(int size) {
    return '$size ميغابايت';
  }

  @override
  String get voiceRecorderTitle => 'الإدخال الصوتي';

  @override
  String get voiceRecorderTap => 'اضغط للتسجيل';

  @override
  String voiceRecorderStep(int step) {
    return 'الخطوة $step من 3';
  }

  @override
  String get voiceRecorderStop => 'إيقاف التسجيل';

  @override
  String get voiceRecorderActive => 'جارٍ التسجيل';

  @override
  String get voiceReviewTitle => 'مراجعة المهام';

  @override
  String voiceReviewCount(int count) {
    return 'المهام بترتيب الإملاء ($count)';
  }

  @override
  String voiceReviewAdd(int count) {
    return 'إضافة المهام ($count)';
  }

  @override
  String get voiceReviewDate => 'التاريخ';

  @override
  String get voiceReviewNote => 'ملاحظة';

  @override
  String get settingsTimeFormatTitle => 'تنسيق الوقت';

  @override
  String get settingsWeekStartTitle => 'أول يوم في الأسبوع';

  @override
  String get settingsDateFormatTitle => 'تنسيق التاريخ';

  @override
  String get settingsDateFormatSubtitle => 'يتبع التنسيق التلقائي لغة التطبيق.';

  @override
  String get settingsDateFormatAutomatic => 'تلقائي';

  @override
  String get settingsDateFormatDayMonthYear => 'يوم.شهر.سنة';

  @override
  String get settingsDateFormatMonthDayYear => 'شهر/يوم/سنة';

  @override
  String get settingsDateFormatYearMonthDay => 'سنة-شهر-يوم';

  @override
  String get settingsDateFormatLong => 'اسم الشهر بالكلمات';

  @override
  String get settingsSectionGeneral => 'عام';

  @override
  String get settingsSectionAppearance => 'المظهر';

  @override
  String get settingsSectionTasksFocus => 'المهام والتركيز';

  @override
  String get settingsSectionPomo => 'Pomo';

  @override
  String get settingsSectionIntegrations => 'التكاملات والبيانات';

  @override
  String get settingsSectionAccount => 'الحساب وPro';

  @override
  String get settingsThemeColorsTab => 'الألوان';

  @override
  String get settingsThemeBackgroundsTab => 'الخلفيات';

  @override
  String get settingsRefreshAccount => 'تحديث الحساب';

  @override
  String get settingsSubscriptionActions => 'إدارة الاشتراك';

  @override
  String get settingsSubscriptionError =>
      'تعذّر تحديث الاشتراك. تم الاحتفاظ بصلاحيات الوصول المؤكدة سابقًا.';

  @override
  String get settingsVersionError => 'تعذّر تحميل الإصدار.';

  @override
  String get appTitle => 'pomodoist';

  @override
  String get commonAdd => 'إضافة';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonDelete => 'حذف';

  @override
  String get commonUndo => 'تراجع';

  @override
  String get commonOpen => 'فتح';

  @override
  String get commonBack => 'رجوع';

  @override
  String get commonClose => 'إغلاق';

  @override
  String get commonCreate => 'إنشاء';

  @override
  String get commonClear => 'مسح';

  @override
  String get commonStop => 'إيقاف';

  @override
  String get skip => 'تخطي';

  @override
  String get onboardingLanguageTitle => 'اختر اللغة';

  @override
  String get onboardingLanguageSubtitle =>
      'اختر اللغة التي يجب أن يستخدمها Pomodoist.';

  @override
  String get onboardingTimerTitle => 'اضبط أسلوب تركيزك';

  @override
  String get onboardingTimerSubtitle => 'اختر شكل المؤقت وطريقة عرض الجلسات.';

  @override
  String get onboardingPaywallTitle => 'افتح Pomodoist';

  @override
  String get onboardingPaywallSubtitle =>
      'يتوفر عرض مدى الحياة لمدة 24 ساعة كل أسبوع.';

  @override
  String get onboardingAccountTitle => 'أنشئ حسابا';

  @override
  String get onboardingAccountSubtitle =>
      'سجل الدخول لمزامنة المهام وسجل التركيز والإعدادات بين الأجهزة.';

  @override
  String get startupPreparingTasks => 'نجهز مهامك';

  @override
  String get operationTakingLonger =>
      'تستغرق العملية وقتًا أطول من المعتاد، لكنها لا تزال قيد التنفيذ.';

  @override
  String get onboardingContinue => 'متابعة';

  @override
  String get onboardingMaybeLater => 'ربما لاحقا';

  @override
  String get onboardingFinish => 'إنهاء';

  @override
  String get billingTitle => 'Pomodoist Pro';

  @override
  String get billingSubtitle =>
      'أملِ المهام بلغة طبيعية، وسيحوّل Pomodoist كلامك إلى مهام. يبقى سجل المهام محفوظا دائما.';

  @override
  String get billingSubtitleHighlight => 'بلغة طبيعية';

  @override
  String get billingCancelAnytime => 'يمكنك الإلغاء في أي وقت.';

  @override
  String get billingMonthlyTitle => 'شهريا';

  @override
  String get billingAnnualTitle => 'سنويا';

  @override
  String billingPricePerMonth(String price) {
    return '$price/شهر';
  }

  @override
  String billingPricePerYear(String price) {
    return '$price/سنة';
  }

  @override
  String billingMonthlyIntroSubtitle(String price) {
    return 'أول 3 أشهر، ثم $price.';
  }

  @override
  String billingAnnualIntroSubtitle(String price) {
    return 'ثم $price.';
  }

  @override
  String get billingLifetimeTitle => 'مدى الحياة';

  @override
  String get billingLifetimeSubtitle => 'دفعة واحدة إلى الأبد.';

  @override
  String get billingBestValue => 'أفضل قيمة';

  @override
  String get billingChoose => 'اختر';

  @override
  String get billingActive => 'Pomodoist Pro نشط على هذا الجهاز.';

  @override
  String get billingActiveShort => 'نشط';

  @override
  String get billingRestore => 'استعادة المشتريات';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get termsOfUse => 'شروط الاستخدام';

  @override
  String get support => 'الدعم';

  @override
  String get billingManageLink => 'الإدارة عبر Link';

  @override
  String get billingExternalBrowserTitle => 'سيُفتح الدفع في المتصفح';

  @override
  String get billingExternalBrowserMessage =>
      'سيفتح Pomodoist صفحة Stripe Checkout في Safari أو متصفحك الافتراضي. اسمح بفتح نافذة المتصفح للمتابعة.';

  @override
  String get billingAppleOnly => 'تتوفر المشتريات على iPhone و iPad و Mac.';

  @override
  String get billingStoreUnavailable => 'App Store غير متاح الآن.';

  @override
  String get billingStoreConnectionFailed => 'عطّل VPN وأعد المحاولة.';

  @override
  String billingPurchaseError(String error) {
    return 'خطأ في الشراء: $error';
  }

  @override
  String get billingStripeAuthenticationRequired =>
      'سجّل الدخول إلى Pomodoist ثم حاول مرة أخرى.';

  @override
  String get billingStripeDisabled =>
      'المدفوعات غير متاحة بعد. حاول مرة أخرى لاحقًا.';

  @override
  String get billingStripeAlreadyEntitled =>
      'Pomodoist Pro مفعّل بالفعل. حدّث حالة حسابك.';

  @override
  String get billingStripeOfferExpired =>
      'انتهى هذا العرض. اختر خطة أخرى متاحة.';

  @override
  String get billingStripeManagedPaymentsUnavailable =>
      'مدفوعات Stripe غير متاحة مؤقتًا. حاول لاحقًا أو تواصل مع الدعم.';

  @override
  String get billingStripeCheckoutFailed => 'تعذّر بدء الدفع. حاول مرة أخرى.';

  @override
  String get billingStripeCheckoutPending =>
      'يجري إعداد دفعة أو تأكيدها. حاول مرة أخرى بعد قليل.';

  @override
  String get purchaseSuccessTitle => 'Pro مفعل';

  @override
  String get purchaseSuccessMessage =>
      'شكرًا لدعم Pomodoist. جميع ميزات Pro متاحة الآن.';

  @override
  String get purchaseSuccessContinue => 'متابعة';

  @override
  String get purchaseProcessingTitle => 'تتم معالجة الدفع';

  @override
  String get purchaseProcessingMessage =>
      'جارٍ تأكيد الدفع. إذا لم يظهر Pro قريبًا، فحاول التحديث لاحقًا.';

  @override
  String get purchaseOpenApp => 'فتح Pomodoist';

  @override
  String launchOfferEndsIn(String time) {
    return '$time متبقية حتى انتهاء عرض مدى الحياة';
  }

  @override
  String get accountApple => 'Apple';

  @override
  String get accountGoogle => 'Google';

  @override
  String get accountEmail => 'البريد الإلكتروني';

  @override
  String get loginWelcomeBack => 'أهلًا بعودتك!';

  @override
  String get loginGuestTimer => 'مؤقت بدون تسجيل الدخول';

  @override
  String get loginGreetPomo => 'ألقِ التحية على بومو';

  @override
  String loginContinueWith(String provider) {
    return 'المتابعة باستخدام $provider';
  }

  @override
  String get loginTitle => 'سجّل الدخول إلى Pomodoist';

  @override
  String get accountChecking => 'جارٍ التحقق من حسابك';

  @override
  String get oauthConsentTitle => 'ربط وكيل';

  @override
  String get oauthConsentLoading => 'جارٍ التحقق من طلب الاتصال';

  @override
  String get oauthConsentInvalidAuthorization =>
      'طلب الاتصال هذا مفقود أو غير صالح.';

  @override
  String get oauthConsentLoadError => 'تعذر تحميل طلب الاتصال.';

  @override
  String get oauthConsentActionError => 'تعذر إكمال الطلب. حاول مرة أخرى.';

  @override
  String get oauthConsentRedirectError =>
      'تلقى Pomodoist عنوان عودة مفقودًا أو غير آمن. لم يتم تسليم الوصول.';

  @override
  String get oauthConsentClientFallback => 'وكيل';

  @override
  String oauthConsentClientRequest(String clientName) {
    return 'يريد $clientName الوصول إلى Pomodoist';
  }

  @override
  String get oauthConsentRedirectOrigin => 'عنوان العودة';

  @override
  String get oauthConsentCapabilitiesTitle => 'يمكن لهذا الوكيل';

  @override
  String get oauthConsentManagePlanning =>
      'قراءة وإدارة المهام والعادات والمشاريع والتسميات الشخصية وكانبان. قراءة اختصارات لوحة المفاتيح والمظهر وتغييرها على جهاز محدد متصل بالإنترنت.';

  @override
  String get oauthConsentReadInsights =>
      'قراءة سجل التركيز المكتمل وتقارير الإنتاجية والإنجازات.';

  @override
  String get oauthConsentUnavailableTitle => 'لا يمكن لهذا الوكيل';

  @override
  String get oauthConsentUnavailable =>
      'الوصول إلى حسابك أو الفوترة أو تقويم Google أو مؤقت التركيز المباشر.';

  @override
  String get oauthConsentUnsupportedScopes =>
      'يطلب هذا الطلب وصولًا غير مدعوم إلى الحساب ولا يمكن الموافقة عليه.';

  @override
  String get oauthConsentApprove => 'سماح';

  @override
  String get oauthConsentDeny => 'رفض';

  @override
  String get oauthConsentApproving => 'جارٍ السماح بالوصول…';

  @override
  String get oauthConsentDenying => 'جارٍ رفض الطلب…';

  @override
  String get oauthConsentRedirecting => 'جارٍ العودة إلى الوكيل…';

  @override
  String get loginCreateAccountPrompt => 'ليس لديك حساب؟';

  @override
  String get loginCreateAccountAction => 'إنشاء حساب';

  @override
  String get registerTitle => 'أنشئ حسابا';

  @override
  String get registerSubtitle =>
      'زامن المهام وسجل التركيز والإعدادات بين الأجهزة.';

  @override
  String get registerPassword => 'كلمة المرور';

  @override
  String get registerSubmit => 'إنشاء حساب';

  @override
  String get registerSignInPrompt => 'لديك حساب بالفعل؟';

  @override
  String get registerSignInAction => 'تسجيل الدخول';

  @override
  String get registerCheckEmailTitle => 'تحقق من بريدك الإلكتروني';

  @override
  String get registerCheckEmailMessage =>
      'إذا كان هذا العنوان يحتاج إلى تأكيد، فستصلك رسالة بريد إلكتروني تحتوي على رابط. إذا كان لديك حساب بالفعل، فسجّل الدخول أو أعد تعيين كلمة المرور.';

  @override
  String registerError(Object error) {
    return 'تعذر إنشاء الحساب: $error';
  }

  @override
  String get authEmailSignInTitle => 'تسجيل الدخول بالبريد الإلكتروني';

  @override
  String get authWelcomeTitle => 'تسجيل الدخول إلى Pomodoist';

  @override
  String get authWelcomeDescription => 'مهامك وتركيزك على كل جهاز.';

  @override
  String get authSignInWithLink => 'تسجيل الدخول باستخدام رابط';

  @override
  String get authForgotPassword => 'هل نسيت كلمة المرور؟';

  @override
  String get authBackToSignIn => 'العودة إلى تسجيل الدخول';

  @override
  String get authNoAccount => 'ليس لديك حساب؟';

  @override
  String get authHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get authShowPassword => 'إظهار كلمة المرور';

  @override
  String get authHidePassword => 'إخفاء كلمة المرور';

  @override
  String get authResetTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get authResetDescription =>
      'أدخل البريد الإلكتروني لحسابك. سنرسل رابطًا لتغيير كلمة المرور.';

  @override
  String get authResetEmailSentTitle => 'تحقق من بريدك الإلكتروني';

  @override
  String get authResetEmailSent =>
      'إذا كان هناك حساب مرتبط بهذا البريد الإلكتروني، فستتلقى رابطًا لإعادة تعيين كلمة المرور.';

  @override
  String get authResetSendAgain => 'إعادة الإرسال';

  @override
  String get authResetEditEmail => 'تغيير البريد الإلكتروني';

  @override
  String get authNewPasswordTitle => 'اختر كلمة مرور جديدة';

  @override
  String get authNewPasswordDescription =>
      'استخدم كلمة مرور لا تستخدمها لحسابات أخرى.';

  @override
  String get authNewPassword => 'كلمة المرور الجديدة';

  @override
  String get authConfirmPassword => 'أعد إدخال كلمة المرور';

  @override
  String get authSavePassword => 'حفظ كلمة المرور';

  @override
  String get authPasswordMismatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get authPasswordUnchanged =>
      'اختر كلمة مرور مختلفة عن كلمة المرور الحالية.';

  @override
  String get authPasswordUpdatedTitle => 'تم تحديث كلمة المرور';

  @override
  String get authPasswordUpdatedMessage =>
      'تم حفظ كلمة المرور الجديدة. يمكنك متابعة استخدام Pomodoist.';

  @override
  String get authResetLinkExpired =>
      'رابط إعادة تعيين كلمة المرور غير صالح أو منتهي الصلاحية. اطلب رابطًا جديدًا.';

  @override
  String get authUnexpectedReset =>
      'تعذر إرسال رسالة إعادة تعيين كلمة المرور. حاول مجددًا.';

  @override
  String get authUnexpectedPasswordUpdate =>
      'تعذر حفظ كلمة المرور الجديدة. حاول مجددًا.';

  @override
  String get authCheckingResetLink =>
      'جارٍ التحقق من رابط إعادة تعيين كلمة المرور…';

  @override
  String get authSignInAction => 'تسجيل الدخول';

  @override
  String get authSendLink => 'إرسال الرابط';

  @override
  String get authMagicLinkSent =>
      'إذا كان هناك حساب بهذا العنوان، فسيصلك رابط لتسجيل الدخول. تحقق من صندوق الوارد ومجلد الرسائل غير المرغوب فيها.';

  @override
  String get authAccountCreated => 'تم إنشاء الحساب.';

  @override
  String get authSignedIn => 'تم تسجيل الدخول.';

  @override
  String get authEmailRequired => 'أدخل بريدك الإلكتروني.';

  @override
  String get authEmailInvalid =>
      'تحقق من عنوان البريد الإلكتروني، مثل name@example.com.';

  @override
  String get authPasswordRequired => 'أدخل كلمة المرور.';

  @override
  String get authInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة. تحقق من العنوان أو أعد تعيين كلمة المرور أو أنشئ حسابًا.';

  @override
  String get authEmailUnconfirmed =>
      'أكد بريدك الإلكتروني عبر الرابط الذي أرسلناه، ثم سجّل الدخول مجددًا.';

  @override
  String get authWeakPassword =>
      'يسهل تخمين كلمة المرور هذه. استخدم كلمة مرور أطول وأقل قابلية للتوقع.';

  @override
  String get authAccountMayExist =>
      'قد يوجد حساب يستخدم هذا البريد الإلكتروني بالفعل. سجّل الدخول أو أعد تعيين كلمة المرور.';

  @override
  String get authRateLimited =>
      'محاولات كثيرة جدًا. انتظر بضع دقائق وحاول مجددًا.';

  @override
  String get authEmailRateLimited =>
      'طُلبت رسائل كثيرة جدًا. انتظر بضع دقائق قبل طلب رسالة أخرى.';

  @override
  String get authOffline =>
      'تعذر الوصول إلى خدمة الحسابات. تحقق من اتصال الإنترنت وحاول مجددًا.';

  @override
  String get authTimeout =>
      'تستغرق خدمة الحسابات وقتًا طويلاً للرد. حاول مجددًا.';

  @override
  String get authServiceUnavailable =>
      'خدمة الحسابات غير متاحة مؤقتًا. حاول لاحقًا.';

  @override
  String get authCaptchaRequired => 'أكمل التحقق الأمني للمتابعة.';

  @override
  String get authCaptchaExpired => 'انتهت صلاحية التحقق الأمني. أكمله مجددًا.';

  @override
  String get authCaptchaFailed => 'فشل التحقق الأمني. حاول التحقق مجددًا.';

  @override
  String get authCaptchaCancelled =>
      'تم إلغاء التحقق الأمني. ابدأه مجددًا للمتابعة.';

  @override
  String get authCaptchaUnavailable =>
      'التحقق الأمني غير متاح الآن. تحقق من اتصالك وحاول مجددًا.';

  @override
  String get authCaptchaOpenFailed =>
      'تعذر على Pomodoist فتح التحقق الأمني في المتصفح. تحقق من المتصفح الافتراضي وحاول مجددًا.';

  @override
  String get authProviderFallback => 'مقدم الخدمة هذا';

  @override
  String authProviderUnavailable(String provider) {
    return 'تسجيل الدخول باستخدام $provider غير متاح الآن. حاول مجددًا أو استخدم طريقة أخرى.';
  }

  @override
  String authProviderUnavailableHere(String provider) {
    return 'تسجيل الدخول باستخدام $provider غير متاح هنا. استخدم طريقة تسجيل دخول أخرى.';
  }

  @override
  String get authSignUpDisabled =>
      'إنشاء الحساب بالبريد الإلكتروني غير متاح مؤقتًا. استخدم طريقة تسجيل دخول أخرى.';

  @override
  String get authAccountRestricted =>
      'لا يمكن تسجيل الدخول إلى هذا الحساب الآن. تواصل مع الدعم إذا كنت تعتقد أن هذا خطأ.';

  @override
  String get authLinkExpired =>
      'رابط تسجيل الدخول هذا غير صالح أو منتهي الصلاحية. اطلب رابطًا جديدًا.';

  @override
  String get authUnexpectedSignIn => 'تعذر تسجيل الدخول. حاول مجددًا.';

  @override
  String get authUnexpectedSignUp => 'تعذر إنشاء الحساب. حاول مجددًا.';

  @override
  String get authUnexpectedMagicLink =>
      'تعذر إرسال رابط تسجيل الدخول. حاول مجددًا.';

  @override
  String get authResendConfirmation => 'إعادة إرسال التأكيد';

  @override
  String get authConfirmationSendFailed =>
      'تعذر إرسال رسالة التأكيد. حاول مرة أخرى لاحقًا.';

  @override
  String get authRetryVerification => 'إعادة محاولة التحقق';

  @override
  String get captchaSecurityLabel => 'التحقق الأمني';

  @override
  String get captchaChallengeTitle => 'تحقق أمان Pomodoist';

  @override
  String get captchaChallengePrompt => 'أكد أنك إنسان للمتابعة في Pomodoist.';

  @override
  String get captchaChallengeInvalid =>
      'رابط التحقق الأمني غير صالح. عُد إلى Pomodoist وحاول مجددًا.';

  @override
  String get captchaChallengeHandoffHelp =>
      'إذا لم يفتح Pomodoist، فاستخدم الزر أدناه. إذا لم يكن التطبيق مثبتًا، فأغلق هذه الصفحة وعُد إلى الجهاز الذي بدأت منه.';

  @override
  String get captchaReturnToApp => 'العودة إلى Pomodoist';

  @override
  String get navSearch => 'بحث';

  @override
  String get navInbox => 'الوارد';

  @override
  String get navPriorityMatrix => 'مصفوفة الأولويات';

  @override
  String get navCalendar => 'التقويم';

  @override
  String get calendarSubtitle => 'خطط ليومك واترك مساحة للحياة.';

  @override
  String get calendarDay => 'يوم';

  @override
  String get calendarWeek => 'أسبوع';

  @override
  String get calendarMonth => 'شهر';

  @override
  String get calendarRoutine => 'الروتين';

  @override
  String get calendarRhythm => 'الإيقاع';

  @override
  String get calendarCollapseMonth => 'طي الشهر';

  @override
  String get calendarExpandMonth => 'عرض الشهر';

  @override
  String get calendarOverview => 'نظرة عامة على اليوم';

  @override
  String get calendarOpenMonth => 'فتح الشهر';

  @override
  String get calendarUnscheduled => 'غير مجدولة';

  @override
  String get calendarAllProjects => 'جميع المشاريع';

  @override
  String get calendarRoutineDefault => 'يومي المعتاد';

  @override
  String get calendarRoutineDescription =>
      'تُجمَّع المهام حسب وقت البدء. خصص الفترات بما يناسب يومك.';

  @override
  String get calendarEditRoutine => 'ضبط الفترات';

  @override
  String get calendarRoutineTitle => 'روتينك اليومي';

  @override
  String get calendarRoutineName => 'اسم الروتين';

  @override
  String get calendarPeriodName => 'اسم الفترة';

  @override
  String get calendarAddPeriod => 'إضافة فترة';

  @override
  String get calendarRemovePeriod => 'إزالة الفترة';

  @override
  String get calendarPeriodStart => 'من';

  @override
  String get calendarPeriodEnd => 'حتى';

  @override
  String get calendarRoutineInvalid =>
      'سمِّ الروتين وفتراته. يجب أن يكون وقت الانتهاء بعد وقت البدء، وألا تتداخل الفترات.';

  @override
  String get calendarOutsideRoutine => 'خارج فترات الروتين';

  @override
  String get calendarFreeTime => 'وقت فراغ';

  @override
  String get calendarMorning => 'الصباح';

  @override
  String get calendarAfternoon => 'بعد الظهر';

  @override
  String get calendarEvening => 'المساء';

  @override
  String get calendarNewPeriod => 'فترة جديدة';

  @override
  String get calendarResize => 'تغيير مدة المهمة';

  @override
  String get calendarPreviousPeriod => 'الفترة السابقة';

  @override
  String get calendarNextPeriod => 'الفترة التالية';

  @override
  String get calendarSaveFailed => 'تعذر حفظ إعدادات التقويم';

  @override
  String get calendarNoActiveFocus => 'لا توجد جلسة تركيز نشطة';

  @override
  String get calendarCurrentTask => 'المهمة الحالية';

  @override
  String get navTimeline => 'المخطط الزمني';

  @override
  String get navKanban => 'كانبان';

  @override
  String get kanbanTitle => 'كانبان';

  @override
  String get kanbanSubtitle => 'اعرض سير العمل وركّز على ما يهم الآن.';

  @override
  String get kanbanDefaultBacklog => 'المهام المؤجلة';

  @override
  String get kanbanDefaultTodo => 'للإنجاز';

  @override
  String get kanbanDefaultInProgress => 'قيد التنفيذ';

  @override
  String get kanbanDefaultDone => 'مكتمل';

  @override
  String get kanbanSearchTooltip => 'البحث في كانبان';

  @override
  String get kanbanSearchHint => 'ابحث عن مهام أو مشاريع';

  @override
  String get kanbanHideDone => 'إخفاء المكتمل';

  @override
  String get kanbanShowDone => 'إظهار المكتمل';

  @override
  String get kanbanProjectsTitle => 'مشاريع هذه اللوحة';

  @override
  String kanbanAddToStatus(String status) {
    return 'إضافة إلى $status';
  }

  @override
  String get kanbanTaskField => 'المهمة';

  @override
  String get kanbanProjectField => 'المشروع';

  @override
  String get kanbanChooseProject => 'اختر مشروعًا.';

  @override
  String get kanbanTaskActions => 'إجراءات المهمة';

  @override
  String get kanbanDragTask => 'سحب المهمة';

  @override
  String kanbanMoveTo(String status) {
    return 'نقل إلى $status';
  }

  @override
  String get kanbanRestoreBeforeFocus => 'استعد المهمة قبل بدء التركيز.';

  @override
  String kanbanCouldNotStartFocus(Object error) {
    return 'تعذر بدء التركيز: $error';
  }

  @override
  String kanbanCouldNotLoad(Object error) {
    return 'تعذر تحميل كانبان: $error';
  }

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get commonContinueWaiting => 'متابعة الانتظار';

  @override
  String kanbanTasksCount(int count) {
    return 'المهام: $count';
  }

  @override
  String kanbanSubtasksProgress(int completed, int total) {
    return 'المهام الفرعية: $completed من $total';
  }

  @override
  String kanbanFocusIntervalsProgress(int completed, int total) {
    return 'فترات التركيز: $completed من $total';
  }

  @override
  String get kanbanActive => 'نشط';

  @override
  String kanbanPriority(int priority) {
    return 'الأولوية $priority';
  }

  @override
  String kanbanMoveAnnouncement(String status) {
    return 'تم النقل إلى $status';
  }

  @override
  String kanbanFocusStartedAnnouncement(String task) {
    return 'بدأ التركيز للمهمة $task';
  }

  @override
  String get kanbanNoTasks => 'لا توجد مهام بعد';

  @override
  String get navToday => 'اليوم';

  @override
  String get navUpcoming => 'القادمة';

  @override
  String get navBrowse => 'تصفح';

  @override
  String get navIntegrations => 'التكاملات';

  @override
  String get navReports => 'التقارير';

  @override
  String get navFocus => 'التركيز';

  @override
  String get navProjects => 'المشاريع';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsAboutTitle => 'حول التطبيق';

  @override
  String get settingsFocusCompletionCelebrationTitle => 'احتفال بإكمال التركيز';

  @override
  String get settingsFocusCompletionCelebrationSubtitle =>
      'عرض احتفال بملء الشاشة بعد الاستراحة الأخيرة.';

  @override
  String get settingsVersionLabel => 'الإصدار';

  @override
  String get settingsPlanLabel => 'الخطة';

  @override
  String get settingsPlanFree => 'مجاني';

  @override
  String get settingsPlanPro => 'Pomodoist Pro';

  @override
  String get settingsShortcutsTitle => 'اختصارات لوحة المفاتيح';

  @override
  String get settingsShortcutsSubtitle =>
      'خصّص الأوامر المتاحة من لوحة مفاتيح فعلية.';

  @override
  String get settingsShortcutsModifier => 'مفتاح التعديل';

  @override
  String get settingsShortcutsAllCommands => 'كل الأوامر';

  @override
  String settingsShortcutsByModifier(String modifier) {
    return 'اختصارات $modifier';
  }

  @override
  String get settingsShortcutsEdit => 'تعديل الاختصار';

  @override
  String get settingsShortcutsOr => 'أو';

  @override
  String get settingsShortcutsToggleSidebar => 'إظهار الشريط الجانبي أو إخفاؤه';

  @override
  String get settingsShortcutsToggleTaskDetails =>
      'إظهار تفاصيل المهمة أو إخفاؤها';

  @override
  String get settingsShortcutsToggleTaskDetailsAlternate =>
      'تفاصيل المهمة (الاختصار الثاني)';

  @override
  String get settingsShortcutsFocusAlternate => 'التركيز (الاختصار الثاني)';

  @override
  String get settingsShortcutsGlobalQuickAdd => 'إضافة سريعة عامة';

  @override
  String get settingsShortcutsGlobalQuickAddSubtitle =>
      'يعمل حتى عندما لا يكون Pomodoist نشطًا.';

  @override
  String get settingsShortcutsRecordTitle => 'اضغط اختصارًا';

  @override
  String get settingsShortcutsRecordPrompt =>
      'استخدم مفتاحًا مع Command أو Control أو Alt. اضغط Esc للإلغاء.';

  @override
  String get settingsShortcutsInvalid => 'أضف Command أو Control أو Alt.';

  @override
  String get settingsShortcutsConflict => 'هذا الاختصار مستخدم بالفعل.';

  @override
  String get settingsShortcutsGlobalError =>
      'هذا الاختصار العام غير متاح. سيبقى الاختصار السابق نشطًا.';

  @override
  String get settingsShortcutsResetAll => 'إعادة ضبط الكل';

  @override
  String get settingsShortcutsResetDone =>
      'تمت إعادة ضبط اختصارات لوحة المفاتيح.';

  @override
  String get csvExportTitle => 'تصدير جميع المهام إلى CSV';

  @override
  String get csvExportSubtitle =>
      'المهام الشخصية والمشتركة المخزّنة محليًا، بما فيها المكتملة. هذا التنسيق للعرض وليس لإعادة الاستيراد.';

  @override
  String get csvExportButton => 'تصدير CSV';

  @override
  String get csvExportSuccess => 'ملف CSV جاهز.';

  @override
  String get csvExportError => 'تعذّر تصدير CSV. يُرجى المحاولة مرة أخرى.';

  @override
  String get csvImportTitle => 'استيراد المهام من CSV';

  @override
  String get csvImportSubtitle =>
      'راجع ملف CSV قبل إنشاء المهام والمشاريع والتسميات والحالات.';

  @override
  String get csvImportSelectFile => 'اختيار ملف CSV';

  @override
  String get csvImportHumanGuideButton => 'دليل للأشخاص';

  @override
  String get csvImportAgentGuideButton => 'دليل للوكلاء';

  @override
  String get csvImportHumanGuideTitle => 'كيفية إعداد ملف CSV';

  @override
  String get csvImportAgentGuideTitle => 'عقد CSV للوكيل';

  @override
  String get csvImportCopy => 'نسخ';

  @override
  String get csvImportCopied => 'تم النسخ إلى الحافظة.';

  @override
  String get csvImportPreviewTitle => 'مراجعة الاستيراد';

  @override
  String get csvImportPreviewTasks => 'المهام';

  @override
  String get csvImportPreviewSubtasks => 'المهام الفرعية';

  @override
  String get csvImportPreviewNewProjects => 'المشاريع الجديدة';

  @override
  String get csvImportPreviewNewLabels => 'التسميات الجديدة';

  @override
  String get csvImportPreviewNewStatuses => 'الحالات الجديدة';

  @override
  String get csvImportNone => 'لا يوجد';

  @override
  String get csvImportDuplicateWarning =>
      'سيؤدي استيراد الملف نفسه مرة أخرى إلى إنشاء مهام مكررة.';

  @override
  String get csvImportConfirm => 'استيراد';

  @override
  String get csvImportSuccess => 'المهام المستوردة';

  @override
  String get csvImportErrorTitle => 'فشل استيراد CSV';

  @override
  String get csvImportUnexpectedError => 'تعذر استيراد الملف.';

  @override
  String get csvImportHumanGuide =>
      '1. احفظ الملف بصيغة CSV وترميز UTF-8. استخدم الفاصلة (موصى بها) أو الفاصلة المنقوطة كفاصل.\n\n2. العمود content إلزامي. ويمكنك أيضًا استخدام: key, description, project, labels, priority, due_date, start_at, end_at, time_zone, recurrence, recurrence_interval, deadline, estimate, kanban_status, parent_key.\n\n3. ينشئ كل صف مهمة مفتوحة واحدة. افصل التسميات بعلامة |. الأولوية من 1 إلى 4، والقيمة الفارغة تعني 4. المشروع الفارغ يعني Inbox والحالة الفارغة تعني Backlog. تُنشأ المشاريع والتسميات والحالات المفتوحة الناقصة تلقائيًا.\n\n4. لمهمة طوال اليوم استخدم due_date بالصيغة YYYY-MM-DD. ولمهمة محددة الوقت املأ start_at وend_at بقيم RFC3339 مع فرق UTC، وحدد time_zone من IANA مثل Asia/Riyadh.\n\n5. لإنشاء مهام فرعية، امنح صف المهمة الأصلية key فريدًا وضع قيمته في parent_key للمهمة الفرعية. يمكن أن يظهر الصف الأصلي لاحقًا في الملف. يجب أن يتطابق المشروعان.\n\n6. يتحقق Pomodoist من الملف كاملًا ويعرض معاينة قبل الاستيراد. إذا كان أي صف غير صالح فلن يُحفظ شيء. إعادة الاستيراد تنشئ نسخًا مكررة.';

  @override
  String get settingsConnectedAgentsTitle => 'الوكلاء المتصلون';

  @override
  String get settingsConnectedAgentsLoading => 'جارٍ تحميل الوكلاء المتصلين…';

  @override
  String get settingsConnectedAgentsEmpty => 'لا يوجد وكلاء متصلون.';

  @override
  String get settingsConnectedAgentsLoadError => 'تعذر تحميل الوكلاء المتصلين.';

  @override
  String get settingsConnectedAgentsUnknownClient => 'وكيل';

  @override
  String settingsConnectedAgentsConnectedOn(String date) {
    return 'تاريخ الاتصال: $date';
  }

  @override
  String get settingsConnectedAgentsRevoke => 'إلغاء الوصول';

  @override
  String get settingsConnectedAgentsRevokeConfirmTitle => 'إلغاء وصول الوكيل؟';

  @override
  String settingsConnectedAgentsRevokeConfirmMessage(String clientName) {
    return 'هل تريد إلغاء وصول $clientName إلى Pomodoist؟';
  }

  @override
  String get settingsConnectedAgentsRevokeError =>
      'تعذر إلغاء الوصول. حاول مرة أخرى.';

  @override
  String get settingsLanguageTitle => 'اللغة';

  @override
  String get settingsLanguageSubtitle => 'اختر لغة التطبيق.';

  @override
  String get settingsLanguageSystem => 'افتراضي النظام';

  @override
  String get settingsVoiceTranscriptionTitle => 'نسخ الصوت';

  @override
  String get settingsVoiceTranscriptionSubtitle =>
      'اختر كيفية تحويل التسجيلات إلى نص على هذا الجهاز.';

  @override
  String get settingsVoiceTranscriptionSystem => 'مدمج';

  @override
  String get settingsVoiceTranscriptionCloud => 'السحابة';

  @override
  String get settingsVoiceTranscriptionCloudDescription =>
      'يرسل Pomodoist التسجيل إلى OpenRouter لتفريغه. يلزم الاتصال بالإنترنت.';

  @override
  String get settingsVoiceTranscriptionCloudRequiresSignIn =>
      'يتطلب النسخ السحابي تسجيل الدخول بحساب لديه اشتراك Pro سارٍ.';

  @override
  String get settingsThemeTitle => 'السمة';

  @override
  String get settingsThemeSubtitle => 'اختر مظهر التطبيق.';

  @override
  String get settingsThemeSystem => 'النظام';

  @override
  String get settingsThemeLight => 'فاتح';

  @override
  String get settingsThemeDark => 'داكن';

  @override
  String get settingsTimerVisualTitle => 'مؤقت بومودورو';

  @override
  String get settingsTimerVisualSubtitle =>
      'اختر طريقة عرض التقدم في شاشة التركيز.';

  @override
  String get settingsTimerVisualBar => 'شريط';

  @override
  String get settingsTimerVisualCircle => 'دائرة';

  @override
  String get settingsReturnRemindersTitle => 'تذكيرات العودة';

  @override
  String get settingsReturnRemindersSubtitle =>
      'تذكير في الساعة 20:30 إذا لم تكمل أي مهمة اليوم.';

  @override
  String get settingsDefaultTimedBlockTitle => 'مدة كتلة التقويم الافتراضية';

  @override
  String get settingsDefaultTimedBlockSubtitle =>
      'عند إدخال وقت فقط، تستخدم المهام الجديدة هذه المدة في التقويم.';

  @override
  String get settingsDefaultTimedBlockCustomLabel => 'مدة مخصصة';

  @override
  String get settingsDefaultTimedBlockError => 'أدخل من 1 إلى 480 دقيقة.';

  @override
  String get settingsTaskTimeDisplayTitle => 'عرض وقت المهمة';

  @override
  String get settingsTaskTimeDisplaySubtitle =>
      'اختر كيفية عرض المهام المجدولة بوقت.';

  @override
  String get settingsTaskTimeDisplaySmart => 'ذكي';

  @override
  String get settingsTaskTimeDisplayRange => 'وقت البدء والانتهاء';

  @override
  String get settingsTaskTimeDisplayStartOnly => 'وقت البدء فقط';

  @override
  String get taskTimeStatusFuture => 'قادم';

  @override
  String get taskTimeStatusFocused => 'قيد التركيز';

  @override
  String get taskTimeStatusCurrent => 'قيد التنفيذ';

  @override
  String get taskTimeStatusOverdue => 'متأخرة';

  @override
  String get taskTimeStatusCompleted => 'مكتملة';

  @override
  String get menuTooltip => 'القائمة';

  @override
  String get localUser => 'مستخدم محلي';

  @override
  String get addTask => 'إضافة مهمة';

  @override
  String get quickAddHint => 'اسم المهمة غدا أ2 #مشروع @وسم 2ب';

  @override
  String couldNotAddTask(Object error) {
    return 'تعذرت إضافة المهمة: $error';
  }

  @override
  String get taskCreateFailed => 'تعذر إنشاء المهمة. حاول مرة أخرى.';

  @override
  String couldNotAddProject(Object error) {
    return 'تعذرت إضافة المشروع: $error';
  }

  @override
  String tasksCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت إضافة $count مهام',
      one: 'تمت إضافة مهمة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get voiceQuickAdd => 'إضافة بالصوت';

  @override
  String get voiceTitle => 'إضافة بالصوت';

  @override
  String get voiceRecord => 'تسجيل';

  @override
  String get voiceAgain => 'مرة أخرى';

  @override
  String get voiceStop => 'إيقاف';

  @override
  String voiceAddCount(int count) {
    return 'إضافة $count';
  }

  @override
  String voiceTaskLabel(int index) {
    return 'مهمة $index';
  }

  @override
  String get voiceRemoveTask => 'إزالة';

  @override
  String get voiceInstruction => 'اضغط تسجيل وأمل المهام.';

  @override
  String get voiceStatusIdle => 'إدخال من الميكروفون المدمج فقط';

  @override
  String get voiceStatusRequestingPermission => 'جار طلب الوصول';

  @override
  String get voiceStatusRecording => 'جار الاستماع إلى الميكروفون المدمج';

  @override
  String get voiceStatusTranscribing => 'جار تفريغ التسجيل';

  @override
  String get voiceStatusCanceled => 'تم إلغاء التسجيل';

  @override
  String get voiceStatusUnsupported => 'المنصة غير مدعومة';

  @override
  String get voiceStatusError => 'تعذر التعرف على الكلام';

  @override
  String get voiceStatusAnalyzing => 'جار التقسيم إلى مهام';

  @override
  String get voiceStatusReview => 'راجع المهام قبل الإضافة';

  @override
  String get voiceStepRecord => 'تسجيل';

  @override
  String get voiceStepText => 'نص';

  @override
  String get voiceStepAnalyze => 'تحليل';

  @override
  String get voiceStepReview => 'مراجعة';

  @override
  String get voiceAnalyzing => 'يقسم Pomodoist الكلام إلى مهام';

  @override
  String get voiceFallbackError =>
      'تعذر على Pomodoist معالجة الكلام، تم الاحتفاظ بمسودة للتعديل اليدوي.';

  @override
  String get voiceMicrophoneUnavailable =>
      'الميكروفون غير متاح حاليًا. أنهِ المكالمة أو الدردشة الصوتية النشطة ثم حاول مرة أخرى.';

  @override
  String get voiceSmartMode => 'الوضع الذكي';

  @override
  String get voiceRetryTranscription => 'إعادة محاولة التفريغ';

  @override
  String get voiceRecordingSaved =>
      'تم حفظ التسجيل على هذا الجهاز. يمكنك إعادة المحاولة دون تسجيل جديد.';

  @override
  String get voiceAllowAccess => 'السماح بالوصول';

  @override
  String get voiceOpenMicrophoneSettings => 'فتح إعدادات الميكروفون';

  @override
  String get voiceOpenSpeechSettings => 'فتح إعدادات التعرف على الكلام';

  @override
  String get voiceEnableDictation => 'تفعيل الإملاء';

  @override
  String get voiceUseCloudTranscription => 'استخدام النسخ السحابي';

  @override
  String get voiceMicrophoneDenied =>
      'اسمح بالوصول إلى الميكروفون في إعدادات النظام.';

  @override
  String get voiceSpeechDenied => 'اسمح بالتعرف على الكلام في إعدادات النظام.';

  @override
  String get voiceAccessRestricted =>
      'الوصول مقيد من المسؤول أو إعدادات مدة استخدام الجهاز.';

  @override
  String get voiceDictationDisabled =>
      'فعّل الإملاء من إعدادات النظام ← لوحة المفاتيح ← الإملاء، واختر لغتك ثم أعد المحاولة.';

  @override
  String get voiceServiceUnavailable =>
      'التعرف على الكلام غير متاح. تحقق من الاتصال. على Mac، تحقق أيضاً من إعدادات النظام ← لوحة المفاتيح ← الإملاء واللغة.';

  @override
  String get voiceSystemRecognitionUnavailable =>
      'التعرّف على الكلام عبر النظام غير متاح على هذا الجهاز.';

  @override
  String get voiceModelDownloadFailed =>
      'تعذّر تنزيل نموذج التعرّف على الكلام. تحقّق من الاتصال وحاول مجددًا.';

  @override
  String get voiceNoSpeechRecognized =>
      'لم يتم التعرّف على أي كلام. جرّب التسجيل مرة أخرى.';

  @override
  String get voiceCloudServiceUnavailable =>
      'فشل النسخ السحابي. تحقق من اتصالك بالإنترنت وأعد محاولة نسخ التسجيل المحفوظ.';

  @override
  String get voiceLocaleUnsupported =>
      'التعرف على الكلام في النظام لا يدعم اللغة المحددة على هذا الجهاز.';

  @override
  String get voiceNetworkUnavailable =>
      'التعرف على هذه اللغة يحتاج إلى اتصال بالإنترنت. اتصل وأعد المحاولة.';

  @override
  String get voiceSettingsFailed =>
      'تعذر فتح الإعدادات. افتح إعدادات النظام يدوياً وتحقق من أذونات الميكروفون والتعرف على الكلام. على Mac، تحقق أيضاً من لوحة المفاتيح ← الإملاء.';

  @override
  String get voiceRetryAnalysis => 'إعادة التحليل';

  @override
  String get screenInboxSubtitle => 'التقط المهام قبل تنظيمها.';

  @override
  String get priorityMatrixSubtitle =>
      'اسحب المهام بين الأولويات. تُستخدم التواريخ فقط لترتيب المهام داخل الأولوية.';

  @override
  String get priorityMatrixP1Title => 'أنجز الآن';

  @override
  String get priorityMatrixP2Title => 'جدولة';

  @override
  String get priorityMatrixP3Title => 'تفويض';

  @override
  String get priorityMatrixP4Title => 'إزالة';

  @override
  String get priorityMatrixAxisUrgent => 'عاجل';

  @override
  String get priorityMatrixAxisNotUrgent => 'غير عاجل';

  @override
  String get priorityMatrixAxisImportant => 'مهم';

  @override
  String get priorityMatrixAxisNotImportant => 'غير مهم';

  @override
  String priorityMatrixShowAll(int count) {
    return 'إظهار الكل ($count)';
  }

  @override
  String get priorityMatrixCollapse => 'طي القائمة';

  @override
  String get timelineSubtitle => 'خطط يوما واحدا على شبكة زمنية.';

  @override
  String get timelineAllDay => 'طوال اليوم';

  @override
  String get timelineBeforeHours => 'قبل الساعات المرئية';

  @override
  String get timelineAfterHours => 'بعد الساعات المرئية';

  @override
  String get timelineVisibleHours => 'الساعات المرئية';

  @override
  String get timelineStartHour => 'البداية';

  @override
  String get timelineEndHour => 'النهاية';

  @override
  String get timelineZoomOut => 'تصغير';

  @override
  String get timelineZoomIn => 'تكبير';

  @override
  String timelineAddTimedHint(String time) {
    return 'مهمة في $time';
  }

  @override
  String get timelineAddAllDayHint => 'مهمة طوال اليوم';

  @override
  String get timelineNoAllDayTasks => 'لا توجد مهام طوال اليوم';

  @override
  String get timelineNoTimedTasks => 'لا توجد مهام بوقت';

  @override
  String get timelinePreviousDay => 'اليوم السابق';

  @override
  String get timelineNextDay => 'اليوم التالي';

  @override
  String get timelinePickDate => 'اختيار تاريخ';

  @override
  String get upcomingPreviousPeriod => 'الفترة السابقة';

  @override
  String get upcomingNextPeriod => 'الفترة التالية';

  @override
  String get upcomingOpenDatePicker => 'فتح منتقي التاريخ';

  @override
  String upcomingTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة',
      many: '$count مهمة',
      few: '$count مهام',
      two: 'مهمتان',
      one: 'مهمة واحدة',
      zero: 'لا توجد مهام',
    );
    return '$_temp0';
  }

  @override
  String screenTodayFocusSummary(int planned, int completed, String focus) {
    return 'حمل التركيز: $planned فترات - المنجز: $completed - التركيز: $focus';
  }

  @override
  String get screenUpcomingSubtitle => 'المهام المخططة بعد اليوم.';

  @override
  String screenUpcomingSelectedSubtitle(String date) {
    return 'مهام مجدولة في $date.';
  }

  @override
  String get noTasksHere => 'لا توجد مهام هنا';

  @override
  String get noUpcomingTasks => 'لا توجد مهام مؤرخة';

  @override
  String get noTasksForDay => 'لا توجد مهام مجدولة لهذا اليوم';

  @override
  String failedToLoadTasks(Object error) {
    return 'تعذر تحميل المهام: $error';
  }

  @override
  String get searchTasks => 'بحث في المهام';

  @override
  String get searchStartTyping => 'ابدأ الكتابة للبحث في المهام';

  @override
  String get searchNoMatches => 'لا توجد مهام مطابقة';

  @override
  String failedToSearchTasks(Object error) {
    return 'تعذر البحث في المهام: $error';
  }

  @override
  String get previousMonth => 'الشهر السابق';

  @override
  String get nextMonth => 'الشهر التالي';

  @override
  String get clearDateFilter => 'مسح مرشح التاريخ';

  @override
  String get weekMon => 'الإثنين';

  @override
  String get weekTue => 'الثلاثاء';

  @override
  String get weekWed => 'الأربعاء';

  @override
  String get weekThu => 'الخميس';

  @override
  String get weekFri => 'الجمعة';

  @override
  String get weekSat => 'السبت';

  @override
  String get weekSun => 'الأحد';

  @override
  String get browseTitle => 'تصفح';

  @override
  String get unifiedAccount => 'حساب موحد';

  @override
  String accountUnavailable(Object error) {
    return 'الحساب غير متاح: $error';
  }

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountConfirmation =>
      'سيؤدي هذا إلى حذف حسابك وبياناتك السحابية والمهام والمشاريع وسجل التركيز المحلي نهائيًا. لا يمكن التراجع عن ذلك. لا تُلغى اشتراكات المتجر تلقائيًا. إذا استخدمت تسجيل الدخول باستخدام Apple، فألغِ وصول Pomodoist بشكل منفصل من إعدادات حساب Apple.';

  @override
  String get manageSignInWithApple => 'إدارة تسجيل الدخول باستخدام Apple';

  @override
  String get deleteAccountFinalConfirmation =>
      'هل أنت متأكد تمامًا؟ هذا هو التأكيد الأخير.';

  @override
  String deleteAccountError(Object error) {
    return 'تعذر حذف الحساب: $error';
  }

  @override
  String get accountDeleted => 'تم حذف الحساب.';

  @override
  String get accountDeletedLocalCleanupError =>
      'تم حذف حسابك، لكن تعذر مسح البيانات المحلية. امسح بيانات التطبيق قبل استخدام هذا الجهاز مرة أخرى.';

  @override
  String get browseSevenDays => '7 أيام';

  @override
  String get browseOpenNow => 'المفتوحة الآن';

  @override
  String get browseQueueLoading => 'جارٍ تحميل التغييرات المعلّقة…';

  @override
  String get browseQueueUnavailable => 'تعذّر تحميل التغييرات المعلّقة.';

  @override
  String get browseQueueExplanation =>
      'تظهر هنا التغييرات المحلية التي تنتظر الإرسال. لا تعني قائمة الانتظار الفارغة أن البيانات محدّثة على جميع الأجهزة.';

  @override
  String get productivityTitle => 'الإنتاجية';

  @override
  String get achievementsTitle => 'الإنجازات';

  @override
  String get allTimeLabel => 'كل الوقت';

  @override
  String get lastSevenDaysLabel => 'آخر 7 أيام';

  @override
  String get noWeeklyStatsLabel => 'لا توجد بيانات تركيز أو مهام بعد';

  @override
  String get completedFocuses => 'التركيزات المكتملة';

  @override
  String get completedTasks => 'المهام المكتملة';

  @override
  String get unlocked => 'مفتوح';

  @override
  String get locked => 'مقفل';

  @override
  String get progressLabel => 'التقدم';

  @override
  String get focusAchievements => 'إنجازات التركيز';

  @override
  String get taskAchievements => 'إنجازات المهام';

  @override
  String get comboAchievements => 'إنجازات الكومبو';

  @override
  String get focusIntervals => 'فترات التركيز';

  @override
  String get focusTime => 'وقت التركيز';

  @override
  String get openTasks => 'المهام المفتوحة';

  @override
  String get plannedIntervals => 'الفترات المخططة';

  @override
  String get labelsTitle => 'التسميات';

  @override
  String get newProject => 'مشروع جديد';

  @override
  String get newLabel => 'تسمية جديدة';

  @override
  String get syncReadyQueue => 'قائمة جاهزة للمزامنة';

  @override
  String pendingLocalCommands(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أوامر محلية معلقة',
      one: 'أمر محلي واحد معلق',
      zero: 'لا توجد أوامر محلية معلقة',
    );
    return '$_temp0';
  }

  @override
  String failedToLoadProjects(Object error) {
    return 'تعذر تحميل المشاريع: $error';
  }

  @override
  String failedToLoadLabels(Object error) {
    return 'تعذر تحميل التسميات: $error';
  }

  @override
  String get addProject => 'إضافة مشروع';

  @override
  String get projectName => 'اسم المشروع';

  @override
  String get addLabel => 'إضافة تسمية';

  @override
  String get labelName => 'اسم التسمية';

  @override
  String couldNotAddLabel(Object error) {
    return 'تعذرت إضافة التسمية: $error';
  }

  @override
  String projectsUnavailable(Object error) {
    return 'المشاريع غير متاحة: $error';
  }

  @override
  String get projectsUnavailableShort => 'المشاريع غير متاحة';

  @override
  String get noProjects => 'لا توجد مشاريع';

  @override
  String get searchProjects => 'بحث في المشاريع';

  @override
  String get searchLabels => 'بحث في التسميات';

  @override
  String get archivedProjectsOnly => 'المشاريع المؤرشفة فقط';

  @override
  String projectsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مشاريع',
      one: 'مشروع واحد',
    );
    return '$_temp0';
  }

  @override
  String get noLabels => 'لا توجد تسميات';

  @override
  String labelsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تسميات',
      one: 'تسمية واحدة',
    );
    return '$_temp0';
  }

  @override
  String get renameProject => 'إعادة تسمية المشروع';

  @override
  String get archiveProject => 'أرشفة المشروع';

  @override
  String get restoreProject => 'استعادة من الأرشيف';

  @override
  String get deleteProject => 'حذف المشروع';

  @override
  String get deleteLabel => 'حذف التسمية';

  @override
  String deleteProjectConfirmation(String name) {
    return 'حذف \"$name\"؟ ستنتقل مهام هذا المشروع إلى Inbox.';
  }

  @override
  String deleteLabelConfirmation(String name) {
    return 'حذف \"$name\"؟';
  }

  @override
  String couldNotDeleteProject(Object error) {
    return 'تعذر حذف المشروع: $error';
  }

  @override
  String couldNotDeleteLabel(Object error) {
    return 'تعذر حذف التسمية: $error';
  }

  @override
  String projectsCountCompact(int count) {
    return 'المشاريع: $count';
  }

  @override
  String get collapseProjects => 'طي المشاريع';

  @override
  String get expandProjects => 'توسيع المشاريع';

  @override
  String get projectFallbackTitle => 'مشروع';

  @override
  String get projectSubtitle => 'عرض القائمة - اللوحة والتقويم ضمن الخطة.';

  @override
  String get reportsTitle => 'التقارير';

  @override
  String get reportsFocusedDay => 'يوم مليء بالتركيز حتى الآن';

  @override
  String get reportsThisWeek => 'أسبوعك في التركيز';

  @override
  String get reportsNextAchievement => 'الإنجاز التالي';

  @override
  String get viewAllAchievements => 'عرض كل الإنجازات';

  @override
  String viewAllAchievementsCount(int count) {
    return 'عرض الكل: $count';
  }

  @override
  String get allAchievementsUnlocked => 'تم فتح جميع الإنجازات';

  @override
  String get noAchievementsYet => 'لا توجد إنجازات بعد';

  @override
  String failedToLoadAchievements(Object error) {
    return 'تعذر تحميل الإنجازات: $error';
  }

  @override
  String get backToReports => 'العودة إلى التقارير';

  @override
  String reportsIntervalProgressSemantics(int completed, int target) {
    return 'اكتمل $completed من $target فترات تركيز';
  }

  @override
  String reportsIntervalCountSemantics(int completed) {
    return 'اكتملت $completed فترات تركيز؛ لا توجد تقديرات للمهام';
  }

  @override
  String reportsWeeklyChartSemantics(String summary) {
    return 'وقت التركيز في آخر 7 أيام: $summary';
  }

  @override
  String failedToLoadReports(Object error) {
    return 'تعذر تحميل التقارير: $error';
  }

  @override
  String get taskNotFound => 'المهمة غير موجودة';

  @override
  String get taskTitleHint => 'عنوان المهمة';

  @override
  String get taskComment => 'تعليق';

  @override
  String get taskCommentHint => 'إضافة تعليق';

  @override
  String get subtasks => 'المهام الفرعية';

  @override
  String get addSubtask => 'إضافة مهمة فرعية';

  @override
  String get addSubtaskHint => 'إضافة مهمة فرعية';

  @override
  String get noSubtasks => 'لا توجد مهام فرعية بعد.';

  @override
  String get makeParentTask => 'تحويل إلى مهمة رئيسية';

  @override
  String couldNotMoveTask(Object error) {
    return 'تعذر نقل المهمة: $error';
  }

  @override
  String get scheduleTitle => 'الجدولة';

  @override
  String get allDay => 'طوال اليوم';

  @override
  String get timedBlock => 'كتلة زمنية';

  @override
  String get recurrenceWorkdays => 'أيام العمل';

  @override
  String get recurrenceWeekends => 'عطلة نهاية الأسبوع';

  @override
  String get recurrenceAllDays => 'كل الأيام';

  @override
  String get recurrenceFirstDate => 'التاريخ الأول';

  @override
  String get recurrenceNextDate => 'التكرار التالي';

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
  String get noDate => 'بلا تاريخ';

  @override
  String get calendarNotLinked => 'التقويم غير مرتبط';

  @override
  String get calendarLinked => 'Calendar مرتبط';

  @override
  String focusProgress(int completed, int total) {
    return '$completed/$total تركيز';
  }

  @override
  String get startFocus => 'بدء التركيز';

  @override
  String get focusStarted => 'بدأ التركيز';

  @override
  String get taskReopened => 'أعيد فتح المهمة';

  @override
  String get taskCompleted => 'اكتملت المهمة';

  @override
  String get taskDeleted => 'حذفت المهمة';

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
  String get markOpen => 'تعليم كمفتوحة';

  @override
  String get markComplete => 'تعليم كمكتملة';

  @override
  String get focusHistory => 'سجل التركيز';

  @override
  String failedToLoadTask(Object error) {
    return 'تعذر تحميل المهمة: $error';
  }

  @override
  String get noFocusIntervals => 'لا توجد فترات تركيز بعد.';

  @override
  String get today => 'اليوم';

  @override
  String get tomorrow => 'غدا';

  @override
  String get yesterday => 'أمس';

  @override
  String get clearDate => 'مسح التاريخ';

  @override
  String priority(int priority) {
    return 'الأولوية $priority';
  }

  @override
  String get focusTitle => 'التركيز';

  @override
  String focusLoadError(Object error) {
    return 'تعذر تحميل التركيز: $error';
  }

  @override
  String get focusViewFull => 'كامل';

  @override
  String get focusViewMinimal => 'مصغر';

  @override
  String get focusSwitchToFullView => 'التبديل إلى العرض الكامل';

  @override
  String get focusSwitchToMinimalView => 'التبديل إلى العرض المصغر';

  @override
  String get focusActionFailed => 'تعذر تحديث Focus. حاول مرة أخرى.';

  @override
  String get noActiveSession => 'لا توجد جلسة نشطة';

  @override
  String get focusIdleSubtitle =>
      'ابدأ فترة تركيز مستقلة أو ابدأ التركيز من مهمة.';

  @override
  String get noPreset => 'لا يوجد إعداد مسبق';

  @override
  String get preparingFocus => 'جار تجهيز التركيز';

  @override
  String get moreFocusOptions => 'المزيد من خيارات التركيز';

  @override
  String get moreFocusActions => 'المزيد من إجراءات التركيز';

  @override
  String get preset => 'إعداد مسبق';

  @override
  String get newPreset => 'إعداد مسبق جديد';

  @override
  String get customize => 'تخصيص';

  @override
  String get customizePreset => 'تخصيص الإعداد المسبق';

  @override
  String get startInterval => 'بدء الفترة';

  @override
  String get intervalStarted => 'بدأت الفترة';

  @override
  String get intervalCompleted => 'اكتملت الفترة';

  @override
  String get focusStopped => 'توقف التركيز';

  @override
  String get focusCompletionTitle => 'عمل رائع!';

  @override
  String get focusCompletionLinkedSubtitle =>
      'اكتملت جميع فترات التركيز المخططة لهذه المهمة.';

  @override
  String get focusCompletionStandaloneSubtitle => 'اكتملت دورة التركيز.';

  @override
  String get focusCompletionQuestion => 'هل تريد إكمال هذه المهمة؟';

  @override
  String get focusCompletionCompleteTask => 'إكمال المهمة';

  @override
  String get focusCompletionKeepOpen => 'إبقاء المهمة مفتوحة';

  @override
  String get focusCompletionDone => 'تم';

  @override
  String get focusCompletionNextTask => 'المهمة المجدولة التالية';

  @override
  String focusCompletionTaskError(Object error) {
    return 'تعذر إكمال المهمة: $error';
  }

  @override
  String get completeInterval => 'إكمال الفترة';

  @override
  String get logDistraction => 'تسجيل تشتيت';

  @override
  String get workInterval => 'فترة عمل';

  @override
  String get work => 'عمل';

  @override
  String get shortBreak => 'استراحة قصيرة';

  @override
  String get breakLabel => 'استراحة';

  @override
  String get longBreak => 'استراحة طويلة';

  @override
  String readyLabel(String label) {
    return 'جاهز: $label';
  }

  @override
  String get readyShort => 'جاهز';

  @override
  String focusTimerTotal(String duration) {
    return 'من أصل $duration';
  }

  @override
  String focusSessionProgress(int current, int total) {
    return 'الجلسة $current من $total';
  }

  @override
  String focusRhythmPreviewSummary(int count) {
    return 'معاينة إيقاع التركيز، $count خطوات';
  }

  @override
  String focusRhythmSummary(
    int current,
    int total,
    String phase,
    String status,
  ) {
    return 'إيقاع التركيز، الخطوة $current من $total: $phase، $status';
  }

  @override
  String focusTimerSummary(
    String phase,
    String status,
    String remaining,
    String total,
  ) {
    return '$phase، $status، متبقٍ $remaining، الإجمالي $total';
  }

  @override
  String get focusStatusRunning => 'جارٍ';

  @override
  String get focusStatusPaused => 'متوقف مؤقتًا';

  @override
  String focusWorkProgress(int completed, int total) {
    return '$completed/$total عمل';
  }

  @override
  String intervalNumber(int number) {
    return 'الفترة $number';
  }

  @override
  String focusIntervalSummary(int completed, int total, int number) {
    return '$completed/$total عمل - الفترة $number';
  }

  @override
  String get pause => 'إيقاف مؤقت';

  @override
  String get resume => 'متابعة';

  @override
  String get presetForNextIntervals => 'إعداد مسبق للفترات التالية';

  @override
  String usePreset(String name) {
    return 'استخدام $name';
  }

  @override
  String minutesWork(int minutes) {
    return '$minutesد عمل';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutesد قصيرة';
  }

  @override
  String minutesLong(int minutes) {
    return '$minutesد طويلة';
  }

  @override
  String longEvery(int count) {
    return 'طويلة كل $count';
  }

  @override
  String get autoBreaks => 'استراحات تلقائية';

  @override
  String get autoWork => 'عمل تلقائي';

  @override
  String get noPause => 'بلا إيقاف مؤقت';

  @override
  String get focusPauseUnavailable =>
      'الإيقاف المؤقت غير متاح لهذا الإعداد المسبق';

  @override
  String get strict => 'صارم';

  @override
  String get flexible => 'مرن';

  @override
  String get name => 'الاسم';

  @override
  String get workField => 'عمل';

  @override
  String get shortField => 'قصيرة';

  @override
  String get longField => 'طويلة';

  @override
  String get every => 'كل';

  @override
  String get minutesSuffix => 'د';

  @override
  String get makeDefault => 'جعله افتراضيا';

  @override
  String get autoStartBreaks => 'بدء الاستراحات تلقائيا';

  @override
  String get autoStartWork => 'بدء العمل تلقائيا';

  @override
  String get allowPause => 'السماح بالإيقاف المؤقت';

  @override
  String get strictMode => 'الوضع الصارم';

  @override
  String get nameRequired => 'الاسم مطلوب';

  @override
  String get nameMustBeUnique => 'يجب أن يكون الاسم فريدا';

  @override
  String get googleCalendarTitle => 'Google Calendar';

  @override
  String get googleCalendarConnectedSubtitle =>
      'المزامنة ثنائية الاتجاه نشطة لتقويم Pomodoist.';

  @override
  String get googleCalendarDisconnectedSubtitle =>
      'صل حساب Google لمزامنة المهام المجدولة.';

  @override
  String get googleCalendarConnectedOnAnotherDeviceSubtitle =>
      'تتم مزامنة Google Calendar على جهاز آخر. ستستمر مزامنة بيانات Pomodoist هنا.';

  @override
  String get syncNow => 'مزامنة الآن';

  @override
  String get useThisDevice => 'استخدم هذا الجهاز';

  @override
  String get connect => 'اتصال';

  @override
  String get disconnect => 'قطع الاتصال';

  @override
  String failedToLoadIntegration(Object error) {
    return 'تعذر تحميل التكامل: $error';
  }

  @override
  String googleCalendarFailed(String message) {
    return 'فشل Google Calendar: $message';
  }

  @override
  String get googleAuthRequired =>
      'يلزم تفويض Google Calendar. سجل الدخول مرة أخرى ثم شغل مزامنة الآن.';

  @override
  String get googleCalendarRateLimited =>
      'تم بلوغ حد طلبات Google Calendar. انتظر بضع دقائق قبل المزامنة مرة أخرى.';

  @override
  String get googleCalendarSyncFailed =>
      'تعذرت مزامنة Google Calendar. حاول مرة أخرى لاحقًا.';

  @override
  String get googleSignInNotConfigured =>
      'Google Sign-In غير مهيأ. عيّن GOOGLE_CLIENT_ID و GOOGLE_REVERSED_CLIENT_ID لهذا هدف iOS.';

  @override
  String get googleCallbackNotConfigured =>
      'رد Google Sign-In غير مهيأ. عيّن GOOGLE_REVERSED_CLIENT_ID في ios/Flutter/GoogleOAuth.xcconfig.';

  @override
  String get googleWebButtonFirst =>
      'على الويب، اضغط زر تسجيل الدخول إلى Google أولا، ثم اتصال.';

  @override
  String get googleAccessDenied =>
      'تم رفض وصول Google. أضف هذا الحساب كمستخدم اختبار OAuth أو انشر تطبيق OAuth وتحقق منه.';

  @override
  String get status => 'الحالة';

  @override
  String get account => 'الحساب';

  @override
  String get calendar => 'التقويم';

  @override
  String get calendarId => 'معرف التقويم';

  @override
  String get lastSync => 'آخر مزامنة';

  @override
  String get notConnected => 'غير متصل';

  @override
  String get notCreated => 'غير منشأ';

  @override
  String get never => 'أبدا';

  @override
  String durationMinutes(int minutes) {
    return '$minutesد';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hoursس $minutesد';
  }

  @override
  String get projectIcon => 'أيقونة المشروع';

  @override
  String projectIconOption(int number) {
    return 'أيقونة $number';
  }

  @override
  String get projectColor => 'لون المشروع';

  @override
  String projectColorOption(int number) {
    return 'اللون $number';
  }

  @override
  String get addProjectToFavorites => 'إضافة المشروع إلى المفضلة';

  @override
  String get removeProjectFromFavorites => 'إزالة المشروع من المفضلة';

  @override
  String get timelineProjectsMenu => 'إدارة مشاريع المخطط الزمني';

  @override
  String get timelineShowProject => 'إظهار المشروع في المخطط الزمني';

  @override
  String get timelineHideProject => 'إخفاء المشروع المؤقت';

  @override
  String get timelineCollapseProject => 'طي فرع المشروع';

  @override
  String get timelineExpandProject => 'توسيع فرع المشروع';

  @override
  String get timelineCurrentTime => 'الوقت الحالي';

  @override
  String couldNotUpdateProject(Object error) {
    return 'تعذر تحديث المشروع: $error';
  }

  @override
  String get commonDone => 'تم';

  @override
  String get taskSelect => 'تحديد';

  @override
  String taskSelectedCount(int count) {
    return 'تم تحديد $count';
  }

  @override
  String get taskSelectAll => 'تحديد الكل';

  @override
  String get taskDeselectAll => 'إلغاء تحديد الكل';

  @override
  String get taskDue => 'الموعد';

  @override
  String get taskProject => 'المشروع';

  @override
  String get taskLabels => 'التسميات';

  @override
  String get taskPriority => 'الأولوية';

  @override
  String get taskMore => 'المزيد';

  @override
  String get taskSchedule => 'جدولة';

  @override
  String get taskMove => 'نقل';

  @override
  String get taskChangeProject => 'تغيير المشروع';

  @override
  String get taskDuplicate => 'تكرار';

  @override
  String get taskDuplicateTitle => 'تكرار المهام';

  @override
  String get taskDuplicateSelectedOnly => 'المحددة فقط';

  @override
  String get taskDuplicateWithSubtasks => 'مع المهام الفرعية';

  @override
  String get taskWeekend => 'نهاية هذا الأسبوع';

  @override
  String get taskNextWeek => 'الأسبوع القادم';

  @override
  String get taskEnterDue => 'أدخل موعداً أو وقتاً';

  @override
  String get taskInvalidDue => 'أدخل تاريخاً أو وقتاً صالحاً';

  @override
  String get taskClearDue => 'مسح الموعد';

  @override
  String get taskDeleteSelectedTitle => 'حذف المهام المحددة؟';

  @override
  String get taskDeleteSelectedMessage =>
      'يمكنك التراجع عن هذا الإجراء خلال 7 ثوانٍ.';

  @override
  String get taskCompleteSelected => 'إكمال المحددة';

  @override
  String get taskReopenSelected => 'إعادة فتح المحددة';

  @override
  String taskActionFailedCount(int count) {
    return 'تعذر تحديث $count من المهام';
  }

  @override
  String get voiceCollapse => 'طي لوحة الصوت';

  @override
  String get voiceExpand => 'توسيع لوحة الصوت';

  @override
  String get voiceMovePanel => 'نقل لوحة الصوت';

  @override
  String get themeClassic => 'كلاسيكي';

  @override
  String get themeOcean => 'المحيط';

  @override
  String get themeForest => 'الغابة';

  @override
  String get themeCustomize => 'تخصيص';

  @override
  String get themeEditorTitle => 'تعديل السمة';

  @override
  String get themeLivePreview =>
      'تظهر التغييرات في التطبيق كله. يعيد الإلغاء السمة السابقة.';

  @override
  String get themeSaveError =>
      'تعذر حفظ السمة. ما زالت تغييراتك في المحرر؛ حاول مرة أخرى.';

  @override
  String get themeLoadError => 'تعذر تحميل سماتك.';

  @override
  String get themeColorsSurfaces => 'الخلفية والأسطح';

  @override
  String get themeColorsText => 'النص';

  @override
  String get themeColorsAccent => 'اللون المميز';

  @override
  String get themeColorsStatus => 'ألوان الحالة';

  @override
  String get themeInvalidHex => 'أدخل لون HEX من ست خانات، مثل #2563EB.';

  @override
  String get themeLowContrast => 'تباين منخفض: قد تصعب قراءة بعض النصوص.';

  @override
  String get themePreviewTask => 'خطط ليومك';

  @override
  String get themePreviewSecondary => 'قليل من التركيز كل يوم.';

  @override
  String get themeColorCanvas => 'الخلفية';

  @override
  String get themeColorSurface => 'السطح';

  @override
  String get themeColorSurfaceTint => 'السطح الثانوي';

  @override
  String get themeColorSurfaceHover => 'سطح التحويم';

  @override
  String get themeColorPrimaryText => 'النص الأساسي';

  @override
  String get themeColorSecondaryText => 'النص الثانوي';

  @override
  String get themeColorMutedText => 'النص الخافت';

  @override
  String get themeColorBorder => 'الحدود';

  @override
  String get themeColorAccent => 'النص والأيقونات المميزة';

  @override
  String get themeColorAccentFill => 'التعبئة المميزة';

  @override
  String get themeColorAccentTint => 'التعبئة المميزة الخفيفة';

  @override
  String get themeColorWarning => 'تحذير';

  @override
  String get themeColorInfo => 'معلومات';

  @override
  String get themeColorSuccess => 'نجاح';

  @override
  String get themeColorError => 'خطأ';

  @override
  String get themeColorOverdue => 'متأخر';

  @override
  String get themeColorOnAccent => 'النص على التعبئة المميزة';

  @override
  String get themeColorOnError => 'النص على تعبئة الخطأ';

  @override
  String get todayShowTaskDetails => 'إظهار تفاصيل المهام';

  @override
  String todayTaskSummary(int tasks, int planned, String time) {
    return 'المهام: $tasks · الجلسات المخططة: $planned · التركيز: $time';
  }

  @override
  String get todayFocusingOn => 'التركيز على';

  @override
  String get openFocus => 'فتح Focus';

  @override
  String todayCompletedTasks(int count) {
    return 'المكتملة اليوم · $count';
  }

  @override
  String get sidebarDaily => 'يوميًا';

  @override
  String get sidebarViews => 'طرق العرض';

  @override
  String get quickAddResetDetails => 'استخدام الافتراضي';

  @override
  String get quickAddChangeTime => 'تغيير الوقت';

  @override
  String get quickAddProjectNameUnsupported =>
      'لا يمكن إدراج اسم هذا المشروع دون تغييره.';

  @override
  String get themeSepia => 'بني داكن';

  @override
  String get themeGraphite => 'الجرافيت';

  @override
  String get themeCustom => 'Custom';

  @override
  String get themeResetToClassic => 'إعادة الضبط إلى كلاسيكي';

  @override
  String get themeBackgroundKindTitle => 'الخلفية';

  @override
  String get themeBackgroundColor => 'اللون';

  @override
  String get themeBackgroundPhoto => 'صورة';

  @override
  String get themeBackgroundGlass => 'زجاج macOS';

  @override
  String get themeBackgroundGlassHint =>
      'يُطبَّق على التطبيق بالكامل والإضافة السريعة. يتحكم macOS في التمويه، ويضبط شريط التمرير صبغة لوحة الألوان.';

  @override
  String get themeBackgroundGlassUnavailable =>
      'متاح في تطبيق macOS. تُستخدم خلفية بلون موحّد على هذه المنصة.';

  @override
  String get themeBackgroundTitle => 'صورة الخلفية';

  @override
  String get themeBackgroundMainOnly => 'المنطقة الرئيسية فقط';

  @override
  String get themeBackgroundWholeApp => 'التطبيق بالكامل';

  @override
  String get themeBackgroundSeparate => 'خلفيات منفصلة';

  @override
  String get themeBackgroundMain => 'المنطقة الرئيسية';

  @override
  String get themeBackgroundSidebar => 'الشريط الجانبي';

  @override
  String get themeBackgroundQuickAdd => 'إضافة سريعة';

  @override
  String get themeBackgroundChoose => 'اختيار صورة';

  @override
  String get themeBackgroundReplace => 'استبدال الصورة';

  @override
  String get themeBackgroundRemove => 'إزالة الصورة';

  @override
  String get themeBackgroundDim => 'التعتيم';

  @override
  String get themeBackgroundBlur => 'التمويه';

  @override
  String get themeBackgroundEmpty => 'لا توجد صورة';

  @override
  String get themeBackgroundImageError =>
      'تعذر فتح هذه الصورة. اختر صورة أخرى.';

  @override
  String get themeBackgroundTooLarge =>
      'اختر صورة لا يزيد حجمها عن 50 ميغابايت.';

  @override
  String get themeBackgroundLoading => 'جارٍ تجهيز الصورة…';

  @override
  String get settingsTaskListStyle => 'نمط صفوف المهام';

  @override
  String get settingsTaskListStyleDescription =>
      'اختر التصميم الجديد أو احتفظ بالصفوف الكلاسيكية المألوفة.';

  @override
  String get settingsTaskListModern => 'حديث';

  @override
  String get settingsTaskListClassic => 'كلاسيكي';

  @override
  String get settingsTaskRowSpacing => 'المسافة بين المهام';

  @override
  String get settingsTaskRowSpacingCompact => 'متقارب';

  @override
  String get settingsTaskRowSpacingComfortable => 'مريح';

  @override
  String get settingsTaskRowSpacingSpacious => 'متباعد';

  @override
  String get settingsSaveError => 'تعذر حفظ الإعداد. حاول مرة أخرى.';

  @override
  String get focusCompletionCompleteAndNext => 'إكمال المهمة وبدء التالية';

  @override
  String get focusCompletionStartNext => 'بدء المهمة التالية';

  @override
  String get focusCompletionRetry => 'إعادة المحاولة';

  @override
  String get searchAllProjects => 'كل المشاريع';

  @override
  String get searchStatusOpen => 'مفتوحة';

  @override
  String get searchStatusCompleted => 'مكتملة';

  @override
  String get searchStatusAll => 'كل الحالات';

  @override
  String get searchClearFilters => 'مسح عوامل التصفية';

  @override
  String get searchEmptyDescription =>
      'ابحث عن مهمة بالعنوان أو الوصف ثم صفِّها حسب المشروع أو الحالة.';

  @override
  String get searchNoMatchesDescription =>
      'جرّب عبارة أخرى أو امسح عوامل التصفية. يمكنك أيضًا إنشاء مهمة من هذا النص.';

  @override
  String get searchCreateTask => 'إنشاء مهمة من النص';

  @override
  String get taskListLoadError => 'تعذر تحميل المهام. حاول مرة أخرى.';

  @override
  String get inboxEmptyTitle => 'صندوق الوارد فارغ';

  @override
  String get inboxEmptyDescription =>
      'دوّن فكرة هنا وقرر لاحقًا متى تعمل عليها.';

  @override
  String get todayEmptyTitle => 'لا شيء مجدول لليوم';

  @override
  String get todayEmptyDescription => 'أضف مهمة لتبدأ بها يومك.';

  @override
  String get todayEmptyCompletedTitle => 'قائمة اليوم فارغة';

  @override
  String get todayEmptyCompletedDescription =>
      'مهامك المكتملة محفوظة أدناه. أضف مهمة أخرى عندما تكون جاهزًا.';

  @override
  String get projectEmptyTitle => 'لا توجد مهام في هذا المشروع بعد';

  @override
  String get projectEmptyDescription => 'أضف الخطوة الأولى نحو هدف المشروع.';

  @override
  String get commandSearchPlaceholder => 'ابحث عن المهام والمشاريع والإجراءات';

  @override
  String get commandSearchTasks => 'المهام';

  @override
  String get commandSearchActions => 'الإجراءات';

  @override
  String get commandSearchDictateTask => 'إملاء مهمة';

  @override
  String get commandSearchAllResults => 'عرض كل النتائج';

  @override
  String get commandSearchEnablePomo => 'تفعيل بومو';

  @override
  String get commandSearchDisablePomo => 'تعطيل بومو';

  @override
  String get commandSearchHint => '↑ ↓ تنقّل · Enter فتح · Esc إغلاق';

  @override
  String get commandSearchNoMatches => 'لا توجد مهام أو مشاريع مطابقة.';

  @override
  String get overdueTitle => 'المهام المتأخرة';

  @override
  String overdueTaskCount(int count) {
    return 'المهام المتأخرة: $count';
  }

  @override
  String get overdueReview => 'مراجعة';

  @override
  String get overdueEmpty => 'لا توجد مهام متأخرة';

  @override
  String get taskFocusSwitchTitle => 'تبديل التركيز؟';

  @override
  String taskFocusSwitchMessage(String task) {
    return 'ستتوقف الجلسة الحالية. هل تريد بدء التركيز على «$task»؟';
  }

  @override
  String get taskFocusSwitchConfirm => 'تبديل';

  @override
  String get labelIcon => 'أيقونة التصنيف';

  @override
  String get labelUpdateFailed => 'تعذر تحديث التصنيف. حاول مرة أخرى.';

  @override
  String get labelNotFound => 'التصنيف غير موجود';

  @override
  String get labelTasksSubtitle =>
      'المهام التي تحمل هذا التصنيف من جميع المشاريع';

  @override
  String labelIconOption(String icon) {
    String _temp0 = intl.Intl.selectLogic(icon, {
      'tag': 'وسم',
      'bookmark': 'إشارة مرجعية',
      'flag': 'علم',
      'bolt': 'برغي',
      'lightbulb': 'مصباح',
      'clock': 'ساعة',
      'bell': 'جرس',
      'pin': 'دبوس',
      'phone': 'هاتف',
      'mail': 'بريد',
      'link': 'رابط',
      'wrench': 'مفتاح ربط',
      'other': 'وسم',
    });
    return '$_temp0';
  }

  @override
  String get addSubproject => 'إنشاء مشروع فرعي';

  @override
  String get moveProject => 'نقل المشروع';

  @override
  String get projectTopLevel => 'المستوى الأعلى';

  @override
  String get projectMoveUp => 'نقل لأعلى';

  @override
  String get projectMoveDown => 'نقل لأسفل';

  @override
  String projectParentName(String name) {
    return 'المشروع الرئيسي: $name';
  }

  @override
  String deleteProjectWithChildrenConfirmation(String name) {
    return 'حذف «$name»؟ ستنتقل مشاريعه الفرعية إلى المستوى الأعلى. ستُنقل مهام هذا المشروع فقط إلى Inbox.';
  }

  @override
  String get accountNickname => 'الاسم المستعار';

  @override
  String get accountChangeNickname => 'تغيير الاسم المستعار';

  @override
  String get accountNicknameSaveError =>
      'تعذر حفظ الاسم المستعار. حاول مرة أخرى.';

  @override
  String get notificationTaskStarting => 'بدء المهمة';

  @override
  String get notificationReturnTitle => 'Pomo يشتاق إليك';

  @override
  String get notificationReturnBody =>
      'إذا كانت لديك طاقة، أنجز مهمة صغيرة واحدة.';

  @override
  String get notificationReturnTitle2 => 'Pomo يتواصل معك';

  @override
  String get notificationReturnBody2 => 'اختر أسهل مهمة في قائمتك؛ واحدة تكفي.';

  @override
  String get notificationReturnTitle3 => 'Pomo بجانبك';

  @override
  String get notificationReturnBody3 =>
      'يمكنك البدء بمهمة تستطيع إنهاءها اليوم.';

  @override
  String get notificationReturnTitle4 => 'أمسية مع Pomo';

  @override
  String get notificationReturnBody4 => 'إنجاز مهمة واحدة خطوة جيدة بالفعل.';

  @override
  String get notificationReturnTitle5 => 'تذكير من Pomo';

  @override
  String get notificationReturnBody5 =>
      'ألق نظرة على قائمتك واختر مهمة مناسبة لهذا المساء.';

  @override
  String get notificationFocusChannel => 'التركيز';

  @override
  String get notificationFocusDescription => 'إشعارات إكمال فترات التركيز';

  @override
  String get notificationReturnChannel => 'تذكيرات العودة';

  @override
  String get notificationReturnDescription =>
      'تذكيرات لطيفة للعودة إلى Pomodoist';

  @override
  String get notificationTaskChannel => 'بدء المهمة';

  @override
  String get notificationTaskDescription => 'إشعارات بدء المهام';

  @override
  String get notificationOpenApp => 'فتح Pomodoist';

  @override
  String get notificationFocusCompleted => 'اكتملت فترة التركيز';

  @override
  String get notificationLongBreakCompleted => 'انتهت الاستراحة الطويلة';

  @override
  String get notificationBreakCompleted => 'انتهت الاستراحة';

  @override
  String get updateTitle => 'تحديث Pomodoist';

  @override
  String get updateAction => 'تحديث';

  @override
  String get updateCheck => 'البحث عن تحديثات';

  @override
  String get updateSettings => 'التحديثات';

  @override
  String get updateReceiveRc => 'تلقي الإصدارات المرشحة (RC)';

  @override
  String get updateStableChannel => 'القناة: الإصدارات المستقرة';

  @override
  String get updateRcChannel => 'القناة: الإصدارات المستقرة والمرشحة';

  @override
  String get updateRcHelp =>
      'قد تحتوي الإصدارات المرشحة على أخطاء. لا تشمل إصدارات ألفا وبيتا.';

  @override
  String get updateRestart => 'سيُعاد تشغيل التطبيق. ستُحفظ بياناتك.';

  @override
  String get updateNotes => 'ملاحظات الإصدار';

  @override
  String get updateOwnerManaged =>
      'يحدّث مالك هذه النسخة التطبيق للحفاظ على إعدادات الخادم. اطلب منه أحدث إصدار.';

  @override
  String get updateUnsupported =>
      'تتوفر التحديثات التلقائية في AppImage الرسمي لنظام Linux. استخدم مدير الحزم للنسخ الأخرى.';

  @override
  String updateVersion(String value) {
    return 'الإصدار $value';
  }

  @override
  String get updatePhaseIdle => 'يمكنك البحث عن تحديثات في أي وقت.';

  @override
  String get updatePhaseChecking => 'جارٍ التحقق من الإصدارات…';

  @override
  String get updatePhaseAvailable => 'يتوفر إصدار جديد';

  @override
  String get updatePhaseDownloading => 'جارٍ تنزيل التحديث…';

  @override
  String get updatePhaseVerifying => 'جارٍ التحقق من السلامة…';

  @override
  String get updatePhaseInstalling => 'جارٍ تجهيز التثبيت وإعادة التشغيل…';

  @override
  String get updatePhaseUpToDate => 'لديك أحدث إصدار متوافق.';

  @override
  String get updatePhaseFailed => 'تعذر إكمال التحديث';

  @override
  String achievementFocusSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أكمل $count جلسات تركيز عمل',
      one: 'أكمل جلسة تركيز عمل واحدة',
    );
    return '$_temp0';
  }

  @override
  String achievementTaskSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أكمل $count مهام',
      one: 'أكمل مهمة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get achievementDayNotWastedSubtitle =>
      'أكمل جلسة تركيز ومهمة في يوم واحد';

  @override
  String get achievementFocusPlusCheckSubtitle =>
      'أكمل 3 جلسات تركيز و3 مهام في يوم واحد';

  @override
  String get achievementNoFussSubtitle =>
      'أكمل 5 جلسات تركيز في يوم دون إيقافها';

  @override
  String get achievementCleanEntrySubtitle =>
      'أكمل مهمة بعد جلسة التركيز المرتبطة بها';

  @override
  String get achievementTomatoClosedSubtitle =>
      'أكمل مهمة في يوم جلسة تركيز العمل الخاصة بها';

  @override
  String achievementTitle(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'focus_1': 'أول طماطم',
      'focus_5': 'الإحماء',
      'focus_10': 'وجدت التركيز',
      'focus_25': 'وردية الطماطم',
      'focus_50': 'الوضع مفعّل',
      'focus_100': 'الحزام الأحمر',
      'focus_250': 'جذور عميقة',
      'focus_500': 'خبير المؤقت',
      'focus_1000': 'الطماطم الألف',
      'focus_5000': 'مزارع التركيز',
      'focus_10000': 'مزرعة الانتباه',
      'focus_50000': 'إمبراطورية الطماطم',
      'focus_100000': 'العقل الأحمر الخارق',
      'focus_1000000': 'تفرّد الطماطم',
      'task_1': 'أول علامة إنجاز',
      'task_5': 'اهتزت القائمة',
      'task_10': 'مربع سعيد',
      'task_25': 'إزالة التراكم',
      'task_50': 'خبير علامات الإنجاز',
      'task_100': 'إنهاء الأمور العالقة',
      'task_250': 'القائمة تحت السيطرة',
      'task_500': 'ضربة قاضية مكتبية',
      'task_1000': 'ألف علامة إنجاز',
      'task_5000': 'أمين أرشيف الانتصارات',
      'task_10000': 'آلة الإنجاز',
      'task_50000': 'مكتب الأمور المنجزة',
      'task_100000': 'سيد القوائم',
      'task_1000000': 'علامة الإنجاز الأخيرة',
      'combo_day_not_wasted': 'يوم لم يضع سدى',
      'combo_focus_plus_check': 'تركيز + إنجاز',
      'combo_no_fuss': 'بلا ضجيج',
      'combo_clean_entry': 'بداية نظيفة',
      'combo_tomato_closed_question': 'الطماطم أنجزتها',
      'other': 'إنجاز',
    });
    return '$_temp0';
  }

  @override
  String get focusPresetDeepWork => 'عمل عميق';

  @override
  String get focusPresetShortSprint => 'دفعة قصيرة';

  @override
  String csvImportIssueRow(int row, String message) {
    return 'الصف $row: $message';
  }

  @override
  String csvImportIssueMessage(String code, String value) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'fileTooLarge': 'يتجاوز ملف CSV حجم 16 ميبيبايت.',
      'invalidUtf8': 'يجب أن يكون CSV بترميز UTF-8 صالح.',
      'missingHeader': 'رأس CSV مفقود.',
      'malformed': 'تنسيق CSV غير صحيح.',
      'unknownHeader': 'رأس غير معروف \"$value\".',
      'duplicateHeader': 'رأس مكرر \"$value\".',
      'contentHeaderRequired': 'الرأس content مطلوب.',
      'tooManyTasks': 'لا يمكن أن يحتوي CSV على أكثر من 1000 مهمة.',
      'tooManyFields': 'يحتوي الصف على حقول أكثر من الرأس.',
      'contentRequired': 'الحقل content مطلوب.',
      'invalidPriority': 'يجب أن تكون priority عددًا صحيحًا من 1 إلى 4.',
      'invalidDate': 'يجب أن يستخدم $value التنسيق YYYY-MM-DD.',
      'mixedSchedule': 'لا يمكن الجمع بين تاريخ الاستحقاق وجدول بوقت محدد.',
      'timedFieldsRequired':
          'يتطلب الجدول بوقت محدد start_at وend_at وtime_zone.',
      'invalidTimestamp': 'يجب أن يكون $value بصيغة RFC3339 مع فرق UTC صريح.',
      'invalidTimeZone': 'يجب أن يكون time_zone اسم IANA صالحًا.',
      'endBeforeStart': 'يجب أن يكون end_at بعد start_at.',
      'invalidWeekdays':
          'recurrence_weekdays — مع week استخدم أيامًا مختلفة من 1 إلى 7 وافصل بينها بعلامة |.',
      'invalidRecurrence': 'يجب أن تكون recurrence هي day أو week أو month.',
      'invalidInteger': 'يجب أن يكون $value عددًا صحيحًا من 1 إلى 999.',
      'intervalWithoutRecurrence': 'recurrence_interval يتطلب recurrence.',
      'recurrenceWithoutSchedule': 'recurrence يتطلب جدولًا.',
      'doneTask': 'لا يمكن استيراد المهام المكتملة.',
      'invalidKey': 'تنسيق $value غير صالح.',
      'empty': 'لا يحتوي CSV على مهام.',
      'duplicateKey': 'مفتاح مكرر \"$value\".',
      'parentCycle': 'تشكل مراجع parent_key حلقة.',
      'missingParent': 'parent_key \"$value\" غير موجود.',
      'childProject': 'يجب أن تستخدم المهمة الفرعية مشروع المهمة الأصلية نفسه.',
      'other': 'تعذر استيراد الملف.',
    });
    return '$_temp0';
  }

  @override
  String billingOfferDays(int count) {
    return '$count يوم';
  }

  @override
  String billingOfferMonths(int count) {
    return '$count شهر';
  }

  @override
  String billingOfferYears(int count) {
    return '$count سنة';
  }

  @override
  String billingTrialFree(String duration) {
    return 'مجانًا لمدة $duration';
  }

  @override
  String billingTrialRenewal(String price) {
    return 'ثم $price. يتجدد تلقائيًا ما لم يُلغَ.';
  }

  @override
  String get billingReturnBadge => 'العودة إلى Pro';

  @override
  String billingReturnSubtitle(String duration, String price) {
    return 'لمدة $duration، ثم $price. يتجدد تلقائيًا ما لم يُلغَ.';
  }

  @override
  String billingReturnPending(String date) {
    return 'خصمك محجوز حتى $date. إذا ألغيت الشراء، يمكنك إعادة المحاولة بعد ذلك.';
  }

  @override
  String get billingReturnFailed =>
      'تعذّر التحقق من عرض العودة. أعد المحاولة للتحقق من الخصم.';

  @override
  String get billingTryFree => 'جرّب مجانًا';

  @override
  String get collaborationShareProject => 'مشاركة المشروع';

  @override
  String get collaborationShareIntro =>
      'ادعُ أشخاصًا للعمل معًا على هذا المشروع. يمكن للأعضاء التحرير بينما يمكن للمراقبين العرض فقط.';

  @override
  String get collaborationShareStart => 'مشاركة';

  @override
  String get collaborationShareInProgress =>
      'جارٍ المشاركة… تتم مزامنة أحدث التغييرات';

  @override
  String get collaborationMembers => 'الأعضاء';

  @override
  String get collaborationPendingInvitations => 'الدعوات المعلّقة';

  @override
  String get collaborationRevoke => 'إبطال';

  @override
  String get collaborationPublicLink => 'رابط عام';

  @override
  String get collaborationPublicLinkHint =>
      'يمكن لأي شخص لديه الرابط عرض هذا المشروع';

  @override
  String get collaborationCopyLink => 'نسخ الرابط';

  @override
  String get collaborationLeaveProject => 'مغادرة المشروع';

  @override
  String get collaborationDeleteSharedProject => 'حذف للجميع';

  @override
  String get collaborationMakePrivate => 'جعله خاصًا';

  @override
  String get collaborationOwner => 'المالك';

  @override
  String get collaborationTransferOwnership => 'نقل الملكية';

  @override
  String get collaborationRemoveMember => 'إزالة العضو';

  @override
  String get collaborationEmail => 'البريد الإلكتروني';

  @override
  String get collaborationInvite => 'دعوة';

  @override
  String get collaborationProjectShared => 'تمت مشاركة المشروع';

  @override
  String get collaborationInviteEmailFailed =>
      'تم حفظ الدعوة لكن تعذّر إرسال البريد';

  @override
  String collaborationInviteSent(String email) {
    return 'تم إرسال الدعوة إلى $email';
  }

  @override
  String get collaborationInvitationRevoked => 'تم إبطال الدعوة';

  @override
  String get collaborationRoleUpdated => 'تم تحديث الدور';

  @override
  String collaborationRemoveConfirm(String name) {
    return 'إزالة $name من هذا المشروع؟';
  }

  @override
  String get collaborationMemberRemoved => 'تمت إزالة العضو';

  @override
  String collaborationTransferConfirm(String name) {
    return 'تعيين $name مالكًا لهذا المشروع؟';
  }

  @override
  String get collaborationOwnershipTransferred => 'تم نقل الملكية';

  @override
  String get collaborationLeaveConfirm => 'مغادرة هذا المشروع المشترك؟';

  @override
  String get collaborationLeftProject => 'لقد غادرت المشروع';

  @override
  String get collaborationDeleteSharedConfirm =>
      'حذف هذا المشروع المشترك لجميع الأعضاء؟ لا يمكن التراجع عن ذلك.';

  @override
  String get collaborationSharedProjectDeleted => 'تم حذف المشروع المشترك';

  @override
  String get collaborationMakePrivateConfirm => 'إيقاف مشاركة هذا المشروع؟';

  @override
  String get collaborationMakePrivateDescription =>
      'يعود المشروع ومحتواه إلى حسابك الشخصي، ويفقد المشاركون الآخرون الوصول فورًا.';

  @override
  String get collaborationProjectMadePrivate => 'أصبح المشروع خاصًا مجددًا';

  @override
  String get collaborationLinkCopied => 'تم نسخ الرابط';

  @override
  String get collaborationRoleAdministrator => 'مسؤول';

  @override
  String get collaborationRoleMember => 'عضو';

  @override
  String get collaborationRoleObserver => 'مراقب';

  @override
  String get collaborationForbidden => 'ليس لديك إذن للقيام بذلك';

  @override
  String get collaborationSignedOut => 'سجّل الدخول لاستخدام المشاريع المشتركة';

  @override
  String get collaborationUnavailable => 'المشاريع المشتركة غير متاحة الآن';

  @override
  String get collaborationError => 'حدث خطأ ما. حاول مرة أخرى';

  @override
  String get collaborationSyncPending => 'أكمل مزامنة هذا المشروع قبل مشاركته';

  @override
  String get collaborationMemberFallback => 'عضو';

  @override
  String get collaborationInboxTitle => 'المشاريع المشتركة والدعوات';

  @override
  String get collaborationInboxSubtitle =>
      'اقبل الدعوات وتابع نشاط المشاريع المشتركة';

  @override
  String get collaborationInvitations => 'الدعوات';

  @override
  String get collaborationNoInvitations => 'لا توجد دعوات معلّقة';

  @override
  String get collaborationAccept => 'قبول';

  @override
  String get collaborationNotifications => 'الإشعارات';

  @override
  String get collaborationMarkAllRead => 'تعليم الكل كمقروء';

  @override
  String get collaborationNoNotifications => 'لا توجد إشعارات';

  @override
  String get collaborationNotificationInvitation => 'دعوة إلى مشروع مشترك';

  @override
  String get collaborationNotificationDiscussion => 'تعليق جديد في مشروع مشترك';

  @override
  String get collaborationNotificationAssignment => 'تم إسناد مهمة إليك';

  @override
  String get collaborationNotificationGeneric => 'نشاط مشروع مشترك';

  @override
  String get collaborationInvitationAccepted => 'تم قبول الدعوة';

  @override
  String get collaborationAssignees => 'المكلّفون';

  @override
  String get collaborationEditAssignees => 'تعديل المكلّفين';

  @override
  String get collaborationNoAssignees => 'لا يوجد مكلّفون';

  @override
  String get collaborationComments => 'التعليقات';

  @override
  String get collaborationCommentHint => 'اكتب تعليقًا';

  @override
  String get collaborationCommentSend => 'إرسال';

  @override
  String get collaborationCommentDelete => 'حذف التعليق';

  @override
  String get collaborationSharedBadge => 'مشروع مشترك';

  @override
  String get collaborationJoinTitle => 'دعوة إلى مشروع';

  @override
  String get collaborationJoinDescription =>
      'تمت دعوتك للانضمام إلى مشروع مشترك. اقبل الدعوة لإضافته إلى مشاريعك.';

  @override
  String get collaborationJoinRole => 'دورك';

  @override
  String get collaborationJoinAccept => 'قبول الدعوة';

  @override
  String get collaborationJoinOpenProject => 'فتح المشروع';

  @override
  String get collaborationJoinInvalid => 'رابط الدعوة غير صالح';

  @override
  String get collaborationJoinUnavailable => 'هذه الدعوة لم تعد متاحة لحسابك';

  @override
  String get collaborationPublicNotice =>
      'عرض للقراءة فقط شاركه أحد أعضاء Pomodoist';

  @override
  String get collaborationPublicUnavailable =>
      'هذا الرابط المشترك لم يعد متاحاً';

  @override
  String get collaborationPublicEmpty => 'لم تتم مشاركة أي شيء بعد';

  @override
  String get collaborationPublicOpen => 'افتح Pomodoist';

  @override
  String get collaborationPublicTasks => 'المهام';

  @override
  String get projectInfoTitle => 'حول المشروع';

  @override
  String get projectInfoPersonal => 'مشروع شخصي';

  @override
  String get projectInfoYou => 'أنت';

  @override
  String get focusSessionDisplay => 'عرض الجلسات';

  @override
  String get focusSessionCompact => 'مضغوط';

  @override
  String get focusSessionIcons => 'أيقونات';

  @override
  String focusNextInterval(String phase, String duration) {
    return 'التالي: $phase · $duration';
  }

  @override
  String get bottomNavigationEditingTitle => 'تعديل الشريط السفلي';

  @override
  String get bottomNavigationEditingHelp =>
      'اسحب الأيقونات أدناه أو استخدم الأسهم. اضغط على أيقونة لاستبدالها.';

  @override
  String get bottomNavigationReplace => 'استبدال بـ';

  @override
  String get bottomNavigationEditHint => 'اضغط مطولاً لتخصيص الشريط السفلي.';

  @override
  String get settingsBottomNavigation => 'التنقل السفلي';

  @override
  String get settingsBottomNavigationDescription =>
      'اختر حتى خمسة أقسام وترتيبها ونمط التنقل. تُحفظ على هذا الجهاز.';

  @override
  String get settingsBottomNavigationSoft => 'تمييز ناعم';

  @override
  String get settingsBottomNavigationLabels => 'مع تسميات';

  @override
  String get settingsBottomNavigationPreview => 'معاينة';

  @override
  String get settingsBottomNavigationEmpty =>
      'الشريط السفلي مخفي. تظل جميع الأقسام وهذه الإعدادات متاحة من القائمة العلوية.';

  @override
  String settingsBottomNavigationCount(int count, int max) {
    return '$count من $max أقسام';
  }

  @override
  String get settingsBottomNavigationEarlier => 'نقل للأمام';

  @override
  String get settingsBottomNavigationLater => 'نقل للخلف';

  @override
  String get settingsBottomNavigationAdd => 'إضافة قسم';

  @override
  String get settingsBottomNavigationClear => 'إزالة الكل';

  @override
  String get settingsBottomNavigationDefaults => 'الإعدادات الافتراضية';

  @override
  String get settingsBottomNavigationLoadError =>
      'تعذر تحميل إعدادات التنقل. حاول مجددًا.';

  @override
  String get settingsBottomNavigationEdit => 'تخصيص';

  @override
  String get settingsBottomNavigationRemove => 'إزالة';

  @override
  String get editLabel => 'تعديل التسمية';

  @override
  String get labelNameTaken => 'يوجد تصنيف بهذا الاسم بالفعل';

  @override
  String get labelBulkAdd => 'إضافة إلى المهام';

  @override
  String get labelBulkRemove => 'إزالة من المهام';

  @override
  String get labelColor => 'لون التسمية';

  @override
  String get taskParentUnavailable => 'مهمة فرعية · المهمة الأصلية غير متاحة';

  @override
  String get taskExpandSubtasks => 'توسيع المهام الفرعية';

  @override
  String get taskCollapseSubtasks => 'طي المهام الفرعية';

  @override
  String taskAllSubtasksProgress(int completed, int total) {
    return 'جميع المهام المتفرعة: اكتمل $completed من $total';
  }

  @override
  String get taskOpenParent => 'فتح المهمة الأصلية';

  @override
  String get taskOpenFullBranch => 'فتح جميع المهام الفرعية';

  @override
  String taskParentPath(String path) {
    return 'جزء من: $path';
  }

  @override
  String get projectViewList => 'قائمة';

  @override
  String get projectViewMap => 'خريطة';

  @override
  String get projectShowCompleted => 'إظهار المكتملة';

  @override
  String get projectExpandBranch => 'توسيع الفرع';

  @override
  String get projectCollapseBranch => 'طي الفرع';

  @override
  String get projectPlaceInside => 'نقل إلى الداخل';

  @override
  String get projectPlaceBefore => 'نقل قبل';

  @override
  String get projectPlaceAfter => 'نقل بعد';

  @override
  String get projectCatalogSearch => 'البحث في المشاريع والمهام';

  @override
  String get settingsTaskBranchStyle => 'مظهر المهام الفرعية';

  @override
  String get settingsTaskBranchConnected => 'خطوط الربط';

  @override
  String get settingsTaskBranchGrouped => 'كتلة مجمّعة';

  @override
  String get onboardingTasksTitle => 'قائمتك. إيقاعك.';

  @override
  String get onboardingTasksSubtitle => 'اختر مظهر المهام والمسافة بينها.';

  @override
  String get onboardingThemeTitle => 'ما لون يومك؟';

  @override
  String get onboardingThemeSubtitle => 'اختر مجموعة ألوان تستمتع بالعمل بها.';

  @override
  String get onboardingModernDescription => 'عناوين بارزة';

  @override
  String get onboardingClassicDescription => 'قائمة هادئة';

  @override
  String get onboardingAppearanceHint =>
      'يمكنك تغيير كل ذلك لاحقًا في الإعدادات.';

  @override
  String get onboardingClassicThemeDescription => 'اللمسة الحمراء المألوفة';

  @override
  String get onboardingOceanDescription => 'أزرق بارد';

  @override
  String get onboardingForestDescription => 'أخضر هادئ';

  @override
  String get onboardingSepiaDescription => 'ورق دافئ';

  @override
  String get onboardingGraphiteDescription => 'الأساسيات فقط';

  @override
  String get onboardingThemeHint =>
      'يمكنك إنشاء ألوانك وخلفيتك الخاصة لاحقًا في الإعدادات.';

  @override
  String get onboardingPreviewSubtask => 'دوّن أفكارك الأولى';

  @override
  String get learningTourInvitationTitle => 'هل تريد جولة سريعة في Pomodoist؟';

  @override
  String get learningTourInvitationBody =>
      'تعرّف على إضافة المهام واستخدام التركيز وتنظيم المشاريع في نحو دقيقة.';

  @override
  String get learningTourStart => 'ابدأ';

  @override
  String get learningTourLater => 'لاحقًا';

  @override
  String get learningTourClose => 'إغلاق الجولة';

  @override
  String get learningTourSettings => 'جولة في التطبيق';

  @override
  String get learningTourAddTask =>
      'اضغط على إضافة مهمة لترى من أين تبدأ المهام الجديدة. لا يلزم حفظ مهمة تجريبية.';

  @override
  String get learningTourFocusNavigation =>
      'افتح التركيز لترى أين تبدأ جلسة العمل.';

  @override
  String get learningTourFocusReady =>
      'اختر مهمة واعمل على فترات. لا يلزم تشغيل المؤقت الآن.';

  @override
  String get learningTourProjectsNavigation =>
      'افتح المشاريع لترى مكان جمع المهام المرتبطة.';

  @override
  String get learningTourProjectsReady => 'تجمع المشاريع مهام الهدف الواحد.';

  @override
  String get learningTourSkipStep => 'تخطي الخطوة';

  @override
  String get learningTourOpenAddTask => 'فتح إضافة مهمة';

  @override
  String get learningTourOpenFocus => 'فتح التركيز';

  @override
  String get learningTourOpenProjects => 'فتح المشاريع';

  @override
  String get filesTitle => 'الملفات';

  @override
  String get filesAdd => 'إضافة ملف';

  @override
  String get filesEmpty => 'لا توجد ملفات بعد';

  @override
  String get filesSearch => 'البحث في الملفات';

  @override
  String get filesList => 'قائمة';

  @override
  String get filesGallery => 'معرض';

  @override
  String get filesAllTogether => 'الكل معًا';

  @override
  String get filesByTask => 'حسب المهام';

  @override
  String get filesProjectGroup => 'ملفات المشروع';

  @override
  String get filesAllTypes => 'كل الأنواع';

  @override
  String get filesImages => 'صور';

  @override
  String get filesDocuments => 'مستندات';

  @override
  String get filesOther => 'ملفات أخرى';

  @override
  String get filesDownload => 'تنزيل';

  @override
  String get filesDelete => 'حذف الملف';

  @override
  String get filesDeleteConfirm => 'هل تريد حذف هذا الملف نهائيًا؟';

  @override
  String get filesUploadFailed => 'فشل الرفع. حاول مرة أخرى.';

  @override
  String get filesRetry => 'إعادة المحاولة';

  @override
  String get filesProRequired => 'يتطلب رفع الملفات اشتراك Pro.';

  @override
  String get filesReadOnly => 'لديك صلاحية القراءة فقط.';

  @override
  String get filesUnavailable =>
      'تخزين الملفات غير متاح. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get filesSignIn => 'سجّل الدخول للوصول إلى الملفات.';

  @override
  String get filesTooLarge => 'يجب ألا يتجاوز حجم الملف 20 ميغابايت.';

  @override
  String get filesQuotaExceeded => 'لقد بلغت الحد المسموح لرفع الملفات.';

  @override
  String get filesDeleteProjectWarning =>
      'سيتم حذف الملفات المرفقة مباشرة بهذا المشروع نهائيًا.';

  @override
  String get filesUpload => 'جارٍ الرفع';

  @override
  String get filesFinish => 'جارٍ إنهاء الرفع';

  @override
  String get filesLoadError => 'تعذر تحميل الملفات.';

  @override
  String get filesPreview => 'معاينة';

  @override
  String get settingsTaskCard => 'بطاقة المهمة';

  @override
  String get settingsTaskCardTabs => 'علامات التبويب';

  @override
  String get settingsTaskCardDescriptionFirst => 'الوصف أولًا';

  @override
  String get taskDetailsTab => 'التفاصيل';

  @override
  String get taskDiscussionTab => 'النقاش';

  @override
  String get taskProperties => 'الخصائص';

  @override
  String get filesGrouping => 'التجميع';

  @override
  String get taskDescriptionHint => 'إضافة وصف';

  @override
  String get projectMapExpand => 'توسيع الخريطة إلى ملء الشاشة';

  @override
  String get projectMapCollapse => 'الخروج من خريطة ملء الشاشة';

  @override
  String get navHabits => 'العادات';

  @override
  String get habitsSubtitle => 'خطوات صغيرة كل يوم';

  @override
  String get habitHistory => 'آخر 5 أيام';

  @override
  String get habitNotScheduled => 'غير مجدول';

  @override
  String get habitsCompletedLabel => 'العادات المكتملة';

  @override
  String get habitNew => 'عادة جديدة';

  @override
  String get habitEdit => 'تعديل العادة';

  @override
  String get habitsActive => 'نشطة';

  @override
  String get habitsFinished => 'منتهية';

  @override
  String get habitsEmpty => 'أضف عادتك الأولى.';

  @override
  String get habitsFinishedEmpty => 'لا توجد عادات منتهية بعد.';

  @override
  String get habitsFuture => 'الأيام القادمة للعرض فقط.';

  @override
  String get habitName => 'اسم العادة';

  @override
  String get habitDaily => 'كل يوم';

  @override
  String get habitWeekdays => 'أيام الأسبوع المحددة';

  @override
  String get habitFrequency => 'الجدول';

  @override
  String get habitTarget => 'مرات في اليوم';

  @override
  String get habitStart => 'تاريخ البدء';

  @override
  String get habitEnd => 'تاريخ الانتهاء';

  @override
  String get habitForever => 'بلا نهاية';

  @override
  String get habitCustom => 'اختيار تاريخ';

  @override
  String get habitProject => 'المشروع';

  @override
  String get habitNoProject => 'بلا مشروع';

  @override
  String get habitReminder => 'تذكير';

  @override
  String get habitReminderTime => 'وقت التذكير';

  @override
  String get habitReminderDenied =>
      'الإشعارات معطلة. اسمح بها في إعدادات النظام.';

  @override
  String get habitReminderUnavailable =>
      'تذكيرات الخلفية غير متاحة على هذه المنصة.';

  @override
  String get habitReminderFailed => 'تعذر تحديث التذكيرات. حاول مجددًا.';

  @override
  String get habitDeleteConfirm => 'هل تريد حذف هذه العادة وسجلها؟';

  @override
  String get habitLoadError => 'تعذر تحميل العادات.';

  @override
  String get habitSaveError => 'تعذر الحفظ. تحقق من الحقول وحاول مجددًا.';

  @override
  String get habitAddCheckIn => 'إضافة إتمام واحد';

  @override
  String get habitUndoCheckIn => 'التراجع عن آخر إتمام';

  @override
  String get habitPreviousWeek => 'الأسبوع السابق';

  @override
  String get habitNextWeek => 'الأسبوع التالي';

  @override
  String get notificationHabitChannel => 'العادات';

  @override
  String get notificationHabitDescription => 'تذكيرات للعادات غير المكتملة';

  @override
  String get notificationHabitTitle => 'حان وقت عادتك';

  @override
  String habitsSummary(int completed, int planned) {
    return 'تم إتمام $completed من $planned عادات';
  }

  @override
  String habitDurationDays(int days) {
    return '$days أيام';
  }

  @override
  String get settingsAppearancePreview => 'معاينة';

  @override
  String get settingsPreviewProject => 'شخصي';

  @override
  String get settingsPreviewLongTask => 'إعداد المواد والتخطيط للخطوات التالية';

  @override
  String get settingsPreviewCompletedTask => 'مراجعة الملاحظات';

  @override
  String get habitsRemaining => 'المتبقية';

  @override
  String get habitsDone => 'المكتملة';

  @override
  String get habitsPlanned => 'المخططة';

  @override
  String get habitDayPeriod => 'فترة اليوم';

  @override
  String get habitPeriodAutomatic => 'تلقائي';

  @override
  String get habitPeriodAnytime => 'على مدار اليوم';

  @override
  String get habitPeriodNight => 'الليل';

  @override
  String get habitPeriodMultipleReason =>
      'يتضمن الهدف عدة تكرارات على مدار اليوم.';

  @override
  String get habitPeriodNoTimeReason => 'لم يتم تحديد وقت للتذكير.';

  @override
  String get habitPeriodReminderReason => 'حسب وقت التذكير.';

  @override
  String habitPeriodExplanation(String period, String reason) {
    return '$period: $reason';
  }

  @override
  String get habitPeriodCustom => 'حسب أوقات اليوم';

  @override
  String get habitPeriodTargetsHint =>
      'اختر وقتًا أو أكثر من اليوم وحدد هدفًا لكل وقت. الإجمالي اليومي: 1–99.';

  @override
  String get accountAvatar => 'الصورة الرمزية';

  @override
  String get accountChangeAvatar => 'تغيير الصورة الرمزية';

  @override
  String get accountAvatarInput => 'أدخل رمزًا تعبيريًا أو الصقه';

  @override
  String get accountAvatarHint =>
      'اختر رمزًا تعبيريًا أدناه أو الصقه من لوحة المفاتيح.';

  @override
  String get accountAvatarInvalid => 'أدخل رمزًا تعبيريًا واحدًا.';

  @override
  String get accountAvatarSaveError =>
      'تعذر حفظ الصورة الرمزية. حاول مرة أخرى.';

  @override
  String get accountAvatarReset => 'إعادة تعيين الصورة الرمزية';

  @override
  String get accountAvatarSkinTone => 'لون البشرة';

  @override
  String get accountAvatarSmileys => 'الوجوه والأشخاص';

  @override
  String get accountAvatarAnimals => 'الحيوانات والطبيعة';

  @override
  String get accountAvatarFood => 'الطعام والشراب';

  @override
  String get accountAvatarActivities => 'الأنشطة';

  @override
  String get accountAvatarTravel => 'السفر والأماكن';

  @override
  String get accountAvatarObjects => 'الأشياء';

  @override
  String get accountAvatarSymbols => 'الرموز';

  @override
  String get accountAvatarFlags => 'الأعلام';

  @override
  String get reportsPlanEstimates =>
      'تقديرات المهام المفتوحة المستحقة اليوم أو قبله';

  @override
  String get reportsDayInProgress => 'اليوم لم ينتهِ بعد';

  @override
  String get reportsFocusStats => 'إحصائيات التركيز';

  @override
  String get reportsYear => 'سنة';

  @override
  String get reportsDailyAverage => 'المتوسط اليومي';

  @override
  String get reportsWeekMap => 'خريطة الأسبوع';

  @override
  String get reportsHourHint => 'متوسط وقت التركيز حسب ساعة البدء';

  @override
  String get reportsTwoHourHint => 'متوسط وقت التركيز حسب وقت البدء لكل ساعتين';

  @override
  String get reportsPeak => 'الذروة';

  @override
  String get reportsHours => 'حسب الساعة';

  @override
  String get reportsDays => 'حسب اليوم';

  @override
  String get reportsWeeks => 'حسب الأسبوع';

  @override
  String get reportsMonths => 'حسب الشهر';

  @override
  String get reportsSessions => 'الجلسات';

  @override
  String get reportsFilterProject => 'تصفية حسب المشروع';

  @override
  String get reportsTimeByProject => 'كيف قضيت وقتك';

  @override
  String get reportsNoProject => 'بدون مشروع';

  @override
  String get reportsNoTask => 'بدون مهمة مرتبطة';

  @override
  String reportsUnavailableName(String name) {
    return '$name (غير متاح)';
  }

  @override
  String get reportsUnknownProject => 'مشروع غير متاح';

  @override
  String get reportsUnknownTask => 'مهمة غير متاحة';

  @override
  String get reportsNoProjectFocus =>
      'لا توجد جلسات تركيز مكتملة في هذه الفترة';

  @override
  String reportsProjectShare(String percent) {
    return '$percent٪ من وقت التركيز';
  }

  @override
  String get habitIcon => 'رمز العادة';

  @override
  String get habitIconEmoji => 'رموز تعبيرية';

  @override
  String get habitIconIcons => 'أيقونات';

  @override
  String get habitIconReset => 'إعادة تعيين الرمز';

  @override
  String habitIconOption(String icon) {
    String _temp0 = intl.Intl.selectLogic(icon, {
      'bookOpen': 'القراءة',
      'dumbbell': 'التمرين',
      'footprints': 'المشي',
      'glassWater': 'الماء',
      'moon': 'النوم',
      'sun': 'الشمس',
      'heart': 'الصحة',
      'brain': 'التعلم',
      'apple': 'التغذية',
      'coffee': 'القهوة',
      'music': 'الموسيقى',
      'pencil': 'الكتابة',
      'code': 'البرمجة',
      'leaf': 'الطبيعة',
      'target': 'الهدف',
      'bike': 'ركوب الدراجة',
      'other': 'رمز العادة',
    });
    return '$_temp0';
  }

  @override
  String get settingsSynchronization => 'المزامنة';

  @override
  String get settingsRestartSync => 'إعادة تشغيل المزامنة';

  @override
  String get settingsSyncRunning => 'جارٍ فحص البيانات ومزامنتها…';

  @override
  String get settingsSyncComplete => 'اكتملت المزامنة.';

  @override
  String get settingsSyncPending => 'بعض التغييرات تنتظر الإرسال أو الاستعادة.';

  @override
  String get settingsSyncFailed =>
      'لم تكتمل المزامنة. سنعيد المحاولة تلقائيًا.';

  @override
  String syncUnresolvedChanges(int rejected, int repair) {
    return 'مرفوضة: $rejected. بانتظار الاستعادة: $repair.';
  }

  @override
  String get externalCalendars => 'التقويمات الخارجية';

  @override
  String get externalCalendarHint =>
      'عرض الأحداث في التقويم للقراءة فقط على هذا الجهاز.';

  @override
  String get externalCalendarWeb =>
      'للقراءة فقط في علامة التبويب هذه. يجب أن يسمح الخادم بوصول المتصفح (CORS).';

  @override
  String get externalName => 'اسم التقويم';

  @override
  String get externalUsername => 'اسم المستخدم';

  @override
  String get externalPassword => 'كلمة مرور التطبيق';

  @override
  String get externalDeviceError =>
      'تحقق من الإذن والتقويمات المتاحة على Android.';

  @override
  String get externalReadError =>
      'تعذرت قراءة التقويم. تحقق من رابط HTTPS المباشر وبيانات الدخول والأذونات.';

  @override
  String get externalEvent => 'حدث بلا عنوان';

  @override
  String get outlookCalendarTitle => 'Outlook Calendar';

  @override
  String get calendarDisconnectedSubtitle => 'صل حساب لمزامنة المهام المجدولة.';

  @override
  String calendarFailed(String message) {
    return 'فشل Calendar: $message';
  }

  @override
  String get calendarAuthRequired =>
      'يلزم تفويض Calendar. سجل الدخول مرة أخرى ثم شغل مزامنة الآن.';

  @override
  String get calendarRateLimited =>
      'تم بلوغ حد طلبات Calendar. انتظر بضع دقائق قبل المزامنة مرة أخرى.';

  @override
  String get calendarSyncFailed =>
      'تعذرت مزامنة Calendar. حاول مرة أخرى لاحقًا.';

  @override
  String get calendarUnsupportedEvent =>
      'بعض الأحداث المرتبطة متكررة أو تم نقلها. صححها في التقويم لاستئناف المزامنة.';

  @override
  String get settingsFocusSoundTitle => 'أصوات التركيز';

  @override
  String get settingsFocusSoundSubtitle =>
      'اختر أصوات بدء فترة التركيز وإيقافها مؤقتًا واستئنافها وإكمالها.';

  @override
  String get settingsFocusSoundPreview => 'استماع';

  @override
  String get settingsFocusSoundPreviewError =>
      'تعذر تشغيل العينة. حاول مرة أخرى.';

  @override
  String get pomoTitle => 'رفيق بومو';

  @override
  String get pomoDescription => 'رفيق صغير لسطح المكتب.';

  @override
  String get pomoFocusOnly => 'أثناء التركيز فقط';

  @override
  String get pomoQuiet => 'الوضع الهادئ';

  @override
  String get pomoQuietDescription =>
      'ردود فعل ثابتة دون رسوم متحركة في الخلفية.';

  @override
  String get pomoReduceMotion => 'تقليل حركة بومو';

  @override
  String get pomoShow => 'إظهار بومو';

  @override
  String get pomoOpenApp => 'فتح التطبيق';

  @override
  String get pomoHide => 'إخفاء بومو';

  @override
  String get pomoResetPosition => 'إعادة تعيين الموضع';

  @override
  String get pomoInteract => 'بومو: تفاعل وتبديل أدوات التحكم. اسحب للتحريك.';

  @override
  String get pomoQuickAdd => 'إضافة مهمة';

  @override
  String get pomoError =>
      'تعذر على بومو إكمال هذا الإجراء. حاول إظهاره مجددًا من الإعدادات.';

  @override
  String get pomoShowTimer => 'إظهار المؤقت';

  @override
  String get pomoSettings => 'إعدادات Pomo';

  @override
  String get pomoSize => 'الحجم';

  @override
  String get pomoSizeDecrease => 'تصغير Pomo';

  @override
  String get pomoSizeIncrease => 'تكبير Pomo';

  @override
  String get pomoSizeReset => 'إعادة إلى 100%';

  @override
  String pomoSizeEffective(int percent) {
    return 'يُعرض بحجم $percent% ليلائم هذه الشاشة';
  }

  @override
  String get appIconTitle => 'أيقونة التطبيق';

  @override
  String get appIconPomo => 'بومو';

  @override
  String get appIconClassic => 'الكلاسيكية';

  @override
  String get appIconError => 'تعذر تطبيق الأيقونة أو حفظها. حاول مرة أخرى.';

  @override
  String get appIconMacosHint =>
      'يغيّر أيقونة Dock أثناء تشغيل Pomodoist. يستخدم Finder أيقونة بومو.';

  @override
  String get appIconDesktopHint =>
      'يغيّر أيقونة التطبيق واختصارات Pomodoist. قد تتحدث النسخ المثبتة لاحقًا.';

  @override
  String get appIconWebHint =>
      'يغيّر أيقونة علامة التبويب. يدير المتصفح أيقونات تطبيقات الويب المثبتة.';

  @override
  String get quickAddFocusEstimate => 'تقدير جلسات بومودورو';

  @override
  String quickAddEstimatedPomodoros(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جلسة بومودورو',
      many: '$count جلسة بومودورو',
      few: '$count جلسات بومودورو',
      two: 'جلستا بومودورو',
      one: 'جلسة بومودورو واحدة',
      zero: 'لا جلسات بومودورو',
    );
    return '$_temp0';
  }

  @override
  String get quickAddDecreaseEstimate => 'تقليل التقدير';

  @override
  String get quickAddIncreaseEstimate => 'زيادة التقدير';

  @override
  String get quickAddEstimateRange => 'أدخل عددًا صحيحًا من 1 إلى 999.';

  @override
  String quickAddEstimateFocusTime(
    String count,
    String workMinutes,
    String totalMinutes,
  ) {
    return '$count × $workMinutes دقيقة = $totalMinutes دقيقة تركيز';
  }

  @override
  String get quickAddEstimateAutomatic => 'حسب مدة المهمة';

  @override
  String get quickAddClearEstimate => 'مسح التقدير';

  @override
  String get pomoLinuxChecking => 'جارٍ التحقق من بيئة سطح المكتب…';

  @override
  String pomoLinuxUnavailable(String environment) {
    return 'Pomo غير متاح بعد في بيئة سطح المكتب لديك: $environment. راسل support@pomodoist.com وأرفق تفاصيل بيئتك.';
  }

  @override
  String get pomoLinuxWrite => 'كتابة رسالة';

  @override
  String get pomoLinuxCopyDetails => 'نسخ تفاصيل البيئة';

  @override
  String get pomoLinuxCopied => 'تم نسخ تفاصيل البيئة.';

  @override
  String get pomoLinuxMailError =>
      'تعذر فتح تطبيق البريد. انسخ تفاصيل البيئة وأرسلها إلى support@pomodoist.com.';

  @override
  String get pomoLinuxDisplayMode => 'شاشة Pomo';

  @override
  String get pomoLinuxFollowUser => 'اتباع شاشتي';

  @override
  String get pomoLinuxPinned => 'اختيار شاشة';

  @override
  String get pomoLinuxMonitor => 'الشاشة';

  @override
  String get pomoLinuxSelectMonitor => 'اختر شاشة';

  @override
  String pomoLinuxMonitorUnavailable(String monitor) {
    return '$monitor (غير متصلة)';
  }

  @override
  String get pomoLinuxCrossDisplayDrag => 'السماح بالسحب بين الشاشات';

  @override
  String get pomoLinuxCrossDisplayDragDescription =>
      'اسحب Pomo إلى شاشة أخرى دون تغيير وضع العرض.';

  @override
  String get pomoLinuxCrossDisplayDragPinned =>
      'يبقى Pomo على الشاشة المختارة. يُحتفظ بتفضيل السحب للوضع التلقائي.';

  @override
  String get pomoLinuxWorkspaceFollow =>
      'في Sway، يتبع Pomo مساحة العمل النشطة.';

  @override
  String get pomoLinuxFollowUnavailable =>
      'المتابعة التلقائية غير متاحة في هذه البيئة. اختر شاشة لإبقاء Pomo عليها.';

  @override
  String get pomoLinuxUnknownEnvironment => 'بيئة سطح مكتب غير معروفة';

  @override
  String get pomoGnomeInstallDescription =>
      'يحتاج Pomo إلى إضافة GNOME Shell للظهور على سطح المكتب. ثبّت الإضافة المرفقة لحساب المستخدم الخاص بك.';

  @override
  String get pomoGnomeEnableDescription =>
      'فعّل إضافة Pomo في GNOME Shell. إذا كانت إضافات المستخدم معطّلة على مستوى النظام، ففعّلها أولاً في تطبيق الإضافات.';

  @override
  String get pomoGnomeReloginDescription =>
      'تم تثبيت الإضافة. سجّل الخروج ثم سجّل الدخول مجدداً ليحمّل GNOME Shell هذا الإصدار، ثم أعد التحقق.';

  @override
  String get pomoGnomeUpdateDescription =>
      'حدّث إضافة Pomo في GNOME Shell لاستخدام هذا الإصدار من Pomo.';

  @override
  String get pomoGnomeIncompatibleDescription =>
      'إضافة Pomo المرفقة لا تدعم هذا الإصدار من GNOME Shell.';

  @override
  String get pomoGnomeErrorDescription =>
      'تعذّر تشغيل إضافة Pomo في GNOME Shell. تحقّق من حالتها أو انسخ تفاصيل البيئة لإرسالها إلى الدعم.';

  @override
  String get pomoGnomePausedDescription =>
      'Pomo غير متاح مؤقتاً في GNOME Shell. سيظهر مجدداً عندما يصبح اتصال سطح المكتب جاهزاً.';

  @override
  String get pomoGnomeInstall => 'تثبيت الإضافة';

  @override
  String get pomoGnomeEnable => 'تفعيل الإضافة';

  @override
  String get pomoGnomeUpdate => 'تحديث الإضافة';

  @override
  String get pomoGnomeCheckAgain => 'التحقق مجدداً';

  @override
  String get pomoGnomeXWaylandDescription =>
      'XWayland غير متاح في جلسة GNOME هذه. يحتاج Pomo إلى XWayland وإضافة Shell معاً. فعّل XWayland وأعد تشغيل Pomodoist، ثم أعد التحقق.';

  @override
  String get pomoGnomeUserExtensionsDisabledDescription =>
      'إضافات مستخدم GNOME معطّلة في هذه الجلسة. افتح تطبيق الإضافات وفعّل إضافات المستخدم، ثم أعد التحقق. لن يغيّر Pomodoist إعداد النظام هذا.';

  @override
  String get settingsSyncRecoveryTitle => 'استعادة البيانات المحلية';

  @override
  String settingsSyncRecoveryBody(int count, String account) {
    return 'عُثر على $count من السجلات الشخصية في أرشيف محلي قديم. أكّد أن هذه البيانات تخص الحساب $account قبل دمجها معه. ستُحفظ التغييرات الأحدث في السحابة وعمليات الحذف المؤكدة، وسيبقى الأرشيف نسخة احتياطية.';
  }

  @override
  String get settingsSyncRecoveryConfirm => 'استعادة بياناتي';

  @override
  String get settingsSyncRecoveryFailed =>
      'لم تكتمل استعادة البيانات المحلية. تم الاحتفاظ بالأرشيف. حاول إعادة تشغيل المزامنة.';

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
      'يُطبّق الملف المحدد على جلسة Focus التالية. يمكن تعديل الفئات والاستثناءات في أي وقت.';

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
  String get distractionAutomatic => 'الفئات التلقائية';

  @override
  String get distractionAutomaticDescription =>
      'يحدد البحث الفئة. للاختيار اليدوي الأولوية.';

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
  String get blockingTitle => 'الحظر';

  @override
  String get blockingDescription =>
      'اختر ملفًا لحظر المواقع والتطبيقات أثناء التركيز.';

  @override
  String blockingRhythm(int work, int short, int long, int count) {
    return 'تركيز $work د · استراحة $short د · استراحة طويلة $long د بعد $count فترات';
  }

  @override
  String blockingSharedPresets(String presets) {
    return 'تسري القواعد على $presets';
  }

  @override
  String get blockingProfileMissing =>
      'الملف المحدد غير متاح. أعد تحميله أو اختر ملفًا آخر.';

  @override
  String get blockingWhatToClose => 'حظر';

  @override
  String get blockingWhatToKeep => 'Always allow';

  @override
  String get blockingBehavior => 'متى يتم الحظر';

  @override
  String blockingProfileName(String name) {
    return 'ملف «$name»';
  }

  @override
  String get blockingChooseProfile => 'اختيار ملف';

  @override
  String get blockingCategories => 'الفئات';

  @override
  String get blockingSites => 'المواقع والتطبيقات';

  @override
  String get blockingRuleRemoved => 'تم حذف القاعدة';

  @override
  String get blockingOnDevice => 'الحظر على هذا الجهاز';

  @override
  String get blockingMobile =>
      'يمكنك هنا تعديل الملفات للكمبيوتر. لا تُحظر المواقع والتطبيقات على هذا الجهاز.';

  @override
  String get blockingApps => 'التطبيقات';

  @override
  String get blockingEnabled => 'مفعّلة';

  @override
  String get blockingDisabled => 'معطّلة';

  @override
  String get blockingDevices => 'هذا الكمبيوتر وChrome';

  @override
  String get blockingDeviceDetails => 'الأجهزة والخصوصية';

  @override
  String get blockingSaving => 'جارٍ الحفظ…';

  @override
  String get blockingCurrentFocus => 'إلى جلسة Focus الحالية';

  @override
  String get blockingReady => 'جاهز للبدء';

  @override
  String get shortcutHintsTitle => 'تلميحات لوحة المفاتيح';

  @override
  String get shortcutHintsNavigation => 'التنقل';

  @override
  String shortcutHintsHeld(String key) {
    return '$key مضغوط · اتركه للإخفاء';
  }

  @override
  String shortcutHintsRelease(String key) {
    return 'اترك $key أولاً لاستخدام هذه المفاتيح';
  }

  @override
  String get shortcutHintsSwitchFocusView => 'تبديل عرض التركيز';

  @override
  String get shortcutHintsNavigate => 'التنقل';

  @override
  String get shortcutHintsAcceptSuggestion => 'قبول الاقتراح';

  @override
  String get blockingShowAllPresets => 'إظهار الكل';

  @override
  String get blockingCollapsePresets => 'طي القائمة';

  @override
  String get taskNew => 'مهمة جديدة';

  @override
  String get taskCreateAction => 'إنشاء مهمة';

  @override
  String get taskDescription => 'الوصف';

  @override
  String get taskExpandEditor => 'توسيع المحرر';

  @override
  String get taskCollapseEditor => 'طي المحرر';

  @override
  String get taskVisibleToYou => 'مرئية لك فقط';

  @override
  String get taskVisibleToTeam => 'مرئية لأعضاء الفريق';

  @override
  String get taskCreatedFilesPending =>
      'تم إنشاء المهمة. أعد رفع الملفات المتبقية أو أزلها من القائمة للإنهاء.';

  @override
  String get taskFormatBold => 'عريض (Markdown)';

  @override
  String get taskFormatItalic => 'مائل (Markdown)';

  @override
  String get taskFormatList => 'قائمة نقطية';

  @override
  String get taskFormatLink => 'رابط (Markdown)';

  @override
  String get settingsShortcutsTogglePomo => 'تفعيل / تعطيل Pomo';

  @override
  String get settingsMenuBarTimerTitle => 'مؤقت شريط القوائم';

  @override
  String get settingsMenuBarTimerClassic => 'القديم';

  @override
  String get settingsMenuBarTimerModern => 'الجديد';

  @override
  String get settingsMenuBarTimerError =>
      'تعذر تحديث مؤقت شريط القوائم. يرجى المحاولة مرة أخرى.';

  @override
  String get quickAddEnterEstimate => 'إدخال عدد';

  @override
  String quickAddEstimateTotalTime(String minutes) {
    return '$minutes دقيقة تركيز';
  }

  @override
  String quickAddEstimateInterval(String minutes) {
    return '$minutes دقيقة لكل جلسة';
  }

  @override
  String get habitCheckIn => 'تسجيل الإنجاز';

  @override
  String get habitWeekHistory => 'هذا الأسبوع';

  @override
  String habitProgressOn(String date) {
    return 'التقدم في $date';
  }

  @override
  String get habitsDayRhythm => 'إيقاع اليوم';

  @override
  String get habitsProgressCircle => 'دائرة التقدم';

  @override
  String get habitsPresentationError => 'تعذر حفظ طريقة العرض.';

  @override
  String get habitsRemainingToday => 'المتبقي اليوم';

  @override
  String get habitsCompletedToday => 'المكتمل اليوم';

  @override
  String habitsRemainingOn(String date) {
    return 'المتبقي في $date';
  }

  @override
  String habitsCompletedOn(String date) {
    return 'المكتمل في $date';
  }

  @override
  String get habitsProgressCaption => 'عادات مكتملة';

  @override
  String get priorityUrgent => 'عاجلة';

  @override
  String get priorityHigh => 'عالية';

  @override
  String get priorityNormal => 'عادية';

  @override
  String get priorityLow => 'منخفضة';

  @override
  String get pickerDateAndTime => 'التاريخ والوقت';

  @override
  String get pickerInOneWeek => 'بعد أسبوع';

  @override
  String get pickerEnterTime => 'إدخال الوقت';

  @override
  String get pickerTimeWheels => 'عجلات الوقت';

  @override
  String pickerMinuteOffset(String offset) {
    return '$offset دقيقة';
  }

  @override
  String get pickerIncrease => 'زيادة';

  @override
  String get pickerDecrease => 'تقليل';

  @override
  String get taskStatusBlocked => 'محظورة';

  @override
  String get taskStatusUrgent => 'عاجلة';

  @override
  String get blockingControls => 'التبعيات والاستعجال';

  @override
  String get blockingUrgent => 'عاجلة بالنسبة لي';

  @override
  String get blockingRepeat => 'إبقاء التكرارات القادمة عاجلة';

  @override
  String get blockingCascade => 'ترتيب الأولويات';

  @override
  String get blockingSearch => 'البحث عن مهمة مسبقة';

  @override
  String get blockingDependency => 'بانتظار المهام المسبقة';

  @override
  String get blockingPriority => 'المهام ذات الأولوية الأعلى أولاً';

  @override
  String get blockingUrgentReason => 'المهمة العاجلة أولاً';

  @override
  String get blockingUnavailable =>
      'هذا الإجراء غير متاح. حدّث البيانات وحاول مرة أخرى.';

  @override
  String get blockingDeleteWarning =>
      'حذف هذه المهمة يلغي حظر المهام التي تعتمد عليها.';

  @override
  String get blockingNoMatches => 'لا توجد مهام مسبقة متاحة';

  @override
  String get blockingSyncConflictDetails =>
      'رفض الخادم إكمال المهمة لأنها كانت محظورة. تمت استعادة حالتها مع الاحتفاظ بوقت التركيز المتراكم.';

  @override
  String get blockingSyncConflict => 'تعارض في المزامنة';

  @override
  String get focusDuration => 'المدة';

  @override
  String focusPlannedDuration(String duration) {
    return 'المخطط · $duration';
  }

  @override
  String get focusShortenDuration => '−٥ د';

  @override
  String get focusExtendDuration => '+٥ د';

  @override
  String get focusFinish => 'إنهاء';

  @override
  String get customAnalysisTitle => 'نموذج تحليل المهام';

  @override
  String get customAnalysisSubtitle =>
      'اختر النموذج الذي يحوّل النص المُفرّغ إلى مسودات مهام. يمكنك أيضًا أن تطلب من وكيل MCP متصل إعداد نموذجك على هذا الجهاز.';

  @override
  String get customDefault => 'الافتراضي · Pomodoist';

  @override
  String get customEndpoint => 'واجهة API أو خادم خاص';

  @override
  String get customBaseUrl => 'العنوان الأساسي لواجهة API المتوافقة مع OpenAI';

  @override
  String get customInvalidUrl =>
      'استخدم HTTPS، أو HTTP مع localhost. لا تُدرج بيانات الدخول أو معلمات الاستعلام أو الجزء المُعرّف بعلامة #.';

  @override
  String get customLocalhost =>
      'على الهاتف، يشير localhost إلى الهاتف نفسه. للاتصال بحاسوب على شبكتك، أدخل عنوان HTTPS الخاص به.';

  @override
  String get customNormalModel => 'معرّف النموذج العادي';

  @override
  String get customRequiredModel => 'أدخل معرّف النموذج.';

  @override
  String get customSmartModel => 'معرّف النموذج الذكي (اختياري)';

  @override
  String get customSmartFallback =>
      'اترك هذا الحقل فارغًا لاستخدام النموذج العادي في الوضع الذكي.';

  @override
  String get customApiKey => 'مفتاح API (اختياري)';

  @override
  String get customRemoveKey => 'إزالة المفتاح المحفوظ';

  @override
  String get customBrowserKey =>
      'يُحفظ المفتاح في ذاكرة علامة التبويب هذه. أدخله مجددًا بعد إعادة التحميل.';

  @override
  String get customTest => 'اختبار الاتصال';

  @override
  String get customTestOk => 'تم استلام مهمة الاختبار';

  @override
  String get customSaved => 'تم حفظ الإعدادات';

  @override
  String get customAccessInfo =>
      'متاح خلال مدة الاشتراك الشهري المدفوعة، أو بشكل دائم بعد شراء اشتراك سنوي أو ترخيص مدى الحياة.';

  @override
  String get customDenied => 'رُفض الوصول. تحقّق من المفتاح ومعرّف النموذج.';

  @override
  String get customRateLimit => 'تم بلوغ حد الطلبات لدى المزوّد.';

  @override
  String get customProviderError =>
      'أرجع المزوّد خطأ. تحقّق من العنوان ومعرّف النموذج.';

  @override
  String get customBrowserNetwork =>
      'تعذّر الاتصال. تحقّق من العنوان وأذونات المتصفح وإعدادات CORS على الخادم.';

  @override
  String get customNetwork => 'تعذّر الاتصال بالخادم.';

  @override
  String get customTimeout => 'انتهت مهلة الطلب.';

  @override
  String get customInvalidResponse =>
      'تعذّرت قراءة المهمة التي أرجعها النموذج.';

  @override
  String customRouteLocal(String host) {
    return 'يبقى التسجيل على هذا الجهاز. يُرسَل النص إلى $host لإنشاء المهام.';
  }

  @override
  String customRouteCloud(String host) {
    return 'يرسل Pomodoist التسجيل إلى OpenRouter لتفريغه، ثم يُرسَل النص إلى $host لإنشاء المهام.';
  }

  @override
  String customRouteApple(String host) {
    return 'تعالج خدمة التعرف على الكلام من Apple التسجيل. يُرسَل النص إلى $host لإنشاء المهام.';
  }

  @override
  String get customUseText => 'استخدام النص كمهمة';

  @override
  String get customAnalysisFailed => 'تعذّر على نموذجك تحويل النص إلى مهام.';

  @override
  String get customAccessExpired => 'الوصول إلى نموذجك الخاص غير متاح.';

  @override
  String get customSetupRequired =>
      'للمتابعة، اربط نموذجك في إعدادات الإدخال الصوتي.';

  @override
  String get focusBlockDistractingSites => 'حظر المواقع المشتتة';

  @override
  String get focusWebsiteSettings => 'إعدادات المواقع';

  @override
  String get focusWebsiteConnectBrowser => 'ربط المتصفح';

  @override
  String get focusWebsiteBrowserRequired => 'اربط متصفحًا لتطبيق حظر المواقع.';

  @override
  String get focusWebsiteStrictLocked =>
      'أنه جلسة التركيز الصارم لإيقاف حظر المواقع.';

  @override
  String get focusWebsiteLocalDescription =>
      'اختر المواقع التي تريد حظرها أثناء التركيز. تبقى القائمة على هذا الكمبيوتر وتعمل دون حساب.';

  @override
  String get focusWebsiteDomainInstructions =>
      'أدخل نطاقًا واحدًا لكل سطر. يشمل الحظر النطاقات الفرعية.';

  @override
  String get focusWebsiteInvalidDomain => 'أدخل عنوان موقع صالحًا في كل سطر.';

  @override
  String get focusWebsiteSaveError => 'تعذّر حفظ إعدادات المواقع. حاول مجددًا.';

  @override
  String get focusWebsiteSetupError => 'تعذّر فتح إعداد المتصفح. حاول مجددًا.';

  @override
  String get focusWebsiteSafariSettings => 'فتح إعدادات Safari';

  @override
  String focusWebsiteApplied(String browser) {
    return 'الحظر مفعّل في $browser';
  }

  @override
  String focusWebsiteConnected(String browser) {
    return '$browser متصل';
  }

  @override
  String get focusBlockingTitle => 'الحظر';

  @override
  String get focusBlockingSites => 'المواقع';

  @override
  String get focusBlockingNoAccess => 'لا يوجد إذن';

  @override
  String get focusBlockingAllow => 'السماح';

  @override
  String get focusBlockDistractingApps => 'حظر التطبيقات المشتتة';

  @override
  String get focusChooseBlockedApps => 'اختيار التطبيقات';

  @override
  String get focusBlockedAppsDescription =>
      'يغطي Pomodoist التطبيقات المحددة أثناء حماية Focus للعمل.';

  @override
  String get focusNoInstalledApps => 'لم يتم العثور على تطبيقات قابلة للتشغيل.';

  @override
  String get focusAndroidSaveError => 'تعذّر حفظ حظر التطبيقات. حاول مرة أخرى.';

  @override
  String get focusAccessibilityRequired =>
      'اسمح بالوصول إلى إمكانية الوصول ليتمكن Pomodoist من تغطية التطبيقات والمواقع المحظورة.';

  @override
  String get focusAccessibilityEnable => 'السماح بالوصول';

  @override
  String get focusAccessibilityReady =>
      'حظر التطبيقات والمواقع مفعّل على هذا الجهاز.';

  @override
  String get focusAccessibilityError =>
      'تعذّر فتح إعدادات إمكانية الوصول. حاول مرة أخرى.';
}
