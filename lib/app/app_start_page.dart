import 'package:flutter/material.dart';

import '../core/session/app_session.dart';
import '../core/session/session_guard.dart';
import '../core/storage/token_storage.dart';
import '../core/theme/app_colors.dart';
import '../features/auth/login_page.dart';
import '../features/home/home_page.dart';

class AppStartPage extends StatelessWidget {
  const AppStartPage({super.key});

  Future<bool> _bootstrap() async {
    final hasToken = await TokenStorage.hasValidToken();
    if (!hasToken) return false;

    try {
      await AppSession.instance.ensureAuthCheck(forceRefresh: true);
      return true;
    } on SessionExpiredException {
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _bootstrap(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: AppColors.navyDark,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.teal),
            ),
          );
        }

        return snapshot.data == true ? const HomePage() : const LoginPage();
      },
    );
  }
}
