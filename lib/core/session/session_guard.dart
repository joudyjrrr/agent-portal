import 'package:flutter/material.dart';

import '../../features/auth/login_page.dart';
import '../storage/token_storage.dart';
import 'app_session.dart';

class SessionExpiredException implements Exception {
  const SessionExpiredException();
}

class SessionGuard {
  SessionGuard._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static bool _isHandlingUnauthorized = false;

  static Future<void> signOut({bool redirect = false}) async {
    AppSession.instance.clear();
    await TokenStorage.clear();
    if (redirect) {
      await redirectToLoginPage();
    }
  }

  static Future<void> handleUnauthorized() async {
    if (_isHandlingUnauthorized) return;
    _isHandlingUnauthorized = true;
    try {
      await signOut(redirect: true);
    } finally {
      _isHandlingUnauthorized = false;
    }
  }

  static Future<void> redirectToLoginPage() async {
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;

    navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }
}
