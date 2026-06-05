import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../data/notifications_repository.dart';
import 'notifications_dropdown.dart';
import 'profile_dropdown.dart';

class HomeBar extends StatefulWidget {
  const HomeBar({super.key, required this.onMenuTap});

  final VoidCallback onMenuTap;

  @override
  State<HomeBar> createState() => _HomeBarState();
}

class _HomeBarState extends State<HomeBar> {
  static const double _height = 72;
  static const double _topGap = 12;

  final _profileKey = GlobalKey();
  final _bellKey = GlobalKey();
  final _notificationsRepository = NotificationsRepository();
  OverlayEntry? _profileOverlay;
  OverlayEntry? _notificationsOverlay;
  int _unreadNotifications = 0;

  @override
  void initState() {
    super.initState();
    _loadUnreadNotifications();
  }

  Future<void> _loadUnreadNotifications() async {
    try {
      final count = await _notificationsRepository.fetchUnreadCount();
      if (!mounted) return;
      setState(() => _unreadNotifications = count);
    } catch (_) {}
  }

  @override
  void dispose() {
    _closeProfileMenu();
    _closeNotificationsMenu();
    super.dispose();
  }

  void _toggleProfileMenu() {
    _closeNotificationsMenu();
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
      minimum: const EdgeInsets.only(top: _topGap, left: 16, right: 16),
      child: Container(
        height: _height,
        margin: const EdgeInsetsDirectional.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.navy,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          children: [
            _BarIconButton(
              icon: Icons.menu_rounded,
              onTap: widget.onMenuTap,
            ),
            const SizedBox(width: 12),
            Image.asset(
              AppAssets.inzoLogo,
              height: 28,
              fit: BoxFit.contain,
            ),
            const Spacer(),
            _BarIconButton(
              icon: Icons.help_outline_rounded,
              onTap: () {},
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
    );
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
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.white.withValues(alpha: 0.12),
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, color: AppColors.white, size: 22),
              if (showStatus)
                const PositionedDirectional(
                  top: 8,
                  start: 8,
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

    return IconButton(
      onPressed: onTap,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(
            Icons.notifications_none_rounded,
            color: AppColors.white,
            size: 24,
          ),
          if (count > 0)
            PositionedDirectional(
              top: -4,
              end: -6,
              child: Container(
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                padding: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  color: AppColors.accentRed,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  badgeText,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: const BoxDecoration(
        color: AppColors.accentGreen,
        shape: BoxShape.circle,
      ),
    );
  }
}
