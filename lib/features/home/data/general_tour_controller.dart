import 'package:flutter/foundation.dart';

import '../../../core/session/app_session.dart';
import '../../../core/storage/onboarding_storage.dart';
import '../../clients/models/clients_tour_content.dart';
import '../models/general_tour_content.dart';
import 'complete_tour_repository.dart';
import 'general_tour_anchors.dart';
import 'general_tour_repository.dart';

class GeneralTourController extends ChangeNotifier {
  GeneralTourController._();

  static final GeneralTourController instance = GeneralTourController._();

  final _repository = GeneralTourRepository();
  final _completeRepository = CompleteTourRepository();

  bool _active = false;
  bool _loading = false;
  int _currentIndex = 0;
  List<GeneralTourStep> _steps = const [];
  GeneralTourDetailedHint _detailedHint = const GeneralTourDetailedHint(
    label: '',
    prefix: '',
    suffix: '',
  );

  bool get active => _active;
  bool get loading => _loading;
  int get currentIndex => _currentIndex;
  int get stepCount => _steps.length;
  GeneralTourDetailedHint get detailedHint => _detailedHint;

  GeneralTourStep? get currentStep =>
      _currentIndex >= 0 && _currentIndex < _steps.length
          ? _steps[_currentIndex]
          : null;

  int get currentPageIndex => currentStep?.pageIndex ?? 0;

  bool get isFirst => _currentIndex == 0;
  bool get isLast => _currentIndex == _steps.length - 1;

  Future<void> start() async {
    if (_loading || _active) return;

    _loading = true;
    notifyListeners();

    try {
      final authCheck = await AppSession.instance.ensureAuthCheck();
      final content = await _repository.fetch(
        agentRankId: authCheck.agentRankId,
      );
      _steps = _buildSteps(content);
      if (_steps.isEmpty) {
        throw const GeneralTourException('لا توجد خطوات للجولة التعريفية');
      }
      _detailedHint = content.detailedHint;
      _currentIndex = 0;
      _active = true;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  List<GeneralTourStep> _buildSteps(GeneralTourContentPackage content) {
    final definitions = <({
      int pageIndex,
      ClientsTourContent source,
      String stepId,
      bool showHint,
    })>[
      (
        pageIndex: 0,
        source: content.home,
        stepId: 'sidebarDashboard',
        showHint: true,
      ),
      (
        pageIndex: 0,
        source: content.home,
        stepId: 'dashboardPageTourHelp',
        showHint: false,
      ),
      (
        pageIndex: 1,
        source: content.clients,
        stepId: 'clientsPageOverview',
        showHint: true,
      ),
      (
        pageIndex: 2,
        source: content.commissions,
        stepId: 'commissionsPageOverview',
        showHint: true,
      ),
      (
        pageIndex: 3,
        source: content.stagesPath,
        stepId: 'agentRanksPageOverview',
        showHint: true,
      ),
      (
        pageIndex: 4,
        source: content.subAgents,
        stepId: 'subibPageOverview',
        showHint: true,
      ),
      (
        pageIndex: 5,
        source: content.referralTransfer,
        stepId: 'myTimelinePageOverview',
        showHint: true,
      ),
      (
        pageIndex: 6,
        source: content.financialOperations,
        stepId: 'transactionHistoryPageOverview',
        showHint: true,
      ),
      (
        pageIndex: 7,
        source: content.salaryTasks,
        stepId: 'salaryTasksPageOverview',
        showHint: true,
      ),
      (
        pageIndex: 8,
        source: content.promotionalBonus,
        stepId: 'promoBonusPageOverview',
        showHint: true,
      ),
    ];

    final steps = <GeneralTourStep>[];
    for (final definition in definitions) {
      final stepContent = definition.source[definition.stepId];
      if (stepContent == null) continue;
      steps.add(
        GeneralTourStep(
          pageIndex: definition.pageIndex,
          stepId: definition.stepId,
          content: stepContent,
          showHint: definition.showHint,
          fullPage: definition.stepId != 'dashboardPageTourHelp',
          targetKey: definition.stepId == 'dashboardPageTourHelp'
              ? GeneralTourAnchors.pageTourHelp
              : null,
        ),
      );
    }
    return steps;
  }

  void next() {
    if (!_active || _steps.isEmpty) return;
    if (isLast) {
      finish();
      return;
    }
    _currentIndex++;
    notifyListeners();
  }

  void previous() {
    if (!_active || isFirst) return;
    _currentIndex--;
    notifyListeners();
  }

  Future<void> skip() => finish();

  Future<void> finish() async {
    if (!_active) return;

    _active = false;
    notifyListeners();

    try {
      await _completeRepository.complete();
      await AppSession.instance.ensureAuthCheck(forceRefresh: true);
      await OnboardingStorage.markGeneralInviteCompleted();
    } catch (_) {}

    notifyListeners();
  }
}
