import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:spark_app/features/premium/controllers/premium_controller.dart';

class PremiumOnboardingScreen extends StatelessWidget {
  const PremiumOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Controller'ı burada put ediyoruz ki onboarding süresince aktif olsun
    final controller = Get.put(PremiumController());

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Column(
          children: [
            // Atla butonu — sağ üst
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: () => Get.offAllNamed('/home'),
                child: const Text(
                  'Atla',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 16,
                  ),
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // Üst ikon
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFFFD700),
                            Color(0xFFE8445A),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFE8445A).withValues(alpha: 0.4),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          )
                        ],
                      ),
                      child: const Icon(
                        Icons.star_rounded,
                        color: Colors.white,
                        size: 56,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Başlık
                    const Text(
                      'SPARK Premium\'a\nHoş Geldin! 🎉',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Daha fazla eşleşme, sınırsız beğeni\nve çok daha fazlası seni bekliyor.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Özellikler listesi
                    _buildFeatureRow(
                      '❤️',
                      'Sınırsız Beğeni',
                      'Günlük limite takılmadan beğen',
                    ),
                    _buildFeatureRow(
                      '👀',
                      'Kim Beğendi',
                      'Seni beğenenleri anında gör',
                    ),
                    _buildFeatureRow(
                      '🚀',
                      'Profil Boost',
                      'Öne çık, daha fazla eşleş',
                    ),
                    _buildFeatureRow(
                      '🔍',
                      'Gelişmiş Filtreler',
                      'Tam aradığın kişiyi bul',
                    ),
                    _buildFeatureRow(
                      '↩️',
                      'Geri Al',
                      'Yanlışlıkla geçtiklerini geri getir',
                    ),
                    _buildFeatureRow(
                      '🚫',
                      'Reklamsız',
                      'Kesintisiz SPARK deneyimi',
                    ),

                    const SizedBox(height: 32),

                    // Plan seçici
                    Obx(() {
                      return Row(
                        children: [
                          // Aylık
                          Expanded(
                            child: GestureDetector(
                              onTap: () => controller.selectPlan('monthly'),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: controller.selectedPlan.value == 'monthly'
                                        ? Colors.white
                                        : Colors.white24,
                                    width: controller.selectedPlan.value == 'monthly' ? 2 : 1,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  color: controller.selectedPlan.value == 'monthly'
                                      ? Colors.white.withValues(alpha: 0.15)
                                      : Colors.transparent,
                                ),
                                child: const Column(
                                  children: [
                                    Text('Aylık',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                        )),
                                    SizedBox(height: 4),
                                    Text('250 TL',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                        )),
                                    Text('/ ay',
                                        style: TextStyle(
                                          color: Colors.white54,
                                          fontSize: 12,
                                        )),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          // Yıllık
                          Expanded(
                            child: GestureDetector(
                              onTap: () => controller.selectPlan('yearly'),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: controller.selectedPlan.value == 'yearly'
                                            ? const Color(0xFFFFD700)
                                            : Colors.white24,
                                        width: controller.selectedPlan.value == 'yearly' ? 2 : 1,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      color: controller.selectedPlan.value == 'yearly'
                                          ? const Color(0xFFFFD700).withValues(alpha: 0.15)
                                          : Colors.transparent,
                                    ),
                                    child: const Column(
                                      children: [
                                        Text('Yıllık',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                            )),
                                        SizedBox(height: 4),
                                        Text('2.400 TL',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                            )),
                                        Text('200 TL/ay',
                                            style: TextStyle(
                                              color: Color(0xFFFFD700),
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            )),
                                        Text('3.000 TL yerine',
                                            style: TextStyle(
                                              color: Colors.white38,
                                              fontSize: 11,
                                              decoration: TextDecoration.lineThrough,
                                            )),
                                      ],
                                    ),
                                  ),
                                  // En İyi Değer rozeti
                                  Positioned(
                                    top: -12,
                                    right: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFD700),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Text(
                                        '%20 İndirim',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    }),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),

            // Alt sabit butonlar
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                children: [
                  // Premium başlat butonu
                  Obx(() {
                    return SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed:
                            controller.isPurchasing.value ? null : () => controller.purchaseFromOnboarding(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE8445A),
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          elevation: 0,
                        ),
                        child: controller.isPurchasing.value
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ))
                            : const Text(
                                'Premium\'u Başlat',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    );
                  }),

                  const SizedBox(height: 12),

                  // Atla butonu
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: TextButton(
                      onPressed: () => Get.offAllNamed('/home'),
                      child: const Text(
                        'Şimdilik Atla',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'İstediğin zaman iptal edebilirsin',
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureRow(String emoji, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    )),
                Text(desc,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 13,
                    )),
              ],
            ),
          ),
          const Icon(Icons.check_circle, color: Color(0xFFFFD700), size: 20),
        ],
      ),
    );
  }
}
