import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:timeago/timeago.dart' as timeago;

import 'app/controllers/theme_controller.dart';
import 'app/core/utils/app_config.dart';
import 'app/core/values/app_strings.dart';
import 'app/data/services/api_service.dart';
import 'app/data/services/cache_service.dart';
import 'app/data/services/storage_service.dart';
import 'app/data/services/logger_service.dart';
import 'app/data/services/bible_service.dart';
import 'app/data/services/session_service.dart';
import 'app/routes/app_pages.dart';

void main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Logger Service first to catch startup errors
  await Get.putAsync(() => LoggerService().init());

  // Initialize app configuration
  await AppConfig().initialize();

  // Initialize timeago French locale
  timeago.setLocaleMessages('fr', timeago.FrMessages());

  // Initialize services
  await _initServices();

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const ChristLumenApp());
}

/// Initialize all services
Future<void> _initServices() async {
  // Storage Service
  await Get.putAsync(() => StorageService().init());

  // Session and cache services
  await Get.putAsync(() => SessionService().init());
  await Get.putAsync(() => CacheService().init());

  // API Service
  await Get.putAsync(() => ApiService().init());

  // Bible Service
  Get.put(BibleService());

  // Theme Controller (must be after StorageService)
  Get.put(ThemeController());
}

/// Main Application Widget
class ChristLumenApp extends StatelessWidget {
  const ChristLumenApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return Obx(
      () => GetMaterialApp(
        // App Info
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,

        // Dynamic Theme based on user preferences
        theme: themeController.generateLightTheme(),
        darkTheme: themeController.generateDarkTheme(),
        themeMode: themeController.themeMode.value,

        // Routing
        initialRoute: AppPages.initial,
        getPages: AppPages.routes,
        unknownRoute: GetPage(
          name: '/not-found',
          page: () =>
              const Scaffold(body: Center(child: Text('Page non trouvée'))),
        ),

        // Default Transitions
        defaultTransition: Transition.cupertino,
        transitionDuration: const Duration(milliseconds: 300),

        // Locale
        locale: const Locale('fr', 'FR'),
        fallbackLocale: const Locale('fr', 'FR'),

        // Builder for global overlays
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.0)),
            child: child!,
          );
        },
      ),
    );
  }
}
