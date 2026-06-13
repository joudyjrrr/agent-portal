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
  static String get navHome => _ar ? 'الرئيسية' : 'Home';
  static String get navStages => _ar ? 'المراحل' : 'Stages';
  static String get navSubAgents => _ar ? 'فرعيون' : 'Agents';
  static String get navReferral => _ar ? 'إحالة وتحويل' : 'Ref. Transfer';
  static String get navFinance => _ar ? 'مالية' : 'Finance';
  static String get navTasks => _ar ? 'المهام' : 'Tasks';
  static String get navBonus => _ar ? 'بونص' : 'Bonus';
  static String get navMore => _ar ? 'أخرى' : 'More';
  static String get commissions => _ar ? 'العمولات' : 'Commissions';
  static String get stagesPath => _ar ? 'مسار المراحل' : 'Stages Path';
  static String get subAgents => _ar ? 'الوكلاء الفرعيون' : 'Sub-agents';
  static String get subAgentName =>
      _ar ? 'اسم الوكيل الفرعي' : 'Sub-agent Name';
  static String get referralTransfer =>
      _ar ? 'إحالة وتحويل الحسابات' : 'Referral & Account Transfer';
  static String get financialOperations =>
      _ar ? 'العمليات المالية' : 'Financial Operations';
  static String get tasksOffers => _ar ? 'المهام والعروض' : 'Tasks & Offers';
  static String get promotionalBonus => _ar ? 'بونص ترويجي' : 'Promotional Bonus';
  static String get loadPromoBonusError =>
      _ar ? 'تعذر تحميل البونص الترويجي' : 'Failed to load promotional bonus';
  static String get noPromoBonusCycles =>
      _ar ? 'لا توجد دورات' : 'No cycles found';
  static String get promoBonusBatches => _ar ? 'الدفعات' : 'Batches';
  static String get promoBonusStatus => _ar ? 'الحالة' : 'Status';
  static String get promoBonusCreatedAt =>
      _ar ? 'تاريخ الإنشاء' : 'Created At';
  static String get promoBonusComplete => _ar ? 'مكتمل' : 'Complete';
  static String get promoBonusPending =>
      _ar ? 'قيد الانتظار' : 'Pending';
  static String get editPromoBonusCycleError =>
      _ar ? 'تعذر تعديل اسم الدورة' : 'Failed to update cycle title';
  static String get promoBonusTitleRequired => _ar
      ? 'يرجى إدخال اسم الدورة'
      : 'Please enter a cycle title';
  static String get loadPromoBonusBatchesError => _ar
      ? 'تعذر تحميل الدفعات'
      : 'Failed to load batches';
  static String get noPromoBonusBatches =>
      _ar ? 'لا توجد دفعات' : 'No batches found';
  static String get addPromoBonusBatch =>
      _ar ? 'إضافة دفعة' : 'Add Batch';
  static String get refreshLabel => _ar ? 'تحديث' : 'Refresh';
  static String get promoBonusBatchStart => _ar ? 'البداية' : 'Start';
  static String get promoBonusBatchEnd => _ar ? 'النهاية' : 'End';
  static String get promoBonusMeetingLink =>
      _ar ? 'رابط الاجتماع' : 'Meeting Link';
  static String get promoBonusBeneficiaries =>
      _ar ? 'المستفيدون' : 'Beneficiaries';
  static String get promoBonusBatchNew => _ar ? 'جديد' : 'New';
  static String get promoBonusBatchActive => _ar ? 'نشط' : 'Active';
  static String get promoBonusBatchComplete => _ar ? 'مكتمل' : 'Complete';
  static String promoBonusBatchNumber(int number) =>
      _ar ? 'دفعة $number' : 'Batch $number';
  static String get meetingLinkCopied =>
      _ar ? 'تم نسخ رابط الاجتماع' : 'Meeting link copied';
  static String get openMeetingLinkError => _ar
      ? 'تعذر فتح رابط الاجتماع'
      : 'Could not open meeting link';
  static String get newPromoBonusBatch => _ar ? 'دفعة جديدة' : 'New Batch';
  static String get promoBonusBatchStartDate =>
      _ar ? 'تاريخ بداية الدفعة' : 'Batch Start Date';
  static String get promoBonusBatchDateHint => _ar
      ? 'اضغط لاختيار التاريخ (من 1 كانون الثاني 2026 فما فوق).'
      : 'Tap to select a date (from January 1, 2026 onwards).';
  static String get saveLabel => _ar ? 'حفظ' : 'Save';
  static String get addPromoBonusBatchError =>
      _ar ? 'تعذر إضافة الدفعة' : 'Failed to add batch';
  static String get promoBonusBatchDateTooEarly => _ar
      ? 'يجب أن يكون تاريخ البداية من 1 كانون الثاني 2026 فما فوق'
      : 'Start date must be from January 1, 2026 onwards';
  static String get addBeneficiary => _ar ? 'إضافة مستفيد' : 'Add Beneficiary';
  static String get fullNameLabel => _ar ? 'الاسم الكامل' : 'Full Name';
  static String get nameLabel => _ar ? 'الاسم' : 'Name';
  static String get addLabel => _ar ? 'إضافة' : 'Add';
  static String get loadBeneficiariesError =>
      _ar ? 'تعذر تحميل المستفيدين' : 'Failed to load beneficiaries';
  static String get addBeneficiaryError =>
      _ar ? 'تعذر إضافة المستفيد' : 'Failed to add beneficiary';
  static String get deleteBeneficiary =>
      _ar ? 'حذف المستفيد' : 'Delete Beneficiary';
  static String get deleteLabel => _ar ? 'حذف' : 'Delete';
  static String get deleteBeneficiaryError =>
      _ar ? 'تعذر حذف المستفيد' : 'Failed to delete beneficiary';
  static String get invalidEmail => _ar
      ? 'يرجى إدخال بريد إلكتروني صالح'
      : 'Please enter a valid email';
  static String get selectCountry =>
      _ar ? 'يرجى اختيار الدولة' : 'Please select a country';
  static String beneficiariesInBatch(int count) => _ar
      ? '$count في هذه الدفعة'
      : '$count in this batch';
  static String pageOf(int current, int last) =>
      _ar ? 'صفحة $current من $last' : 'Page $current of $last';
  static String get noBeneficiaries =>
      _ar ? 'لا يوجد مستفيدون' : 'No beneficiaries';
  static String get nameRequired =>
      _ar ? 'يرجى إدخال الاسم' : 'Please enter a name';
  static String get startBatch => _ar ? 'بدء الدفعة' : 'Start Batch';
  static String get meetingLinkRequired =>
      _ar ? 'يرجى إدخال رابط الاجتماع' : 'Please enter a meeting link';
  static String get meetingLinkHint =>
      _ar ? 'https://meet.google.com/...' : 'https://meet.google.com/...';
  static String get startBatchError =>
      _ar ? 'تعذر بدء الدفعة' : 'Failed to start batch';
  static String get completeBatch => _ar ? 'إكمال الدفعة' : 'Complete Batch';
  static String get completeBatchError =>
      _ar ? 'تعذر إكمال الدفعة' : 'Failed to complete batch';
  static String get cannotStartBatchNoBeneficiariesAndDate => _ar
      ? 'لا يمكن بدء الدفعة: لا يوجد مستفيدون ولم يحن تاريخ البداية بعد'
      : 'Cannot start batch: no beneficiaries and the start date has not arrived yet';
  static String get cannotStartBatchNoBeneficiaries => _ar
      ? 'لا يمكن بدء الدفعة: لا يوجد مستفيدون'
      : 'Cannot start batch: no beneficiaries';
  static String get cannotStartBatchDateNotReached => _ar
      ? 'لا يمكن بدء الدفعة: لم يحن تاريخ البداية بعد'
      : 'Cannot start batch: the start date has not arrived yet';

  static String get loadDashboardError =>
      _ar ? 'تعذر تحميل بيانات لوحة التحكم' : 'Failed to load dashboard data';
  static String get loadTasksOffersError =>
      _ar ? 'تعذر تحميل بيانات المهام والعروض' : 'Failed to load tasks & offers';
  static String get sentSubmissions => _ar ? 'المُرسل' : 'Sent';
  static String get canApplySubmissions =>
      _ar ? 'يمكن التقديم' : 'Can Apply';
  static String get cannotSubmitNow => _ar
      ? 'لا يمكن التقديم حالياً'
      : 'Cannot submit currently';
  static String get remainingLabel => _ar ? 'المتبقي' : 'Remaining';
  static String get weeklyPeriod => _ar ? 'أسبوعي' : 'Weekly';
  static String get monthlyPeriod => _ar ? 'شهري' : 'Monthly';
  static String get dailyPeriod => _ar ? 'يومي' : 'Daily';
  static String get submitTask => _ar ? 'تقديم' : 'Submit';
  static String get mySubmissions => _ar ? 'مشاركاتي' : 'My Submissions';
  static String companyRequests(int count) =>
      _ar ? 'طلبات الشركة ($count)' : 'Company Requests ($count)';
  static String get companyRequestsDialogTitle =>
      _ar ? 'طلبات الشركة' : 'Company Requests';
  static String get platformLockedByCompanyRequest => _ar
      ? 'المنصة محددة من طلب الشركة'
      : 'Platform is set by the company request';
  static String get noCompanyRequests =>
      _ar ? 'لا توجد طلبات شركة حالياً' : 'No company requests right now';
  static String get noPublishingTasks =>
      _ar ? 'لا توجد مهام' : 'No tasks available';
  static String get loadPublishingTasksError =>
      _ar ? 'تعذر تحميل المهام' : 'Failed to load tasks';
  static String publishingTaskName(String apiName) {
    if (_ar) return apiName;
    final name = apiName.trim();
    if (name.isEmpty) return apiName;

    if (name.contains('المنشورات اليومية') ||
        name.contains('النشر اليومي') ||
        name.contains('اليومي')) {
      return 'Daily Posts';
    }
    if (name.contains('التحليل الأسبوعي') ||
        name.contains('التحليل الاسبوعي') ||
        (name.contains('التحليل') &&
            (name.contains('الأسبوعي') || name.contains('الاسبوعي')))) {
      return 'Weekly Analysis';
    }
    if (name.contains('اثبات') ||
        name.contains('الترحيبي') ||
        name.contains('بونص ترحيبي')) {
      return 'Welcome Bonus Proof';
    }
    if (name.contains('ريلز') ||
        name.contains('ريلزات') ||
        name.contains('تفاعلي')) {
      return 'Interactive Reels';
    }
    if (name.contains('ندوة') || name.contains('ندوات')) {
      return 'Seminar';
    }
    if (name.contains('تعاون')) {
      return 'Collaboration';
    }
    if (name.contains('طلبات') && name.contains('الشركة')) {
      return 'Company Requests';
    }
    if (name.contains('اختيار') ||
        name.contains('انزو') ||
        name.contains('إنزو') ||
        name.contains('اسباب') ||
        name.contains('أسباب')) {
      return 'Enzo Reasons';
    }
    if (name.contains('المدرسة') ||
        name.contains('تعليمي') ||
        name.contains('تعليمية') ||
        name.contains('المادة التعليمية')) {
      return 'School Material';
    }
    if (name.contains('سحب') || name.contains('السحب')) {
      return 'Withdrawal Proof';
    }
    return apiName;
  }
  static String get submitPostTitle => _ar ? 'تقديم منشور' : 'Submit Post';
  static String get selectPlatform =>
      _ar ? 'اختر المنصة' : 'Select Platform';
  static String get postLinkLabel => _ar ? 'رابط المنشور' : 'Post Link';
  static String get postLinkPlaceholder => _ar
      ? 'الصق رابط المنشور هنا...'
      : 'Paste the post link here...';
  static String get invalidPostLink => _ar
      ? 'يرجى إدخال رابط صالح يبدأ بـ http أو https'
      : 'Please enter a valid URL starting with http or https';
  static String get selectPlatformRequired =>
      _ar ? 'يرجى اختيار المنصة' : 'Please select a platform';
  static String get sendSubmission => _ar ? 'إرسال' : 'Send';
  static String get submissionSentSuccess => _ar
      ? 'تم إرسال التقديم بنجاح'
      : 'Submission sent successfully';
  static String get submissionSendError =>
      _ar ? 'تعذر إرسال التقديم' : 'Failed to send submission';
  static String get taskIdMissing =>
      _ar ? 'لا يمكن تقديم هذه المهمة حالياً' : 'This task cannot be submitted';
  static String get mySubmissionsHistory =>
      _ar ? 'سجل مشاركاتي' : 'My Submissions History';
  static String get platformLabel => _ar ? 'المنصة:' : 'Platform:';
  static String get submissionTimeLabel =>
      _ar ? 'وقت التقديم:' : 'Submitted at:';
  static String get sharedAtLabel => _ar ? 'وقت المشاركة:' : 'Shared at:';
  static String get submissionStatusPending =>
      _ar ? 'قيد الانتظار' : 'Pending';
  static String get submissionStatusSubmitted => _ar ? 'مُرسل' : 'Submitted';
  static String get submissionStatusVerified => _ar ? 'موثق' : 'Verified';
  static String get submissionStatusRejected => _ar ? 'مرفوض' : 'Rejected';
  static String get noSubmissionsHistory =>
      _ar ? 'لا توجد مشاركات' : 'No submissions yet';
  static String get loadSubmissionsHistoryError =>
      _ar ? 'تعذر تحميل المشاركات' : 'Failed to load submissions';
  static String get requestDailyPost =>
      _ar ? 'طلب بوست يومي' : 'Request Daily Post';
  static String incompleteDailyPosts(int count) => _ar
      ? 'المنشورات الغير مكتملة ($count)'
      : 'Incomplete Posts ($count)';
  static String get incompleteDailyPostsTitle =>
      _ar ? 'منشورات غير مكتملة' : 'Incomplete Posts';
  static String get confirmShareTitle =>
      _ar ? 'تأكيد المشاركة' : 'Confirm Share';
  static String get requestDateLabel => _ar ? 'تاريخ الطلب:' : 'Request date:';
  static String get requestTimeLabel => _ar ? 'وقت الطلب:' : 'Request time:';
  static String get confirmShareAction =>
      _ar ? 'تأكيد المشاركة' : 'Confirm Share';
  static String get dailyPostRequestedSuccess => _ar
      ? 'تم طلب البوست اليومي بنجاح'
      : 'Daily post requested successfully';
  static String get dailyPostRequestError =>
      _ar ? 'تعذر طلب البوست اليومي' : 'Failed to request daily post';
  static String get noIncompleteShares => _ar
      ? 'لا توجد منشورات غير مكتملة'
      : 'No incomplete posts';
  static String get loadIncompleteSharesError => _ar
      ? 'تعذر تحميل المنشورات غير المكتملة'
      : 'Failed to load incomplete posts';
  static String get shareConfirmedSuccess => _ar
      ? 'تم تأكيد المشاركة بنجاح'
      : 'Share confirmed successfully';
  static String get shareConfirmError =>
      _ar ? 'تعذر تأكيد المشاركة' : 'Failed to confirm share';
  static String get exclusiveOnlyTitle =>
      _ar ? 'خاص للوكالة الحصرية فقط' : 'Exclusive agency only';
  static String get salaryTasksOpeningSoon => _ar
      ? 'ستفتح لديك مهام الراتب قريباً بعد انتقالك للمرتبة التالية'
      : 'Salary tasks will open soon after you reach the next rank';
  static String get opensAtNextRank =>
      _ar ? 'ستفتح في المرتبة القادمة' : 'Opens at the next rank';
  static String get switchToExclusiveAgency => _ar
      ? 'التحويل للوكالة الحصرية'
      : 'Switch to Exclusive Agency';
  static String get higherRewardsAwait => _ar
      ? 'مكافآت أعلى بانتظارك'
      : 'Higher rewards await you';
  static String get moveToExclusiveNow => _ar
      ? 'انتقل للوكالة الحصرية الآن'
      : 'Move to the exclusive agency now';
  static String get exclusiveAgencyTitle =>
      _ar ? 'الوكالة الحصرية' : 'Exclusive Agency';
  static String get startExclusiveJourney => _ar
      ? 'ابدأ رحلتك مع الوكالة الحصرية'
      : 'Start your journey with the exclusive agency';
  static String get exclusiveIntroText => _ar
      ? 'إذا كنت تحقق نتائج كوكيل اعتيادي... فتخيل حجم النتائج التي يمكنك الوصول إليها عندما تنتقل إلى الوكالة الحصرية.'
      : 'If you are achieving results as a regular agent... imagine the results you can reach when you move to the exclusive agency.';
  static String get exclusiveBenefit1 => _ar
      ? 'نظام مراتب متطور يمنحك مكافآت وهدايا مميزة مع كل إنجاز جديد'
      : 'Advanced ranking system with special rewards for every achievement';
  static String get exclusiveBenefit2 => _ar
      ? 'عمولات أعلى تساعدك على تحقيق أرباح أكبر بنفس حجم العمل'
      : 'Higher commissions for greater profits with the same workload';
  static String get exclusiveBenefit3 => _ar
      ? 'راتب شهري يتطور تدريجياً مع تطور أداء وكالتك ومستواك'
      : 'Monthly salary that grows with your agency performance';
  static String get exclusiveBenefit4 => _ar
      ? 'نظام أفكار ومزايا إبداعية يفتح لك فرص دخل إضافية بطرق مبتكرة ومتجددة'
      : 'Creative ideas system opening additional income opportunities';
  static String get exclusiveClosingText => _ar
      ? 'هذه خطوتك الحقيقية نحو النمو والاحترافية. ابدأ رحلتك نحو مستوى جديد من النجاح مع نظام الوكالات الحصرية من انزو.'
      : 'Your real step toward growth and professionalism with Inzo exclusive agencies.';
  static String get exclusiveCommitment => _ar
      ? 'عند ترقيتي إلى الوكالة الحصرية، ألتزم بعدم الترويج لشركات أخرى.'
      : 'When promoted to exclusive agency, I commit not to promote other companies.';
  static String get confirm => _ar ? 'تأكيد' : 'Confirm';
  static String get exclusiveRequestSent => _ar
      ? 'تم إرسال طلب التحويل للوكالة الحصرية'
      : 'Exclusive agency request sent';
  static String get exclusiveRequestError => _ar
      ? 'تعذر إرسال طلب التحويل'
      : 'Failed to send conversion request';

  static String get dueSalary => _ar ? 'الراتب المستحق' : 'Due Salary';
  static String get baseSalary => _ar ? 'الراتب الأساسي' : 'Base Salary';
  static String get depositedAccountsLot =>
      _ar ? 'اللوت للحسابات المودعة' : 'Lot for Deposited Accounts';
  static String get lot => _ar ? 'لوت' : 'Lot';
  static String get lotReward =>
      _ar ? 'مكافأة لوت الحسابات المودعة' : 'Deposited Accounts Lot Reward';
  static String get totalPoints => _ar ? 'إجمالي النقاط' : 'Total Points';
  static String get salaryStatistics =>
      _ar ? 'إحصائيات الرواتب' : 'Salary Statistics';
  static String get pointsAndLot => _ar ? 'النقاط واللوت' : 'Points & Lot';
  static String get totalDepositedAccountsLot => _ar
      ? 'إجمالي لوت الحسابات المودعة'
      : 'Total Deposited Accounts Lot';
  static String get paidSalary => _ar ? 'الراتب المدفوع' : 'Paid Salary';
  static String get noSalaryStatsToShow => _ar
      ? 'لا توجد إحصائيات رواتب لعرضها حالياً.'
      : 'No salary statistics to display currently.';
  static String get loadSalaryStatsError => _ar
      ? 'تعذر تحميل إحصائيات الرواتب'
      : 'Failed to load salary statistics';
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

  static String get rankProgressConditionInfo => _ar
      ? 'يُعتبر الشرط محققًا عند بلوغ أحد الهدفين: عدد العملاء الموثقين أو عدد العملاء المودعين المتداولين، لتنتقل للمرحلة التالية.'
      : 'The condition is considered fulfilled upon reaching one of the two goals: the number of verified clients or the number of depositing trading clients, to advance to the next stage.';

  static String get stageCompletedMessage => _ar
      ? 'تم تحقيق جميع شروط هذه المرحلة'
      : 'All conditions for this stage have been met';

  static String get stageCurrentMessage => _ar
      ? 'استمر بنفس الأداء للوصول للمرحلة التالية'
      : 'Keep up the same performance to reach the next stage';

  static String get exclusiveWorldTitle =>
      _ar ? 'عالم الوكالة الحصرية' : 'Exclusive Agency World';

  static String get exclusiveWorldSubtitle => _ar
      ? 'مزايا حصرية • رواتب ثابتة • مكافآت استثنائية'
      : 'Exclusive benefits • Fixed salaries • Exceptional rewards';

  static String get stageCompletedBadge => _ar ? 'مكتملة' : 'Completed';

  static String get stageLockedBadge => _ar ? 'مقفولة' : 'Locked';

  static String get stageRequirements => _ar ? 'المتطلبات' : 'Requirements';

  static String get stageBenefits => _ar ? 'المزايا' : 'Benefits';

  static String get stageRewards => _ar ? 'المكافآت' : 'Rewards';

  static String get loadStagePathError =>
      _ar ? 'تعذر تحميل مسار المراحل' : 'Failed to load stages path';

  static String get stagePathTourCurrentTitle =>
      _ar ? 'مرتبتك الحالية' : 'Your Current Rank';

  static String get stagePathTourNextTitle =>
      _ar ? 'المرحلة القادمة' : 'Next Stage';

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

  static String get entryExitStatsTitle => _ar
      ? 'إحصائيات عمليات الدخول والخروج'
      : 'Entry & Exit Operations Statistics';
  static String get verifiedReferralAccountsTitle => _ar
      ? 'حسابات موثقة من رابط الإحالة'
      : 'Verified Accounts from Referral Link';
  static String get totalIn => _ar ? 'إجمالي الدخول' : 'Total In';
  static String get totalOut => _ar ? 'إجمالي الخروج' : 'Total Out';
  static String get net => _ar ? 'صافي' : 'Net';
  static String get totalVerifiedAccounts => _ar
      ? 'إجمالي الحسابات الموثقة'
      : 'Total Verified Accounts';
  static String get fromDate => _ar ? 'من تاريخ' : 'From Date';
  static String get toDate => _ar ? 'إلى تاريخ' : 'To Date';
  static String get apply => _ar ? 'تطبيق' : 'Apply';
  static String get cancel => _ar ? 'إلغاء' : 'Cancel';
  static String get loadTimelineStatsError => _ar
      ? 'تعذر تحميل إحصائيات المخطط'
      : 'Failed to load chart statistics';

  static String get numberOfAccounts =>
      _ar ? 'عدد الحسابات' : 'Number of Accounts';
  static String get totalBalance => _ar ? 'الرصيد الإجمالي' : 'Total Balance';
  static String get creationDate => _ar ? 'تاريخ الإنشاء' : 'Creation Date';
  static String get totalCommissions =>
      _ar ? 'إجمالي العمولات' : 'Total Commissions';
  static String get clientName => _ar ? 'الاسم' : 'Name';
  static String get verifiedBadge => _ar ? 'موثق' : 'Verified';
  static String get unverifiedBadge => _ar ? 'غير موثق' : 'Unverified';
  static String get referralBadge => _ar ? 'إحالة' : 'Referral';
  static String get transferBadge => _ar ? 'تحويل' : 'Transfer';
  static String get depositingTrader =>
      _ar ? 'مودع متداول' : 'Depositing Trader';
  static String get nonDepositor => _ar ? 'غير مودع' : 'Non-depositor';
  static String get tradingAccounts =>
      _ar ? 'حسابات التداول' : 'Trading Accounts';
  static String get openingDate => _ar ? 'تاريخ الفتح' : 'Opening Date';
  static String get lastAccess => _ar ? 'آخر دخول' : 'Last Access';
  static String get bonus => _ar ? 'البونص' : 'Bonus';
  static String get accountLabel => _ar ? 'الحساب' : 'Account';
  static String get activeStatus => _ar ? 'نشط' : 'Active';
  static String get archivedStatus => _ar ? 'مؤرشف' : 'Archived';
  static String get loadClientAccountError => _ar
      ? 'تعذر تحميل بيانات العميل'
      : 'Failed to load client details';
  static String get loadClientsError =>
      _ar ? 'تعذر تحميل العملاء' : 'Failed to load clients';
  static String get loadSubAgentsError =>
      _ar ? 'تعذر تحميل الوكلاء الفرعيين' : 'Failed to load sub-agents';
  static String get noSubAgents =>
      _ar ? 'لا يوجد وكلاء فرعيون' : 'No sub-agents found';
  static String get numberOfClients =>
      _ar ? 'عدد العملاء' : 'Number of Clients';
  static String get loadCommissionsError =>
      _ar ? 'تعذر تحميل العمولات' : 'Failed to load commissions';
  static String get noCommissions =>
      _ar ? 'لا توجد عمولات' : 'No commissions found';
  static String get searchByAccountNumber => _ar
      ? 'البحث برقم الحساب...'
      : 'Search by account number...';
  static String get volume => _ar ? 'الحجم' : 'Volume';
  static String get symbol => _ar ? 'الزوج' : 'Symbol';
  static String get time => _ar ? 'الوقت' : 'Time';
  static String get dateRangeTo => _ar ? 'إلى' : 'to';
  static String get commissionsStatistics =>
      _ar ? 'إحصائيات العمولات' : 'Commission Statistics';
  static String get commissionsAndLots =>
      _ar ? 'العمولات واللوتات' : 'Commissions & Lots';
  static String get topPairsAndClients =>
      _ar ? 'أقوى الأزواج والعملاء' : 'Top Pairs & Clients';
  static String get lotStatistics =>
      _ar ? 'إحصائيات اللوتات' : 'Lot Statistics';
  static String get totalLotLabel => _ar ? 'إجمالي اللوت' : 'Total Lot';
  static String get fundedLotLabel => _ar
      ? 'اللوت للحسابات المودعة'
      : 'Lot for Funded Accounts';
  static String get commissionStatisticsTitle =>
      _ar ? 'إحصائيات العمولات' : 'Commission Statistics';
  static String get totalCommissionLabel =>
      _ar ? 'إجمالي العمولة' : 'Total Commission';
  static String get timeframeDay => _ar ? 'يوم' : 'Day';
  static String get timeframeWeek => _ar ? 'أسبوع' : 'Week';
  static String get timeframeMonth => _ar ? 'شهر' : 'Month';
  static String pageIndicator(int page, int total) =>
      _ar ? 'ص $page/$total' : 'p $page/$total';
  static String get loadCommissionStatsError => _ar
      ? 'تعذر تحميل إحصائيات العمولات'
      : 'Failed to load commission statistics';
  static String get topClientsByVolume => _ar
      ? 'أعلى 5 عملاء بالحجم خلال آخر 30 يوماً'
      : 'Top 5 clients by volume in the last 30 days';
  static String get mostTradedPairs => _ar
      ? 'الأزواج الأكثر تداولاً خلال آخر 30 يوماً'
      : 'Most traded pairs in the last 30 days';
  static String get topPair => _ar ? 'أعلى زوج' : 'Top Pair';
  static String get comingSoon => _ar ? 'قريباً' : 'Coming soon';

  static String clientsSummary(int verified, int unverified) => _ar
      ? 'موثق: $verified | غير موثق: $unverified'
      : 'Verified: $verified | Unverified: $unverified';

  static String accountsSummary(int active, int archived) => _ar
      ? 'نشط: $active | مؤرشف: $archived'
      : 'Active: $active | Archived: $archived';

  static String get filters => _ar ? 'الفلاتر' : 'Filters';
  static String get applyFilters =>
      _ar ? 'تطبيق الفلاتر' : 'Apply Filters';
  static String get clearAllFilters =>
      _ar ? 'مسح الفلاتر' : 'Clear Filters';
  static String get clearFilter => _ar ? 'إلغاء الفلتر' : 'Clear filter';
  static String get country => _ar ? 'الدولة' : 'Country';
  static String get allCountries => _ar ? 'الكل' : 'All';
  static String get hasBonus => _ar ? 'لديه بونص' : 'Has Bonus';
  static String get yes => _ar ? 'نعم' : 'Yes';
  static String get no => _ar ? 'لا' : 'No';

  static String get statistics => _ar ? 'الإحصائيات' : 'Statistics';
  static String get accountDistribution =>
      _ar ? 'توزيع الحسابات' : 'Account Distribution';
  static String get verifiedWithBonus =>
      _ar ? 'موثق ببونص' : 'Verified with Bonus';
  static String get verifiedWithoutBonus =>
      _ar ? 'موثق بدون بونص' : 'Verified without Bonus';
  static String get total => _ar ? 'الإجمالي' : 'Total';
  static String get referralsVsTransfers =>
      _ar ? 'الإحالات مقابل التحويلات' : 'Referrals vs Transfers';
  static String get referrals => _ar ? 'إحالات' : 'Referrals';
  static String get transfers => _ar ? 'تحويلات' : 'Transfers';
  static String get depositorsByBalance =>
      _ar ? 'المودعون حسب الرصيد' : 'Depositors by Balance';
  static String get fundedWithBalance =>
      _ar ? 'مودعون برصيد' : 'With Balance';
  static String get fundedWithoutBalance =>
      _ar ? 'مودعون بلا رصيد' : 'Without Balance';
  static String get accountStatus =>
      _ar ? 'حالة الحسابات' : 'Account Status';
  static String get countriesDistribution =>
      _ar ? 'توزيع الدول' : 'Countries Distribution';
  static String get clientsByCountry =>
      _ar ? 'العملاء حسب الدولة' : 'Clients by Country';
  static String get accountSingular => _ar ? 'حساب' : 'Account';
  static String get highest => _ar ? 'الأعلى' : 'Highest';
  static String get loadClientStatsError => _ar
      ? 'تعذر تحميل إحصائيات العملاء'
      : 'Failed to load client statistics';
  static String get retry => _ar ? 'إعادة المحاولة' : 'Retry';
  static String get next => _ar ? 'التالي' : 'Next';
  static String get previous => _ar ? 'السابق' : 'Previous';
  static String get skip => _ar ? 'تخطي' : 'Skip';
  static String get finish => _ar ? 'إنهاء' : 'Finish';
  static String get loadTourError =>
      _ar ? 'تعذر تحميل الجولة التعريفية' : 'Failed to load tour';

  static String get timelineIn => _ar ? 'دخول' : 'In';
  static String get timelineOut => _ar ? 'خروج' : 'Out';
  static String get sourceLabel => _ar ? 'المصدر' : 'Source';
  static String get typeLabel => _ar ? 'النوع' : 'Type';
  static String get today => _ar ? 'اليوم' : 'Today';
  static String get thisWeek => _ar ? 'أسبوع' : 'Week';
  static String get thisMonth => _ar ? 'شهر' : 'Month';
  static String get secondaryReferralBadge =>
      _ar ? 'إحالة ثانوية' : 'Secondary Referral';
  static String get loadTimelineError => _ar
      ? 'تعذر تحميل سجل الإحالة والتحويل'
      : 'Failed to load referral & transfer timeline';
  static String get noTimelineEntries => _ar
      ? 'لا توجد عمليات إحالة أو تحويل'
      : 'No referral or transfer entries found';
  static String get referralTransferStatsTitle => _ar
      ? 'إحصائيات الإحالة والتحويل'
      : 'Referral & Transfer Statistics';
  static String get inOutByCountry => _ar
      ? 'الدخول / الخروج حسب الدولة'
      : 'In / Out by Country';
  static String get totalInOut =>
      _ar ? 'إجمالي الدخول / الخروج' : 'Total In / Out';
  static String get generalView => _ar ? 'عام' : 'General';
  static String get detailedView => _ar ? 'مفصل' : 'Detailed';
  static String get netLabel => _ar ? 'صافي' : 'Net';
  static String get fromShort => _ar ? 'من' : 'From';
  static String get toShort => _ar ? 'إلى' : 'To';
  static String inOutSummary(int value) =>
      _ar ? 'دخول: $value' : 'In: $value';
  static String outSummary(int value) =>
      _ar ? 'خروج: $value' : 'Out: $value';
  static String inPercent(double value) =>
      _ar ? '${value.toStringAsFixed(1)}% دخول' : '${value.toStringAsFixed(1)}% In';
  static String outPercent(double value) =>
      _ar ? '${value.toStringAsFixed(1)}% خروج' : '${value.toStringAsFixed(1)}% Out';
  static String get loadCountryFlowStatsError => _ar
      ? 'تعذر تحميل إحصائيات الإحالة والتحويل'
      : 'Failed to load referral & transfer statistics';
  static String get loadAgencyStatsError => _ar
      ? 'تعذر تحميل الإحصائيات المفصلة'
      : 'Failed to load detailed statistics';
  static String get clientsTotalLabel => _ar ? 'الإجمالي' : 'Total';
  static String get clientsApprovedLabel => _ar ? 'موثق' : 'Approved';
  static String get clientsBonusLabel => _ar ? 'بونص' : 'Bonus';
  static String get clientsRejectedLabel => _ar ? 'مرفوض' : 'Rejected';
  static String get newOrTransferredAccounts => _ar
      ? 'حسابات جديدة او تم تحويلها'
      : 'New or Transferred Accounts';
  static String get accountsInitialLabel => _ar ? 'أساسي' : 'Initial';
  static String get accountsSecondaryLabel => _ar ? 'ثانوي' : 'Secondary';
  static String get accountsTransferLabel => _ar ? 'تحويل' : 'Transfer';
  static String get accountsTotalOutLabel =>
      _ar ? 'إجمالي الخروج' : 'Total Out';
  static String netValueLabel(int value) =>
      value >= 0 ? '+$value' : '$value';
  static String get fromAccountLabel => _ar ? 'من حساب' : 'From account';
  static String get toAccountLabel => _ar ? 'إلى حساب' : 'To account';
  static String get dateLabel => _ar ? 'التاريخ' : 'Date';
  static String get financialOperation =>
      _ar ? 'عملية مالية' : 'Financial Operation';
  static String get loadFinancialTransactionsError => _ar
      ? 'تعذر تحميل العمليات المالية'
      : 'Failed to load financial transactions';
  static String get noFinancialTransactions => _ar
      ? 'لا توجد عمليات مالية'
      : 'No financial transactions found';
  static String get allFilter => _ar ? 'الكل' : 'All';
  static String get depositLabel => _ar ? 'ايداع' : 'Deposit';
  static String get withdrawLabel => _ar ? 'سحب' : 'Withdraw';
}
