import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/config/debug_config.dart';
import '../../core/locale/app_strings.dart';
import '../../core/locale/locale_controller.dart';
import '../../core/constants/app_assets.dart';
import '../../core/session/app_session.dart';
import '../../core/theme/app_colors.dart';
import '../home/home_page.dart';
import 'data/auth_repository.dart';
import 'models/auth_session.dart';
import 'utils/device_fingerprint.dart';
import 'widgets/video_background.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authRepository = AuthRepository();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showError(AppStrings.enterEmailPassword);
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _authRepository.login(
        email: email,
        password: password,
        fingerprint: DeviceFingerprint.build(context),
      );
      await AppSession.instance.ensureAuthCheck(forceRefresh: true);

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const HomePage()),
      );
    } on AuthException catch (error) {
      _showError(error.message);
    } catch (error) {
      _showError(AppStrings.connectionError);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.right),
        backgroundColor: AppColors.accentRed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        return Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (DebugConfig.enableLoginVideo)
              const VideoBackground(asset: AppAssets.loginVideo)
            else
              const ColoredBox(color: AppColors.navyDark),
            ColoredBox(color: AppColors.navyDark.withValues(alpha: 0.45)),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: _LoginCard(
                    emailController: _emailController,
                    passwordController: _passwordController,
                    obscurePassword: _obscurePassword,
                    isLoading: _isLoading,
                    onTogglePassword: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                    onLogin: _isLoading ? null : _onLogin,
                  ),
                ),
              ),
            ),
          ],
        ),
        );
      },
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.isLoading,
    required this.onTogglePassword,
    required this.onLogin,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final bool isLoading;
  final VoidCallback onTogglePassword;
  final VoidCallback? onLogin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxWidth: 420.w),
      padding: EdgeInsets.all(28.r),
      decoration: BoxDecoration(
        color: AppColors.cardOverlay,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.login,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.white,
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 28.h),
          _RequiredLabel(AppStrings.email),
          const SizedBox(height: 8),
          _LoginTextField(
            controller: emailController,
            hint: AppStrings.email,
            keyboardType: TextInputType.emailAddress,
            suffixIcon: Icons.email_outlined,
            enabled: !isLoading,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _RequiredLabel(AppStrings.password),
              const Spacer(),
              TextButton(
                onPressed: isLoading ? null : () {},
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  AppStrings.forgotPassword,
                  style: const TextStyle(color: AppColors.teal, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _LoginTextField(
            controller: passwordController,
            hint: AppStrings.password,
            obscureText: obscurePassword,
            suffixIcon: obscurePassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            onSuffixTap: isLoading ? null : onTogglePassword,
            enabled: !isLoading,
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: onLogin,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.teal,
              foregroundColor: AppColors.white,
              disabledBackgroundColor: AppColors.teal.withValues(alpha: 0.6),
              minimumSize: Size(double.infinity, 48.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: isLoading
                ? SizedBox(
                    width: 22.r,
                    height: 22.r,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.white,
                    ),
                  )
                : Text(
                    AppStrings.login,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _RequiredLabel extends StatelessWidget {
  const _RequiredLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: text,
        style: const TextStyle(color: AppColors.white, fontSize: 14),
        children: const [
          TextSpan(
            text: '*',
            style: TextStyle(color: AppColors.accentRed),
          ),
        ],
      ),
    );
  }
}

class _LoginTextField extends StatelessWidget {
  const _LoginTextField({
    required this.controller,
    required this.hint,
    this.keyboardType,
    this.obscureText = false,
    required this.suffixIcon,
    this.onSuffixTap,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;
  final bool obscureText;
  final IconData suffixIcon;
  final VoidCallback? onSuffixTap;
  final bool enabled;

  static final _border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: BorderSide(color: AppColors.white.withValues(alpha: 0.2)),
  );

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      enabled: enabled,
      textAlign: TextAlign.right,
      style: const TextStyle(color: AppColors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: AppColors.white.withValues(alpha: 0.4)),
        filled: true,
        fillColor: AppColors.inputFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: _border,
        enabledBorder: _border,
        focusedBorder: _border.copyWith(
          borderSide: const BorderSide(color: AppColors.teal),
        ),
        suffixIcon: IconButton(
          onPressed: onSuffixTap,
          icon: Icon(suffixIcon, color: AppColors.white.withValues(alpha: 0.6)),
        ),
      ),
    );
  }
}
