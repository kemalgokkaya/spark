import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:spark_app/features/home/controllers/profile_view_controller.dart';
import 'package:spark_app/core/services/ad_service.dart';
import 'package:spark_app/features/home/controllers/discover_controller.dart';
import 'package:get_storage/get_storage.dart';

class PremiumController extends GetxController {
  RxString selectedPlan = 'yearly'.obs;
  RxBool isPurchasing = false.obs;
  final isPremium = false.obs;

  @override
  void onInit() {
    super.onInit();
    isPremium.value = GetStorage().read<bool>('isPremium') ?? false;
  }

  void selectPlan(String plan) {
    selectedPlan.value = plan;
  }

  // Onboarding'den satın alma
  Future<void> purchaseFromOnboarding() async {
    isPurchasing.value = true;
    await Future.delayed(const Duration(seconds: 2));

    // Mock: premium aktif et
    _activatePremium();

    isPurchasing.value = false;

    // Ana sayfaya git
    Get.offAllNamed('/home');

    // Snackbar
    Future.delayed(const Duration(milliseconds: 500), () {
      Get.snackbar(
        '⭐ Premium',
        'Hoş geldin! Tüm özellikler aktif.',
        backgroundColor: const Color(0xFFFFD700),
        colorText: Colors.black,
        duration: const Duration(seconds: 3),
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(12),
        borderRadius: 12,
      );
    });
  }

  // Normal premium ekranından satın alma
  Future<void> purchase() async {
    isPurchasing.value = true;

    // Yükleniyor simülasyonu
    Get.dialog(
      const Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
      barrierDismissible: false,
    );

    await Future.delayed(const Duration(seconds: 2));

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        await FirebaseFirestore.instance.collection('users').doc(uid).update({
          'premium': true,
        });
      }
    } catch (e) {
      debugPrint('Purchase error: $e');
    }

    _activatePremium();

    isPurchasing.value = false;

    Get.back(); // Diyaloğu kapat

    Get.snackbar(
      '⭐ Premium',
      'premium_success'.tr,
      backgroundColor: const Color(0xFFFFD700),
      colorText: Colors.black,
      duration: const Duration(seconds: 3),
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(12),
      borderRadius: 12,
      icon: const Icon(Icons.star, color: Colors.black),
    );

    Get.back(); // Premium ekranını kapat
  }

  void _activatePremium() {
    try {
      if (Get.isRegistered<ProfileViewController>()) {
        final profileController = Get.find<ProfileViewController>();
        final updatedUser = Map<String, dynamic>.from(profileController.user.value);
        updatedUser['premium'] = true;
        profileController.user.value = updatedUser;
      }
    } catch (e) {
      debugPrint('Profile update error: $e');
    }

    isPremium.value = true;
    GetStorage().write('isPremium', true); // Updated to use 'isPremium' key

    // Ads'leri hemen temizle
    try {
      if (Get.isRegistered<AdService>()) {
        final adService = Get.find<AdService>();
        adService.bannerAd?.dispose();
        adService.bannerAd = null;
        adService.isBannerLoaded.value = false;

        adService.nativeAd?.dispose();
        adService.nativeAd = null;
        adService.isNativeLoaded.value = false;
      }

      // Feed'den reklamları çıkar
      if (Get.isRegistered<DiscoverController>()) {
        Get.find<DiscoverController>().removeAdsFromFeed();
      }
    } catch (e) {
      debugPrint('Ad disposal error: $e');
    }

    Get.snackbar(
      'premium_activated'.tr,
      'premium_welcome_msg'.tr,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }
}
