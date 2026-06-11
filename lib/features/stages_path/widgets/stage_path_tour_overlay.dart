import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../clients/models/clients_tour_content.dart';
import '../data/stage_path_tour_repository.dart';
import '../models/stage_path_models.dart';

enum _StagePathTourPhase { introBeam, currentRank, nextRank, finishBeam }

class StagePathTourOverlay extends StatefulWidget {
  const StagePathTourOverlay({
    super.key,
    required this.data,
    required this.content,
    required this.nodeKeys,
    required this.cardKeys,
    required this.scrollController,
    required this.onClose,
    this.beamIntroOnly = false,
  });

  /// Plays the intro beam animation only (e.g. during the general platform tour).
  const StagePathTourOverlay.beamIntro({
    super.key,
    required this.data,
    required this.nodeKeys,
    required this.cardKeys,
    required this.scrollController,
  })  : content = null,
        onClose = null,
        beamIntroOnly = true;

  final StagePathPageData data;
  final StagePathTourContent? content;
  final List<GlobalKey> nodeKeys;
  final List<GlobalKey> cardKeys;
  final ScrollController scrollController;
  final VoidCallback? onClose;
  final bool beamIntroOnly;

  @override
  State<StagePathTourOverlay> createState() => _StagePathTourOverlayState();
}

class _StagePathTourOverlayState extends State<StagePathTourOverlay>
    with TickerProviderStateMixin {
  final _overlayKey = GlobalKey();

  _StagePathTourPhase _phase = _StagePathTourPhase.introBeam;
  int _stepIndex = 0;
  Offset? _beamPosition;
  Rect? _targetRect;
  bool _beamIsExclusive = false;

  late final int _currentIndex;
  late final int _nextIndex;
  late final int _lastIndex;
  late final bool _hasNextStep;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.data.items.indexWhere(
      (item) => item.state == StagePathTierState.current,
    );
    _nextIndex = widget.data.items.indexWhere(
      (item) => item.state == StagePathTierState.next,
    );
    _lastIndex = widget.data.items.length - 1;
    _hasNextStep = !widget.beamIntroOnly &&
        widget.content!.nextRank != null &&
        _nextIndex >= 0 &&
        _nextIndex != _currentIndex;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.beamIntroOnly) {
        _beginBeamIntro();
      } else {
        _beginTour();
      }
    });
  }

  Future<void> _beginBeamIntro() async {
    await _scrollToBeginning();
    if (!mounted) return;
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (!mounted) return;
    final targetIndex = _currentIndex < 0 ? 0 : _currentIndex;
    await _animateBeam(0, targetIndex);
  }

  Future<void> _beginTour() async {
    await _scrollToBeginning();
    if (!mounted) return;
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (!mounted) return;
    await _animateBeam(0, _currentIndex < 0 ? 0 : _currentIndex);
    if (!mounted) return;
    await _showStep(_StagePathTourPhase.currentRank, _currentIndex);
  }

  Future<void> _scrollToBeginning() async {
    if (!widget.scrollController.hasClients) return;
    await widget.scrollController.animateTo(
      widget.scrollController.position.minScrollExtent,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
    );
    await WidgetsBinding.instance.endOfFrame;
    await Future<void>.delayed(const Duration(milliseconds: 80));
  }

  void _followBeamNode(int index) {
    if (index < 0 || index >= widget.cardKeys.length) return;
    final targetContext = widget.cardKeys[index].currentContext;
    if (targetContext == null || !targetContext.mounted) return;
    Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOut,
      alignment: 0.42,
    );
  }

  Offset? _nodeCenter(int index) {
    if (index < 0 || index >= widget.nodeKeys.length) return null;
    final box =
        widget.nodeKeys[index].currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final overlayBox =
        _overlayKey.currentContext?.findRenderObject() as RenderBox?;
    if (overlayBox == null) return null;
    final global = box.localToGlobal(box.size.center(Offset.zero));
    return overlayBox.globalToLocal(global);
  }

  Rect? _cardRect(int index, {double padding = 8}) {
    if (index < 0 || index >= widget.cardKeys.length) return null;
    final box =
        widget.cardKeys[index].currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final overlayBox =
        _overlayKey.currentContext?.findRenderObject() as RenderBox?;
    if (overlayBox == null) return null;
    final topLeft = overlayBox.globalToLocal(box.localToGlobal(Offset.zero));
    final bottomRight = overlayBox.globalToLocal(
      box.localToGlobal(box.size.bottomRight(Offset.zero)),
    );
    return Rect.fromLTRB(
      topLeft.dx - padding,
      topLeft.dy - padding,
      bottomRight.dx + padding,
      bottomRight.dy + padding,
    );
  }

  Future<void> _animateBeam(int fromIndex, int toIndex) async {
    if (fromIndex < 0) fromIndex = 0;
    if (toIndex < 0) toIndex = 0;

    if (fromIndex == toIndex) {
      final end = _nodeCenter(toIndex);
      if (mounted && end != null) {
        setState(() {
          _beamPosition = end;
          _beamIsExclusive = _tierIsExclusive(toIndex);
        });
      }
      return;
    }

    if (fromIndex > toIndex) {
      final end = _nodeCenter(toIndex);
      if (mounted && end != null) {
        setState(() {
          _beamPosition = end;
          _beamIsExclusive = _tierIsExclusive(toIndex);
        });
      }
      return;
    }

    setState(() => _targetRect = null);

    if (fromIndex == 0) {
      await _scrollToBeginning();
      if (!mounted) return;
    }

    final segmentCount = toIndex - fromIndex;
    final controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 700 + segmentCount * 420),
    );
    final animation = CurvedAnimation(
      parent: controller,
      curve: Curves.linear,
    );

    var lastFollowIndex = fromIndex;
    _followBeamNode(fromIndex);

    final startPos = _nodeCenter(fromIndex);
    if (startPos != null && mounted) {
      setState(() {
        _beamPosition = startPos;
        _beamIsExclusive = _tierIsExclusive(fromIndex);
      });
    }

    void onTick() {
      if (!mounted) return;

      final segmentProgress = animation.value * segmentCount;
      final segmentIndex =
          segmentProgress.floor().clamp(0, segmentCount - 1).toInt();
      final localT = (segmentProgress - segmentIndex).clamp(0.0, 1.0);
      final nodeFrom = fromIndex + segmentIndex;
      final nodeTo = nodeFrom + 1;

      final start = _nodeCenter(nodeFrom);
      final end = _nodeCenter(nodeTo);
      if (start == null || end == null) return;

      setState(() {
        _beamPosition = Offset.lerp(start, end, localT);
        _beamIsExclusive = localT >= 0.5
            ? _tierIsExclusive(nodeTo)
            : _tierIsExclusive(nodeFrom);
      });

      if (nodeTo > lastFollowIndex) {
        lastFollowIndex = nodeTo;
        _followBeamNode(nodeTo);
      }
    }

    animation.addListener(onTick);
    await controller.forward();
    animation.removeListener(onTick);
    controller.dispose();

    final finalPos = _nodeCenter(toIndex);
    if (mounted && finalPos != null) {
      setState(() {
        _beamPosition = finalPos;
        _beamIsExclusive = _tierIsExclusive(toIndex);
      });
    }
  }

  bool _tierIsExclusive(int index) {
    if (index < 0 || index >= widget.data.items.length) return false;
    return widget.data.items[index].isExclusive;
  }

  Future<void> _scrollToNode(int index) async {
    if (index < 0 || index >= widget.cardKeys.length) return;
    final targetContext = widget.cardKeys[index].currentContext;
    if (targetContext == null || !targetContext.mounted) return;
    await Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      alignment: 0.35,
    );
    await WidgetsBinding.instance.endOfFrame;
  }

  Future<void> _showStep(_StagePathTourPhase phase, int index) async {
    if (index < 0) index = 0;
    setState(() {
      _phase = phase;
      _stepIndex = phase == _StagePathTourPhase.currentRank ? 0 : 1;
      _beamPosition = _nodeCenter(index);
      _beamIsExclusive = _tierIsExclusive(index);
    });

    await _scrollToNode(index);
    await Future<void>.delayed(const Duration(milliseconds: 80));
    if (!mounted) return;
    setState(() => _targetRect = _cardRect(index));
  }

  Future<void> _handleNext() async {
    if (_phase == _StagePathTourPhase.currentRank && _hasNextStep) {
      await _showStep(_StagePathTourPhase.nextRank, _nextIndex);
      return;
    }

    final start = _phase == _StagePathTourPhase.nextRank && _nextIndex >= 0
        ? _nextIndex
        : (_currentIndex >= 0 ? _currentIndex : 0);

    setState(() {
      _phase = _StagePathTourPhase.finishBeam;
      _targetRect = null;
    });

    await _animateBeam(start, _lastIndex);
    if (!mounted) return;
    widget.onClose?.call();
  }

  void _handlePrevious() {
    if (_phase != _StagePathTourPhase.nextRank) return;
    _showStep(_StagePathTourPhase.currentRank, _currentIndex);
  }

  bool get _isLastStep =>
      _phase == _StagePathTourPhase.nextRank || !_hasNextStep;

  int get _stepCount => _hasNextStep ? 2 : 1;

  ClientsTourStepContent get _stepContent {
    if (_phase == _StagePathTourPhase.nextRank &&
        widget.content!.nextRank != null) {
      return widget.content!.nextRank!;
    }
    return widget.content!.currentRank;
  }

  @override
  Widget build(BuildContext context) {
    final showCard = !widget.beamIntroOnly &&
        (_phase == _StagePathTourPhase.currentRank ||
            _phase == _StagePathTourPhase.nextRank);

    return Positioned.fill(
      child: Material(
        color: Colors.transparent,
        child: Stack(
          key: _overlayKey,
          children: [
            if (showCard)
              Positioned.fill(
                child: CustomPaint(
                  painter: _StagePathTourFramePainter(target: _targetRect),
                ),
              ),
            if (_beamPosition != null)
              Positioned(
                left: _beamPosition!.dx - 14,
                top: _beamPosition!.dy - 14,
                child: _BeamGlow(isExclusive: _beamIsExclusive),
              ),
            if (showCard && _targetRect != null)
              _StagePathTourCard(
                title: _stepContent.title,
                description: _stepContent.description,
                stepIndex: _stepIndex,
                stepCount: _stepCount,
                isLast: _isLastStep,
                onNext: _handleNext,
                onPrevious:
                    _phase == _StagePathTourPhase.nextRank ? _handlePrevious : null,
                onSkip: widget.onClose!,
              ),
          ],
        ),
      ),
    );
  }
}

class _BeamGlow extends StatelessWidget {
  const _BeamGlow({required this.isExclusive});

  final bool isExclusive;

  static const _regularBlue = Color(0xFF38BDF8);
  static const _regularCore = Color(0xFFB8EEFF);

  @override
  Widget build(BuildContext context) {
    final coreColor = isExclusive ? const Color(0xFFFFF3B0) : _regularCore;
    final midColor = isExclusive
        ? AppColors.gold.withValues(alpha: 0.95)
        : _regularBlue.withValues(alpha: 0.95);
    final outerColor = isExclusive
        ? AppColors.gold.withValues(alpha: 0.35)
        : _regularBlue.withValues(alpha: 0.35);
    final glowStrong = isExclusive
        ? AppColors.gold.withValues(alpha: 0.85)
        : _regularBlue.withValues(alpha: 0.85);
    final glowSoft = isExclusive
        ? AppColors.gold.withValues(alpha: 0.45)
        : _regularBlue.withValues(alpha: 0.45);

    return IgnorePointer(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              coreColor,
              midColor,
              outerColor,
              Colors.transparent,
            ],
            stops: const [0.1, 0.35, 0.65, 1],
          ),
          boxShadow: [
            BoxShadow(
              color: glowStrong,
              blurRadius: 18,
              spreadRadius: 3,
            ),
            BoxShadow(
              color: glowSoft,
              blurRadius: 32,
              spreadRadius: 8,
            ),
          ],
        ),
      ),
    );
  }
}

class _StagePathTourFramePainter extends CustomPainter {
  const _StagePathTourFramePainter({required this.target});

  final Rect? target;

  @override
  void paint(Canvas canvas, Size size) {
    final scrim = Paint()..color = Colors.black.withValues(alpha: 0.48);
    final fullPath = Path()..addRect(Offset.zero & size);

    if (target == null) {
      canvas.drawPath(fullPath, scrim);
      return;
    }

    final radius = Radius.circular(16.r);
    final targetPath = Path()
      ..addRRect(RRect.fromRectAndRadius(target!, radius));
    final overlay =
        Path.combine(PathOperation.difference, fullPath, targetPath);
    canvas.drawPath(overlay, scrim);

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = AppColors.gold.withValues(alpha: 0.28)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawRRect(RRect.fromRectAndRadius(target!, radius), glowPaint);

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = AppColors.gold;
    canvas.drawRRect(RRect.fromRectAndRadius(target!, radius), borderPaint);
  }

  @override
  bool shouldRepaint(covariant _StagePathTourFramePainter oldDelegate) {
    return oldDelegate.target != target;
  }
}

class _StagePathTourCard extends StatelessWidget {
  const _StagePathTourCard({
    required this.title,
    required this.description,
    required this.stepIndex,
    required this.stepCount,
    required this.isLast,
    required this.onNext,
    required this.onSkip,
    this.onPrevious,
  });

  final String title;
  final String description;
  final int stepIndex;
  final int stepCount;
  final bool isLast;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final VoidCallback? onPrevious;

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final cardWidth = math.min(screenSize.width - 32.w, 360.w);
    final left = ((screenSize.width - cardWidth) / 2).clamp(16.w, 10000.0);

    return Positioned(
      bottom: 14.h,
      left: left,
      width: cardWidth,
      child: Container(
        padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 14.h),
        decoration: BoxDecoration(
          color: const Color(0xFFE8EEF5).withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(14.r),
          border: const BorderDirectional(
            end: BorderSide(color: Color(0xFF0EA5E9), width: 4),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF38BDF8).withValues(alpha: 0.35),
              blurRadius: 18,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.start,
              style: TextStyle(
                color: const Color(0xFF061B3A),
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              description,
              textAlign: TextAlign.start,
              style: TextStyle(
                color: const Color(0xFF17325A),
                fontSize: 13.sp,
                height: 1.65,
              ),
            ),
            SizedBox(height: 14.h),
            Row(
              children: [
                _TourButton(
                  label: AppStrings.previous,
                  filled: false,
                  onTap: onPrevious,
                ),
                SizedBox(width: 16.w),
                TextButton(
                  onPressed: onSkip,
                  child: Text(
                    AppStrings.skip,
                    style: TextStyle(
                      color: const Color(0xFF507096),
                      fontSize: 12.sp,
                    ),
                  ),
                ),
                const Spacer(),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < stepCount; i++) ...[
                      if (i > 0) SizedBox(width: 6.w),
                      Container(
                        width: i == stepIndex ? 18.w : 8.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: i == stepIndex
                              ? const Color(0xFF0EA5E9)
                              : const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(width: 12.w),
                _TourButton(
                  label: isLast ? AppStrings.finish : AppStrings.next,
                  filled: true,
                  onTap: onNext,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TourButton extends StatelessWidget {
  const _TourButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        backgroundColor: filled ? const Color(0xFF0EA5E9) : AppColors.white,
        foregroundColor: filled ? AppColors.white : const Color(0xFF0EA5E9),
        disabledForegroundColor: const Color(0xFF8AA0B8),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.r)),
      ),
      child: Text(label, style: TextStyle(fontSize: 12.sp)),
    );
  }
}
