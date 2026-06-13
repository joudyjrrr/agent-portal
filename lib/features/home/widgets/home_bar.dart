import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/locale/app_strings.dart';
import '../../../core/session/app_session.dart';
import '../../../core/storage/onboarding_storage.dart';
import '../../../core/theme/app_card_theme.dart';
import '../../../core/theme/app_colors.dart';
import '../data/general_tour_anchors.dart';
import '../data/general_tour_controller.dart';
import '../data/general_invite_repository.dart';
import '../models/general_tour_content.dart';
import '../data/notifications_repository.dart';
import '../models/general_invite_content.dart';
import 'general_invite_popover.dart';
import 'notifications_dropdown.dart';
import 'profile_dropdown.dart';

const double _kBarHeight = 52;
const double _kBarTopGap = 6;
const double _kBarIconBoxSize = 30;
const double _kBarIconSize = 15;
const double _kBarRadius = 16;

class HomeBar extends StatefulWidget {
  const HomeBar({
    super.key,
    this.title,
    this.onHomeTap,
  });

  final String? title;
  final VoidCallback? onHomeTap;

  @override
  State<HomeBar> createState() => _HomeBarState();
}

class _HomeBarState extends State<HomeBar> with SingleTickerProviderStateMixin {

  final _profileKey = GlobalKey();
  final _bellKey = GlobalKey();
  final _notificationsRepository = NotificationsRepository();
  final _generalInviteRepository = GeneralInviteRepository();
  final _generalTourController = GeneralTourController.instance;
  OverlayEntry? _profileOverlay;
  OverlayEntry? _notificationsOverlay;
  OverlayEntry? _inviteOverlay;
  int _unreadNotifications = 0;
  GeneralInviteContent? _inviteContent;
  GeneralInvitePopoverPhase _invitePhase = GeneralInvitePopoverPhase.invite;
  var _highlightHelp = false;
  late final AnimationController _helpRingController;

  @override
  void initState() {
    super.initState();
    _helpRingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    _loadUnreadNotifications();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initTourInvite();
    });
    _generalTourController.addListener(_onGeneralTourChanged);
  }

  @override
  void dispose() {
    _generalTourController.removeListener(_onGeneralTourChanged);
    _closeInvitePopover();
    _closeProfileMenu();
    _closeNotificationsMenu();
    _helpRingController.dispose();
    super.dispose();
  }

  Future<void> _loadUnreadNotifications() async {
    try {
      final count = await _notificationsRepository.fetchUnreadCount();
      if (!mounted) return;
      setState(() => _unreadNotifications = count);
    } catch (_) {}
  }

  void _startHelpHighlight() {
    if (_highlightHelp) return;
    setState(() => _highlightHelp = true);
    if (!_helpRingController.isAnimating) {
      _helpRingController.repeat();
    }
  }

  void _stopHelpHighlight() {
    if (!_highlightHelp) return;
    setState(() => _highlightHelp = false);
    _helpRingController.stop();
  }

  void _onGeneralTourChanged() {
    if (!mounted) return;
    if (_generalTourController.active) return;

    final tourCompleted = AppSession.instance.authCheck?.tour ?? false;
    if (tourCompleted) {
      _stopHelpHighlight();
    }
  }

  Future<void> _initTourInvite() async {
    try {
      final authCheck = await AppSession.instance.ensureAuthCheck();
      if (!mounted) return;

      // Show invite + animation only when tour is false from auth/check.
      if (authCheck.tour) return;

      _startHelpHighlight();

      final content = await _generalInviteRepository.fetch();
      if (!mounted) return;

      final completed = await OnboardingStorage.hasCompletedGeneralInvite();
      if (!mounted) return;

      setState(() {
        _inviteContent = content;
        if (!completed) {
          _invitePhase = GeneralInvitePopoverPhase.invite;
        }
      });

      if (!completed) {
        _openInvitePopover();
      }
    } catch (_) {}
  }

  void _openInvitePopover() {
    if (_inviteContent == null) return;

    _closeInvitePopover();
    final overlay = Overlay.of(context);
    _inviteOverlay = OverlayEntry(
      builder: (context) => Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            GeneralInvitePopover(
              anchorKey: GeneralTourAnchors.headerHelp,
              content: _inviteContent!,
              phase: _invitePhase,
              onYes: _onInviteYes,
              onNo: _onInviteNo,
              onFinish: _onInviteFinish,
            ),
          ],
        ),
      ),
    );
    overlay.insert(_inviteOverlay!);
  }

  void _closeInvitePopover() {
    _inviteOverlay?.remove();
    _inviteOverlay = null;
  }

  Future<void> _dismissInvitePopover({required bool markCompleted}) async {
    if (markCompleted) {
      await OnboardingStorage.markGeneralInviteCompleted();
    }
    if (!mounted) return;
    _closeInvitePopover();
  }

  Future<void> _onInviteYes() async {
    _closeInvitePopover();
    await _startGeneralTour();
  }

  Future<void> _startGeneralTour() async {
    try {
      await _generalTourController.start();
    } on GeneralTourException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message, textAlign: TextAlign.right)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.loadTourError, textAlign: TextAlign.right),
        ),
      );
    }
  }

  void _onInviteNo() {
    setState(() => _invitePhase = GeneralInvitePopoverPhase.declineGuide);
    _closeInvitePopover();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openInvitePopover();
    });
  }

  Future<void> _onInviteFinish() async {
    await _dismissInvitePopover(markCompleted: true);
  }

  void _onHelpTap() {
    _closeProfileMenu();
    _closeNotificationsMenu();

    if (_generalTourController.active) return;

    final tourCompleted = AppSession.instance.authCheck?.tour ?? false;
    if (tourCompleted) {
      _startGeneralTour();
      return;
    }

    if (!_highlightHelp || _inviteContent == null) return;

    if (_inviteOverlay != null) {
      _closeInvitePopover();
      return;
    }

    setState(() => _invitePhase = GeneralInvitePopoverPhase.invite);
    _openInvitePopover();
  }

  void _toggleProfileMenu() {
    _closeNotificationsMenu();
    _closeInvitePopover();
    if (_profileOverlay != null) {
      _closeProfileMenu();
      return;
    }

    final overlay = Overlay.of(context);
    _profileOverlay = OverlayEntry(
      builder: (context) => Theme(
        data: Theme.of(context),
        child: ProfileDropdown(
          anchorKey: _profileKey,
          onClose: _closeProfileMenu,
        ),
      ),
    );
    overlay.insert(_profileOverlay!);
  }

  void _closeProfileMenu() {
    _profileOverlay?.remove();
    _profileOverlay = null;
  }

  void _toggleNotificationsMenu() {
    _closeProfileMenu();
    _closeInvitePopover();
    if (_notificationsOverlay != null) {
      _closeNotificationsMenu();
      return;
    }

    final overlay = Overlay.of(context);
    _notificationsOverlay = OverlayEntry(
      builder: (context) => Theme(
        data: Theme.of(context),
        child: NotificationsDropdown(
          anchorKey: _bellKey,
          onClose: _closeNotificationsMenu,
          onChanged: _loadUnreadNotifications,
        ),
      ),
    );
    overlay.insert(_notificationsOverlay!);
  }

  void _closeNotificationsMenu() {
    _notificationsOverlay?.remove();
    _notificationsOverlay = null;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      minimum: const EdgeInsets.only(top: _kBarTopGap, left: 16, right: 16),
      child: Container(
        height: _kBarHeight,
        margin: const EdgeInsetsDirectional.only(bottom: 6),
        decoration: appCardDecoration(
          borderRadius: BorderRadius.circular(_kBarRadius),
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
          borderRadius: BorderRadius.circular(_kBarRadius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: _kBarHeight * 0.55,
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
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [
                    if (widget.title == null)
                      Image.asset(
                        AppAssets.inzoLogo,
                        height: 20,
                        fit: BoxFit.contain,
                      )
                    else
                      Expanded(
                        child: Row(
                          children: [
                            if (widget.onHomeTap != null) ...[
                              _BarIconButton(
                                icon: Icons.home_rounded,
                                onTap: widget.onHomeTap!,
                              ),
                              const SizedBox(width: 6),
                            ],
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: Text(
                                  widget.title!,
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: AppColors.white
                                        .withValues(alpha: 0.95),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (widget.title == null) const Spacer(),
                    _HelpIconButton(
                      key: GeneralTourAnchors.headerHelp,
                      highlight: _highlightHelp,
                      ringController: _helpRingController,
                      onTap: _onHelpTap,
                    ),
                    const SizedBox(width: 4),
                    _NotificationBellButton(
                      key: _bellKey,
                      count: _unreadNotifications,
                      onTap: _toggleNotificationsMenu,
                    ),
                    const SizedBox(width: 4),
                    _BarIconButton(
                      key: _profileKey,
                      icon: Icons.person_outline_rounded,
                      showStatus: true,
                      onTap: _toggleProfileMenu,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HelpIconButton extends StatelessWidget {
  const _HelpIconButton({
    super.key,
    required this.highlight,
    required this.ringController,
    required this.onTap,
  });

  final bool highlight;
  final AnimationController ringController;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const ringSize = 36.0;

    return SizedBox(
      width: ringSize,
      height: ringSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (highlight)
            AnimatedBuilder(
              animation: ringController,
              builder: (context, _) {
                return CustomPaint(
                  size: const Size(ringSize, ringSize),
                  painter: _HelpShimmerRingPainter(
                    progress: ringController.value,
                  ),
                );
              },
            ),
          _BarIconButton(
            icon: Icons.help_outline_rounded,
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}

class _HelpShimmerRingPainter extends CustomPainter {
  const _HelpShimmerRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 3;

    canvas.drawCircle(
      center,
      radius + 2.5,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final rect = Rect.fromCircle(center: center, radius: radius);
    final start = progress * 2 * math.pi;
    const sweep = math.pi * 0.72;

    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.82)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round,
    );

    final tipAngle = start + sweep;
    final tip = center +
        Offset(math.cos(tipAngle), math.sin(tipAngle)) * (radius - 0.5);
    canvas.drawCircle(
      tip,
      2.2,
      Paint()..color = Colors.white.withValues(alpha: 0.95),
    );
    canvas.drawCircle(
      tip,
      4.5,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
  }

  @override
  bool shouldRepaint(covariant _HelpShimmerRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _BarIconButton extends StatelessWidget {
  const _BarIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.showStatus = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        splashColor: AppColors.white.withValues(alpha: 0.06),
        highlightColor: AppColors.white.withValues(alpha: 0.03),
        child: Container(
          width: _kBarIconBoxSize,
          height: _kBarIconBoxSize,
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.white.withValues(alpha: 0.1),
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                icon,
                color: AppColors.white.withValues(alpha: 0.92),
                size: _kBarIconSize,
              ),
              if (showStatus)
                const PositionedDirectional(
                  top: 5,
                  start: 5,
                  child: _StatusDot(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationBellButton extends StatelessWidget {
  const _NotificationBellButton({
    super.key,
    required this.count,
    required this.onTap,
  });

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badgeText = count > 99 ? '99+' : count.toString();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        splashColor: AppColors.white.withValues(alpha: 0.06),
        highlightColor: AppColors.white.withValues(alpha: 0.03),
        child: SizedBox(
          width: _kBarIconBoxSize,
          height: _kBarIconBoxSize,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.notifications_none_rounded,
                color: AppColors.white.withValues(alpha: 0.92),
                size: _kBarIconSize + 1,
              ),
              if (count > 0)
                PositionedDirectional(
                  top: 2,
                  end: 2,
                  child: Container(
                    constraints:
                        const BoxConstraints(minWidth: 14, minHeight: 14),
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: AppColors.accentRed,
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: const Color(0xFF0A0F24),
                        width: 1.2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      badgeText,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: 5,
      decoration: BoxDecoration(
        color: AppColors.accentGreen,
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFF0A0F24),
          width: 1,
        ),
      ),
    );
  }
}
