import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:get/get.dart';

class AdService extends GetxService {
  static const String bannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111';
  static const String nativeAdUnitId = 'ca-app-pub-3940256099942544/2247696110';

  BannerAd? bannerAd;
  final RxBool isBannerLoaded = false.obs;

  NativeAd? nativeAd;
  final RxBool isNativeLoaded = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeAds();
  }

  Future<void> _initializeAds() async {
    try {
      final initFuture = MobileAds.instance.initialize();
      initFuture.then((status) {
        debugPrint('AdMob başlatıldı: ${status.adapterStatuses}');
        _loadBannerAd();
        _loadNativeAd();
      });
    } catch (e) {
      debugPrint('AdMob init error: $e');
    }
  }

  void _loadBannerAd() {
    debugPrint('Banner yükleme başladı...');

    // Önce dispose et, sonra null yap
    bannerAd?.dispose();
    bannerAd = null;
    isBannerLoaded.value = false;

    // Kısa gecikme ile yeni instance oluştur (platform view çakışmasını önler)
    Future.delayed(const Duration(milliseconds: 300), () {
      bannerAd = BannerAd(
        adUnitId: bannerAdUnitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            debugPrint('Banner yüklendi!');
            isBannerLoaded.value = true;
          },
          onAdFailedToLoad: (ad, error) {
            debugPrint('Banner HATA: $error');
            isBannerLoaded.value = false;
            ad.dispose();
            bannerAd = null;

            // 30 saniye sonra tekrar dene
            Future.delayed(const Duration(seconds: 30), () {
              _loadBannerAd();
            });
          },
          onAdOpened: (ad) => debugPrint('Banner açıldı'),
          onAdClosed: (ad) => debugPrint('Banner kapatıldı'),
        ),
      )..load();
    });
  }

  void _loadNativeAd() {
    debugPrint('Native yükleme başladı...');

    // Önce dispose et, sonra null yap
    nativeAd?.dispose();
    nativeAd = null;
    isNativeLoaded.value = false;

    // Kısa gecikme ile yeni instance oluştur (platform view çakışmasını önler)
    Future.delayed(const Duration(milliseconds: 300), () {
      nativeAd = NativeAd(
        adUnitId: nativeAdUnitId,
        listener: NativeAdListener(
          onAdLoaded: (ad) {
            debugPrint('Native yüklendi!');
            isNativeLoaded.value = true;
          },
          onAdFailedToLoad: (ad, error) {
            debugPrint('Native HATA: $error');
            isNativeLoaded.value = false;
            ad.dispose();
            nativeAd = null;

            // 60 saniye sonra tekrar dene
            Future.delayed(const Duration(seconds: 60), () {
              _loadNativeAd();
            });
          },
        ),
        request: const AdRequest(),
        nativeTemplateStyle: NativeTemplateStyle(
          templateType: TemplateType.small,
          mainBackgroundColor: Colors.white,
          cornerRadius: 12.0,
          callToActionTextStyle: NativeTemplateTextStyle(
            textColor: Colors.white,
            backgroundColor: const Color(0xFFE8445A),
            style: NativeTemplateFontStyle.bold,
            size: 14.0,
          ),
          primaryTextStyle: NativeTemplateTextStyle(
            textColor: const Color(0xFF1A1A2E),
            style: NativeTemplateFontStyle.bold,
            size: 14.0,
          ),
          secondaryTextStyle: NativeTemplateTextStyle(
            textColor: Colors.grey,
            style: NativeTemplateFontStyle.normal,
            size: 12.0,
          ),
        ),
      )..load();
    });
  }

  // Native reklam widget'ı helper
  Widget? getNativeWidget() {
    if (!isNativeLoaded.value || nativeAd == null) return null;

    return Container(
      key: ValueKey('native_${nativeAd.hashCode}'),
      height: 120,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            AdWidget(ad: nativeAd!),
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Reklam',
                  style: TextStyle(color: Colors.grey[600], fontSize: 10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void onClose() {
    bannerAd?.dispose();
    bannerAd = null;
    nativeAd?.dispose();
    nativeAd = null;
    super.onClose();
  }
}
