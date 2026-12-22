import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/ward_theme.dart';
import 'state/app_controller.dart';
import 'ui/home_shell.dart';
import 'ui/screens/welcome_screen.dart';

class WardApp extends StatelessWidget {
  const WardApp({required this.controller, super.key});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'وِرد',
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: WardTheme.light(),
          darkTheme: WardTheme.dark(),
          themeMode: controller.themePreference.mode,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            final systemScale = media.textScaler.scale(1);
            final scale = (systemScale * controller.fontScale)
                .clamp(0.85, 2.0)
                .toDouble();
            return MediaQuery(
              data: media.copyWith(textScaler: TextScaler.linear(scale)),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
          home: controller.hasSeenWelcome
              ? HomeShell(controller: controller)
              : WelcomeScreen(onStart: controller.completeWelcome),
        );
      },
    );
  }
}
