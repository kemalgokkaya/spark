import 'package:get/get.dart';
import 'package:spark_app/features/auth/screens/onboarding_screen.dart';
import 'package:spark_app/features/auth/screens/otp_screen.dart';
import 'package:spark_app/features/auth/screens/phone_input_screen.dart';
import 'package:spark_app/features/auth/screens/splash_screen.dart';
import 'package:spark_app/features/profile/screens/create_profile_screen.dart';
import 'package:spark_app/features/home/screens/home_screen.dart';
import 'package:spark_app/features/premium/screens/premium_onboarding_screen.dart';

class AppRouter {
  AppRouter._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String phoneInput = '/phone';
  static const String otp = '/otp';
  static const String createProfile = '/create-profile';
  static const String home = '/home';
  static const String premiumOnboarding = '/premium-onboarding';

  static final List<GetPage> routes = [
    GetPage(
      name: splash,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: onboarding,
      page: () => const OnboardingScreen(),
    ),
    GetPage(
      name: phoneInput,
      page: () => const PhoneInputScreen(),
    ),
    GetPage(
      name: otp,
      page: () => const OtpScreen(),
    ),
    GetPage(
      name: createProfile,
      page: () => const CreateProfileScreen(),
    ),
    GetPage(
      name: home,
      page: () => const HomeScreen(),
    ),
    GetPage(
      name: premiumOnboarding,
      page: () => const PremiumOnboardingScreen(),
      transition: Transition.fadeIn,
    ),
  ];
}

