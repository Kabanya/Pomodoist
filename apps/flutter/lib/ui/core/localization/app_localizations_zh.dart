// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get localModelFound => '此电脑上的模型';

  @override
  String get localModelPick => '选择 GGUF 文件…';

  @override
  String get localModelRefresh => '刷新列表';

  @override
  String get localModelFolder => '允许访问文件夹…';

  @override
  String get localModelFile => '本地文件';

  @override
  String get localModelRemove => '从列表中移除';

  @override
  String get localModelApple => 'Apple 听写';

  @override
  String get localModelChecking => '正在检查模型…';

  @override
  String get localModelInvalid => '请选择兼容的 GGUF 语音识别模型。';

  @override
  String get localModelUnavailable => '模型不可用。请在设置中重新选择文件。';

  @override
  String get localModelEngineError => '本地语音识别失败。请重试。';

  @override
  String get localModelActivate => '选择内置语音识别以使用此模型。';

  @override
  String get whisperDefault => '默认（Tiny）';

  @override
  String get whisperFast => '快速';

  @override
  String get whisperBalanced => '兼顾速度与准确度';

  @override
  String get whisperAccuracy => '更高准确度';

  @override
  String get whisperReady => '可以录音';

  @override
  String get whisperNeedsDownload => '需要下载';

  @override
  String whisperDownloadTitle(String model) {
    return '下载 $model？';
  }

  @override
  String whisperDownloadBody(int size) {
    return '设备端语音识别需要下载 $size MB。下载后即可离线听写。';
  }

  @override
  String whisperDownloadButton(int size) {
    return '下载 $size MB';
  }

  @override
  String get whisperNotNow => '暂时不用';

  @override
  String whisperSize(int size) {
    return '$size MB';
  }

  @override
  String get voiceRecorderTitle => '语音输入';

  @override
  String get voiceRecorderTap => '轻点录音';

  @override
  String voiceRecorderStep(int step) {
    return '第 $step 步，共 3 步';
  }

  @override
  String get voiceRecorderStop => '停止录音';

  @override
  String get voiceRecorderActive => '正在录音';

  @override
  String get voiceReviewTitle => '检查任务';

  @override
  String voiceReviewCount(int count) {
    return '按口述顺序排列的 $count 项任务';
  }

  @override
  String voiceReviewAdd(int count) {
    return '添加 $count 项任务';
  }

  @override
  String get voiceReviewDate => '日期';

  @override
  String get voiceReviewNote => '备注';

  @override
  String get settingsTimeFormatTitle => '时间格式';

  @override
  String get settingsWeekStartTitle => '每周起始日';

  @override
  String get settingsDateFormatTitle => '日期格式';

  @override
  String get settingsDateFormatSubtitle => '自动格式遵循应用语言。';

  @override
  String get settingsDateFormatAutomatic => '自动';

  @override
  String get settingsDateFormatDayMonthYear => '日.月.年';

  @override
  String get settingsDateFormatMonthDayYear => '月/日/年';

  @override
  String get settingsDateFormatYearMonthDay => '年-月-日';

  @override
  String get settingsDateFormatLong => '文字月份';

  @override
  String get settingsSectionGeneral => '通用';

  @override
  String get settingsSectionAppearance => '外观';

  @override
  String get settingsSectionTasksFocus => '任务与专注';

  @override
  String get settingsSectionPomo => 'Pomo';

  @override
  String get settingsSectionIntegrations => '集成与数据';

  @override
  String get settingsSectionAccount => '账户与 Pro';

  @override
  String get settingsThemeColorsTab => '颜色';

  @override
  String get settingsThemeBackgroundsTab => '背景';

  @override
  String get settingsRefreshAccount => '刷新账户';

  @override
  String get settingsSubscriptionActions => '管理订阅';

  @override
  String get settingsSubscriptionError => '无法刷新订阅。此前已确认的访问权限将保留。';

  @override
  String get settingsVersionError => '无法加载版本。';

  @override
  String get appTitle => 'pomodoist';

  @override
  String get commonAdd => '添加';

  @override
  String get commonCancel => '取消';

  @override
  String get commonSave => '保存';

  @override
  String get commonDelete => '删除';

  @override
  String get commonUndo => '撤销';

  @override
  String get commonOpen => '打开';

  @override
  String get commonBack => '返回';

  @override
  String get commonClose => '关闭';

  @override
  String get commonCreate => '创建';

  @override
  String get commonClear => '清除';

  @override
  String get commonStop => '停止';

  @override
  String get skip => '跳过';

  @override
  String get onboardingLanguageTitle => '选择语言';

  @override
  String get onboardingLanguageSubtitle => '选择 Pomodoist 要使用的语言。';

  @override
  String get onboardingTimerTitle => '设置你的专注方式';

  @override
  String get onboardingTimerSubtitle => '选择计时器样式和专注时段的显示方式。';

  @override
  String get onboardingPaywallTitle => '解锁 Pomodoist';

  @override
  String get onboardingPaywallSubtitle => '终身优惠每周开放 24 小时。';

  @override
  String get onboardingAccountTitle => '创建账户';

  @override
  String get onboardingAccountSubtitle => '登录后可在设备间同步任务、专注历史和设置。';

  @override
  String get startupPreparingTasks => '正在准备你的任务';

  @override
  String get operationTakingLonger => '此操作耗时比平时更长，但仍在进行中。';

  @override
  String get onboardingContinue => '继续';

  @override
  String get onboardingMaybeLater => '稍后再说';

  @override
  String get onboardingFinish => '完成';

  @override
  String get billingTitle => 'Pomodoist Pro';

  @override
  String get billingSubtitle => '用自然语言口述任务，Pomodoist 会把你的语音变成任务。任务历史会永久保存。';

  @override
  String get billingSubtitleHighlight => '自然语言';

  @override
  String get billingCancelAnytime => '可随时取消。';

  @override
  String get billingMonthlyTitle => '月度';

  @override
  String get billingAnnualTitle => '年度';

  @override
  String billingPricePerMonth(String price) {
    return '$price/月';
  }

  @override
  String billingPricePerYear(String price) {
    return '$price/年';
  }

  @override
  String billingMonthlyIntroSubtitle(String price) {
    return '前 3 个月，之后为 $price。';
  }

  @override
  String billingAnnualIntroSubtitle(String price) {
    return '之后为 $price。';
  }

  @override
  String get billingLifetimeTitle => '终身';

  @override
  String get billingLifetimeSubtitle => '一次付费，永久使用。';

  @override
  String get billingBestValue => '最划算';

  @override
  String get billingChoose => '选择';

  @override
  String get billingActive => 'Pomodoist Pro 已在此设备上激活。';

  @override
  String get billingActiveShort => '已激活';

  @override
  String get billingRestore => '恢复购买';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get termsOfUse => '使用条款';

  @override
  String get support => '支持';

  @override
  String get billingManageLink => '通过 Link 管理';

  @override
  String get billingExternalBrowserTitle => '付款将在浏览器中打开';

  @override
  String get billingExternalBrowserMessage =>
      'Pomodoist 将在 Safari 或默认浏览器中打开 Stripe Checkout。请允许打开浏览器窗口以继续。';

  @override
  String get billingAppleOnly => '可在 iPhone、iPad 和 Mac 上购买。';

  @override
  String get billingStoreUnavailable => 'App Store 当前不可用。';

  @override
  String get billingStoreConnectionFailed => '请关闭 VPN 后重试。';

  @override
  String billingPurchaseError(String error) {
    return '购买错误：$error';
  }

  @override
  String get billingStripeAuthenticationRequired => '请登录 Pomodoist 后重试。';

  @override
  String get billingStripeDisabled => '付款功能尚未开放。请稍后重试。';

  @override
  String get billingStripeAlreadyEntitled => 'Pomodoist Pro 已激活。请刷新帐户状态。';

  @override
  String get billingStripeOfferExpired => '此优惠已过期。请选择其他可用方案。';

  @override
  String get billingStripeManagedPaymentsUnavailable =>
      'Stripe 付款暂时不可用。请稍后重试或联系支持。';

  @override
  String get billingStripeCheckoutFailed => '无法开始付款。请重试。';

  @override
  String get billingStripeCheckoutPending => '正在准备或确认付款。请稍后重试。';

  @override
  String get purchaseSuccessTitle => 'Pro 已激活';

  @override
  String get purchaseSuccessMessage => '感谢支持 Pomodoist。所有 Pro 功能现在都可以使用。';

  @override
  String get purchaseSuccessContinue => '继续';

  @override
  String get purchaseProcessingTitle => '付款处理中';

  @override
  String get purchaseProcessingMessage => '正在确认付款。如果 Pro 未很快出现，请稍后再次刷新。';

  @override
  String get purchaseOpenApp => '打开 Pomodoist';

  @override
  String launchOfferEndsIn(String time) {
    return '$time 后终身优惠结束';
  }

  @override
  String get accountApple => 'Apple';

  @override
  String get accountGoogle => 'Google';

  @override
  String get accountEmail => '邮箱';

  @override
  String get loginWelcomeBack => '欢迎回来！';

  @override
  String get loginGuestTimer => '免登录使用计时器';

  @override
  String get loginGreetPomo => '和 Pomo 打个招呼';

  @override
  String loginContinueWith(String provider) {
    return '使用$provider继续';
  }

  @override
  String get loginTitle => '登录 Pomodoist';

  @override
  String get accountChecking => '正在检查你的账户';

  @override
  String get oauthConsentTitle => '连接智能体';

  @override
  String get oauthConsentLoading => '正在检查连接请求';

  @override
  String get oauthConsentInvalidAuthorization => '此连接请求缺失或无效。';

  @override
  String get oauthConsentLoadError => '无法加载连接请求。';

  @override
  String get oauthConsentActionError => '无法完成请求，请重试。';

  @override
  String get oauthConsentRedirectError => 'Pomodoist 收到了不安全或缺失的返回地址，未移交访问权限。';

  @override
  String get oauthConsentClientFallback => '智能体';

  @override
  String oauthConsentClientRequest(String clientName) {
    return '$clientName 想要访问 Pomodoist';
  }

  @override
  String get oauthConsentRedirectOrigin => '返回地址';

  @override
  String get oauthConsentCapabilitiesTitle => '此智能体可以';

  @override
  String get oauthConsentManagePlanning =>
      '读取和管理任务、习惯、项目、自定义标签与看板。 读取和更改所选在线设备的快捷键与外观。';

  @override
  String get oauthConsentReadInsights => '读取已完成的专注历史、效率报告与成就。';

  @override
  String get oauthConsentUnavailableTitle => '此智能体不能';

  @override
  String get oauthConsentUnavailable => '访问你的账户或账单、Google 日历或正在运行的专注计时器。';

  @override
  String get oauthConsentUnsupportedScopes => '此请求要求不支持的账户访问权限，无法批准。';

  @override
  String get oauthConsentApprove => '允许';

  @override
  String get oauthConsentDeny => '拒绝';

  @override
  String get oauthConsentApproving => '正在允许访问…';

  @override
  String get oauthConsentDenying => '正在拒绝请求…';

  @override
  String get oauthConsentRedirecting => '正在返回智能体…';

  @override
  String get loginCreateAccountPrompt => '还没有账户？';

  @override
  String get loginCreateAccountAction => '创建账户';

  @override
  String get registerTitle => '创建账户';

  @override
  String get registerSubtitle => '在设备间同步任务、专注历史和设置。';

  @override
  String get registerPassword => '密码';

  @override
  String get registerSubmit => '创建账户';

  @override
  String get registerSignInPrompt => '已有账户？';

  @override
  String get registerSignInAction => '登录';

  @override
  String get registerCheckEmailTitle => '查看你的邮箱';

  @override
  String get registerCheckEmailMessage =>
      '如果此邮箱需要验证，你将收到一封包含验证链接的邮件。如果已有账户，请登录或重置密码。';

  @override
  String registerError(Object error) {
    return '无法创建账户：$error';
  }

  @override
  String get authEmailSignInTitle => '使用邮箱登录';

  @override
  String get authWelcomeTitle => '登录 Pomodoist';

  @override
  String get authWelcomeDescription => '你的任务与专注，跨设备随时同步。';

  @override
  String get authSignInWithLink => '使用链接登录';

  @override
  String get authForgotPassword => '忘记密码？';

  @override
  String get authBackToSignIn => '返回登录';

  @override
  String get authNoAccount => '还没有账户？';

  @override
  String get authHaveAccount => '已有账户？';

  @override
  String get authShowPassword => '显示密码';

  @override
  String get authHidePassword => '隐藏密码';

  @override
  String get authResetTitle => '重置密码';

  @override
  String get authResetDescription => '输入账户邮箱。我们会发送更改密码的链接。';

  @override
  String get authResetEmailSentTitle => '查看你的邮箱';

  @override
  String get authResetEmailSent => '如果此邮箱对应的账户存在，你将收到密码重置链接。';

  @override
  String get authResetSendAgain => '重新发送';

  @override
  String get authResetEditEmail => '更改邮箱';

  @override
  String get authNewPasswordTitle => '设置新密码';

  @override
  String get authNewPasswordDescription => '请使用未在其他账户中使用的密码。';

  @override
  String get authNewPassword => '新密码';

  @override
  String get authConfirmPassword => '再次输入密码';

  @override
  String get authSavePassword => '保存密码';

  @override
  String get authPasswordMismatch => '两次输入的密码不一致。';

  @override
  String get authPasswordUnchanged => '请选择与当前密码不同的密码。';

  @override
  String get authPasswordUpdatedTitle => '密码已更新';

  @override
  String get authPasswordUpdatedMessage => '新密码已保存。你可以继续使用 Pomodoist。';

  @override
  String get authResetLinkExpired => '此密码重置链接无效或已过期。请申请新链接。';

  @override
  String get authUnexpectedReset => '无法发送密码重置邮件。请重试。';

  @override
  String get authUnexpectedPasswordUpdate => '无法保存新密码。请重试。';

  @override
  String get authCheckingResetLink => '正在检查密码重置链接…';

  @override
  String get authSignInAction => '登录';

  @override
  String get authSendLink => '发送链接';

  @override
  String get authMagicLinkSent => '如果此邮箱已有账户，你将收到登录链接。请检查收件箱和垃圾邮件文件夹。';

  @override
  String get authAccountCreated => '账户已创建。';

  @override
  String get authSignedIn => '已登录。';

  @override
  String get authEmailRequired => '请输入邮箱。';

  @override
  String get authEmailInvalid => '请检查邮箱地址，例如 name@example.com。';

  @override
  String get authPasswordRequired => '请输入密码。';

  @override
  String get authInvalidCredentials => '邮箱或密码不正确。请检查邮箱地址、重置密码或创建账户。';

  @override
  String get authEmailUnconfirmed => '请使用我们发送的链接确认邮箱，然后重新登录。';

  @override
  String get authWeakPassword => '此密码太容易被猜到。请使用更长、更难预测的密码。';

  @override
  String get authAccountMayExist => '此邮箱可能已有关联账户。请登录或重置密码。';

  @override
  String get authRateLimited => '尝试次数过多。请等待几分钟后重试。';

  @override
  String get authEmailRateLimited => '请求邮件次数过多。请等待几分钟后再请求。';

  @override
  String get authOffline => '无法连接账户服务。请检查网络连接后重试。';

  @override
  String get authTimeout => '账户服务响应时间过长。请重试。';

  @override
  String get authServiceUnavailable => '账户服务暂时不可用。请稍后重试。';

  @override
  String get authCaptchaRequired => '请完成安全验证以继续。';

  @override
  String get authCaptchaExpired => '安全验证已过期。请重新完成验证。';

  @override
  String get authCaptchaFailed => '安全验证失败。请重新验证。';

  @override
  String get authCaptchaCancelled => '安全验证已取消。请重新开始以继续。';

  @override
  String get authCaptchaUnavailable => '安全验证暂时不可用。请检查网络后重试。';

  @override
  String get authCaptchaOpenFailed => 'Pomodoist 无法在浏览器中打开安全验证。请检查默认浏览器后重试。';

  @override
  String get authProviderFallback => '此服务商';

  @override
  String authProviderUnavailable(String provider) {
    return '暂时无法使用 $provider 登录。请重试或使用其他方式。';
  }

  @override
  String authProviderUnavailableHere(String provider) {
    return '此处无法使用 $provider 登录。请使用其他登录方式。';
  }

  @override
  String get authSignUpDisabled => '暂时无法使用邮箱创建账户。请使用其他登录方式。';

  @override
  String get authAccountRestricted => '此账户目前无法登录。如果你认为这是错误，请联系支持。';

  @override
  String get authLinkExpired => '此登录链接无效或已过期。请申请新链接。';

  @override
  String get authUnexpectedSignIn => '无法登录。请重试。';

  @override
  String get authUnexpectedSignUp => '无法创建账户。请重试。';

  @override
  String get authUnexpectedMagicLink => '无法发送登录链接。请重试。';

  @override
  String get authResendConfirmation => '重新发送验证邮件';

  @override
  String get authConfirmationSendFailed => '无法发送验证邮件。请稍后重试。';

  @override
  String get authRetryVerification => '重新验证';

  @override
  String get captchaSecurityLabel => '安全验证';

  @override
  String get captchaChallengeTitle => 'Pomodoist 安全验证';

  @override
  String get captchaChallengePrompt => '请确认你是真人，以继续使用 Pomodoist。';

  @override
  String get captchaChallengeInvalid => '此安全验证链接无效。请返回 Pomodoist 后重试。';

  @override
  String get captchaChallengeHandoffHelp =>
      '如果 Pomodoist 未打开，请使用下方按钮。如果尚未安装应用，请关闭此页面并返回开始操作的设备。';

  @override
  String get captchaReturnToApp => '返回 Pomodoist';

  @override
  String get navSearch => '搜索';

  @override
  String get navInbox => '收件箱';

  @override
  String get navPriorityMatrix => '优先级矩阵';

  @override
  String get navCalendar => '日历';

  @override
  String get calendarSubtitle => '规划一天，也为生活留出空间。';

  @override
  String get calendarDay => '日';

  @override
  String get calendarWeek => '周';

  @override
  String get calendarMonth => '月';

  @override
  String get calendarRoutine => '日程';

  @override
  String get calendarRhythm => '节奏';

  @override
  String get calendarCollapseMonth => '收起月份';

  @override
  String get calendarExpandMonth => '显示月份';

  @override
  String get calendarOverview => '当日概览';

  @override
  String get calendarOpenMonth => '打开月视图';

  @override
  String get calendarUnscheduled => '未安排时间';

  @override
  String get calendarAllProjects => '所有项目';

  @override
  String get calendarRoutineDefault => '我平常的一天';

  @override
  String get calendarRoutineDescription => '任务按开始时间分组。请根据自己的日程调整时间段。';

  @override
  String get calendarEditRoutine => '设置时间段';

  @override
  String get calendarRoutineTitle => '你的每日安排';

  @override
  String get calendarRoutineName => '日程名称';

  @override
  String get calendarPeriodName => '时间段名称';

  @override
  String get calendarAddPeriod => '添加时间段';

  @override
  String get calendarRemovePeriod => '删除时间段';

  @override
  String get calendarPeriodStart => '从';

  @override
  String get calendarPeriodEnd => '至';

  @override
  String get calendarRoutineInvalid => '请为日程和时间段命名。结束时间必须晚于开始时间，时间段不能重叠。';

  @override
  String get calendarOutsideRoutine => '日程时间段之外';

  @override
  String get calendarFreeTime => '空闲时间';

  @override
  String get calendarMorning => '早晨';

  @override
  String get calendarAfternoon => '下午';

  @override
  String get calendarEvening => '晚上';

  @override
  String get calendarNewPeriod => '新时间段';

  @override
  String get calendarResize => '调整任务时长';

  @override
  String get calendarPreviousPeriod => '上一时间段';

  @override
  String get calendarNextPeriod => '下一时间段';

  @override
  String get calendarSaveFailed => '无法保存日历设置';

  @override
  String get calendarNoActiveFocus => '没有进行中的专注会话';

  @override
  String get calendarCurrentTask => '当前任务';

  @override
  String get navTimeline => '时间线';

  @override
  String get navKanban => '看板';

  @override
  String get kanbanTitle => '看板';

  @override
  String get kanbanSubtitle => '可视化工作流程，专注当下最重要的事情。';

  @override
  String get kanbanDefaultBacklog => '待整理';

  @override
  String get kanbanDefaultTodo => '待办';

  @override
  String get kanbanDefaultInProgress => '进行中';

  @override
  String get kanbanDefaultDone => '已完成';

  @override
  String get kanbanSearchTooltip => '搜索看板';

  @override
  String get kanbanSearchHint => '搜索任务或项目';

  @override
  String get kanbanHideDone => '隐藏已完成';

  @override
  String get kanbanShowDone => '显示已完成';

  @override
  String get kanbanProjectsTitle => '此看板中的项目';

  @override
  String kanbanAddToStatus(String status) {
    return '添加到$status';
  }

  @override
  String get kanbanTaskField => '任务';

  @override
  String get kanbanProjectField => '项目';

  @override
  String get kanbanChooseProject => '请选择项目。';

  @override
  String get kanbanTaskActions => '任务操作';

  @override
  String get kanbanDragTask => '拖动任务';

  @override
  String kanbanMoveTo(String status) {
    return '移动到$status';
  }

  @override
  String get kanbanRestoreBeforeFocus => '开始专注前请先恢复任务。';

  @override
  String kanbanCouldNotStartFocus(Object error) {
    return '无法开始专注：$error';
  }

  @override
  String kanbanCouldNotLoad(Object error) {
    return '无法加载看板：$error';
  }

  @override
  String get commonRetry => '重试';

  @override
  String get commonContinueWaiting => '继续等待';

  @override
  String kanbanTasksCount(int count) {
    return '$count 个任务';
  }

  @override
  String kanbanSubtasksProgress(int completed, int total) {
    return '子任务 $completed/$total';
  }

  @override
  String kanbanFocusIntervalsProgress(int completed, int total) {
    return '专注时段 $completed/$total';
  }

  @override
  String get kanbanActive => '进行中';

  @override
  String kanbanPriority(int priority) {
    return '优先级 $priority';
  }

  @override
  String kanbanMoveAnnouncement(String status) {
    return '已移动到$status';
  }

  @override
  String kanbanFocusStartedAnnouncement(String task) {
    return '已为$task开始专注';
  }

  @override
  String get kanbanNoTasks => '暂无任务';

  @override
  String get navToday => '今天';

  @override
  String get navUpcoming => '即将到来';

  @override
  String get navBrowse => '浏览';

  @override
  String get navIntegrations => '集成';

  @override
  String get navReports => '报告';

  @override
  String get navFocus => '专注';

  @override
  String get navProjects => '项目';

  @override
  String get navSettings => '设置';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsAboutTitle => '关于';

  @override
  String get settingsFocusCompletionCelebrationTitle => '专注完成庆祝';

  @override
  String get settingsFocusCompletionCelebrationSubtitle => '在最后一次休息后显示全屏庆祝画面。';

  @override
  String get settingsVersionLabel => '版本';

  @override
  String get settingsPlanLabel => '方案';

  @override
  String get settingsPlanFree => '免费';

  @override
  String get settingsPlanPro => 'Pomodoist Pro';

  @override
  String get settingsShortcutsTitle => '键盘快捷键';

  @override
  String get settingsShortcutsSubtitle => '自定义实体键盘可用的命令。';

  @override
  String get settingsShortcutsModifier => '修饰键';

  @override
  String get settingsShortcutsAllCommands => '所有命令';

  @override
  String settingsShortcutsByModifier(String modifier) {
    return '$modifier 快捷键';
  }

  @override
  String get settingsShortcutsEdit => '编辑快捷键';

  @override
  String get settingsShortcutsOr => '或';

  @override
  String get settingsShortcutsToggleSidebar => '显示或隐藏侧边栏';

  @override
  String get settingsShortcutsToggleTaskDetails => '显示或隐藏任务详情';

  @override
  String get settingsShortcutsToggleTaskDetailsAlternate => '任务详情（第二个快捷键）';

  @override
  String get settingsShortcutsFocusAlternate => '专注（第二个快捷键）';

  @override
  String get settingsShortcutsGlobalQuickAdd => '全局快速添加';

  @override
  String get settingsShortcutsGlobalQuickAddSubtitle => '即使 Pomodoist 未激活也可使用。';

  @override
  String get settingsShortcutsRecordTitle => '按下快捷键';

  @override
  String get settingsShortcutsRecordPrompt =>
      '请将按键与 Command、Control 或 Alt 组合使用。按 Esc 取消。';

  @override
  String get settingsShortcutsInvalid => '请加入 Command、Control 或 Alt。';

  @override
  String get settingsShortcutsConflict => '此快捷键已被使用。';

  @override
  String get settingsShortcutsGlobalError => '该全局快捷键不可用。先前的快捷键仍然有效。';

  @override
  String get settingsShortcutsResetAll => '全部重置';

  @override
  String get settingsShortcutsResetDone => '键盘快捷键已重置。';

  @override
  String get csvExportTitle => '将所有任务导出为 CSV';

  @override
  String get csvExportSubtitle => '导出本地保存的个人和共享任务，包括已完成的任务。此格式用于查看，不支持重新导入。';

  @override
  String get csvExportButton => '导出 CSV';

  @override
  String get csvExportSuccess => 'CSV 文件已准备就绪。';

  @override
  String get csvExportError => '无法导出 CSV，请重试。';

  @override
  String get csvImportTitle => '从 CSV 导入任务';

  @override
  String get csvImportSubtitle => '创建任务、项目、标签和状态前先检查 CSV 文件。';

  @override
  String get csvImportSelectFile => '选择 CSV 文件';

  @override
  String get csvImportHumanGuideButton => '用户说明';

  @override
  String get csvImportAgentGuideButton => '智能体说明';

  @override
  String get csvImportHumanGuideTitle => '如何准备 CSV 文件';

  @override
  String get csvImportAgentGuideTitle => '智能体 CSV 规范';

  @override
  String get csvImportCopy => '复制';

  @override
  String get csvImportCopied => '已复制到剪贴板。';

  @override
  String get csvImportPreviewTitle => '检查导入内容';

  @override
  String get csvImportPreviewTasks => '任务';

  @override
  String get csvImportPreviewSubtasks => '子任务';

  @override
  String get csvImportPreviewNewProjects => '新项目';

  @override
  String get csvImportPreviewNewLabels => '新标签';

  @override
  String get csvImportPreviewNewStatuses => '新状态';

  @override
  String get csvImportNone => '无';

  @override
  String get csvImportDuplicateWarning => '再次导入同一文件会创建重复任务。';

  @override
  String get csvImportConfirm => '导入';

  @override
  String get csvImportSuccess => '已导入任务';

  @override
  String get csvImportErrorTitle => 'CSV 导入失败';

  @override
  String get csvImportUnexpectedError => '无法导入该文件。';

  @override
  String get csvImportHumanGuide =>
      '1. 将文件保存为 UTF-8 编码的 CSV。使用逗号（推荐）或分号作为分隔符。\n\n2. content 列为必填。还可使用：key, description, project, labels, priority, due_date, start_at, end_at, time_zone, recurrence, recurrence_interval, deadline, estimate, kanban_status, parent_key。\n\n3. 每行创建一个未完成任务。多个标签用 | 分隔。优先级为 1–4，空值表示 4。项目为空表示 Inbox，状态为空表示 Backlog。缺少的项目、标签和未完成状态会自动创建。\n\n4. 全天任务使用 YYYY-MM-DD 格式的 due_date。定时任务需填写带 UTC 偏移的 RFC3339 格式 start_at 和 end_at，并提供 IANA time_zone，例如 Asia/Shanghai。\n\n5. 创建子任务时，为父行设置唯一 key，并在子行的 parent_key 中填写该值。父行可以出现在文件后面。子任务必须与父任务使用同一项目。\n\n6. Pomodoist 会验证整个文件并在导入前显示预览。只要有一行无效，就不会保存任何内容。再次导入会创建重复任务。';

  @override
  String get settingsConnectedAgentsTitle => '已连接的智能体';

  @override
  String get settingsConnectedAgentsLoading => '正在加载已连接的智能体…';

  @override
  String get settingsConnectedAgentsEmpty => '尚未连接智能体。';

  @override
  String get settingsConnectedAgentsLoadError => '无法加载已连接的智能体。';

  @override
  String get settingsConnectedAgentsUnknownClient => '智能体';

  @override
  String settingsConnectedAgentsConnectedOn(String date) {
    return '连接日期：$date';
  }

  @override
  String get settingsConnectedAgentsRevoke => '撤销访问权限';

  @override
  String get settingsConnectedAgentsRevokeConfirmTitle => '撤销智能体访问权限？';

  @override
  String settingsConnectedAgentsRevokeConfirmMessage(String clientName) {
    return '撤销 $clientName 对 Pomodoist 的访问权限？';
  }

  @override
  String get settingsConnectedAgentsRevokeError => '无法撤销访问权限，请重试。';

  @override
  String get settingsLanguageTitle => '语言';

  @override
  String get settingsLanguageSubtitle => '选择应用语言。';

  @override
  String get settingsLanguageSystem => '跟随系统';

  @override
  String get settingsVoiceTranscriptionTitle => '语音转写';

  @override
  String get settingsVoiceTranscriptionSubtitle => '选择如何在此设备上将录音转换为文字。';

  @override
  String get settingsVoiceTranscriptionSystem => '内置';

  @override
  String get settingsVoiceTranscriptionCloud => '云端';

  @override
  String get settingsVoiceTranscriptionCloudDescription =>
      'Pomodoist 会将录音发送到 OpenRouter 进行转写。此过程需要互联网连接。';

  @override
  String get settingsVoiceTranscriptionCloudRequiresSignIn =>
      '使用云端转录需要登录已开通且仍有效的 Pro 账户。';

  @override
  String get settingsThemeTitle => '主题';

  @override
  String get settingsThemeSubtitle => '选择应用外观。';

  @override
  String get settingsThemeSystem => '跟随系统';

  @override
  String get settingsThemeLight => '浅色';

  @override
  String get settingsThemeDark => '深色';

  @override
  String get settingsTimerVisualTitle => '番茄钟计时器';

  @override
  String get settingsTimerVisualSubtitle => '选择专注屏幕上的进度显示方式。';

  @override
  String get settingsTimerVisualBar => '进度条';

  @override
  String get settingsTimerVisualCircle => '圆环';

  @override
  String get settingsReturnRemindersTitle => '回归提醒';

  @override
  String get settingsReturnRemindersSubtitle => '如果今天没有完成任何任务，将在20:30提醒你。';

  @override
  String get settingsDefaultTimedBlockTitle => '默认日历块时长';

  @override
  String get settingsDefaultTimedBlockSubtitle => '只输入时间时，新任务会使用这个日历时长。';

  @override
  String get settingsDefaultTimedBlockCustomLabel => '自定义时长';

  @override
  String get settingsDefaultTimedBlockError => '请输入 1 到 480 分钟。';

  @override
  String get settingsTaskTimeDisplayTitle => '任务时间显示';

  @override
  String get settingsTaskTimeDisplaySubtitle => '选择如何显示有时间安排的任务。';

  @override
  String get settingsTaskTimeDisplaySmart => '智能';

  @override
  String get settingsTaskTimeDisplayRange => '开始和结束时间';

  @override
  String get settingsTaskTimeDisplayStartOnly => '仅开始时间';

  @override
  String get taskTimeStatusFuture => '即将开始';

  @override
  String get taskTimeStatusFocused => '正在专注';

  @override
  String get taskTimeStatusCurrent => '进行中';

  @override
  String get taskTimeStatusOverdue => '已逾期';

  @override
  String get taskTimeStatusCompleted => '已完成';

  @override
  String get menuTooltip => '菜单';

  @override
  String get localUser => '本地用户';

  @override
  String get addTask => '添加任务';

  @override
  String get quickAddHint => '任务名称 明天 优2 #项目 @标签 2番';

  @override
  String couldNotAddTask(Object error) {
    return '无法添加任务：$error';
  }

  @override
  String get taskCreateFailed => '无法创建任务。请重试。';

  @override
  String couldNotAddProject(Object error) {
    return '无法添加项目：$error';
  }

  @override
  String tasksCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已添加 $count 个任务',
    );
    return '$_temp0';
  }

  @override
  String get voiceQuickAdd => '语音快速添加';

  @override
  String get voiceTitle => '语音添加';

  @override
  String get voiceRecord => '录制';

  @override
  String get voiceAgain => '重来';

  @override
  String get voiceStop => '停止';

  @override
  String voiceAddCount(int count) {
    return '添加 $count';
  }

  @override
  String voiceTaskLabel(int index) {
    return '任务 $index';
  }

  @override
  String get voiceRemoveTask => '移除';

  @override
  String get voiceInstruction => '点击录制并说出任务。';

  @override
  String get voiceStatusIdle => '仅使用内置麦克风输入';

  @override
  String get voiceStatusRequestingPermission => '正在请求访问权限';

  @override
  String get voiceStatusRecording => '正在监听内置麦克风';

  @override
  String get voiceStatusTranscribing => '正在转写录音';

  @override
  String get voiceStatusCanceled => '录制已取消';

  @override
  String get voiceStatusUnsupported => '平台不受支持';

  @override
  String get voiceStatusError => '无法识别语音';

  @override
  String get voiceStatusAnalyzing => '正在拆分为任务';

  @override
  String get voiceStatusReview => '添加前请检查任务';

  @override
  String get voiceStepRecord => '录音';

  @override
  String get voiceStepText => '文本';

  @override
  String get voiceStepAnalyze => '分析';

  @override
  String get voiceStepReview => '检查';

  @override
  String get voiceAnalyzing => 'Pomodoist 正在将语音拆分为任务';

  @override
  String get voiceFallbackError => 'Pomodoist 无法处理语音，已保留草稿供手动编辑。';

  @override
  String get voiceMicrophoneUnavailable => '麦克风当前不可用。请结束正在进行的通话或语音聊天，然后重试。';

  @override
  String get voiceSmartMode => '智能模式';

  @override
  String get voiceRetryTranscription => '重试转写';

  @override
  String get voiceRecordingSaved => '录音已保存在此设备上。您可以重试，无需重新录音。';

  @override
  String get voiceAllowAccess => '允许访问';

  @override
  String get voiceOpenMicrophoneSettings => '打开麦克风设置';

  @override
  String get voiceOpenSpeechSettings => '打开语音识别设置';

  @override
  String get voiceEnableDictation => '启用听写';

  @override
  String get voiceUseCloudTranscription => '使用云端转写';

  @override
  String get voiceMicrophoneDenied => '请在系统设置中允许访问麦克风。';

  @override
  String get voiceSpeechDenied => '请在系统设置中允许语音识别。';

  @override
  String get voiceAccessRestricted => '管理员或“屏幕使用时间”限制了访问。';

  @override
  String get voiceDictationDisabled => '请在“系统设置 → 键盘 → 听写”中启用听写并选择语言，然后重试。';

  @override
  String get voiceServiceUnavailable =>
      '语音识别暂不可用。请检查网络连接。在 Mac 上，还请检查“系统设置 → 键盘 → 听写”和所选语言。';

  @override
  String get voiceSystemRecognitionUnavailable => '此设备不支持系统语音识别。';

  @override
  String get voiceModelDownloadFailed => '无法下载语音识别模型。请检查网络连接后重试。';

  @override
  String get voiceNoSpeechRecognized => '未识别到语音，请重新录音。';

  @override
  String get voiceCloudServiceUnavailable => '云端转写失败。请检查网络连接，然后重试转写已保存的录音。';

  @override
  String get voiceLocaleUnsupported => '此设备的系统语音识别不支持所选语言。';

  @override
  String get voiceNetworkUnavailable => '识别此语言需要互联网连接。请联网后重试。';

  @override
  String get voiceSettingsFailed =>
      '无法打开设置。请手动打开系统设置，检查麦克风和语音识别权限。在 Mac 上，还请检查“键盘 → 听写”。';

  @override
  String get voiceRetryAnalysis => '重试分析';

  @override
  String get screenInboxSubtitle => '先收集任务，再进行整理。';

  @override
  String get priorityMatrixSubtitle => '在优先级之间拖动任务。日期只用于排序同一优先级内的任务。';

  @override
  String get priorityMatrixP1Title => '立即处理';

  @override
  String get priorityMatrixP2Title => '安排计划';

  @override
  String get priorityMatrixP3Title => '委派';

  @override
  String get priorityMatrixP4Title => '移除';

  @override
  String get priorityMatrixAxisUrgent => '紧急';

  @override
  String get priorityMatrixAxisNotUrgent => '不紧急';

  @override
  String get priorityMatrixAxisImportant => '重要';

  @override
  String get priorityMatrixAxisNotImportant => '不重要';

  @override
  String priorityMatrixShowAll(int count) {
    return '显示全部 $count 项';
  }

  @override
  String get priorityMatrixCollapse => '收起';

  @override
  String get timelineSubtitle => '在时间网格上规划一天。';

  @override
  String get timelineAllDay => '全天';

  @override
  String get timelineBeforeHours => '可见时间前';

  @override
  String get timelineAfterHours => '可见时间后';

  @override
  String get timelineVisibleHours => '可见时间';

  @override
  String get timelineStartHour => '开始';

  @override
  String get timelineEndHour => '结束';

  @override
  String get timelineZoomOut => '缩小';

  @override
  String get timelineZoomIn => '放大';

  @override
  String timelineAddTimedHint(String time) {
    return '$time 的任务';
  }

  @override
  String get timelineAddAllDayHint => '全天任务';

  @override
  String get timelineNoAllDayTasks => '没有全天任务';

  @override
  String get timelineNoTimedTasks => '没有定时任务';

  @override
  String get timelinePreviousDay => '前一天';

  @override
  String get timelineNextDay => '后一天';

  @override
  String get timelinePickDate => '选择日期';

  @override
  String get upcomingPreviousPeriod => '上一时段';

  @override
  String get upcomingNextPeriod => '下一时段';

  @override
  String get upcomingOpenDatePicker => '打开日期选择器';

  @override
  String upcomingTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个任务',
      one: '1 个任务',
      zero: '没有任务',
    );
    return '$_temp0';
  }

  @override
  String screenTodayFocusSummary(int planned, int completed, String focus) {
    return '专注负载：$planned 个间隔 - 已完成：$completed - 专注：$focus';
  }

  @override
  String get screenUpcomingSubtitle => '今天之后计划的任务。';

  @override
  String screenUpcomingSelectedSubtitle(String date) {
    return '$date 的任务。';
  }

  @override
  String get noTasksHere => '这里没有任务';

  @override
  String get noUpcomingTasks => '没有带日期的任务';

  @override
  String get noTasksForDay => '这一天没有计划任务';

  @override
  String failedToLoadTasks(Object error) {
    return '无法加载任务：$error';
  }

  @override
  String get searchTasks => '搜索任务';

  @override
  String get searchStartTyping => '开始输入以搜索任务';

  @override
  String get searchNoMatches => '没有匹配的任务';

  @override
  String failedToSearchTasks(Object error) {
    return '无法搜索任务：$error';
  }

  @override
  String get previousMonth => '上个月';

  @override
  String get nextMonth => '下个月';

  @override
  String get clearDateFilter => '清除日期筛选';

  @override
  String get weekMon => '一';

  @override
  String get weekTue => '二';

  @override
  String get weekWed => '三';

  @override
  String get weekThu => '四';

  @override
  String get weekFri => '五';

  @override
  String get weekSat => '六';

  @override
  String get weekSun => '日';

  @override
  String get browseTitle => '浏览';

  @override
  String get unifiedAccount => '统一账户';

  @override
  String accountUnavailable(Object error) {
    return '账户不可用：$error';
  }

  @override
  String get signOut => '退出登录';

  @override
  String get deleteAccount => '删除账户';

  @override
  String get deleteAccountConfirmation =>
      '这将永久删除您的账户、云端数据，以及本地任务、项目和专注历史记录。此操作无法撤销。应用商店订阅不会自动取消。如果您使用了“通过 Apple 登录”，还需在 Apple 账户设置中单独撤销 Pomodoist 的访问权限。';

  @override
  String get manageSignInWithApple => '管理通过 Apple 登录';

  @override
  String get deleteAccountFinalConfirmation => '您确定要继续吗？这是最后一次确认。';

  @override
  String deleteAccountError(Object error) {
    return '无法删除账户：$error';
  }

  @override
  String get accountDeleted => '账户已删除。';

  @override
  String get accountDeletedLocalCleanupError =>
      '您的账户已删除，但无法清除本地数据。再次使用此设备前，请先清除应用数据。';

  @override
  String get browseSevenDays => '7 天';

  @override
  String get browseOpenNow => '当前未完成';

  @override
  String get browseQueueLoading => '正在加载待发送的更改…';

  @override
  String get browseQueueUnavailable => '无法加载待发送的更改。';

  @override
  String get browseQueueExplanation => '这里显示等待发送的本地更改。队列为空并不代表所有设备上的数据均已更新。';

  @override
  String get productivityTitle => '生产力';

  @override
  String get achievementsTitle => '成就';

  @override
  String get allTimeLabel => '全部时间';

  @override
  String get lastSevenDaysLabel => '最近 7 天';

  @override
  String get noWeeklyStatsLabel => '暂无专注或任务数据';

  @override
  String get completedFocuses => '已完成专注';

  @override
  String get completedTasks => '已完成任务';

  @override
  String get unlocked => '已解锁';

  @override
  String get locked => '未解锁';

  @override
  String get progressLabel => '进度';

  @override
  String get focusAchievements => '专注成就';

  @override
  String get taskAchievements => '任务成就';

  @override
  String get comboAchievements => '组合成就';

  @override
  String get focusIntervals => '专注间隔';

  @override
  String get focusTime => '专注时间';

  @override
  String get openTasks => '未完成任务';

  @override
  String get plannedIntervals => '计划间隔';

  @override
  String get labelsTitle => '标签';

  @override
  String get newProject => '新项目';

  @override
  String get newLabel => '新标签';

  @override
  String get syncReadyQueue => '待同步队列';

  @override
  String pendingLocalCommands(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个本地命令待处理',
    );
    return '$_temp0';
  }

  @override
  String failedToLoadProjects(Object error) {
    return '无法加载项目：$error';
  }

  @override
  String failedToLoadLabels(Object error) {
    return '无法加载标签：$error';
  }

  @override
  String get addProject => '添加项目';

  @override
  String get projectName => '项目名称';

  @override
  String get addLabel => '添加标签';

  @override
  String get labelName => '标签名称';

  @override
  String couldNotAddLabel(Object error) {
    return '无法添加标签：$error';
  }

  @override
  String projectsUnavailable(Object error) {
    return '项目不可用：$error';
  }

  @override
  String get projectsUnavailableShort => '项目不可用';

  @override
  String get noProjects => '没有项目';

  @override
  String get searchProjects => '搜索项目';

  @override
  String get searchLabels => '搜索标签';

  @override
  String get archivedProjectsOnly => '仅归档项目';

  @override
  String projectsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个项目',
    );
    return '$_temp0';
  }

  @override
  String get noLabels => '没有标签';

  @override
  String labelsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个标签',
    );
    return '$_temp0';
  }

  @override
  String get renameProject => '重命名项目';

  @override
  String get archiveProject => '归档项目';

  @override
  String get restoreProject => '从归档恢复';

  @override
  String get deleteProject => '删除项目';

  @override
  String get deleteLabel => '删除标签';

  @override
  String deleteProjectConfirmation(String name) {
    return '删除 \"$name\"？此项目中的任务将移至 Inbox。';
  }

  @override
  String deleteLabelConfirmation(String name) {
    return '删除 \"$name\"？';
  }

  @override
  String couldNotDeleteProject(Object error) {
    return '无法删除项目：$error';
  }

  @override
  String couldNotDeleteLabel(Object error) {
    return '无法删除标签：$error';
  }

  @override
  String projectsCountCompact(int count) {
    return '项目：$count';
  }

  @override
  String get collapseProjects => '折叠项目';

  @override
  String get expandProjects => '展开项目';

  @override
  String get projectFallbackTitle => '项目';

  @override
  String get projectSubtitle => '列表视图 - 看板和日历在路线图中。';

  @override
  String get reportsTitle => '报告';

  @override
  String get reportsFocusedDay => '今天专注得不错';

  @override
  String get reportsThisWeek => '本周专注情况';

  @override
  String get reportsNextAchievement => '下一个成就';

  @override
  String get viewAllAchievements => '查看所有成就';

  @override
  String viewAllAchievementsCount(int count) {
    return '查看全部 $count 个';
  }

  @override
  String get allAchievementsUnlocked => '所有成就均已解锁';

  @override
  String get noAchievementsYet => '暂无成就';

  @override
  String failedToLoadAchievements(Object error) {
    return '无法加载成就：$error';
  }

  @override
  String get backToReports => '返回报告';

  @override
  String reportsIntervalProgressSemantics(int completed, int target) {
    return '已完成 $completed/$target 个专注时段';
  }

  @override
  String reportsIntervalCountSemantics(int completed) {
    return '已完成 $completed 个专注时段；无任务预计时段数';
  }

  @override
  String reportsWeeklyChartSemantics(String summary) {
    return '过去 7 天的专注时间：$summary';
  }

  @override
  String failedToLoadReports(Object error) {
    return '无法加载报告：$error';
  }

  @override
  String get taskNotFound => '未找到任务';

  @override
  String get taskTitleHint => '任务标题';

  @override
  String get taskComment => '评论';

  @override
  String get taskCommentHint => '添加评论';

  @override
  String get subtasks => '子任务';

  @override
  String get addSubtask => '添加子任务';

  @override
  String get addSubtaskHint => '添加子任务';

  @override
  String get noSubtasks => '还没有子任务。';

  @override
  String get makeParentTask => '设为父任务';

  @override
  String couldNotMoveTask(Object error) {
    return '无法移动任务：$error';
  }

  @override
  String get scheduleTitle => '日程';

  @override
  String get allDay => '全天';

  @override
  String get timedBlock => '时间块';

  @override
  String get recurrenceWorkdays => '工作日';

  @override
  String get recurrenceWeekends => '周末';

  @override
  String get recurrenceAllDays => '每天';

  @override
  String get recurrenceFirstDate => '首次日期';

  @override
  String get recurrenceNextDate => '下次重复';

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
  String get noDate => '无日期';

  @override
  String get calendarNotLinked => '日历未关联';

  @override
  String get calendarLinked => 'Calendar 已关联';

  @override
  String focusProgress(int completed, int total) {
    return '$completed/$total 专注';
  }

  @override
  String get startFocus => '开始专注';

  @override
  String get focusStarted => '已开始专注';

  @override
  String get taskReopened => '任务已重新打开';

  @override
  String get taskCompleted => '任务已完成';

  @override
  String get taskDeleted => '任务已删除';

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
  String get markOpen => '标记为未完成';

  @override
  String get markComplete => '标记为完成';

  @override
  String get focusHistory => '专注历史';

  @override
  String failedToLoadTask(Object error) {
    return '无法加载任务：$error';
  }

  @override
  String get noFocusIntervals => '还没有专注间隔。';

  @override
  String get today => '今天';

  @override
  String get tomorrow => '明天';

  @override
  String get yesterday => '昨天';

  @override
  String get clearDate => '清除日期';

  @override
  String priority(int priority) {
    return '优先级 $priority';
  }

  @override
  String get focusTitle => '专注';

  @override
  String focusLoadError(Object error) {
    return '无法加载专注：$error';
  }

  @override
  String get focusViewFull => '完整';

  @override
  String get focusViewMinimal => '极简';

  @override
  String get focusSwitchToFullView => '切换到完整模式';

  @override
  String get focusSwitchToMinimalView => '切换到极简模式';

  @override
  String get focusActionFailed => '无法更新 Focus，请重试。';

  @override
  String get noActiveSession => '没有活动会话';

  @override
  String get focusIdleSubtitle => '启动单独的专注间隔，或从任务启动专注。';

  @override
  String get noPreset => '无预设';

  @override
  String get preparingFocus => '正在准备专注';

  @override
  String get moreFocusOptions => '更多专注选项';

  @override
  String get moreFocusActions => '更多专注操作';

  @override
  String get preset => '预设';

  @override
  String get newPreset => '新预设';

  @override
  String get customize => '自定义';

  @override
  String get customizePreset => '自定义预设';

  @override
  String get startInterval => '开始间隔';

  @override
  String get intervalStarted => '间隔已开始';

  @override
  String get intervalCompleted => '间隔已完成';

  @override
  String get focusStopped => '专注已停止';

  @override
  String get focusCompletionTitle => '做得漂亮！';

  @override
  String get focusCompletionLinkedSubtitle => '此任务计划的所有专注时段均已完成。';

  @override
  String get focusCompletionStandaloneSubtitle => '你的专注周期已完成。';

  @override
  String get focusCompletionQuestion => '要完成此任务吗？';

  @override
  String get focusCompletionCompleteTask => '完成任务';

  @override
  String get focusCompletionKeepOpen => '保持任务未完成';

  @override
  String get focusCompletionDone => '完成';

  @override
  String get focusCompletionNextTask => '下一个计划任务';

  @override
  String focusCompletionTaskError(Object error) {
    return '无法完成任务：$error';
  }

  @override
  String get completeInterval => '完成间隔';

  @override
  String get logDistraction => '记录分心';

  @override
  String get workInterval => '工作间隔';

  @override
  String get work => '工作';

  @override
  String get shortBreak => '短休息';

  @override
  String get breakLabel => '休息';

  @override
  String get longBreak => '长休息';

  @override
  String readyLabel(String label) {
    return '就绪：$label';
  }

  @override
  String get readyShort => '就绪';

  @override
  String focusTimerTotal(String duration) {
    return '共 $duration';
  }

  @override
  String focusSessionProgress(int current, int total) {
    return '第 $current/$total 节';
  }

  @override
  String focusRhythmPreviewSummary(int count) {
    return '专注节奏预览，共 $count 步';
  }

  @override
  String focusRhythmSummary(
    int current,
    int total,
    String phase,
    String status,
  ) {
    return '专注节奏，第 $current/$total 步：$phase，$status';
  }

  @override
  String focusTimerSummary(
    String phase,
    String status,
    String remaining,
    String total,
  ) {
    return '$phase，$status，剩余 $remaining，总计 $total';
  }

  @override
  String get focusStatusRunning => '进行中';

  @override
  String get focusStatusPaused => '已暂停';

  @override
  String focusWorkProgress(int completed, int total) {
    return '$completed/$total 工作';
  }

  @override
  String intervalNumber(int number) {
    return '间隔 $number';
  }

  @override
  String focusIntervalSummary(int completed, int total, int number) {
    return '$completed/$total 工作 - 间隔 $number';
  }

  @override
  String get pause => '暂停';

  @override
  String get resume => '继续';

  @override
  String get presetForNextIntervals => '后续间隔的预设';

  @override
  String usePreset(String name) {
    return '使用 $name';
  }

  @override
  String minutesWork(int minutes) {
    return '$minutes 分钟工作';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes 分钟短休息';
  }

  @override
  String minutesLong(int minutes) {
    return '$minutes 分钟长休息';
  }

  @override
  String longEvery(int count) {
    return '每 $count 次长休息';
  }

  @override
  String get autoBreaks => '自动休息';

  @override
  String get autoWork => '自动工作';

  @override
  String get noPause => '不可暂停';

  @override
  String get focusPauseUnavailable => '此预设不可暂停';

  @override
  String get strict => '严格';

  @override
  String get flexible => '灵活';

  @override
  String get name => '名称';

  @override
  String get workField => '工作';

  @override
  String get shortField => '短';

  @override
  String get longField => '长';

  @override
  String get every => '每';

  @override
  String get minutesSuffix => '分钟';

  @override
  String get makeDefault => '设为默认';

  @override
  String get autoStartBreaks => '自动开始休息';

  @override
  String get autoStartWork => '自动开始工作';

  @override
  String get allowPause => '允许暂停';

  @override
  String get strictMode => '严格模式';

  @override
  String get nameRequired => '名称必填';

  @override
  String get nameMustBeUnique => '名称必须唯一';

  @override
  String get googleCalendarTitle => 'Google Calendar';

  @override
  String get googleCalendarConnectedSubtitle => 'Pomodoist 日历的双向同步已启用。';

  @override
  String get googleCalendarDisconnectedSubtitle => '连接 Google 账户以同步计划任务。';

  @override
  String get googleCalendarConnectedOnAnotherDeviceSubtitle =>
      'Google 日历同步正在另一台设备上运行。Pomodoist 数据仍会在此同步。';

  @override
  String get syncNow => '立即同步';

  @override
  String get useThisDevice => '使用此设备';

  @override
  String get connect => '连接';

  @override
  String get disconnect => '断开连接';

  @override
  String failedToLoadIntegration(Object error) {
    return '无法加载集成：$error';
  }

  @override
  String googleCalendarFailed(String message) {
    return 'Google Calendar 失败：$message';
  }

  @override
  String get googleAuthRequired => '需要 Google Calendar 授权。请重新登录并运行立即同步。';

  @override
  String get googleCalendarRateLimited =>
      '已达到 Google Calendar 请求频率上限。请等待几分钟后再同步。';

  @override
  String get googleCalendarSyncFailed => 'Google Calendar 同步失败。请稍后重试。';

  @override
  String get googleSignInNotConfigured =>
      'Google Sign-In 未配置。请为此 iOS target 设置 GOOGLE_CLIENT_ID 和 GOOGLE_REVERSED_CLIENT_ID。';

  @override
  String get googleCallbackNotConfigured =>
      'Google Sign-In 回调未配置。请在 ios/Flutter/GoogleOAuth.xcconfig 中设置 GOOGLE_REVERSED_CLIENT_ID。';

  @override
  String get googleWebButtonFirst => '在 Web 上，请先点击 Google 登录按钮，然后点击连接。';

  @override
  String get googleAccessDenied =>
      'Google 访问被拒绝。请将此 Google 账户添加为 OAuth 测试用户，或发布并验证 OAuth 应用。';

  @override
  String get status => '状态';

  @override
  String get account => '账户';

  @override
  String get calendar => '日历';

  @override
  String get calendarId => '日历 ID';

  @override
  String get lastSync => '上次同步';

  @override
  String get notConnected => '未连接';

  @override
  String get notCreated => '未创建';

  @override
  String get never => '从不';

  @override
  String durationMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String get projectIcon => '项目图标';

  @override
  String projectIconOption(int number) {
    return '图标 $number';
  }

  @override
  String get projectColor => '项目颜色';

  @override
  String projectColorOption(int number) {
    return '颜色 $number';
  }

  @override
  String get addProjectToFavorites => '将项目添加到收藏';

  @override
  String get removeProjectFromFavorites => '从收藏中移除项目';

  @override
  String get timelineProjectsMenu => '管理时间轴项目';

  @override
  String get timelineShowProject => '在时间轴中显示项目';

  @override
  String get timelineHideProject => '隐藏临时项目';

  @override
  String get timelineCollapseProject => '折叠项目分支';

  @override
  String get timelineExpandProject => '展开项目分支';

  @override
  String get timelineCurrentTime => '当前时间';

  @override
  String couldNotUpdateProject(Object error) {
    return '无法更新项目：$error';
  }

  @override
  String get commonDone => '完成';

  @override
  String get taskSelect => '选择';

  @override
  String taskSelectedCount(int count) {
    return '已选择 $count 项';
  }

  @override
  String get taskSelectAll => '全选';

  @override
  String get taskDeselectAll => '取消全选';

  @override
  String get taskDue => '截止日期';

  @override
  String get taskProject => '项目';

  @override
  String get taskLabels => '标签';

  @override
  String get taskPriority => '优先级';

  @override
  String get taskMore => '更多';

  @override
  String get taskSchedule => '安排';

  @override
  String get taskMove => '移动';

  @override
  String get taskChangeProject => '更改项目';

  @override
  String get taskDuplicate => '复制';

  @override
  String get taskDuplicateTitle => '复制任务';

  @override
  String get taskDuplicateSelectedOnly => '仅所选任务';

  @override
  String get taskDuplicateWithSubtasks => '包含子任务';

  @override
  String get taskWeekend => '本周末';

  @override
  String get taskNextWeek => '下周';

  @override
  String get taskEnterDue => '输入截止日期或时间';

  @override
  String get taskInvalidDue => '请输入有效的日期或时间';

  @override
  String get taskClearDue => '清除截止日期';

  @override
  String get taskDeleteSelectedTitle => '删除所选任务？';

  @override
  String get taskDeleteSelectedMessage => '你可以在 7 秒内撤销此操作。';

  @override
  String get taskCompleteSelected => '完成所选任务';

  @override
  String get taskReopenSelected => '重新打开所选任务';

  @override
  String taskActionFailedCount(int count) {
    return '有 $count 项任务无法更新';
  }

  @override
  String get voiceCollapse => '收起语音面板';

  @override
  String get voiceExpand => '展开语音面板';

  @override
  String get voiceMovePanel => '移动语音面板';

  @override
  String get themeClassic => '经典';

  @override
  String get themeOcean => '海洋';

  @override
  String get themeForest => '森林';

  @override
  String get themeCustomize => '自定义';

  @override
  String get themeEditorTitle => '编辑主题';

  @override
  String get themeLivePreview => '更改会立即显示在整个应用中。取消将恢复之前的主题。';

  @override
  String get themeSaveError => '无法保存主题。你的更改仍保留在编辑器中，请重试。';

  @override
  String get themeLoadError => '无法加载你的主题。';

  @override
  String get themeColorsSurfaces => '背景与表面';

  @override
  String get themeColorsText => '文字';

  @override
  String get themeColorsAccent => '强调色';

  @override
  String get themeColorsStatus => '状态颜色';

  @override
  String get themeInvalidHex => '请输入六位 HEX 颜色，例如 #2563EB。';

  @override
  String get themeLowContrast => '对比度较低：部分文字可能难以阅读。';

  @override
  String get themePreviewTask => '规划你的一天';

  @override
  String get themePreviewSecondary => '每天专注一点。';

  @override
  String get themeColorCanvas => '背景';

  @override
  String get themeColorSurface => '表面';

  @override
  String get themeColorSurfaceTint => '次要表面';

  @override
  String get themeColorSurfaceHover => '悬停表面';

  @override
  String get themeColorPrimaryText => '主要文字';

  @override
  String get themeColorSecondaryText => '次要文字';

  @override
  String get themeColorMutedText => '弱化文字';

  @override
  String get themeColorBorder => '边框';

  @override
  String get themeColorAccent => '强调文字与图标';

  @override
  String get themeColorAccentFill => '强调填充';

  @override
  String get themeColorAccentTint => '柔和强调填充';

  @override
  String get themeColorWarning => '警告';

  @override
  String get themeColorInfo => '信息';

  @override
  String get themeColorSuccess => '成功';

  @override
  String get themeColorError => '错误';

  @override
  String get themeColorOverdue => '逾期';

  @override
  String get themeColorOnAccent => '强调填充上的文字';

  @override
  String get themeColorOnError => '错误填充上的文字';

  @override
  String get todayShowTaskDetails => '显示任务详情';

  @override
  String todayTaskSummary(int tasks, int planned, String time) {
    return '$tasks 个任务 · 计划 $planned 次专注 · 已专注 $time';
  }

  @override
  String get todayFocusingOn => '正在专注';

  @override
  String get openFocus => '打开 Focus';

  @override
  String todayCompletedTasks(int count) {
    return '今日已完成 · $count';
  }

  @override
  String get sidebarDaily => '日常';

  @override
  String get sidebarViews => '视图';

  @override
  String get quickAddResetDetails => '使用默认值';

  @override
  String get quickAddChangeTime => '更改时间';

  @override
  String get quickAddProjectNameUnsupported => '无法原样插入此项目名称。';

  @override
  String get themeSepia => '复古棕';

  @override
  String get themeGraphite => '石墨';

  @override
  String get themeCustom => 'Custom';

  @override
  String get themeResetToClassic => '重置为经典';

  @override
  String get themeBackgroundKindTitle => '背景';

  @override
  String get themeBackgroundColor => '颜色';

  @override
  String get themeBackgroundPhoto => '照片';

  @override
  String get themeBackgroundGlass => 'macOS 玻璃';

  @override
  String get themeBackgroundGlassHint =>
      '应用于整个应用和快速添加。模糊效果由 macOS 控制；滑块用于调整调色板色调。';

  @override
  String get themeBackgroundGlassUnavailable => '仅在 macOS 应用中可用。此平台将使用纯色背景。';

  @override
  String get themeBackgroundTitle => '背景图片';

  @override
  String get themeBackgroundMainOnly => '仅主区域';

  @override
  String get themeBackgroundWholeApp => '整个应用';

  @override
  String get themeBackgroundSeparate => '独立背景';

  @override
  String get themeBackgroundMain => '主区域';

  @override
  String get themeBackgroundSidebar => '侧边栏';

  @override
  String get themeBackgroundQuickAdd => '快速添加';

  @override
  String get themeBackgroundChoose => '选择照片';

  @override
  String get themeBackgroundReplace => '替换照片';

  @override
  String get themeBackgroundRemove => '移除照片';

  @override
  String get themeBackgroundDim => '调暗';

  @override
  String get themeBackgroundBlur => '模糊';

  @override
  String get themeBackgroundEmpty => '无照片';

  @override
  String get themeBackgroundImageError => '无法打开此图片。请选择其他照片。';

  @override
  String get themeBackgroundTooLarge => '请选择不超过 50 MB 的图片。';

  @override
  String get themeBackgroundLoading => '正在准备图片…';

  @override
  String get settingsTaskListStyle => '任务行样式';

  @override
  String get settingsTaskListStyleDescription => '选择新布局或保留熟悉的经典任务行。';

  @override
  String get settingsTaskListModern => '现代';

  @override
  String get settingsTaskListClassic => '经典';

  @override
  String get settingsTaskRowSpacing => '任务间距';

  @override
  String get settingsTaskRowSpacingCompact => '紧凑';

  @override
  String get settingsTaskRowSpacingComfortable => '舒适';

  @override
  String get settingsTaskRowSpacingSpacious => '宽松';

  @override
  String get settingsSaveError => '无法保存设置。请重试。';

  @override
  String get focusCompletionCompleteAndNext => '完成并开始下一项';

  @override
  String get focusCompletionStartNext => '开始下一项任务';

  @override
  String get focusCompletionRetry => '重试';

  @override
  String get searchAllProjects => '所有项目';

  @override
  String get searchStatusOpen => '未完成';

  @override
  String get searchStatusCompleted => '已完成';

  @override
  String get searchStatusAll => '所有状态';

  @override
  String get searchClearFilters => '清除筛选';

  @override
  String get searchEmptyDescription => '按标题或描述查找任务，再按项目或状态筛选。';

  @override
  String get searchNoMatchesDescription => '尝试其他关键词或清除筛选。也可以将这段文字创建为新任务。';

  @override
  String get searchCreateTask => '用此文字创建任务';

  @override
  String get taskListLoadError => '无法加载任务。请重试。';

  @override
  String get inboxEmptyTitle => '收件箱已清空';

  @override
  String get inboxEmptyDescription => '在这里记录想法，稍后再决定何时处理。';

  @override
  String get todayEmptyTitle => '今天还没有安排';

  @override
  String get todayEmptyDescription => '添加一项任务，开始今天的计划。';

  @override
  String get todayEmptyCompletedTitle => '今日列表已清空';

  @override
  String get todayEmptyCompletedDescription => '已完成的任务保留在下方。准备好后再添加下一项。';

  @override
  String get projectEmptyTitle => '此项目还没有任务';

  @override
  String get projectEmptyDescription => '添加迈向项目目标的第一步。';

  @override
  String get commandSearchPlaceholder => '搜索任务、项目和操作';

  @override
  String get commandSearchTasks => '任务';

  @override
  String get commandSearchActions => '操作';

  @override
  String get commandSearchDictateTask => '口述任务';

  @override
  String get commandSearchAllResults => '查看所有结果';

  @override
  String get commandSearchEnablePomo => '启用 Pomo';

  @override
  String get commandSearchDisablePomo => '禁用 Pomo';

  @override
  String get commandSearchHint => '↑ ↓ 选择 · Enter 打开 · Esc 关闭';

  @override
  String get commandSearchNoMatches => '没有匹配的任务或项目。';

  @override
  String get overdueTitle => '已逾期';

  @override
  String overdueTaskCount(int count) {
    return '$count 个逾期任务';
  }

  @override
  String get overdueReview => '处理';

  @override
  String get overdueEmpty => '没有逾期任务';

  @override
  String get taskFocusSwitchTitle => '切换专注任务？';

  @override
  String taskFocusSwitchMessage(String task) {
    return '当前专注将停止。要开始专注于“$task”吗？';
  }

  @override
  String get taskFocusSwitchConfirm => '切换';

  @override
  String get labelIcon => '标签图标';

  @override
  String get labelUpdateFailed => '无法更新标签，请重试。';

  @override
  String get labelNotFound => '未找到标签';

  @override
  String get labelTasksSubtitle => '所有项目中带有此标签的任务';

  @override
  String labelIconOption(String icon) {
    String _temp0 = intl.Intl.selectLogic(icon, {
      'tag': '标签',
      'bookmark': '书签',
      'flag': '旗帜',
      'bolt': '螺栓',
      'lightbulb': '灯泡',
      'clock': '时钟',
      'bell': '铃铛',
      'pin': '图钉',
      'phone': '电话',
      'mail': '邮件',
      'link': '链接',
      'wrench': '扳手',
      'other': '标签',
    });
    return '$_temp0';
  }

  @override
  String get addSubproject => '创建子项目';

  @override
  String get moveProject => '移动项目';

  @override
  String get projectTopLevel => '顶层';

  @override
  String get projectMoveUp => '上移';

  @override
  String get projectMoveDown => '下移';

  @override
  String projectParentName(String name) {
    return '父项目：$name';
  }

  @override
  String deleteProjectWithChildrenConfirmation(String name) {
    return '删除“$name”？其子项目将上移一级。只有此项目中的任务会移至 Inbox。';
  }

  @override
  String get accountNickname => '昵称';

  @override
  String get accountChangeNickname => '修改昵称';

  @override
  String get accountNicknameSaveError => '无法保存昵称，请重试。';

  @override
  String get notificationTaskStarting => '任务开始';

  @override
  String get notificationReturnTitle => 'Pomo 想你了';

  @override
  String get notificationReturnBody => '如果还有精力，完成一件小任务吧。';

  @override
  String get notificationReturnTitle2 => 'Pomo 来问候你';

  @override
  String get notificationReturnBody2 => '从清单里选最简单的一项，完成一件就够了。';

  @override
  String get notificationReturnTitle3 => 'Pomo 陪着你';

  @override
  String get notificationReturnBody3 => '可以先做一件今天能够完成的任务。';

  @override
  String get notificationReturnTitle4 => '和 Pomo 一起度过夜晚';

  @override
  String get notificationReturnBody4 => '完成一件任务，也是很好的进展。';

  @override
  String get notificationReturnTitle5 => 'Pomo 提醒你';

  @override
  String get notificationReturnBody5 => '看看清单，选一件今晚做得到的事。';

  @override
  String get notificationFocusChannel => '专注';

  @override
  String get notificationFocusDescription => '专注时段完成通知';

  @override
  String get notificationReturnChannel => '回归提醒';

  @override
  String get notificationReturnDescription => '温和提醒你回到 Pomodoist';

  @override
  String get notificationTaskChannel => '任务开始';

  @override
  String get notificationTaskDescription => '任务开始通知';

  @override
  String get notificationOpenApp => '打开 Pomodoist';

  @override
  String get notificationFocusCompleted => '专注时段已完成';

  @override
  String get notificationLongBreakCompleted => '长休息已结束';

  @override
  String get notificationBreakCompleted => '休息已结束';

  @override
  String get updateTitle => 'Pomodoist 更新';

  @override
  String get updateAction => '更新';

  @override
  String get updateCheck => '检查更新';

  @override
  String get updateSettings => '更新';

  @override
  String get updateReceiveRc => '接收候选版本（RC）';

  @override
  String get updateStableChannel => '渠道：稳定版本';

  @override
  String get updateRcChannel => '渠道：稳定版本和 RC';

  @override
  String get updateRcHelp => 'RC 版本可能存在错误，不包含 Alpha 和 Beta 版本。';

  @override
  String get updateRestart => '应用将重新启动，你的数据会保留。';

  @override
  String get updateNotes => '更新说明';

  @override
  String get updateOwnerManaged => '此版本由其所有者更新，以保留服务器配置。请向其索取最新版本。';

  @override
  String get updateUnsupported => '自动更新适用于官方 Linux AppImage。其他版本请通过软件包管理器更新。';

  @override
  String updateVersion(String value) {
    return '版本 $value';
  }

  @override
  String get updatePhaseIdle => '你可以随时检查更新。';

  @override
  String get updatePhaseChecking => '正在检查版本…';

  @override
  String get updatePhaseAvailable => '有新版本可用';

  @override
  String get updatePhaseDownloading => '正在下载更新…';

  @override
  String get updatePhaseVerifying => '正在验证完整性…';

  @override
  String get updatePhaseInstalling => '正在准备安装和重启…';

  @override
  String get updatePhaseUpToDate => '你已安装最新兼容版本。';

  @override
  String get updatePhaseFailed => '无法完成更新';

  @override
  String achievementFocusSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完成 $count 次工作专注',
      one: '完成 1 次工作专注',
    );
    return '$_temp0';
  }

  @override
  String achievementTaskSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完成 $count 个任务',
      one: '完成 1 个任务',
    );
    return '$_temp0';
  }

  @override
  String get achievementDayNotWastedSubtitle => '一天内完成一次专注和一个任务';

  @override
  String get achievementFocusPlusCheckSubtitle => '一天内完成 3 次专注和 3 个任务';

  @override
  String get achievementNoFussSubtitle => '一天内不中止地完成 5 次专注';

  @override
  String get achievementCleanEntrySubtitle => '在关联专注结束后完成任务';

  @override
  String get achievementTomatoClosedSubtitle => '在工作专注当天完成对应任务';

  @override
  String achievementTitle(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'focus_1': '第一颗番茄',
      'focus_5': '热身',
      'focus_10': '找到专注',
      'focus_25': '番茄班次',
      'focus_50': '模式开启',
      'focus_100': '红带',
      'focus_250': '深深扎根',
      'focus_500': '计时器权威',
      'focus_1000': '第一千颗番茄',
      'focus_5000': '专注农夫',
      'focus_10000': '注意力种植园',
      'focus_50000': '番茄帝国',
      'focus_100000': '红色超级大脑',
      'focus_1000000': '番茄奇点',
      'task_1': '第一个勾',
      'task_5': '清单动摇了',
      'task_10': '开心的复选框',
      'task_25': '清理积压',
      'task_50': '勾选大师',
      'task_100': '收尾能手',
      'task_250': '清单尽在掌握',
      'task_500': '办公室完胜',
      'task_1000': '一千个勾',
      'task_5000': '胜利档案员',
      'task_10000': '勾选机器',
      'task_50000': '问题解决局',
      'task_100000': '清单主宰',
      'task_1000000': '最后一个勾',
      'combo_day_not_wasted': '今天没白过',
      'combo_focus_plus_check': '专注 + 勾选',
      'combo_no_fuss': '从容不迫',
      'combo_clean_entry': '顺利完成',
      'combo_tomato_closed_question': '番茄解决了',
      'other': '成就',
    });
    return '$_temp0';
  }

  @override
  String get focusPresetDeepWork => '深度工作';

  @override
  String get focusPresetShortSprint => '短时冲刺';

  @override
  String csvImportIssueRow(int row, String message) {
    return '第 $row 行：$message';
  }

  @override
  String csvImportIssueMessage(String code, String value) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'fileTooLarge': 'CSV 文件超过 16 MiB。',
      'invalidUtf8': 'CSV 必须使用有效的 UTF-8 编码。',
      'missingHeader': '缺少 CSV 表头。',
      'malformed': 'CSV 格式不正确。',
      'unknownHeader': '未知表头“$value”。',
      'duplicateHeader': '表头“$value”重复。',
      'contentHeaderRequired': '必须包含 content 表头。',
      'tooManyTasks': 'CSV 最多包含 1000 个任务。',
      'tooManyFields': '此行字段数多于表头。',
      'contentRequired': 'content 为必填项。',
      'invalidPriority': 'priority 必须是 1 到 4 的整数。',
      'invalidDate': '$value 必须使用 YYYY-MM-DD 格式。',
      'mixedSchedule': '不能同时指定到期日期和定时日程。',
      'timedFieldsRequired': '定时日程需要 start_at、end_at 和 time_zone。',
      'invalidTimestamp': '$value 必须是带有明确 UTC 偏移的 RFC3339 时间。',
      'invalidTimeZone': 'time_zone 必须是有效的 IANA 名称。',
      'endBeforeStart': 'end_at 必须晚于 start_at。',
      'invalidWeekdays':
          'recurrence_weekdays — 仅适用于 week，请用 | 分隔 1 至 7 之间不重复的数字。',
      'invalidRecurrence': 'recurrence 必须是 day、week 或 month。',
      'invalidInteger': '$value 必须是 1 到 999 的整数。',
      'intervalWithoutRecurrence': 'recurrence_interval 需要 recurrence。',
      'recurrenceWithoutSchedule': 'recurrence 需要日程。',
      'doneTask': '无法导入已完成的任务。',
      'invalidKey': '$value 格式不正确。',
      'empty': 'CSV 中没有任务。',
      'duplicateKey': '键“$value”重复。',
      'parentCycle': 'parent_key 引用形成循环。',
      'missingParent': 'parent_key“$value”不存在。',
      'childProject': '子任务必须与父任务属于同一项目。',
      'other': '无法导入该文件。',
    });
    return '$_temp0';
  }

  @override
  String billingOfferDays(int count) {
    return '$count 天';
  }

  @override
  String billingOfferMonths(int count) {
    return '$count 个月';
  }

  @override
  String billingOfferYears(int count) {
    return '$count 年';
  }

  @override
  String billingTrialFree(String duration) {
    return '免费试用 $duration';
  }

  @override
  String billingTrialRenewal(String price) {
    return '之后为 $price。除非取消，否则将自动续订。';
  }

  @override
  String get billingReturnBadge => '重返 Pro';

  @override
  String billingReturnSubtitle(String duration, String price) {
    return '优惠持续 $duration，之后为 $price。除非取消，否则将自动续订。';
  }

  @override
  String billingReturnPending(String date) {
    return '你的优惠已保留至 $date。如果取消了购买，可在此时间之后重试。';
  }

  @override
  String get billingReturnFailed => '无法验证回归优惠。请重试以检查折扣。';

  @override
  String get billingTryFree => '免费试用';

  @override
  String get collaborationShareProject => '共享项目';

  @override
  String get collaborationShareIntro => '邀请他人一起处理此项目。成员可以编辑，观察者只能查看。';

  @override
  String get collaborationShareStart => '共享';

  @override
  String get collaborationShareInProgress => '正在共享…同步最近的更改';

  @override
  String get collaborationMembers => '成员';

  @override
  String get collaborationPendingInvitations => '待处理的邀请';

  @override
  String get collaborationRevoke => '撤销';

  @override
  String get collaborationPublicLink => '公开链接';

  @override
  String get collaborationPublicLinkHint => '任何拥有链接的人都可以查看此项目';

  @override
  String get collaborationCopyLink => '复制链接';

  @override
  String get collaborationLeaveProject => '退出项目';

  @override
  String get collaborationDeleteSharedProject => '为所有人删除';

  @override
  String get collaborationMakePrivate => '设为私有';

  @override
  String get collaborationOwner => '所有者';

  @override
  String get collaborationTransferOwnership => '转移所有权';

  @override
  String get collaborationRemoveMember => '移除成员';

  @override
  String get collaborationEmail => '电子邮件';

  @override
  String get collaborationInvite => '邀请';

  @override
  String get collaborationProjectShared => '项目已共享';

  @override
  String get collaborationInviteEmailFailed => '邀请已保存，但邮件发送失败';

  @override
  String collaborationInviteSent(String email) {
    return '邀请已发送至 $email';
  }

  @override
  String get collaborationInvitationRevoked => '邀请已撤销';

  @override
  String get collaborationRoleUpdated => '角色已更新';

  @override
  String collaborationRemoveConfirm(String name) {
    return '将 $name 移除此项目？';
  }

  @override
  String get collaborationMemberRemoved => '成员已移除';

  @override
  String collaborationTransferConfirm(String name) {
    return '将 $name 设为项目所有者？';
  }

  @override
  String get collaborationOwnershipTransferred => '所有权已转移';

  @override
  String get collaborationLeaveConfirm => '退出此共享项目？';

  @override
  String get collaborationLeftProject => '你已退出项目';

  @override
  String get collaborationDeleteSharedConfirm => '为所有成员删除此共享项目？此操作无法撤销。';

  @override
  String get collaborationSharedProjectDeleted => '共享项目已删除';

  @override
  String get collaborationMakePrivateConfirm => '停止共享此项目？';

  @override
  String get collaborationMakePrivateDescription =>
      '项目及其内容将回到你的个人账户，其他参与者会立即失去访问权限。';

  @override
  String get collaborationProjectMadePrivate => '项目已恢复为私有';

  @override
  String get collaborationLinkCopied => '链接已复制';

  @override
  String get collaborationRoleAdministrator => '管理员';

  @override
  String get collaborationRoleMember => '成员';

  @override
  String get collaborationRoleObserver => '观察者';

  @override
  String get collaborationForbidden => '你没有权限执行此操作';

  @override
  String get collaborationSignedOut => '登录后使用共享项目';

  @override
  String get collaborationUnavailable => '共享项目当前不可用';

  @override
  String get collaborationError => '出现错误，请重试';

  @override
  String get collaborationSyncPending => '共享前请完成此项目的同步';

  @override
  String get collaborationMemberFallback => '成员';

  @override
  String get collaborationInboxTitle => '共享项目和邀请';

  @override
  String get collaborationInboxSubtitle => '接受邀请并查看共享项目动态';

  @override
  String get collaborationInvitations => '邀请';

  @override
  String get collaborationNoInvitations => '没有待处理的邀请';

  @override
  String get collaborationAccept => '接受';

  @override
  String get collaborationNotifications => '通知';

  @override
  String get collaborationMarkAllRead => '全部标为已读';

  @override
  String get collaborationNoNotifications => '没有通知';

  @override
  String get collaborationNotificationInvitation => '共享项目邀请';

  @override
  String get collaborationNotificationDiscussion => '共享项目中的新评论';

  @override
  String get collaborationNotificationAssignment => '你被分配了一项任务';

  @override
  String get collaborationNotificationGeneric => '共享项目动态';

  @override
  String get collaborationInvitationAccepted => '已接受邀请';

  @override
  String get collaborationAssignees => '负责人';

  @override
  String get collaborationEditAssignees => '编辑负责人';

  @override
  String get collaborationNoAssignees => '无负责人';

  @override
  String get collaborationComments => '评论';

  @override
  String get collaborationCommentHint => '写评论';

  @override
  String get collaborationCommentSend => '发送';

  @override
  String get collaborationCommentDelete => '删除评论';

  @override
  String get collaborationSharedBadge => '共享项目';

  @override
  String get collaborationJoinTitle => '项目邀请';

  @override
  String get collaborationJoinDescription => '你已被邀请加入一个共享项目。接受邀请即可将其添加到你的项目。';

  @override
  String get collaborationJoinRole => '你的角色';

  @override
  String get collaborationJoinAccept => '接受邀请';

  @override
  String get collaborationJoinOpenProject => '打开项目';

  @override
  String get collaborationJoinInvalid => '此邀请链接无效';

  @override
  String get collaborationJoinUnavailable => '此邀请已不适用于你的账户';

  @override
  String get collaborationPublicNotice => '由 Pomodoist 成员共享的只读视图';

  @override
  String get collaborationPublicUnavailable => '此共享链接已不可用';

  @override
  String get collaborationPublicEmpty => '尚未共享任何内容';

  @override
  String get collaborationPublicOpen => '打开 Pomodoist';

  @override
  String get collaborationPublicTasks => '任务';

  @override
  String get projectInfoTitle => '关于项目';

  @override
  String get projectInfoPersonal => '个人项目';

  @override
  String get projectInfoYou => '你';

  @override
  String get focusSessionDisplay => '专注轮次显示';

  @override
  String get focusSessionCompact => '紧凑';

  @override
  String get focusSessionIcons => '图标';

  @override
  String focusNextInterval(String phase, String duration) {
    return '下一项：$phase · $duration';
  }

  @override
  String get bottomNavigationEditingTitle => '编辑底部面板';

  @override
  String get bottomNavigationEditingHelp => '拖动下方图标或使用箭头调整顺序。点击图标即可替换。';

  @override
  String get bottomNavigationReplace => '替换为';

  @override
  String get bottomNavigationEditHint => '长按以自定义底部面板。';

  @override
  String get settingsBottomNavigation => '底部导航';

  @override
  String get settingsBottomNavigationDescription =>
      '选择最多五个板块、排列顺序和导航样式。保存在此设备上。';

  @override
  String get settingsBottomNavigationSoft => '柔和强调';

  @override
  String get settingsBottomNavigationLabels => '显示标签';

  @override
  String get settingsBottomNavigationPreview => '预览';

  @override
  String get settingsBottomNavigationEmpty => '底部导航栏已隐藏。仍可通过顶部菜单访问所有板块和此设置。';

  @override
  String settingsBottomNavigationCount(int count, int max) {
    return '已选 $count 个板块，最多 $max 个';
  }

  @override
  String get settingsBottomNavigationEarlier => '向前移动';

  @override
  String get settingsBottomNavigationLater => '向后移动';

  @override
  String get settingsBottomNavigationAdd => '添加板块';

  @override
  String get settingsBottomNavigationClear => '全部移除';

  @override
  String get settingsBottomNavigationDefaults => '恢复默认';

  @override
  String get settingsBottomNavigationLoadError => '无法加载导航设置。请重试。';

  @override
  String get settingsBottomNavigationEdit => '自定义';

  @override
  String get settingsBottomNavigationRemove => '移除';

  @override
  String get editLabel => '编辑标签';

  @override
  String get labelNameTaken => '已存在同名标签';

  @override
  String get labelBulkAdd => '添加到任务';

  @override
  String get labelBulkRemove => '从任务中移除';

  @override
  String get labelColor => '标签颜色';

  @override
  String get taskParentUnavailable => '子任务 · 父任务不可用';

  @override
  String get taskExpandSubtasks => '展开子任务';

  @override
  String get taskCollapseSubtasks => '折叠子任务';

  @override
  String taskAllSubtasksProgress(int completed, int total) {
    return '所有下级任务：已完成 $completed/$total';
  }

  @override
  String get taskOpenParent => '打开父任务';

  @override
  String get taskOpenFullBranch => '打开所有子任务';

  @override
  String taskParentPath(String path) {
    return '所属任务：$path';
  }

  @override
  String get projectViewList => '列表';

  @override
  String get projectViewMap => '地图';

  @override
  String get projectShowCompleted => '显示已完成';

  @override
  String get projectExpandBranch => '展开分支';

  @override
  String get projectCollapseBranch => '折叠分支';

  @override
  String get projectPlaceInside => '移入';

  @override
  String get projectPlaceBefore => '移到前面';

  @override
  String get projectPlaceAfter => '移到后面';

  @override
  String get projectCatalogSearch => '搜索项目和任务';

  @override
  String get settingsTaskBranchStyle => '子任务外观';

  @override
  String get settingsTaskBranchConnected => '连接线';

  @override
  String get settingsTaskBranchGrouped => '分组区块';

  @override
  String get onboardingTasksTitle => '你的列表，你的节奏。';

  @override
  String get onboardingTasksSubtitle => '选择任务的样式和间距。';

  @override
  String get onboardingThemeTitle => '今天是什么颜色？';

  @override
  String get onboardingThemeSubtitle => '选择让你工作舒心的配色。';

  @override
  String get onboardingModernDescription => '突出标题';

  @override
  String get onboardingClassicDescription => '简洁列表';

  @override
  String get onboardingAppearanceHint => '之后可以在设置中随时更改。';

  @override
  String get onboardingClassicThemeDescription => '熟悉的红色点缀';

  @override
  String get onboardingOceanDescription => '清爽蓝色';

  @override
  String get onboardingForestDescription => '沉静绿色';

  @override
  String get onboardingSepiaDescription => '温暖纸张';

  @override
  String get onboardingGraphiteDescription => '只留必要元素';

  @override
  String get onboardingThemeHint => '之后可以在设置中创建自己的配色和背景。';

  @override
  String get onboardingPreviewSubtask => '记下最初的想法';

  @override
  String get learningTourInvitationTitle => '快速了解 Pomodoist？';

  @override
  String get learningTourInvitationBody => '用大约一分钟了解如何添加任务、使用专注和整理项目。';

  @override
  String get learningTourStart => '开始';

  @override
  String get learningTourLater => '稍后';

  @override
  String get learningTourClose => '关闭导览';

  @override
  String get learningTourSettings => '查看应用导览';

  @override
  String get learningTourAddTask => '点击“添加任务”，了解新任务从哪里开始。无需保存测试任务。';

  @override
  String get learningTourFocusNavigation => '打开专注，了解如何开始工作时段。';

  @override
  String get learningTourFocusReady => '选择任务，按时间段专注工作。现在无需启动计时器。';

  @override
  String get learningTourProjectsNavigation => '打开项目，了解相关任务放在哪里。';

  @override
  String get learningTourProjectsReady => '项目将同一目标的任务集中在一起。';

  @override
  String get learningTourSkipStep => '跳过此步';

  @override
  String get learningTourOpenAddTask => '打开添加任务';

  @override
  String get learningTourOpenFocus => '打开专注';

  @override
  String get learningTourOpenProjects => '打开项目';

  @override
  String get filesTitle => '文件';

  @override
  String get filesAdd => '添加文件';

  @override
  String get filesEmpty => '暂无文件';

  @override
  String get filesSearch => '搜索文件';

  @override
  String get filesList => '列表';

  @override
  String get filesGallery => '图库';

  @override
  String get filesAllTogether => '全部汇总';

  @override
  String get filesByTask => '按任务';

  @override
  String get filesProjectGroup => '项目文件';

  @override
  String get filesAllTypes => '所有类型';

  @override
  String get filesImages => '图片';

  @override
  String get filesDocuments => '文档';

  @override
  String get filesOther => '其他文件';

  @override
  String get filesDownload => '下载';

  @override
  String get filesDelete => '删除文件';

  @override
  String get filesDeleteConfirm => '永久删除此文件？';

  @override
  String get filesUploadFailed => '上传失败，请重试。';

  @override
  String get filesRetry => '重试';

  @override
  String get filesProRequired => '上传文件需要 Pro。';

  @override
  String get filesReadOnly => '您拥有只读权限。';

  @override
  String get filesUnavailable => '文件存储不可用，请检查连接后重试。';

  @override
  String get filesSignIn => '登录以访问文件。';

  @override
  String get filesTooLarge => '文件大小不得超过 20 MB。';

  @override
  String get filesQuotaExceeded => '已达到文件上传限额。';

  @override
  String get filesDeleteProjectWarning => '直接附加到此项目的文件将被永久删除。';

  @override
  String get filesUpload => '正在上传';

  @override
  String get filesFinish => '正在完成上传';

  @override
  String get filesLoadError => '无法加载文件。';

  @override
  String get filesPreview => '预览';

  @override
  String get settingsTaskCard => '任务卡片';

  @override
  String get settingsTaskCardTabs => '选项卡';

  @override
  String get settingsTaskCardDescriptionFirst => '描述优先';

  @override
  String get taskDetailsTab => '详情';

  @override
  String get taskDiscussionTab => '讨论';

  @override
  String get taskProperties => '属性';

  @override
  String get filesGrouping => '分组';

  @override
  String get taskDescriptionHint => '添加描述';

  @override
  String get projectMapExpand => '全屏展开地图';

  @override
  String get projectMapCollapse => '退出地图全屏';

  @override
  String get navHabits => '习惯';

  @override
  String get habitsSubtitle => '每天一小步';

  @override
  String get habitHistory => '最近5天';

  @override
  String get habitNotScheduled => '未安排';

  @override
  String get habitsCompletedLabel => '已完成的习惯';

  @override
  String get habitNew => '新建习惯';

  @override
  String get habitEdit => '编辑习惯';

  @override
  String get habitsActive => '进行中';

  @override
  String get habitsFinished => '已结束';

  @override
  String get habitsEmpty => '添加你的第一个习惯。';

  @override
  String get habitsFinishedEmpty => '暂无已结束的习惯。';

  @override
  String get habitsFuture => '未来日期仅可查看。';

  @override
  String get habitName => '习惯名称';

  @override
  String get habitDaily => '每天';

  @override
  String get habitWeekdays => '选择星期';

  @override
  String get habitFrequency => '计划';

  @override
  String get habitTarget => '每天次数';

  @override
  String get habitStart => '开始日期';

  @override
  String get habitEnd => '结束日期';

  @override
  String get habitForever => '无限期';

  @override
  String get habitCustom => '选择日期';

  @override
  String get habitProject => '项目';

  @override
  String get habitNoProject => '无项目';

  @override
  String get habitReminder => '提醒';

  @override
  String get habitReminderTime => '提醒时间';

  @override
  String get habitReminderDenied => '通知已关闭。请在系统设置中允许通知。';

  @override
  String get habitReminderUnavailable => '此平台不支持后台提醒。';

  @override
  String get habitReminderFailed => '无法更新提醒，请重试。';

  @override
  String get habitDeleteConfirm => '删除此习惯及其历史记录？';

  @override
  String get habitLoadError => '无法加载习惯。';

  @override
  String get habitSaveError => '无法保存。请检查输入并重试。';

  @override
  String get habitAddCheckIn => '增加一次完成';

  @override
  String get habitUndoCheckIn => '撤销最后一次完成';

  @override
  String get habitPreviousWeek => '上一周';

  @override
  String get habitNextWeek => '下一周';

  @override
  String get notificationHabitChannel => '习惯';

  @override
  String get notificationHabitDescription => '未完成习惯的提醒';

  @override
  String get notificationHabitTitle => '该完成习惯了';

  @override
  String habitsSummary(int completed, int planned) {
    return '已完成 $completed/$planned 个习惯';
  }

  @override
  String habitDurationDays(int days) {
    return '$days 天';
  }

  @override
  String get settingsAppearancePreview => '预览';

  @override
  String get settingsPreviewProject => '个人';

  @override
  String get settingsPreviewLongTask => '准备资料并规划下一步';

  @override
  String get settingsPreviewCompletedTask => '检查笔记';

  @override
  String get habitsRemaining => '待完成';

  @override
  String get habitsDone => '已完成';

  @override
  String get habitsPlanned => '已计划';

  @override
  String get habitDayPeriod => '时段';

  @override
  String get habitPeriodAutomatic => '自动';

  @override
  String get habitPeriodAnytime => '全天';

  @override
  String get habitPeriodNight => '深夜';

  @override
  String get habitPeriodMultipleReason => '目标包含一天中的多次重复。';

  @override
  String get habitPeriodNoTimeReason => '未设置提醒时间。';

  @override
  String get habitPeriodReminderReason => '根据提醒时间分组。';

  @override
  String habitPeriodExplanation(String period, String reason) {
    return '$period：$reason';
  }

  @override
  String get habitPeriodCustom => '按时段';

  @override
  String get habitPeriodTargetsHint => '选择一个或多个时段，并为每个时段设置目标。每日总目标：1–99。';

  @override
  String get accountAvatar => '头像';

  @override
  String get accountChangeAvatar => '更改头像';

  @override
  String get accountAvatarInput => '输入或粘贴表情符号';

  @override
  String get accountAvatarHint => '在下方选择表情符号，或从键盘粘贴。';

  @override
  String get accountAvatarInvalid => '请输入一个表情符号。';

  @override
  String get accountAvatarSaveError => '无法保存头像，请重试。';

  @override
  String get accountAvatarReset => '重置头像';

  @override
  String get accountAvatarSkinTone => '肤色';

  @override
  String get accountAvatarSmileys => '笑脸和人物';

  @override
  String get accountAvatarAnimals => '动物和自然';

  @override
  String get accountAvatarFood => '食物和饮料';

  @override
  String get accountAvatarActivities => '活动';

  @override
  String get accountAvatarTravel => '旅行和地点';

  @override
  String get accountAvatarObjects => '物品';

  @override
  String get accountAvatarSymbols => '符号';

  @override
  String get accountAvatarFlags => '旗帜';

  @override
  String get reportsPlanEstimates => '今天或更早到期的未完成任务的预计时段数';

  @override
  String get reportsDayInProgress => '今天尚未结束';

  @override
  String get reportsFocusStats => '专注统计';

  @override
  String get reportsYear => '一年';

  @override
  String get reportsDailyAverage => '日均时长';

  @override
  String get reportsWeekMap => '每周热力图';

  @override
  String get reportsHourHint => '按开始时间统计的平均专注时长';

  @override
  String get reportsTwoHourHint => '按开始时间统计的平均专注时长（每两小时）';

  @override
  String get reportsPeak => '高峰';

  @override
  String get reportsHours => '按小时';

  @override
  String get reportsDays => '按天';

  @override
  String get reportsWeeks => '按周';

  @override
  String get reportsMonths => '按月';

  @override
  String get reportsSessions => '专注次数';

  @override
  String get reportsFilterProject => '按项目筛选';

  @override
  String get reportsTimeByProject => '时间花在哪里';

  @override
  String get reportsNoProject => '无项目';

  @override
  String get reportsNoTask => '无关联任务';

  @override
  String reportsUnavailableName(String name) {
    return '$name（不可用）';
  }

  @override
  String get reportsUnknownProject => '不可用的项目';

  @override
  String get reportsUnknownTask => '不可用的任务';

  @override
  String get reportsNoProjectFocus => '此期间没有已完成的专注会话';

  @override
  String reportsProjectShare(String percent) {
    return '占专注时间的 $percent%';
  }

  @override
  String get habitIcon => '习惯图标';

  @override
  String get habitIconEmoji => '表情符号';

  @override
  String get habitIconIcons => '图标';

  @override
  String get habitIconReset => '重置图标';

  @override
  String habitIconOption(String icon) {
    String _temp0 = intl.Intl.selectLogic(icon, {
      'bookOpen': '阅读',
      'dumbbell': '运动',
      'footprints': '步行',
      'glassWater': '喝水',
      'moon': '睡眠',
      'sun': '阳光',
      'heart': '健康',
      'brain': '学习',
      'apple': '营养',
      'coffee': '咖啡',
      'music': '音乐',
      'pencil': '写作',
      'code': '编程',
      'leaf': '自然',
      'target': '目标',
      'bike': '骑行',
      'other': '习惯图标',
    });
    return '$_temp0';
  }

  @override
  String get settingsSynchronization => '同步';

  @override
  String get settingsRestartSync => '重新启动同步';

  @override
  String get settingsSyncRunning => '正在检查并同步数据…';

  @override
  String get settingsSyncComplete => '同步已完成。';

  @override
  String get settingsSyncPending => '部分更改仍在等待上传或恢复。';

  @override
  String get settingsSyncFailed => '同步尚未完成，将自动重试。';

  @override
  String syncUnresolvedChanges(int rejected, int repair) {
    return '已拒绝：$rejected。等待恢复：$repair。';
  }

  @override
  String get externalCalendars => '外部日历';

  @override
  String get externalCalendarHint => '仅在此设备的日历中以只读方式显示日程。';

  @override
  String get externalCalendarWeb => '仅在此标签页内只读。服务器必须允许浏览器访问（CORS）。';

  @override
  String get externalName => '日历名称';

  @override
  String get externalUsername => '用户名';

  @override
  String get externalPassword => '应用专用密码';

  @override
  String get externalDeviceError => '请检查日历权限和可用的 Android 日历。';

  @override
  String get externalReadError => '无法读取日历。请检查 HTTPS 直链、账号密码和访问权限。';

  @override
  String get externalEvent => '无标题日程';

  @override
  String get outlookCalendarTitle => 'Outlook Calendar';

  @override
  String get calendarDisconnectedSubtitle => '连接 账户以同步计划任务。';

  @override
  String calendarFailed(String message) {
    return 'Calendar 失败：$message';
  }

  @override
  String get calendarAuthRequired => '需要 Calendar 授权。请重新登录并运行立即同步。';

  @override
  String get calendarRateLimited => '已达到 Calendar 请求频率上限。请等待几分钟后再同步。';

  @override
  String get calendarSyncFailed => 'Calendar 同步失败。请稍后重试。';

  @override
  String get calendarUnsupportedEvent => '部分关联事件为重复事件或已被移动。请在日历中修正以恢复同步。';

  @override
  String get settingsFocusSoundTitle => '专注音效';

  @override
  String get settingsFocusSoundSubtitle => '选择专注时段开始、暂停、继续和完成时的音效。';

  @override
  String get settingsFocusSoundPreview => '试听';

  @override
  String get settingsFocusSoundPreviewError => '无法播放示例，请重试。';

  @override
  String get pomoTitle => 'Pomo 伙伴';

  @override
  String get pomoDescription => '桌面上的小伙伴。';

  @override
  String get pomoFocusOnly => '仅在专注期间显示';

  @override
  String get pomoQuiet => '安静模式';

  @override
  String get pomoQuietDescription => '静态反应，无背景动画。';

  @override
  String get pomoReduceMotion => '减少 Pomo 动画';

  @override
  String get pomoShow => '显示 Pomo';

  @override
  String get pomoOpenApp => '打开应用';

  @override
  String get pomoHide => '隐藏 Pomo';

  @override
  String get pomoResetPosition => '重置位置';

  @override
  String get pomoInteract => 'Pomo：互动并切换控制按钮。拖动以移动。';

  @override
  String get pomoQuickAdd => '添加任务';

  @override
  String get pomoError => 'Pomo 无法完成此操作。请在设置中尝试重新显示 Pomo。';

  @override
  String get pomoShowTimer => '显示计时器';

  @override
  String get pomoSettings => 'Pomo 设置';

  @override
  String get pomoSize => '大小';

  @override
  String get pomoSizeDecrease => '缩小 Pomo';

  @override
  String get pomoSizeIncrease => '放大 Pomo';

  @override
  String get pomoSizeReset => '重置为 100%';

  @override
  String pomoSizeEffective(int percent) {
    return '为适应屏幕，当前显示为 $percent%';
  }

  @override
  String get appIconTitle => '应用图标';

  @override
  String get appIconPomo => 'Pomo';

  @override
  String get appIconClassic => '经典';

  @override
  String get appIconError => '无法应用或保存图标。请重试。';

  @override
  String get appIconMacosHint => '在 Pomodoist 运行时更改 Dock 图标。Finder 使用 Pomo。';

  @override
  String get appIconDesktopHint => '更改应用图标和 Pomodoist 快捷方式。固定的副本可能稍后更新。';

  @override
  String get appIconWebHint => '更改标签页图标。已安装的网页应用图标由浏览器管理。';

  @override
  String get quickAddFocusEstimate => '番茄钟预估';

  @override
  String quickAddEstimatedPomodoros(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个番茄钟',
    );
    return '$_temp0';
  }

  @override
  String get quickAddDecreaseEstimate => '减少预估';

  @override
  String get quickAddIncreaseEstimate => '增加预估';

  @override
  String get quickAddEstimateRange => '请输入 1 到 999 之间的整数。';

  @override
  String quickAddEstimateFocusTime(
    String count,
    String workMinutes,
    String totalMinutes,
  ) {
    return '$count × $workMinutes 分钟 = 专注 $totalMinutes 分钟';
  }

  @override
  String get quickAddEstimateAutomatic => '根据任务时长计算';

  @override
  String get quickAddClearEstimate => '清除预估';

  @override
  String get pomoLinuxChecking => '正在检查桌面环境…';

  @override
  String pomoLinuxUnavailable(String environment) {
    return 'Pomo 尚不支持您的桌面环境：$environment。请发送邮件至 support@pomodoist.com，并附上环境信息。';
  }

  @override
  String get pomoLinuxWrite => '写邮件';

  @override
  String get pomoLinuxCopyDetails => '复制环境信息';

  @override
  String get pomoLinuxCopied => '已复制环境信息。';

  @override
  String get pomoLinuxMailError =>
      '无法打开邮件应用。请复制环境信息并发送至 support@pomodoist.com。';

  @override
  String get pomoLinuxDisplayMode => 'Pomo 显示屏';

  @override
  String get pomoLinuxFollowUser => '跟随我使用的屏幕';

  @override
  String get pomoLinuxPinned => '选择显示器';

  @override
  String get pomoLinuxMonitor => '显示器';

  @override
  String get pomoLinuxSelectMonitor => '请选择显示器';

  @override
  String pomoLinuxMonitorUnavailable(String monitor) {
    return '$monitor（已断开）';
  }

  @override
  String get pomoLinuxCrossDisplayDrag => '允许在显示器之间拖动';

  @override
  String get pomoLinuxCrossDisplayDragDescription => '将 Pomo 拖到其他显示器，无需更改显示模式。';

  @override
  String get pomoLinuxCrossDisplayDragPinned => 'Pomo 将留在所选显示器上。拖动偏好将保留用于自动模式。';

  @override
  String get pomoLinuxWorkspaceFollow => '在 Sway 中，Pomo 会跟随当前活动工作区。';

  @override
  String get pomoLinuxFollowUnavailable =>
      '此环境不支持自动跟随。请选择一个显示器，将 Pomo 固定在该屏幕上。';

  @override
  String get pomoLinuxUnknownEnvironment => '未知桌面环境';

  @override
  String get pomoGnomeInstallDescription =>
      'Pomo 需要 GNOME Shell 扩展才能显示在桌面上。请为当前用户账户安装随附的扩展。';

  @override
  String get pomoGnomeEnableDescription =>
      '请在 GNOME Shell 中启用 Pomo 扩展。如果用户扩展被全局禁用，请先在“扩展”应用中启用它们。';

  @override
  String get pomoGnomeReloginDescription =>
      '扩展已安装。请注销后重新登录，让 GNOME Shell 加载此版本，然后再次检查。';

  @override
  String get pomoGnomeUpdateDescription =>
      '请更新 GNOME Shell 的 Pomo 扩展，以使用此版本的 Pomo。';

  @override
  String get pomoGnomeIncompatibleDescription =>
      '随附的 Pomo 扩展不支持此 GNOME Shell 版本。';

  @override
  String get pomoGnomeErrorDescription =>
      '无法启动 GNOME Shell 的 Pomo 扩展。请检查状态，或复制环境详情以寻求支持。';

  @override
  String get pomoGnomePausedDescription =>
      'Pomo 在 GNOME Shell 中暂时不可用。桌面连接恢复后会重新显示。';

  @override
  String get pomoGnomeInstall => '安装扩展';

  @override
  String get pomoGnomeEnable => '启用扩展';

  @override
  String get pomoGnomeUpdate => '更新扩展';

  @override
  String get pomoGnomeCheckAgain => '再次检查';

  @override
  String get pomoGnomeXWaylandDescription =>
      '此 GNOME 会话中无法使用 XWayland。Pomo 需要 XWayland 和 Shell 扩展。请启用 XWayland 并重启 Pomodoist，然后再次检查。';

  @override
  String get pomoGnomeUserExtensionsDisabledDescription =>
      '此会话中的 GNOME 用户扩展已关闭。请打开“扩展”应用，启用用户扩展，然后再次检查。Pomodoist 不会更改此系统设置。';

  @override
  String get settingsSyncRecoveryTitle => '恢复本地数据';

  @override
  String settingsSyncRecoveryBody(int count, String account) {
    return '在旧的本地存档中找到 $count 条个人记录。与此账户合并前，请确认这些数据属于 $account。云端较新的更改和已确认的删除将保留。存档将作为备份保留。';
  }

  @override
  String get settingsSyncRecoveryConfirm => '恢复我的数据';

  @override
  String get settingsSyncRecoveryFailed => '本地数据恢复尚未完成。存档已保留。请尝试重新启动同步。';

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
  String get distractionBeforeStart => '所选配置将应用于下一次Focus。类别和例外可随时修改。';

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
  String get distractionAutomatic => '自动分类';

  @override
  String get distractionAutomaticDescription => '搜索确定类别，手动选择优先。';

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
  String get blockingTitle => '屏蔽';

  @override
  String get blockingDescription => '选择一个配置，在专注时屏蔽网站和应用。';

  @override
  String blockingRhythm(int work, int short, int long, int count) {
    return '专注 $work 分钟 · 休息 $short 分钟 · 每 $count 轮长休息 $long 分钟';
  }

  @override
  String blockingSharedPresets(String presets) {
    return '规则适用于 $presets';
  }

  @override
  String get blockingProfileMissing => '指定的配置不可用。请重新加载或选择其他配置。';

  @override
  String get blockingWhatToClose => '屏蔽';

  @override
  String get blockingWhatToKeep => 'Always allow';

  @override
  String get blockingBehavior => '何时屏蔽';

  @override
  String blockingProfileName(String name) {
    return '配置“$name”';
  }

  @override
  String get blockingChooseProfile => '选择配置';

  @override
  String get blockingCategories => '类别';

  @override
  String get blockingSites => '网站和应用';

  @override
  String get blockingRuleRemoved => '已删除规则';

  @override
  String get blockingOnDevice => '此设备上的屏蔽';

  @override
  String get blockingMobile => '在这里编辑电脑上使用的配置。此设备不会屏蔽网站或应用。';

  @override
  String get blockingApps => '应用';

  @override
  String get blockingEnabled => '已启用';

  @override
  String get blockingDisabled => '已停用';

  @override
  String get blockingDevices => '此电脑和 Chrome';

  @override
  String get blockingDeviceDetails => '设备与隐私';

  @override
  String get blockingSaving => '正在保存…';

  @override
  String get blockingCurrentFocus => '前往当前 Focus';

  @override
  String get blockingReady => '准备开始';

  @override
  String get shortcutHintsTitle => '快捷键提示';

  @override
  String get shortcutHintsNavigation => '导航';

  @override
  String shortcutHintsHeld(String key) {
    return '正在按住 $key · 松开以隐藏';
  }

  @override
  String shortcutHintsRelease(String key) {
    return '请先松开 $key，再使用这些按键';
  }

  @override
  String get shortcutHintsSwitchFocusView => '切换专注视图';

  @override
  String get shortcutHintsNavigate => '导航';

  @override
  String get shortcutHintsAcceptSuggestion => '接受建议';

  @override
  String get blockingShowAllPresets => '显示全部';

  @override
  String get blockingCollapsePresets => '收起';

  @override
  String get taskNew => '新建任务';

  @override
  String get taskCreateAction => '创建任务';

  @override
  String get taskDescription => '描述';

  @override
  String get taskExpandEditor => '展开编辑器';

  @override
  String get taskCollapseEditor => '收起编辑器';

  @override
  String get taskVisibleToYou => '仅自己可见';

  @override
  String get taskVisibleToTeam => '团队成员可见';

  @override
  String get taskCreatedFilesPending => '任务已创建。请重试上传剩余文件，或从列表中移除后完成。';

  @override
  String get taskFormatBold => '粗体 (Markdown)';

  @override
  String get taskFormatItalic => '斜体 (Markdown)';

  @override
  String get taskFormatList => '项目符号列表';

  @override
  String get taskFormatLink => '链接 (Markdown)';

  @override
  String get settingsShortcutsTogglePomo => '启用 / 停用 Pomo';

  @override
  String get settingsMenuBarTimerTitle => '菜单栏计时器';

  @override
  String get settingsMenuBarTimerClassic => '旧版';

  @override
  String get settingsMenuBarTimerModern => '新版';

  @override
  String get settingsMenuBarTimerError => '无法更新菜单栏计时器，请重试。';

  @override
  String get quickAddEnterEstimate => '输入数量';

  @override
  String quickAddEstimateTotalTime(String minutes) {
    return '专注 $minutes 分钟';
  }

  @override
  String quickAddEstimateInterval(String minutes) {
    return '每次 $minutes 分钟';
  }

  @override
  String get habitCheckIn => '打卡';

  @override
  String get habitWeekHistory => '本周';

  @override
  String habitProgressOn(String date) {
    return '$date进度';
  }

  @override
  String get habitsDayRhythm => '每日节奏';

  @override
  String get habitsProgressCircle => '进度环';

  @override
  String get habitsPresentationError => '无法记住此视图。';

  @override
  String get habitsRemainingToday => '今日待完成';

  @override
  String get habitsCompletedToday => '今日已完成';

  @override
  String habitsRemainingOn(String date) {
    return '$date待完成';
  }

  @override
  String habitsCompletedOn(String date) {
    return '$date已完成';
  }

  @override
  String get habitsProgressCaption => '个习惯已完成';

  @override
  String get priorityUrgent => '紧急';

  @override
  String get priorityHigh => '高';

  @override
  String get priorityNormal => '普通';

  @override
  String get priorityLow => '低';

  @override
  String get pickerDateAndTime => '日期和时间';

  @override
  String get pickerInOneWeek => '一周后';

  @override
  String get pickerEnterTime => '输入时间';

  @override
  String get pickerTimeWheels => '时间滚轮';

  @override
  String pickerMinuteOffset(String offset) {
    return '$offset分钟';
  }

  @override
  String get pickerIncrease => '增加';

  @override
  String get pickerDecrease => '减少';

  @override
  String get taskStatusBlocked => '已阻塞';

  @override
  String get taskStatusUrgent => '紧急';

  @override
  String get blockingControls => '依赖关系与紧急程度';

  @override
  String get blockingUrgent => '对我而言很紧急';

  @override
  String get blockingRepeat => '将后续重复任务保持为紧急';

  @override
  String get blockingCascade => '优先级顺序';

  @override
  String get blockingSearch => '查找前置任务';

  @override
  String get blockingDependency => '等待前置任务';

  @override
  String get blockingPriority => '优先处理高优先级任务';

  @override
  String get blockingUrgentReason => '优先处理紧急任务';

  @override
  String get blockingUnavailable => '此操作不可用。请刷新数据后重试。';

  @override
  String get blockingDeleteWarning => '删除此任务将解除依赖任务的阻塞。';

  @override
  String get blockingNoMatches => '没有可用的前置任务';

  @override
  String get blockingSyncConflictDetails =>
      '由于此任务处于阻塞状态，服务器拒绝将其标记为完成。任务状态已恢复，累计专注时长已保留。';

  @override
  String get blockingSyncConflict => '同步冲突';

  @override
  String get focusDuration => '时长';

  @override
  String focusPlannedDuration(String duration) {
    return '计划 · $duration';
  }

  @override
  String get focusShortenDuration => '−5 分钟';

  @override
  String get focusExtendDuration => '+5 分钟';

  @override
  String get focusFinish => '结束';

  @override
  String get customAnalysisTitle => '任务解析模型';

  @override
  String get customAnalysisSubtitle =>
      '选择将转写文本转换为任务草稿的模型。也可以让已连接的 MCP 智能体在此设备上配置你的模型。';

  @override
  String get customDefault => '默认 · Pomodoist';

  @override
  String get customEndpoint => '自定义 API 或服务器';

  @override
  String get customBaseUrl => '兼容 OpenAI 的 API 基础 URL';

  @override
  String get customInvalidUrl =>
      '请使用 HTTPS，或在 localhost 上使用 HTTP。请勿包含凭据、查询参数或片段。';

  @override
  String get customLocalhost =>
      '在手机上，localhost 指手机本身。如需连接同一网络中的电脑，请输入电脑的 HTTPS 地址。';

  @override
  String get customNormalModel => '标准模型 ID';

  @override
  String get customRequiredModel => '请输入模型 ID。';

  @override
  String get customSmartModel => '智能模型 ID（可选）';

  @override
  String get customSmartFallback => '留空时，智能模式将使用标准模型。';

  @override
  String get customApiKey => 'API 密钥（可选）';

  @override
  String get customRemoveKey => '移除已保存的密钥';

  @override
  String get customBrowserKey => '密钥保存在此标签页的内存中。刷新后请重新输入。';

  @override
  String get customTest => '测试连接';

  @override
  String get customTestOk => '已收到测试任务';

  @override
  String get customSaved => '设置已保存';

  @override
  String get customAccessInfo => '在已付费的月度订阅期内可用。购买年度订阅或终身使用权后可永久使用。';

  @override
  String get customDenied => '访问被拒绝。请检查密钥和模型 ID。';

  @override
  String get customRateLimit => '已达到服务商的请求频率限制。';

  @override
  String get customProviderError => '服务商返回错误。请检查 URL 和模型 ID。';

  @override
  String get customBrowserNetwork => '无法连接。请检查 URL、浏览器权限和服务器的 CORS 设置。';

  @override
  String get customNetwork => '无法连接到服务器。';

  @override
  String get customTimeout => '请求超时。';

  @override
  String get customInvalidResponse => '无法读取模型返回的任务。';

  @override
  String customRouteLocal(String host) {
    return '录音保留在此设备上。转写文本将发送到 $host 以创建任务。';
  }

  @override
  String customRouteCloud(String host) {
    return 'Pomodoist 会将录音发送到 OpenRouter 进行转写，然后将转写文本发送到 $host 以创建任务。';
  }

  @override
  String customRouteApple(String host) {
    return 'Apple 的语音识别服务会处理录音。转写文本将发送到 $host 以创建任务。';
  }

  @override
  String get customUseText => '将文本用作任务';

  @override
  String get customAnalysisFailed => '你的模型未能将此文本转换为任务。';

  @override
  String get customAccessExpired => '目前无法使用自定义模型。';

  @override
  String get customSetupRequired => '如要继续，请在语音输入设置中连接你的模型。';

  @override
  String get focusBlockDistractingSites => '屏蔽分心网站';

  @override
  String get focusWebsiteSettings => '网站设置';

  @override
  String get focusWebsiteConnectBrowser => '连接浏览器';

  @override
  String get focusWebsiteBrowserRequired => '连接浏览器以启用网站屏蔽。';

  @override
  String get focusWebsiteStrictLocked => '结束严格专注后即可关闭网站屏蔽。';

  @override
  String get focusWebsiteLocalDescription =>
      '选择专注期间要屏蔽的网站。列表仅保存在此电脑上，无需账号即可使用。';

  @override
  String get focusWebsiteDomainInstructions => '每行输入一个域名。子域名也会被屏蔽。';

  @override
  String get focusWebsiteInvalidDomain => '请在每行输入有效的网址。';

  @override
  String get focusWebsiteSaveError => '无法保存网站设置。请重试。';

  @override
  String get focusWebsiteSetupError => '无法打开浏览器设置。请重试。';

  @override
  String get focusWebsiteSafariSettings => '打开 Safari 设置';

  @override
  String focusWebsiteApplied(String browser) {
    return '正在 $browser 中屏蔽网站';
  }

  @override
  String focusWebsiteConnected(String browser) {
    return '$browser 已连接';
  }

  @override
  String get focusBlockingTitle => '屏蔽';

  @override
  String get focusBlockingSites => '网站';

  @override
  String get focusBlockingNoAccess => '无权限';

  @override
  String get focusBlockingAllow => '允许';

  @override
  String get focusBlockDistractingApps => '屏蔽分心应用';

  @override
  String get focusChooseBlockedApps => '选择应用';

  @override
  String get focusBlockedAppsDescription => 'Focus 保护工作期间，Pomodoist 会遮挡所选应用。';

  @override
  String get focusNoInstalledApps => '未找到可启动的应用。';

  @override
  String get focusAndroidSaveError => '无法保存应用屏蔽设置，请重试。';

  @override
  String get focusAccessibilityRequired => '允许无障碍权限，以便 Pomodoist 遮挡被屏蔽的应用和网站。';

  @override
  String get focusAccessibilityEnable => '允许访问';

  @override
  String get focusAccessibilityReady => '此设备上的应用和网站屏蔽已启用。';

  @override
  String get focusAccessibilityError => '无法打开无障碍设置，请重试。';
}
