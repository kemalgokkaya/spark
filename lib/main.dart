// SPARK: Uygulama giriş noktası.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:get/get.dart';
import 'package:spark_app/core/routes/app_router.dart';
import 'package:spark_app/core/theme/app_theme.dart';
import 'package:get_storage/get_storage.dart';

import 'package:spark_app/core/translations/app_translations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:spark_app/core/services/ad_service.dart';
import 'package:spark_app/core/services/notification_service.dart';
import 'firebase_options.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('Firebase başarıyla başlatıldı');
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }
  await GetStorage.init();
  
  // FCM Arka Plan Handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Services
  Get.put(AdService());
  Get.put(NotificationService());

  // AdMob Test Device Config (Optional, but good for testing)
  MobileAds.instance.updateRequestConfiguration(
    RequestConfiguration(testDeviceIds: []), // Add your device ID here
  );

  runApp(const SparkApp());
}

Locale _getSavedLocale() {
  final storage = GetStorage();
  final lang = storage.read<String>('language') ?? 'tr_TR';
  final parts = lang.split('_');
  return Locale(parts[0], parts[parts.length > 1 ? 1 : 0]);
}

void changeLanguage(String langCode) {
  final parts = langCode.split('_');
  final locale = Locale(parts[0], parts[parts.length > 1 ? 1 : 0]);
  Get.updateLocale(locale);
  GetStorage().write('language', langCode);
}

class SparkApp extends StatelessWidget {
  const SparkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SPARK',
      theme: AppTheme.light(),
      translations: AppTranslations(),
      locale: _getSavedLocale(),
      fallbackLocale: const Locale('tr', 'TR'),
      initialRoute: AppRouter.splash,
      getPages: AppRouter.routes,
      supportedLocales: const [
        Locale('tr', 'TR'),
        Locale('en', 'US'),
        Locale('es', 'ES'),
        Locale('de', 'DE'),
        Locale('ru', 'RU'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
