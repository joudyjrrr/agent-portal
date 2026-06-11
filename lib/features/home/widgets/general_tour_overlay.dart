import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../data/general_tour_anchors.dart';
import '../data/general_tour_controller.dart';
import '../models/general_tour_content.dart';

class GeneralTourOverlay extends StatefulWidget {
  const GeneralTourOverlay({
    super.key,
    required this.controller,
  });

  final GeneralTourController controller;

  @override
  State<GeneralTourOverlay> createState() => _GeneralTourOverlayState();
}

class _GeneralTourOverlayState extends State<GeneralTourOverlay> {
  final _overlayKey = GlobalKey();
  Rect? _targetRect;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateTargetRect());
  }

  @override
  void didUpdateWidget(covariant GeneralTourOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller.currentIndex != widget.controller.currentIndex) {
      setState(() => _targetRect = null);
      WidgetsBinding.instance.addPostFrameCallback((_) => _updateTargetRect());
    }
  }

  Future<void> _updateTargetRect() async {
    final step = widget.controller.currentStep;
    if (step == null || !mounted) return;

    if (step.fullPage) {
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

    await WidgetsBinding.instance.endOfFrame;
    await Future<void>.delayed(const Duration(milliseconds: 80));
    if (!mounted) return;

    final rect = _readRect(step.targetKey, padding: 10) ??
        _readRect(GeneralTourAnchors.headerHelp, padding: 10) ??
        _readRect(GeneralTourAnchors.pageTourHelp, padding: 10);

    setState(() => _targetRect = rect);
  }

  Size? get _overlaySize {
    final renderObject = _overlayKey.currentContext?.findRenderObject();
    if (renderObject is RenderBox && renderObject.hasSize) {
      return renderObject.size;
    }
    return null;
  }

  Rect? _readRect(GlobalKey? key, {required double padding}) {
    final targetContext = key?.currentContext;
    if (targetContext == null) return null;

    final renderObject = targetContext.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return null;

    final overlayRenderObject =
        _overlayKey.currentContext?.findRenderObject();
    if (overlayRenderObject is! RenderBox) return null;

    final globalTopLeft = renderObject.localToGlobal(Offset.zero);
    final overlayTopLeft = overlayRenderObject.localToGlobal(Offset.zero);
    final topLeft = globalTopLeft - overlayTopLeft;
    return (topLeft & renderObject.size).inflate(padding.r);
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.controller.currentStep;
    if (step == null) return const SizedBox.shrink();

    final mediaSize = MediaQuery.sizeOf(context);

    return Positioned.fill(
      child: Material(
        color: Colors.transparent,
        child: Stack(
          key: _overlayKey,
          children: [
            Positioned.fill(
              child: _GeneralTourScrim(target: _targetRect),
            ),
            _GeneralTourCard(
              controller: widget.controller,
              step: step,
              hint: widget.controller.detailedHint,
              screenSize: mediaSize,
            ),
          ],
        ),
      ),
    );
  }
}

class _GeneralTourScrim extends StatelessWidget {
  const _GeneralTourScrim({required this.target});

  final Rect? target;

  @override
  Widget build(BuildContext context) {
    if (target == null) {
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(color: Colors.black.withValues(alpha: 0.35)),
      );
    }

    return CustomPaint(
      painter: _GeneralTourFramePainter(target: target!),
      child: ClipPath(
        clipper: _InverseHoleClipper(hole: target!),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(color: Colors.black.withValues(alpha: 0.42)),
        ),
      ),
    );
  }
}

class _InverseHoleClipper extends CustomClipper<Path> {
  const _InverseHoleClipper({required this.hole});

  final Rect hole;

  @override
  Path getClip(Size size) {
    final full = Path()..addRect(Offset.zero & size);
    final holePath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(hole, Radius.circular(14.r)),
      );
    return Path.combine(PathOperation.difference, full, holePath);
  }

  @override
  bool shouldReclip(covariant _InverseHoleClipper oldClipper) {
    return oldClipper.hole != hole;
  }
}

class _GeneralTourFramePainter extends CustomPainter {
  const _GeneralTourFramePainter({required this.target});

  final Rect target;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(14.r);

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..color = const Color(0xFF38BDF8).withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawRRect(RRect.fromRectAndRadius(target, radius), glowPaint);

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = const Color(0xFF38BDF8);
    canvas.drawRRect(RRect.fromRectAndRadius(target, radius), borderPaint);
  }

  @override
  bool shouldRepaint(covariant _GeneralTourFramePainter oldDelegate) {
    return oldDelegate.target != target;
  }
}

class _GeneralTourCard extends StatelessWidget {
  const _GeneralTourCard({
    required this.controller,
    required this.step,
    required this.hint,
    required this.screenSize,
  });

  final GeneralTourController controller;
  final GeneralTourStep step;
  final GeneralTourDetailedHint hint;
  final Size screenSize;

  @override
  Widget build(BuildContext context) {
    final cardWidth = math.min(screenSize.width - 32.w, 360.w);
    final left = ((screenSize.width - cardWidth) / 2).clamp(16.w, 10000.0);

    return Positioned(
      bottom: 14.h,
      left: left,
      width: cardWidth,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: screenSize.height * 0.42),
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
                step.content.title,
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
                    step.content.description,
                    style: TextStyle(
                      color: const Color(0xFF17325A),
                      fontSize: 13.sp,
                      height: 1.65,
                    ),
                  ),
                ),
              ),
              if (step.showHint &&
                  hint.label.isNotEmpty &&
                  hint.prefix.isNotEmpty) ...[
                SizedBox(height: 12.h),
                _DetailedHintRow(hint: hint),
              ],
              SizedBox(height: 14.h),
              _TourDots(
                count: controller.stepCount,
                currentIndex: controller.currentIndex,
              ),
              SizedBox(height: 14.h),
              Row(
                children: [
                  _TourButton(
                    label: AppStrings.previous,
                    filled: false,
                    onTap: controller.isFirst ? null : controller.previous,
                  ),
                  SizedBox(width: 16.w),
                  TextButton(
                    onPressed: controller.skip,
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
                    label: controller.isLast
                        ? AppStrings.finish
                        : AppStrings.next,
                    filled: true,
                    onTap: controller.next,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailedHintRow extends StatelessWidget {
  const _DetailedHintRow({required this.hint});

  final GeneralTourDetailedHint hint;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.help_outline_rounded,
          color: const Color(0xFF0EA5E9),
          size: 16.sp,
        ),
        SizedBox(width: 6.w),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(
                color: const Color(0xFF17325A),
                fontSize: 11.5.sp,
                height: 1.5,
              ),
              children: [
                TextSpan(text: hint.prefix),
                TextSpan(
                  text: ' ${hint.label} ',
                  style: const TextStyle(
                    color: Color(0xFF0EA5E9),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(text: hint.suffix),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TourDots extends StatelessWidget {
  const _TourDots({
    required this.count,
    required this.currentIndex,
  });

  final int count;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) SizedBox(width: 6.w),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: i == currentIndex ? 22.w : 8.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: i == currentIndex
                  ? const Color(0xFF0EA5E9)
                  : const Color(0xFF0EA5E9).withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ],
      ],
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
