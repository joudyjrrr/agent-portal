import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../models/general_invite_content.dart';

enum GeneralInvitePopoverPhase { invite, declineGuide, pageTourHint }

class GeneralInvitePopover extends StatelessWidget {
  const GeneralInvitePopover({
    super.key,
    required this.anchorKey,
    required this.content,
    required this.phase,
    required this.onYes,
    required this.onNo,
    required this.onFinish,
  });

  final GlobalKey anchorKey;
  final GeneralInviteContent content;
  final GeneralInvitePopoverPhase phase;
  final VoidCallback onYes;
  final VoidCallback onNo;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        final anchorBox =
            anchorKey.currentContext?.findRenderObject() as RenderBox?;
        if (anchorBox == null) return const SizedBox.shrink();

        final screenWidth = MediaQuery.sizeOf(context).width;
        final anchorOffset = anchorBox.localToGlobal(Offset.zero);
        final anchorCenterX = anchorOffset.dx + (anchorBox.size.width / 2);
        final top = anchorOffset.dy + anchorBox.size.height + 10.h;
        final cardWidth = switch (phase) {
          GeneralInvitePopoverPhase.invite =>
            math.min(screenWidth - 28.w, 228.w),
          GeneralInvitePopoverPhase.declineGuide =>
            math.min(screenWidth - 28.w, 312.w),
          GeneralInvitePopoverPhase.pageTourHint =>
            math.min(screenWidth - 28.w, 210.w),
        };
        final left = (anchorCenterX - (cardWidth / 2))
            .clamp(14.w, screenWidth - cardWidth - 14.w);
        final triangleLeft = anchorCenterX - left - 8.w;

        final decoration = switch (phase) {
          GeneralInvitePopoverPhase.declineGuide => BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFF0F4F8), Color(0xFFE3EAF2)],
              ),
              borderRadius: BorderRadius.circular(14.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.22),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
          GeneralInvitePopoverPhase.pageTourHint => BoxDecoration(
              color: const Color(0xFFE8EEF5).withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
          GeneralInvitePopoverPhase.invite => BoxDecoration(
              color: const Color(0xFFE8EEF5).withValues(alpha: 0.98),
              borderRadius: BorderRadius.circular(12.r),
              border: const BorderDirectional(
                start: BorderSide(color: Color(0xFF0EA5E9), width: 3),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.22),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
        };

        final padding = switch (phase) {
          GeneralInvitePopoverPhase.invite =>
            EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 10.h),
          GeneralInvitePopoverPhase.declineGuide =>
            EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 12.h),
          GeneralInvitePopoverPhase.pageTourHint =>
            EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        };

        return Stack(
          children: [
            Positioned(
              top: top - 9.h,
              left: left + triangleLeft,
              child: CustomPaint(
                size: Size(16.w, 9.h),
                painter: _PopoverArrowPainter(
                  color: phase == GeneralInvitePopoverPhase.declineGuide
                      ? const Color(0xFFF0F4F8)
                      : const Color(0xFFE8EEF5).withValues(alpha: 0.98),
                ),
              ),
            ),
            Positioned(
              top: top,
              left: left,
              width: cardWidth,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: padding,
                  decoration: decoration,
                  child: switch (phase) {
                    GeneralInvitePopoverPhase.invite => _InviteBody(
                        content: content,
                        onYes: onYes,
                        onNo: onNo,
                      ),
                    GeneralInvitePopoverPhase.declineGuide => _DeclineGuideBody(
                        content: content.declineGuide,
                        onFinish: onFinish,
                      ),
                    GeneralInvitePopoverPhase.pageTourHint => _PageTourHintBody(
                        message: content.declineGuide.pageTourMessage,
                      ),
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _InviteBody extends StatelessWidget {
  const _InviteBody({
    required this.content,
    required this.onYes,
    required this.onNo,
  });

  final GeneralInviteContent content;
  final VoidCallback onYes;
  final VoidCallback onNo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          content.message,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFF17325A),
            fontSize: 11.5.sp,
            height: 1.55,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _PopoverButton(
                label: content.no,
                filled: false,
                compact: true,
                onTap: onNo,
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: _PopoverButton(
                label: content.yes,
                filled: true,
                compact: true,
                onTap: onYes,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DeclineGuideBody extends StatelessWidget {
  const _DeclineGuideBody({
    required this.content,
    required this.onFinish,
  });

  final GeneralInviteDeclineGuide content;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          content.message,
          textAlign: TextAlign.start,
          style: TextStyle(
            color: const Color(0xFF17325A),
            fontSize: 12.sp,
            height: 1.7,
          ),
        ),
        SizedBox(height: 14.h),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: _PopoverButton(
            label: content.finish,
            filled: true,
            primaryBlue: true,
            onTap: onFinish,
          ),
        ),
      ],
    );
  }
}

class _PageTourHintBody extends StatelessWidget {
  const _PageTourHintBody({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: const Color(0xFF17325A),
        fontSize: 12.sp,
        height: 1.45,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _PopoverButton extends StatelessWidget {
  const _PopoverButton({
    required this.label,
    required this.filled,
    required this.onTap,
    this.primaryBlue = false,
    this.compact = false,
  });

  final String label;
  final bool filled;
  final bool primaryBlue;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = primaryBlue
        ? const Color(0xFF0EA5E9)
        : (filled ? AppColors.white : Colors.transparent);
    final fg = primaryBlue
        ? AppColors.white
        : (filled ? const Color(0xFF17325A) : const Color(0xFF507096));
    final border = primaryBlue
        ? const Color(0xFF0EA5E9)
        : (filled
            ? AppColors.white.withValues(alpha: 0.85)
            : const Color(0xFF507096).withValues(alpha: 0.35));

    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10.w : 16.w,
          vertical: compact ? 8.h : 10.h,
        ),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.r),
          side: BorderSide(color: border),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: compact ? 11.sp : 12.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _PopoverArrowPainter extends CustomPainter {
  const _PopoverArrowPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _PopoverArrowPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
