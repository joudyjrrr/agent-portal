import 'locale_controller.dart';

abstract final class AppStrings {
  static bool get _ar => LocaleController.instance.isArabic;

  static String get appTitle => _ar ? 'بوابة الوكلاء' : 'Agents Portal';

  static String get notifications => _ar ? 'الإشعارات' : 'Notifications';
  static String get noNotifications => _ar ? 'لا توجد إشعارات' : 'No notifications';
  static String get loadNotificationsError =>
      _ar ? 'تعذر تحميل الإشعارات' : 'Failed to load notifications';

  static String get accountNumber => _ar ? 'رقم الحساب' : 'Account Number';
  static String get balance => _ar ? 'الرصيد' : 'Balance';
  static String get registrationDate => _ar ? 'تاريخ التسجيل' : 'Registration Date';
  static String get referralLink => _ar ? 'رابط الإحالة' : 'Referral Link';
  static String get logout => _ar ? 'تسجيل الخروج' : 'Log out';
  static String get active => _ar ? 'نشط' : 'Active';
  static String get exclusiveAgency => _ar ? 'وكالة حصرية' : 'Exclusive Agency';
  static String get exclusiveBadge => _ar ? 'حصرية' : 'Exclusive';
  static String get agency => _ar ? 'وكالة' : 'Agency';
  static String get agent => _ar ? 'الوكيل' : 'Agent';
  static String get referralCopied =>
      _ar ? 'تم نسخ رابط الإحالة' : 'Referral link copied';
  static String get loadProfileError =>
      _ar ? 'تعذر تحميل بيانات الحساب' : 'Failed to load account data';

  static String get login => _ar ? 'تسجيل الدخول' : 'Sign in';
  static String get email => _ar ? 'البريد الإلكتروني' : 'Email';
  static String get password => _ar ? 'كلمة المرور' : 'Password';
  static String get forgotPassword => _ar ? 'نسيت كلمة المرور؟' : 'Forgot password?';
  static String get enterEmailPassword => _ar
      ? 'يرجى إدخال البريد الإلكتروني وكلمة المرور'
      : 'Please enter your email and password';
  static String get connectionError => _ar
      ? 'حدث خطأ في الاتصال، حاول مرة أخرى'
      : 'Connection error, please try again';

  static String get dashboard => _ar ? 'لوحة التحكم' : 'Dashboard';
  static String get commissions => _ar ? 'العمولات' : 'Commissions';
  static String get stagesPath => _ar ? 'مسار المراحل' : 'Stages Path';
  static String get subAgents => _ar ? 'الوكلاء الفرعيون' : 'Sub-agents';
  static String get referralTransfer =>
      _ar ? 'إحالة وتحويل الحسابات' : 'Referral & Account Transfer';
  static String get financialOperations =>
      _ar ? 'العمليات المالية' : 'Financial Operations';
  static String get tasksOffers => _ar ? 'المهام والعروض' : 'Tasks & Offers';
  static String get promotionalBonus => _ar ? 'بونص ترويجي' : 'Promotional Bonus';

  static String get loadDashboardError =>
      _ar ? 'تعذر تحميل بيانات لوحة التحكم' : 'Failed to load dashboard data';

  static String get dueSalary => _ar ? 'الراتب المستحق' : 'Due Salary';
  static String get baseSalary => _ar ? 'الراتب الأساسي' : 'Base Salary';
  static String get depositedAccountsLot =>
      _ar ? 'اللوت للحسابات المودعة' : 'Lot for Deposited Accounts';
  static String get lot => _ar ? 'لوت' : 'Lot';
  static String get lotReward =>
      _ar ? 'مكافأة لوت الحسابات المودعة' : 'Deposited Accounts Lot Reward';
  static String get totalPoints => _ar ? 'إجمالي النقاط' : 'Total Points';
  static String get currentRank => _ar ? 'المرتبة الحالية' : 'Current Rank';
  static String get nextRank => _ar ? 'المرتبة التالية' : 'Next Rank';
  static String get clients => _ar ? 'العملاء' : 'Clients';
  static String get accounts => _ar ? 'الحسابات' : 'Accounts';
  static String get verifiedClients => _ar ? 'موثقون' : 'Verified';
  static String get unverifiedClients => _ar ? 'غير موثقين' : 'Unverified';
  static String get tradingDepositors =>
      _ar ? 'مودعون متداولون' : 'Trading Depositors';
  static String get depositorsNoTrading =>
      _ar ? 'مودعون بلا تداول' : 'Depositors without Trading';
  static String get depositorsWithBalance =>
      _ar ? 'مودعون برصيد' : 'Depositors with Balance';
  static String get depositorsWithoutBalance =>
      _ar ? 'مودعون بدون رصيد' : 'Depositors without Balance';
  static String get activeAccounts => _ar ? 'نشطة' : 'Active';
  static String get archivedAccounts => _ar ? 'مؤرشف' : 'Archived';
  static String get clientsUnderAgency =>
      _ar ? 'العملاء تحت الوكالة' : 'Clients under Agency';
  static String get tradingFundedClients =>
      _ar ? 'العملاء المودعون المتداولون' : 'Trading Funded Clients';
  static String get depositingClients =>
      _ar ? 'العملاء المودعون' : 'Depositing Clients';
  static String get nonDepositingClients =>
      _ar ? 'العملاء غير المودعين' : 'Non-depositing Clients';

  static String progressTowards(String rank) =>
      _ar ? 'التقدم نحو $rank' : 'Progress towards $rank';

  static String get exclusiveRejectedTag =>
      _ar ? 'رفض وكالة حصرية' : 'Exclusive Agency Rejected';
  static String get exclusiveAgencyTag => _ar ? 'وكالة حصرية' : 'Exclusive Agency';
  static String get exclusiveRejectedTitle => _ar
      ? 'تم رفض طلب الوكالة الحصرية'
      : 'Exclusive agency request was rejected';
  static String get exclusiveAcceptedTitle => _ar
      ? 'تمت الموافقة على طلب الترقية الى الوكالة الحصرية'
      : 'Promotion to exclusive agency was approved';
  static String congratulations(String name) =>
      _ar ? 'تهانينا، $name! يسرنا...' : 'Congratulations, $name! We are pleased...';

  static String get exclusiveRejectionHeader => _ar
      ? 'رفض طلب الوكالة الحصرية'
      : 'Exclusive agency request rejected';
  static String get startExclusiveJourney => _ar
      ? 'ابدأ رحلتك مع الوكالة الحصرية'
      : 'Start your exclusive agency journey';
  static String congratulationsTitle(String name) =>
      _ar ? 'تهانينا، $name!' : 'Congratulations, $name!';
  static String get acceptedBody1 => _ar
      ? 'يسرنا إبلاغك بأنه تمت الموافقة على طلب الترقية إلى الوكالة الحصرية. هذا الإنجاز يعكس جهودك والتزامك، ونحن فخورون بشراكتك معنا.'
      : 'We are pleased to inform you that your promotion to the Exclusive Agency has been approved. This achievement reflects your effort and commitment, and we are proud to partner with you.';
  static String get acceptedBody2 => _ar
      ? 'هذه المرتبة تمنحك مزايا إضافية وفرص نمو أكبر كشريك مميز، ونحن متحمسون لرؤية ما ستبنيه خلال المرحلة القادمة.'
      : 'This rank gives you additional benefits and greater growth opportunities as a distinguished partner, and we are excited to see what you will build in the coming phase.';
  static String get acceptedBody3 => _ar
      ? 'ننصحك بمتابعة الأهداف الشهرية والعمل على متطلبات المرتبة الجديدة للاستفادة من المزايا مثل الراتب والمكافآت المرتبطة بالأداء.'
      : 'We recommend following monthly goals and working on the new rank requirements to benefit from features such as salary and performance-based bonuses.';
  static String get acceptedBody4 => _ar
      ? 'نثق بقدرتك على تحقيق المزيد من النجاحات، ونتطلع لرؤيتك تواصل التقدم نحو مراتب أعلى وإنجازات أكبر.'
      : 'We trust your ability to achieve more success, and we look forward to seeing you continue progressing towards higher ranks and greater achievements.';

  static String get switchToEnglish => 'EN';
  static String get switchToArabic => 'AR';
}
