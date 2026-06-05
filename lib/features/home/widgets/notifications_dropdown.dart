import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/session/app_session.dart';
import '../../../core/theme/app_colors.dart';
import '../data/notifications_repository.dart';
import '../models/agent_notification.dart';
import 'notification_detail_sheets.dart';

const _borderColor = Color(0x1AFFFFFF);

const _cardGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [AppColors.navy, AppColors.navyDark],
);

const _unreadGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF12244A), Color(0xFF081428)],
);

class NotificationsDropdown extends StatefulWidget {
  const NotificationsDropdown({
    super.key,
    required this.anchorKey,
    required this.onClose,
    this.onChanged,
  });

  final GlobalKey anchorKey;
  final VoidCallback onClose;
  final VoidCallback? onChanged;

  @override
  State<NotificationsDropdown> createState() => _NotificationsDropdownState();
}

class _NotificationsDropdownState extends State<NotificationsDropdown>
    with SingleTickerProviderStateMixin {
  final _repository = NotificationsRepository();
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;

  List<AgentNotification> _notifications = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _scaleAnim = Tween<double>(begin: 0.95, end: 1).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _animController.forward();
    _loadNotifications();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _loadNotifications() async {
    try {
      final notifications = await _repository.fetchNotifications();
      if (!mounted) return;
      setState(() {
        _notifications = notifications;
        _isLoading = false;
      });
    } on NotificationsException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.loadNotificationsError;
        _isLoading = false;
      });
    }
  }

  String get _agentName =>
      AppSession.instance.authCheck?.agentName ?? AppStrings.agent;

  Future<void> _openNotification(AgentNotification notification) async {
    widget.onClose();

    if (!mounted) return;

    switch (notification.type) {
      case AgentNotificationType.exclusiveRejected:
        await showRejectedAgencySheet(context, notification);
      case AgentNotificationType.exclusiveAccepted:
        await showAcceptedAgencySheet(
          context,
          agentName: _agentName,
        );
      case AgentNotificationType.unknown:
        break;
    }

    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) => _buildOverlay(context),
    );
  }

  Widget _buildOverlay(BuildContext context) {
    final anchorBox =
        widget.anchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (anchorBox == null) return const SizedBox.shrink();

    final anchorOffset = anchorBox.localToGlobal(Offset.zero);
    final top = anchorOffset.dy + anchorBox.size.height + 10.h;
    final triangleLeft = anchorOffset.dx + (anchorBox.size.width / 2) - 10.w;

    return Material(
      type: MaterialType.transparency,
      child: DefaultTextStyle(
        style: const TextStyle(
          color: AppColors.white,
          decoration: TextDecoration.none,
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: GestureDetector(
                  onTap: widget.onClose,
                  behavior: HitTestBehavior.opaque,
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.45),
                  ),
                ),
              ),
            ),
            Positioned(
              top: top - 11.h,
              left: triangleLeft,
              child: FadeTransition(
                opacity: _fadeAnim,
                child: CustomPaint(
                  size: Size(20.w, 11.h),
                  painter: _TrianglePainter(
                    fillColor: AppColors.navy,
                    borderColor: _borderColor,
                  ),
                ),
              ),
            ),
            Positioned(
              top: top,
              left: 14.w,
              right: 14.w,
              child: FadeTransition(
                opacity: _fadeAnim,
                child: ScaleTransition(
                  scale: _scaleAnim,
                  alignment: Alignment.topCenter,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.45),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20.r),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: _cardGradient,
                          border: Border.all(color: _borderColor),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 10.h),
                          child: _buildContent(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                color: AppColors.navyDark,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.12),
                ),
              ),
              child: Icon(
                Icons.notifications_none_rounded,
                color: AppColors.white,
                size: 20.r,
              ),
            ),
            SizedBox(width: 10.w),
            Text(
              AppStrings.notifications,
              style: TextStyle(
                color: AppColors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        if (_isLoading)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 40.h),
            child: const Center(
              child: CircularProgressIndicator(
                color: AppColors.teal,
                strokeWidth: 2.5,
              ),
            ),
          )
        else if (_error != null)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 24.h),
            child: Text(
              _error!,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.55),
                fontSize: 14.sp,
              ),
              textAlign: TextAlign.center,
            ),
          )
        else if (_notifications.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 24.h),
            child: Text(
              AppStrings.noNotifications,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.55),
                fontSize: 14.sp,
              ),
              textAlign: TextAlign.center,
            ),
          )
        else
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < _notifications.length; i++) ...[
                if (i > 0) SizedBox(height: 8.h),
                _NotificationTile(
                  notification: _notifications[i],
                  agentName: _agentName,
                  onTap: () => _openNotification(_notifications[i]),
                ),
              ],
            ],
          ),
      ],
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.agentName,
    required this.onTap,
  });

  final AgentNotification notification;
  final String agentName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isRead = notification.isRead;
    final muted = AppColors.white.withValues(alpha: isRead ? 0.45 : 0.75);
    final titleColor = isRead
        ? AppColors.white.withValues(alpha: 0.55)
        : AppColors.white;
    final tagColor = notification.type ==
            AgentNotificationType.exclusiveRejected
        ? const Color(0xFF5A2440)
        : AppColors.navyDark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Ink(
          decoration: BoxDecoration(
            gradient: isRead ? null : _unreadGradient,
            color: isRead ? AppColors.navyDark.withValues(alpha: 0.65) : null,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: AppColors.white.withValues(alpha: isRead ? 0.06 : 0.12),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(12.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      notification.formattedDate,
                      style: TextStyle(color: muted, fontSize: 11.sp),
                    ),
                    const Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: tagColor,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: AppColors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Text(
                        notification.tagLabel,
                        style: TextStyle(
                          color: AppColors.white.withValues(
                            alpha: isRead ? 0.7 : 1,
                          ),
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Text(
                  notification.titleText,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  notification.previewMessage(agentName),
                  style: TextStyle(
                    color: muted,
                    fontSize: 12.sp,
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  const _TrianglePainter({
    required this.fillColor,
    required this.borderColor,
  });

  final Color fillColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, Paint()..color = fillColor);
    canvas.drawPath(
      path,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
