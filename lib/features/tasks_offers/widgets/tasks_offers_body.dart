import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/session/app_session.dart';
import '../../../core/theme/app_card_theme.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/tiers/agent_tier_service.dart';
import '../../clients/models/clients_tour_content.dart';
import '../../clients/widgets/clients_tour_overlay.dart';
import '../../home/data/salary_repository.dart';
import '../../home/models/agent_salary.dart';
import '../data/daily_posts_repository.dart';
import '../data/publishing_tasks_repository.dart';
import '../data/tasks_offers_tour_repository.dart';
import '../models/daily_post_share.dart';
import '../models/publishing_task.dart';
import '../models/tasks_offers_access.dart';
import 'change_to_exclusive_dialog.dart';
import 'company_requests_dialog.dart';
import 'daily_post_incomplete_shares_dialog.dart';
import 'daily_post_my_shares_dialog.dart';
import 'publishing_my_submissions_dialog.dart';
import 'publishing_submit_dialog.dart';
import 'publishing_task_card.dart';
import 'salary_statistics_dialog.dart';

const Color _gold = Color(0xFFD4AF37);

final Color _mutedText = AppColors.white.withValues(alpha: 0.55);
final Color _barBg = AppColors.white.withValues(alpha: 0.12);

const double _kHeaderRadius = 16;
const double _kHeaderIconBox = 30;
const double _kHeaderIconSize = 15;

class TasksOffersBody extends StatefulWidget {
  const TasksOffersBody({super.key});

  @override
  State<TasksOffersBody> createState() => _TasksOffersBodyState();
}

class _TasksOffersBodyState extends State<TasksOffersBody> {
  final _salaryRepository = SalaryRepository();
  final _tasksRepository = PublishingTasksRepository();
  final _dailyPostsRepository = DailyPostsRepository();
  final _tourRepository = TasksOffersTourRepository();
  final _pageKey = GlobalKey();
  final _headerStatsKey = GlobalKey();
  final _lotBonusKey = GlobalKey();
  final _statsButtonKey = GlobalKey();
  final _statsModalKey = GlobalKey();
  final _upgradeCtaKey = GlobalKey();
  final _exclusiveAgreementKey = GlobalKey();
  final _taskCardKeys = <String, GlobalKey>{};
  bool _loading = true;
  String? _error;
  String? _tasksError;
  AgentSalary? _salary;
  List<PublishingTask> _tasks = const [];
  int _activeDailySharesCount = 0;
  TasksOffersAccess? _access;
  ClientsTourContent? _tourContent;
  TasksOffersTourKind? _tourKind;
  bool _showTour = false;
  bool _tourLoading = false;
  bool _showTourStatsModal = false;
  bool _showTourExclusiveDialog = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _tasksError = null;
    });

    AgentSalary? salary;
    List<PublishingTask> tasks = const [];
    String? salaryError;
    String? tasksError;
    TasksOffersAccess? access;

    try {
      final authCheck = await AppSession.instance.ensureAuthCheck();
      access = TasksOffersAccess(authCheck.agentRankId);
    } catch (_) {
      access = const TasksOffersAccess(6);
    }

    if (access.isFullExclusiveAgency) {
      try {
        salary = await _salaryRepository.fetchSalary();
      } on AgentSalaryException catch (e) {
        salaryError = e.message;
      } catch (_) {
        salaryError = AppStrings.loadTasksOffersError;
      }
    }

    try {
      tasks = await _tasksRepository.fetchTasks();
    } on PublishingTasksException catch (e) {
      tasksError = e.message;
    } catch (_) {
      tasksError = AppStrings.loadPublishingTasksError;
    }

    var activeDailySharesCount = 0;
    if (tasks.any((task) => task.isDailyPost)) {
      try {
        activeDailySharesCount =
            (await _dailyPostsRepository.fetchActiveShares()).length;
      } catch (_) {
        activeDailySharesCount = 0;
      }
    }

    if (!mounted) return;
    setState(() {
      _salary = salary;
      _tasks = tasks;
      _error = salaryError;
      _tasksError = tasksError;
      _activeDailySharesCount = activeDailySharesCount;
      _access = access;
      _loading = false;
    });
  }

  Future<void> _showChangeToExclusive() async {
    final sent = await showChangeToExclusiveDialog(context);
    if (sent == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.exclusiveRequestSent)),
      );
      await _load();
    }
  }

  Future<void> _onSubmitTask(PublishingTask task) async {
    if (!task.canSubmit || !task.opensStandardSubmitDialog) return;
    if (task.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.taskIdMissing)),
      );
      return;
    }

    final submitted = await showPublishingSubmitDialog(context, task: task);
    if (submitted == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.submissionSentSuccess)),
      );
      await _load();
    }
  }

  Future<void> _onCompanyRequests(PublishingTask task) async {
    final refreshed = await showCompanyRequestsDialog(context, task: task);
    if (refreshed == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.submissionSentSuccess)),
      );
      await _load();
    }
  }

  Future<void> _onMySubmissions(PublishingTask task) async {
    if (task.isDailyPost) {
      await showDailyPostMySharesDialog(
        context,
        taskName: AppStrings.publishingTaskName(task.name),
      );
      return;
    }
    await showPublishingMySubmissionsDialog(context, task: task);
  }

  Future<void> _onRequestDailyPost() async {
    try {
      await _dailyPostsRepository.requestPost();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.dailyPostRequestedSuccess)),
      );
      await _load();
    } on DailyPostsException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.dailyPostRequestError)),
      );
    }
  }

  Future<void> _onIncompleteDailyShares() async {
    await showDailyPostIncompleteSharesDialog(
      context,
      onChanged: _load,
    );
  }

  Future<void> _startTour() async {
    final access = _access;
    if (_tourLoading || access == null) return;
    if (!access.isFullExclusiveAgency &&
        !access.isRegularAgency &&
        !access.isEntryExclusiveRank) {
      return;
    }

    setState(() => _tourLoading = true);

    try {
      final kind = switch (access) {
        _ when access.isRegularAgency => TasksOffersTourKind.normal,
        _ when access.isEntryExclusiveRank => TasksOffersTourKind.noRank,
        _ => TasksOffersTourKind.exclusive,
      };

      var rankName = '';
      var targetLots = '';
      if (kind == TasksOffersTourKind.exclusive) {
        await AgentTierService.instance.ensureLoaded();
        final authCheck = await AppSession.instance.ensureAuthCheck();
        final tier = await AgentTierService.instance.findTierByRankId(
          authCheck.agentRankId,
        );
        rankName = LocaleController.instance.isArabic
            ? tier?.nameAr ?? authCheck.agencyName
            : tier?.nameEn ?? authCheck.agencyName;
        targetLots = (_salary?.lotTarget ?? 100).toStringAsFixed(0);
      }

      final content = await _tourRepository.fetch(
        kind: kind,
        rankName: rankName,
        targetLots: targetLots,
      );
      if (!mounted) return;
      setState(() {
        _tourContent = content;
        _tourKind = kind;
        _showTour = true;
        _tourLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _tourLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.loadTourError),
          backgroundColor: AppColors.navy,
        ),
      );
    }
  }

  List<ClientsTourTarget> _tourTargets() {
    final content = _tourContent;
    final kind = _tourKind;
    if (content == null || kind == null) return const [];

    return switch (kind) {
      TasksOffersTourKind.exclusive => _exclusiveTourTargets(content),
      TasksOffersTourKind.normal => _normalTourTargets(content),
      TasksOffersTourKind.noRank => _noRankTourTargets(content),
    };
  }

  List<ClientsTourTarget> _exclusiveTourTargets(ClientsTourContent content) {
    final targets = <ClientsTourTarget>[
      ClientsTourTarget(
        id: 'pageOverview',
        key: _pageKey,
        padding: 6,
        fullPage: true,
      ),
      ClientsTourTarget(
        id: 'headerStats',
        key: _headerStatsKey,
        padding: 8,
      ),
      ClientsTourTarget(
        id: 'lotBonus',
        key: _lotBonusKey,
        padding: 8,
      ),
      ClientsTourTarget(
        id: 'statisticsButton',
        key: _statsButtonKey,
        padding: 8,
      ),
      ClientsTourTarget(
        id: 'statisticsModal',
        key: _statsModalKey,
        padding: 8,
      ),
    ];

    for (final task in _tasks) {
      final tourKey = task.tourCardKey;
      if (tourKey == null || content[tourKey] == null) continue;
      final mapKey = _taskCardMapKey(task, tourKey);
      targets.add(
        ClientsTourTarget(
          id: tourKey,
          key: _taskCardKey(mapKey),
          padding: 8,
        ),
      );
    }

    return targets;
  }

  List<ClientsTourTarget> _normalTourTargets(ClientsTourContent content) {
    final access = _access;
    final targets = <ClientsTourTarget>[
      ClientsTourTarget(
        id: 'pageOverview',
        key: _pageKey,
        padding: 6,
        fullPage: true,
      ),
      ClientsTourTarget(
        id: 'exclusiveUpgradeCta',
        key: _upgradeCtaKey,
        padding: 8,
      ),
      ClientsTourTarget(
        id: 'exclusiveAgreement',
        key: _exclusiveAgreementKey,
        padding: 8,
      ),
    ];

    for (final task in _tasks) {
      if (access?.canTourDailyPostsTask ?? false) {
        if (task.isDailyPost && content['dailyPosts'] != null) {
          targets.add(
            ClientsTourTarget(
              id: 'dailyPosts',
              key: _taskCardKey(_taskCardMapKey(task, 'dailyPosts')),
              padding: 8,
            ),
          );
        }
      }
      if (access?.canTourWeeklyAnalysisTask ?? false) {
        if (task.isWeeklyAnalysis && content['weeklyAnalysis'] != null) {
          targets.add(
            ClientsTourTarget(
              id: 'weeklyAnalysis',
              key: _taskCardKey(_taskCardMapKey(task, 'weeklyAnalysis')),
              padding: 8,
            ),
          );
        }
      }
    }

    return targets;
  }

  List<ClientsTourTarget> _noRankTourTargets(ClientsTourContent content) {
    final targets = <ClientsTourTarget>[
      ClientsTourTarget(
        id: 'pageOverview',
        key: _pageKey,
        padding: 6,
        fullPage: true,
      ),
    ];

    for (final task in _tasks) {
      if (task.isDailyPost && content['dailyPosts'] != null) {
        targets.add(
          ClientsTourTarget(
            id: 'dailyPosts',
            key: _taskCardKey(_taskCardMapKey(task, 'dailyPosts')),
            padding: 8,
          ),
        );
      }
      if (task.isWeeklyAnalysis && content['weeklyAnalysis'] != null) {
        targets.add(
          ClientsTourTarget(
            id: 'weeklyAnalysis',
            key: _taskCardKey(_taskCardMapKey(task, 'weeklyAnalysis')),
            padding: 8,
          ),
        );
      }
    }

    return targets;
  }

  GlobalKey _taskCardKey(String mapKey) {
    return _taskCardKeys.putIfAbsent(mapKey, GlobalKey.new);
  }

  String _taskCardMapKey(PublishingTask task, String tourKey) {
    return switch (tourKey) {
      'dailyPosts' => 'dailyPosts-${task.id ?? task.name}',
      'weeklyAnalysis' => 'weeklyAnalysis-${task.id ?? task.name}',
      _ => '${task.id ?? task.name}-$tourKey',
    };
  }

  void _onTourStepChanged(String stepId) {
    final showStatsModal = _tourKind == TasksOffersTourKind.exclusive &&
        stepId == 'statisticsModal';
    final showExclusiveDialog = _tourKind == TasksOffersTourKind.normal &&
        stepId == 'exclusiveAgreement';
    if (_showTourStatsModal == showStatsModal &&
        _showTourExclusiveDialog == showExclusiveDialog) {
      return;
    }
    setState(() {
      _showTourStatsModal = showStatsModal;
      _showTourExclusiveDialog = showExclusiveDialog;
    });
  }

  void _closeTour() {
    setState(() {
      _showTour = false;
      _showTourStatsModal = false;
      _showTourExclusiveDialog = false;
      _tourKind = null;
    });
  }

  Widget _buildTaskCard(PublishingTask task, TasksOffersAccess access) {
    final card = PublishingTaskCard(
      task: task,
      access: access,
      onUpgradeToExclusive: _showChangeToExclusive,
      activeDailySharesCount:
          task.isDailyPost ? _activeDailySharesCount : 0,
      onSubmit: task.hasCompanyRequests || !task.opensStandardSubmitDialog
          ? null
          : () => _onSubmitTask(task),
      onCompanyRequests:
          task.hasCompanyRequests ? () => _onCompanyRequests(task) : null,
      onRequestDailyPost: task.isDailyPost ? _onRequestDailyPost : null,
      onIncompleteDailyShares:
          task.isDailyPost ? _onIncompleteDailyShares : null,
      onMySubmissions: () => _onMySubmissions(task),
    );

    final tourKey = task.tourCardKey;
    if (tourKey == null) return card;

    return KeyedSubtree(
      key: _taskCardKey(_taskCardMapKey(task, tourKey)),
      child: card,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        if (_loading && _tasks.isEmpty && _access == null) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.teal),
          );
        }

        final access = _access ?? const TasksOffersAccess(6);
        final isRegularAgency = access.isRegularAgency;
        final isEntryExclusiveRank = access.isEntryExclusiveRank;

        if (_error != null &&
            _salary == null &&
            access.isFullExclusiveAgency) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _error!,
                    style: TextStyle(color: _mutedText, fontSize: 14.sp),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12.h),
                  TextButton(
                    onPressed: _load,
                    child: Text(AppStrings.retry),
                  ),
                ],
              ),
            ),
          );
        }

        final salary = _salary;
        final canTour = access.isFullExclusiveAgency && salary != null;

        return Stack(
          children: [
            KeyedSubtree(
              key: _pageKey,
              child: Column(
                children: [
                  Expanded(
                    child: RefreshIndicator(
                      color: AppColors.teal,
                      backgroundColor: AppColors.navy,
                      onRefresh: _load,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding:
                            EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 24.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (isRegularAgency)
                              _RegularAgencyUpgradeBanner(
                                onUpgrade: _showChangeToExclusive,
                                onTourTap: _startTour,
                                tourLoading: _tourLoading,
                                upgradeCtaKey: _upgradeCtaKey,
                              )
                            else if (isEntryExclusiveRank)
                              _EntryExclusiveRankBanner(
                                onTourTap: _startTour,
                                tourLoading: _tourLoading,
                              )
                            else if (salary != null)
                              _HeaderPanel(
                                salary: salary,
                                loading: _loading,
                                onRefresh: _load,
                                onStatsTap: () =>
                                    showSalaryStatisticsDialog(context),
                                onTourTap: _startTour,
                                tourLoading: _tourLoading,
                                canTour: canTour,
                                headerStatsKey: _headerStatsKey,
                                lotBonusKey: _lotBonusKey,
                                statsButtonKey: _statsButtonKey,
                              ),
                            SizedBox(height: 16.h),
                            if (_loading && _tasks.isEmpty)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 24.h),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.teal,
                                  ),
                                ),
                              )
                            else if (_tasksError != null)
                              _TasksSectionMessage(
                                message: _tasksError!,
                                onRetry: _load,
                              )
                            else if (_tasks.isEmpty)
                              _TasksSectionMessage(
                                message: AppStrings.noPublishingTasks,
                              )
                            else
                              ..._tasks.map(
                                (task) => Padding(
                                  padding: EdgeInsets.only(bottom: 12.h),
                                  child: _buildTaskCard(task, access),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_showTour && _showTourExclusiveDialog)
              Positioned.fill(
                child: Center(
                  child: ChangeToExclusiveDialog(
                    embedded: true,
                    onClose: _closeTour,
                    agreementSectionKey: _exclusiveAgreementKey,
                  ),
                ),
              ),
            if (_showTour && _showTourStatsModal)
              Positioned.fill(
                child: Center(
                  child: Container(
                    key: _statsModalKey,
                    margin: EdgeInsets.symmetric(horizontal: 16.w),
                    child: SalaryStatisticsDialog(
                      embedded: true,
                      onClose: _closeTour,
                    ),
                  ),
                ),
              ),
            if (_showTour && _tourContent != null)
              ClientsTourOverlay(
                targets: _tourTargets(),
                content: _tourContent!,
                modalStepIds: _tourKind == TasksOffersTourKind.normal
                    ? const {'exclusiveAgreement'}
                    : const {'statisticsModal'},
                onStepChanged: _onTourStepChanged,
                onClose: _closeTour,
              ),
          ],
        );
      },
    );
  }
}

class _EntryExclusiveRankBanner extends StatelessWidget {
  const _EntryExclusiveRankBanner({
    required this.onTourTap,
    required this.tourLoading,
  });

  final VoidCallback onTourTap;
  final bool tourLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(minWidth: 36.w, minHeight: 36.w),
            onPressed: tourLoading ? null : onTourTap,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.white.withValues(alpha: 0.05),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
                side: BorderSide(
                  color: AppColors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            icon: Icon(
              Icons.help_outline_rounded,
              color: AppColors.white.withValues(alpha: 0.55),
              size: 18.sp,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: _gold.withValues(alpha: 0.45)),
                color: AppColors.white.withValues(alpha: 0.03),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.salaryTasksOpeningSoon,
                      style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.88),
                        fontSize: 11.sp,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Icon(Icons.lock_rounded, color: _gold, size: 18.sp),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RegularAgencyUpgradeBanner extends StatelessWidget {
  const _RegularAgencyUpgradeBanner({
    required this.onUpgrade,
    required this.onTourTap,
    required this.tourLoading,
    required this.upgradeCtaKey,
  });

  final VoidCallback onUpgrade;
  final VoidCallback onTourTap;
  final bool tourLoading;
  final GlobalKey upgradeCtaKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            const Color(0xFF0F172A),
            const Color(0xFF1E293B).withValues(alpha: 0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: _gold.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(minWidth: 32.w, minHeight: 32.w),
            onPressed: tourLoading ? null : onTourTap,
            icon: Icon(
              Icons.help_outline_rounded,
              color: AppColors.white.withValues(alpha: 0.55),
              size: 20.sp,
            ),
          ),
          SizedBox(width: 4.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.workspace_premium_rounded,
                        color: _gold, size: 18.sp),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text(
                        AppStrings.higherRewardsAwait,
                        style: TextStyle(
                          color: _gold,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  AppStrings.moveToExclusiveNow,
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.82),
                    fontSize: 11.sp,
                    height: 1.3,
                  ),
                ),
                SizedBox(height: 10.h),
                KeyedSubtree(
                  key: upgradeCtaKey,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onUpgrade,
                      borderRadius: BorderRadius.circular(999),
                      child: Ink(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          border:
                              Border.all(color: _gold.withValues(alpha: 0.55)),
                          color: _gold.withValues(alpha: 0.08),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.workspace_premium_rounded,
                                color: _gold, size: 14.sp),
                            SizedBox(width: 6.w),
                            Flexible(
                              child: Text(
                                AppStrings.switchToExclusiveAgency,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _gold,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TasksSectionMessage extends StatelessWidget {
  const _TasksSectionMessage({
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            style: TextStyle(color: _mutedText, fontSize: 13.sp),
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            SizedBox(height: 8.h),
            TextButton(onPressed: onRetry, child: Text(AppStrings.retry)),
          ],
        ],
      ),
    );
  }
}

class _HeaderPanel extends StatelessWidget {
  const _HeaderPanel({
    required this.salary,
    required this.loading,
    required this.onRefresh,
    required this.onStatsTap,
    required this.onTourTap,
    required this.tourLoading,
    required this.canTour,
    required this.headerStatsKey,
    required this.lotBonusKey,
    required this.statsButtonKey,
  });

  final AgentSalary salary;
  final bool loading;
  final VoidCallback onRefresh;
  final VoidCallback onStatsTap;
  final VoidCallback onTourTap;
  final bool tourLoading;
  final bool canTour;
  final GlobalKey headerStatsKey;
  final GlobalKey lotBonusKey;
  final GlobalKey statsButtonKey;

  String _format(num value) => value.toStringAsFixed(2);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: appCardDecoration(
        borderRadius: BorderRadius.circular(_kHeaderRadius),
      ).copyWith(
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF38BDF8).withValues(alpha: 0.07),
            blurRadius: 18,
            offset: const Offset(0, 2),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.32),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_kHeaderRadius),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 64.h,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.white.withValues(alpha: 0.06),
                      AppColors.white.withValues(alpha: 0.01),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KeyedSubtree(
                    key: headerStatsKey,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _DualMetricCard(
                            rightLabel: AppStrings.dueSalary,
                            rightValue: _format(salary.salary),
                            leftLabel: AppStrings.baseSalary,
                            leftValue: _format(salary.baseSalary),
                            progress: salary.salaryProgress,
                            muteRight: salary.salary == 0,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Expanded(
                          child: _DualMetricCard(
                            rightLabel: AppStrings.totalPoints,
                            rightValue: _format(salary.points),
                            leftLabel: AppStrings.totalPoints,
                            leftValue: _format(salary.pointsTarget),
                            progress: salary.pointsProgress,
                            muteRight: salary.points == 0,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Expanded(
                          child: _DualMetricCard(
                            rightLabel: AppStrings.depositedAccountsLot,
                            rightValue: _format(salary.lot),
                            leftLabel: AppStrings.lot,
                            leftValue: _format(salary.lotTarget),
                            progress: salary.lotProgress,
                            muteRight: salary.lot == 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: KeyedSubtree(
                          key: lotBonusKey,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 6.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF22C55E).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10.r),
                              border: Border.all(
                                color: const Color(0xFF22C55E).withValues(alpha: 0.22),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    AppStrings.lotReward,
                                    textAlign: TextAlign.end,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: AppColors.white.withValues(alpha: 0.72),
                                      fontSize: 11.sp,
                                      height: 1.1,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 6.w),
                                Text(
                                  '\$${_format(salary.lotsReward)}',
                                  style: TextStyle(
                                    color: const Color(0xFF7CB896),
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                    height: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      _ToolbarIconButton(
                        icon: Icons.help_outline_rounded,
                        onTap: canTour ? onTourTap : () {},
                        active: tourLoading,
                      ),
                      SizedBox(width: 4.w),
                      _ToolbarIconButton(
                        icon: Icons.sync_rounded,
                        onTap: loading ? () {} : onRefresh,
                        active: loading,
                        activeColor: const Color(0xFF9333EA),
                      ),
                      SizedBox(width: 4.w),
                      KeyedSubtree(
                        key: statsButtonKey,
                        child: _ToolbarIconButton(
                          icon: Icons.pie_chart_outline_rounded,
                          onTap: onStatsTap,
                          activeColor: const Color(0xFF9333EA),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryStatCard(
                          label: AppStrings.sentSubmissions,
                          value:
                              '${salary.sent.toInt()} / ${salary.sentTarget.toInt()}',
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: _SummaryStatCard(
                          label: AppStrings.canApplySubmissions,
                          value: '${salary.canApply.toInt()}',
                          highlight: salary.canApply > 0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DualMetricCard extends StatelessWidget {
  const _DualMetricCard({
    required this.rightLabel,
    required this.rightValue,
    required this.leftLabel,
    required this.leftValue,
    required this.progress,
    this.muteRight = false,
  });

  final String rightLabel;
  final String rightValue;
  final String leftLabel;
  final String leftValue;
  final double progress;
  final bool muteRight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _MetricColumn(
                  label: rightLabel,
                  value: rightValue,
                  muted: muteRight,
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: _MetricColumn(
                  label: leftLabel,
                  value: leftValue,
                  alignEnd: true,
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(4.r),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 3.h,
              backgroundColor: _barBg,
              color: AppColors.gold,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  const _MetricColumn({
    required this.label,
    required this.value,
    this.muted = false,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool muted;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final textAlign = alignEnd ? TextAlign.end : TextAlign.start;
    final crossAxisAlignment =
        alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start;

    return Column(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: textAlign,
          style: TextStyle(
            color: _mutedText,
            fontSize: 11.sp,
            height: 1.15,
          ),
        ),
        SizedBox(height: 3.h),
        Text(
          value,
          textAlign: textAlign,
          style: TextStyle(
            color: muted ? _mutedText : AppColors.white,
            fontSize: 10.sp,
            fontWeight: FontWeight.w600,
            height: 1,
          ),
        ),
      ],
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  const _SummaryStatCard({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: _mutedText, fontSize: 11.sp),
            ),
          ),
          SizedBox(width: 6.w),
          Text(
            value,
            style: TextStyle(
              color: highlight ? AppColors.teal : AppColors.white,
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolbarIconButton extends StatelessWidget {
  const _ToolbarIconButton({
    required this.icon,
    required this.onTap,
    this.active = false,
    this.activeColor = AppColors.white,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool active;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    final useGreenActive = activeColor == AppColors.white;
    final iconColor = active
        ? (useGreenActive
            ? const Color(0xFF86EFAC)
            : activeColor)
        : AppColors.white.withValues(alpha: 0.92);
    final borderColor = active
        ? (useGreenActive
            ? const Color(0xFF86EFAC).withValues(alpha: 0.35)
            : activeColor.withValues(alpha: 0.45))
        : AppColors.white.withValues(alpha: 0.1);
    final bgColor = active
        ? (useGreenActive
            ? const Color(0x1A22C55E)
            : activeColor.withValues(alpha: 0.12))
        : AppColors.white.withValues(alpha: 0.04);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.r),
        splashColor: AppColors.white.withValues(alpha: 0.06),
        highlightColor: AppColors.white.withValues(alpha: 0.03),
        child: Container(
          width: _kHeaderIconBox,
          height: _kHeaderIconBox,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: borderColor),
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: iconColor, size: _kHeaderIconSize),
        ),
      ),
    );
  }
}
