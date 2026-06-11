import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../models/clients_tour_content.dart';

class ClientsTourTarget {
  const ClientsTourTarget({
    required this.id,
    required this.key,
    this.padding = 8,
    this.fullPage = false,
  });

  final String id;
  final GlobalKey key;
  final double padding;
  final bool fullPage;
}

class ClientsTourOverlay extends StatefulWidget {
  const ClientsTourOverlay({
    super.key,
    required this.targets,
    required this.content,
    required this.onClose,
    this.onStepChanged,
    this.onLastNext,
    this.modalStepIds = const {'statsModal'},
  });

  final List<ClientsTourTarget> targets;
  final ClientsTourContent content;
  final VoidCallback onClose;
  final ValueChanged<String>? onStepChanged;
  final VoidCallback? onLastNext;
  final Set<String> modalStepIds;

  @override
  State<ClientsTourOverlay> createState() => _ClientsTourOverlayState();
}

class _ClientsTourOverlayState extends State<ClientsTourOverlay> {
  final _overlayKey = GlobalKey();
  int _index = 0;
  Rect? _targetRect;

  ClientsTourTarget get _target => widget.targets[_index];
  ClientsTourStepContent get _step =>
      widget.content[_target.id] ??
      const ClientsTourStepContent(title: '', description: '');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      widget.onStepChanged?.call(_target.id);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      if (mounted) await _focusCurrent();
    });
  }

  Future<void> _focusCurrent() async {
    if (_target.fullPage) {
      if (!mounted) return;
      final size = _overlaySize ?? MediaQuery.sizeOf(context);
      setState(() {
        _targetRect = Rect.fromLTWH(
          10.w,
          10.h,
          size.width - 20.w,
          size.height - 20.h,
        );
      });
      return;
    }

    final targetContext = _target.key.currentContext;
    if (targetContext == null) return;

    if (!_target.fullPage && !widget.modalStepIds.contains(_target.id)) {
      await Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        alignment: 0.2,
      );
    }

    await WidgetsBinding.instance.endOfFrame;
    await Future<void>.delayed(const Duration(milliseconds: 80));
    if (!mounted) return;
    setState(() => _targetRect = _readRect(_target.key, _target.padding));
  }

  Size? get _overlaySize {
    final renderObject = _overlayKey.currentContext?.findRenderObject();
    if (renderObject is RenderBox && renderObject.hasSize) {
      return renderObject.size;
    }
    return null;
  }

  Rect? _readRect(GlobalKey key, double padding) {
    final context = key.currentContext;
    if (context == null) return null;

    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return null;

    final overlayRenderObject =
        _overlayKey.currentContext?.findRenderObject();
    if (overlayRenderObject is! RenderBox) return null;

    final globalTopLeft = renderObject.localToGlobal(Offset.zero);
    final overlayTopLeft = overlayRenderObject.localToGlobal(Offset.zero);
    final topLeft = globalTopLeft - overlayTopLeft;
    return (topLeft & renderObject.size).inflate(padding.r);
  }

  Future<void> _goTo(int index) async {
    if (index < 0 || index >= widget.targets.length) return;
    setState(() {
      _index = index;
      _targetRect = null;
    });
    widget.onStepChanged?.call(_target.id);
    await WidgetsBinding.instance.endOfFrame;
    await Future<void>.delayed(const Duration(milliseconds: 80));
    await _focusCurrent();
  }

  bool get _isLast => _index == widget.targets.length - 1;

  bool get _continuesOnLastStep => _isLast && widget.onLastNext != null;

  void _handleNext() {
    if (_isLast) {
      if (widget.onLastNext != null) {
        widget.onLastNext!();
      } else {
        widget.onClose();
      }
      return;
    }
    _goTo(_index + 1);
  }

  @override
  Widget build(BuildContext context) {
    final rect = _targetRect;
    final mediaSize = MediaQuery.sizeOf(context);

    return Positioned.fill(
      child: Material(
        color: Colors.transparent,
        child: Stack(
          key: _overlayKey,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _TourFramePainter(target: rect),
              ),
            ),
            if (rect != null)
              _TourCard(
                rect: rect,
                screenSize: mediaSize,
                title: _step.title,
                description: _step.description,
                isLast: _isLast && widget.onLastNext == null,
                continuesOnLastStep: _continuesOnLastStep,
                forceBottom:
                    _target.fullPage || widget.modalStepIds.contains(_target.id),
                onNext: _handleNext,
                onPrevious: _index == 0 ? null : () => _goTo(_index - 1),
                onSkip: widget.onClose,
              ),
          ],
        ),
      ),
    );
  }
}

class _TourFramePainter extends CustomPainter {
  _TourFramePainter({required this.target});

  final Rect? target;

  @override
  void paint(Canvas canvas, Size size) {
    final scrim = Paint()..color = Colors.black.withValues(alpha: 0.48);
    final fullPath = Path()..addRect(Offset.zero & size);

    if (target == null) {
      canvas.drawPath(fullPath, scrim);
      return;
    }

    final radius = Radius.circular(18.r);
    final targetPath = Path()
      ..addRRect(RRect.fromRectAndRadius(target!, radius));
    final overlay = Path.combine(PathOperation.difference, fullPath, targetPath);
    canvas.drawPath(overlay, scrim);

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..color = const Color(0xFF38BDF8).withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawRRect(RRect.fromRectAndRadius(target!, radius), glowPaint);

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = const Color(0xFF38BDF8);
    canvas.drawRRect(RRect.fromRectAndRadius(target!, radius), borderPaint);
  }

  @override
  bool shouldRepaint(covariant _TourFramePainter oldDelegate) {
    return oldDelegate.target != target;
  }
}

class _TourCard extends StatelessWidget {
  const _TourCard({
    required this.rect,
    required this.screenSize,
    required this.title,
    required this.description,
    required this.isLast,
    required this.continuesOnLastStep,
    required this.forceBottom,
    required this.onNext,
    required this.onSkip,
    this.onPrevious,
  });

  final Rect rect;
  final Size screenSize;
  final String title;
  final String description;
  final bool isLast;
  final bool continuesOnLastStep;
  final bool forceBottom;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final VoidCallback? onPrevious;

  @override
  Widget build(BuildContext context) {
    final cardWidth = math.min(screenSize.width - 32.w, 360.w);
    const gap = 14.0;
    final belowTop = rect.bottom + gap.h;
    final aboveTop = rect.top - 220.h - gap.h;
    final top = belowTop + 210.h < screenSize.height
        ? belowTop
        : math.max(24.h, aboveTop);
    final left = ((screenSize.width - cardWidth) / 2).clamp(16.w, 10000.0);
    final maxCardHeight = forceBottom
        ? screenSize.height * 0.38
        : screenSize.height * 0.55;

    final card = ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxCardHeight),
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
            SizedBox(height: 10.h),
            Flexible(
              child: SingleChildScrollView(
                child: Text(
                  description,
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    color: const Color(0xFF17325A),
                    fontSize: 13.sp,
                    height: 1.65,
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.h),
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
                _TourButton(
                  label: continuesOnLastStep
                      ? AppStrings.next
                      : (isLast ? AppStrings.finish : AppStrings.next),
                  filled: true,
                  onTap: onNext,
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (forceBottom) {
      return Positioned(
        bottom: 14.h,
        left: left,
        width: cardWidth,
        child: card,
      );
    }

    return Positioned(
      top: top,
      left: left,
      width: cardWidth,
      child: card,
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
