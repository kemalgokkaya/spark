import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:spark_app/core/constants/app_colors.dart';
import 'package:spark_app/main.dart'; // changeLanguage burada

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> languages = [
      {'name': 'Türkçe', 'native': 'Türkçe', 'code': 'tr_TR', 'flag': '🇹🇷'},
      {
        'name': 'İngilizce',
        'native': 'English',
        'code': 'en_US',
        'flag': '🇺🇸',
      },
      {
        'name': 'İspanyolca',
        'native': 'Español',
        'code': 'es_ES',
        'flag': '🇪🇸',
      },
      {'name': 'Almanca', 'native': 'Deutsch', 'code': 'de_DE', 'flag': '🇩🇪'},
      {'name': 'Rusça', 'native': 'Русский', 'code': 'ru_RU', 'flag': '🇷🇺'},
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: AppColors.text,
            size: 20,
          ),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'select_language'.tr,
          style: const TextStyle(
            color: AppColors.text,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: languages.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final lang = languages[index];
          final bool isSelected =
              Get.locale?.toString() == lang['code'] ||
              (Get.locale?.toString() == 'tr' && lang['code'] == 'tr_TR');

          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? AppColors.primary : Colors.transparent,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 8,
              ),
              leading: Text(
                lang['flag']!,
                style: const TextStyle(fontSize: 32),
              ),
              title: Text(
                lang['native']!,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.text,
                ),
              ),
              subtitle: Text(
                lang['name']!,
                style: const TextStyle(fontSize: 13, color: AppColors.grayText),
              ),
              trailing: isSelected
                  ? const Icon(Icons.check_circle, color: AppColors.primary)
                  : const Icon(Icons.circle_outlined, color: AppColors.border),
              onTap: () {
                changeLanguage(lang['code']!);
                Get.snackbar(
                  'success'.tr,
                  '${'language'.tr} ✓',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: AppColors.primary.withOpacity(0.9),
                  colorText: Colors.white,
                  margin: const EdgeInsets.all(20),
                  borderRadius: 12,
                );
                Get.back();
              },
            ),
          );
        },
      ),
    );
  }
}
