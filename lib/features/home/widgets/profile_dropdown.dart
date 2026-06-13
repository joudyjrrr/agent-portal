import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:simple_icons/simple_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_controller.dart';
import '../../../core/session/session_guard.dart';
import '../../../core/theme/app_colors.dart';
import '../data/agent_repository.dart';
import '../models/agent_profile.dart';

const _borderColor = Color(0x1AFFFFFF);

const _cardGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [AppColors.navy, AppColors.navyDark],
);

const _tileGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF12244A), Color(0xFF081428)],
);

class ProfileDropdown extends StatefulWidget {
  const ProfileDropdown({
    super.key,
    required this.anchorKey,
    required this.onClose,
  });

  final GlobalKey anchorKey;
  final VoidCallback onClose;

  @override
  State<ProfileDropdown> createState() => _ProfileDropdownState();
}

class _ProfileDropdownState extends State<ProfileDropdown>
    with SingleTickerProviderStateMixin {
  final _agentRepository = AgentRepository();
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;

  AgentProfile? _profile;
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
    _loadProfile();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await _agentRepository.fetchMe();
      if (mounted) {
        setState(() {
          _profile = profile;
          _isLoading = false;
        });
      }
    } on AgentException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = AppStrings.loadProfileError;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _logout() async {
    widget.onClose();
    await SessionGuard.signOut(redirect: true);
  }

  void _copyReferral(String url) {
    Clipboard.setData(ClipboardData(text: url));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppStrings.referralCopied),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.navy,
      ),
    );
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
                  alignment: Alignment.topLeft,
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
                          padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 14.h),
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
    if (_isLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 48.h),
        child: const Center(
          child: CircularProgressIndicator(
            color: AppColors.teal,
            strokeWidth: 2.5,
          ),
        ),
      );
    }

    if (_error != null) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 32.h),
        child: Text(
          _error!,
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.accentRed, fontSize: 14.sp),
        ),
      );
    }

    final profile = _profile!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ProfileHeader(profile: profile),
        SizedBox(height: 18.h),
        _InfoTile(
          label: AppStrings.accountNumber,
          value: '${profile.agencyNumber}',
          icon: Icons.tag_rounded,
        ),
        SizedBox(height: 10.h),
        _InfoTile(
          label: AppStrings.balance,
          value: 'USD ${profile.balance}',
          icon: Icons.account_balance_wallet_outlined,
          valueColor: AppColors.accentGreen,
        ),
        SizedBox(height: 10.h),
        _InfoTile(
          label: AppStrings.registrationDate,
          value: _formatDate(profile.createdAt),
          icon: Icons.calendar_month_outlined,
        ),
        SizedBox(height: 18.h),
        _SocialRow(profile: profile),
        SizedBox(height: 14.h),
        _ReferralField(
          url: profile.referralUrl,
          onCopy: () => _copyReferral(profile.referralUrl),
        ),
        SizedBox(height: 14.h),
        const Divider(height: 1, color: _borderColor),
        SizedBox(height: 6.h),
        _LogoutButton(onTap: _logout),
      ],
    );
  }

  static String _formatDate(String iso) {
    try {
      final date = DateTime.parse(iso);
      const months = [
        'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December',
      ];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    } catch (_) {
      return iso;
    }
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});

  final AgentProfile profile;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Avatar(initials: profile.initials),
        SizedBox(width: 14.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 2.h),
              Text(
                profile.displayName,
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 6.h),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.mail_outline_rounded,
                      size: 14.sp,
                      color: AppColors.white.withValues(alpha: 0.45),
                    ),
                    SizedBox(width: 5.w),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 190.w),
                      child: Text(
                        profile.email,
                        style: TextStyle(
                          color: AppColors.white.withValues(alpha: 0.45),
                          fontSize: 12.sp,
                          decoration: TextDecoration.none,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.ltr,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
              Wrap(
                spacing: 6.w,
                runSpacing: 6.h,
                children: [
                  if (profile.isActive)
                    _Badge(
                      label: AppStrings.active,
                      color: AppColors.accentGreen,
                    ),
                  _Badge(
                    label: AppStrings.exclusiveAgency,
                    color: AppColors.white,
                  ),
                  _Badge(
                    label: profile.rankLabel,
                    color: AppColors.gold,
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(width: 8.w),
        Padding(
          padding: EdgeInsets.only(top: 2.h),
          child: _LangChip(),
        ),
      ],
    );
  }
}

class _LangChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        final isArabic = LocaleController.instance.isArabic;
        final label =
            isArabic ? AppStrings.switchToEnglish : AppStrings.switchToArabic;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: LocaleController.instance.toggle,
            borderRadius: BorderRadius.circular(8.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: const Color(0xFF152847),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: AppColors.teal.withValues(alpha: 0.55),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.language_rounded,
                    size: 14.sp,
                    color: AppColors.teal,
                  ),
                  SizedBox(width: 5.w),
                  Text(
                    label,
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 62.r,
      height: 62.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1A3058),
            const Color(0xFF0F2040),
          ],
        ),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.1)),
      ),
      child: Text(
        initials,
        style: TextStyle(
          color: AppColors.white,
          fontSize: 22.sp,
          fontWeight: FontWeight.w700,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10.sp,
          fontWeight: FontWeight.w600,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
      decoration: BoxDecoration(
        gradient: _tileGradient,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Container(
            width: 32.r,
            height: 32.r,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(9.r),
            ),
            child: Icon(
              icon,
              size: 16.sp,
              color: AppColors.white.withValues(alpha: 0.45),
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            label,
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.5),
              fontSize: 12.sp,
              decoration: TextDecoration.none,
            ),
          ),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                value,
                style: TextStyle(
                  color: valueColor ?? AppColors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.none,
                ),
                textDirection: TextDirection.ltr,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialRow extends StatelessWidget {
  const _SocialRow({required this.profile});

  final AgentProfile profile;

  @override
  Widget build(BuildContext context) {
    final items = [
      _SocialItem(
        Icons.link_rounded,
        profile.otherLinks ?? profile.agencyGroupUrl,
        platform: _SocialPlatform.link,
      ),
      _SocialItem(
        Icons.send_rounded,
        profile.telegramChannelUrl,
        color: const Color(0xFF2AABEE),
        platform: _SocialPlatform.telegram,
      ),
      _SocialItem(
        Icons.music_note_rounded,
        profile.tiktokUrl,
        platform: _SocialPlatform.tiktok,
      ),
      _SocialItem(
        Icons.facebook_rounded,
        profile.facebookUrl,
        color: const Color(0xFF1877F2),
        platform: _SocialPlatform.facebook,
      ),
      _SocialItem(
        Icons.camera_alt_outlined,
        profile.instagramUrl,
        color: const Color(0xFFE4405F),
        platform: _SocialPlatform.instagram,
      ),
      _SocialItem(
        Icons.play_circle_fill_rounded,
        profile.youtubeUrl,
        color: const Color(0xFFFF0000),
        platform: _SocialPlatform.youtube,
      ),
      _SocialItem(
        SimpleIcons.whatsapp,
        profile.whatsapp,
        color: const Color(0xFF25D366),
        platform: _SocialPlatform.whatsapp,
      ),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: items
          .map((item) => _SocialButton(item: item))
          .toList(),
    );
  }
}

enum _SocialPlatform {
  link,
  telegram,
  tiktok,
  facebook,
  instagram,
  youtube,
  whatsapp,
}

class _SocialItem {
  const _SocialItem(
    this.icon,
    this.url, {
    this.color,
    this.platform = _SocialPlatform.link,
  });

  final IconData icon;
  final String? url;
  final Color? color;
  final _SocialPlatform platform;
}

String? _normalizeSocialUrl(String? raw, _SocialPlatform platform) {
  if (raw == null) return null;

  var value = raw.trim();
  if (value.isEmpty) return null;

  if (value.startsWith('http://') || value.startsWith('https://')) {
    return value;
  }

  switch (platform) {
    case _SocialPlatform.whatsapp:
      final digits = value.replaceAll(RegExp(r'\D'), '');
      return digits.isEmpty ? null : 'https://wa.me/$digits';
    case _SocialPlatform.telegram:
      if (value.startsWith('@')) {
        return 'https://t.me/${value.substring(1)}';
      }
      if (value.startsWith('t.me/')) {
        return 'https://$value';
      }
      return 'https://t.me/$value';
    default:
      return 'https://$value';
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.item});

  final _SocialItem item;

  Future<void> _openLink(BuildContext context) async {
    final normalized = _normalizeSocialUrl(item.url, item.platform);
    if (normalized == null) return;

    final uri = Uri.tryParse(normalized);
    if (uri == null) return;

    if (await canLaunchUrl(uri)) {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) return;
    }

    await Clipboard.setData(ClipboardData(text: normalized));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppStrings.openMeetingLinkError),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.navy,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isActive = item.url != null && item.url!.isNotEmpty;
    final iconColor = isActive
        ? (item.color ?? AppColors.white)
        : AppColors.white.withValues(alpha: 0.2);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isActive ? () => _openLink(context) : null,
        customBorder: const CircleBorder(),
        child: Container(
          width: 38.r,
          height: 38.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive
                ? (item.color ?? AppColors.white).withValues(alpha: 0.1)
                : AppColors.white.withValues(alpha: 0.03),
            border: Border.all(
              color: isActive
                  ? (item.color ?? AppColors.white).withValues(alpha: 0.25)
                  : AppColors.white.withValues(alpha: 0.07),
            ),
          ),
          child: Icon(item.icon, color: iconColor, size: 17.sp),
        ),
      ),
    );
  }
}

class _ReferralField extends StatelessWidget {
  const _ReferralField({required this.url, required this.onCopy});

  final String url;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        gradient: _tileGradient,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: onCopy,
            borderRadius: BorderRadius.circular(8.r),
            child: Container(
              padding: EdgeInsets.all(6.r),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                Icons.copy_rounded,
                size: 16.sp,
                color: AppColors.white.withValues(alpha: 0.55),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              url,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.45),
                fontSize: 11.sp,
                decoration: TextDecoration.none,
              ),
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.ltr,
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            AppStrings.referralLink,
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.5),
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.logout_rounded,
                color: AppColors.accentRed.withValues(alpha: 0.9),
                size: 17.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                AppStrings.logout,
                style: TextStyle(
                  color: AppColors.accentRed.withValues(alpha: 0.9),
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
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
