import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'config/app_config.dart';
import 'l10n/app_strings.dart';
import 'screens/home_screen.dart';
import 'state/game_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final deviceLangCode =
      PlatformDispatcher.instance.locale.languageCode.toLowerCase();
  final defaultLang =
      deviceLangCode == 'de' ? AppLanguage.de : AppLanguage.en;

  final controller = GameController();
  await controller.load(defaultLanguage: defaultLang);

  runApp(HoppelHillApp(controller: controller));
}

class HoppelHillApp extends StatelessWidget {
  final GameController controller;

  const HoppelHillApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppConfig.skyBlue,
          primary: AppConfig.skyBlue,
          secondary: AppConfig.carrotOrange,
        ),
        scaffoldBackgroundColor: AppConfig.creamWhite,
      ),
      home: HomeScreen(controller: controller),
    );
  }
}
