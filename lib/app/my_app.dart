import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../core/locale/app_locale.dart';
import '../core/locale/app_strings.dart';
import '../core/locale/locale_controller.dart';
import '../core/session/session_guard.dart';
import '../core/theme/app_theme.dart';
import 'app_start_page.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return ListenableBuilder(
          listenable: LocaleController.instance,
          builder: (context, _) {
            final localeController = LocaleController.instance;

            return MaterialApp(
              navigatorKey: SessionGuard.navigatorKey,
              title: AppStrings.appTitle,
              debugShowCheckedModeBanner: false,
              locale: localeController.locale,
              supportedLocales: AppLocale.supported,
              localizationsDelegates: AppLocale.delegates,
              theme: AppTheme.dark,
              themeMode: ThemeMode.dark,
              builder: (context, appChild) {
                SystemChrome.setSystemUIOverlayStyle(AppTheme.darkOverlay);

                return AnnotatedRegion<SystemUiOverlayStyle>(
                  value: AppTheme.darkOverlay,
                  child: Directionality(
                    textDirection: localeController.textDirection,
                    child: appChild ?? const SizedBox.shrink(),
                  ),
                );
              },
              home: child,
            );
          },
        );
      },
      child: const AppStartPage(),
    );
  }
}
