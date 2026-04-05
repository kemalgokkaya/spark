// SPARK: 4 aşamalı profil oluşturma ekranı.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:spark_app/core/constants/app_colors.dart';
import 'package:spark_app/core/routes/app_router.dart';
import 'package:spark_app/features/profile/controllers/profile_controller.dart';

class CreateProfileScreen extends StatelessWidget {
  const CreateProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProfileController());

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (controller.currentStep.value > 0) {
          controller.previousStep();
          return;
        }

        final result = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Çıkmak istiyor musun?'),
            content: const Text('Profil oluşturmayı iptal etmek üzeresin.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Vazgeç'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Evet, çık'),
              ),
            ],
          ),
        );

        if (result == true && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () async {
              if (controller.currentStep.value > 0) {
                controller.previousStep();
              } else {
                final shouldExit = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Çıkmak istiyor musun?'),
                    content:
                        const Text('Profil oluşturmayı iptal etmek üzeresin.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: const Text('Vazgeç'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: const Text('Evet, çık'),
                      ),
                    ],
                  ),
                );
                if (shouldExit == true) {
                    Get.offAllNamed(AppRouter.home);
                }
              }
            },
          ),
          title: const Text('Profilini Oluştur'),
        ),
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Obx(
                          () => LinearProgressIndicator(
                            value: (controller.currentStep.value + 1) / 4,
                            color: AppColors.primary,
                            backgroundColor: AppColors.border,
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                    Expanded(
                      child: PageView(
                        controller: controller.pageController,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _StepBasicInfo(controller: controller),
                          _StepIntent(controller: controller),
                          _StepInterests(controller: controller),
                          _StepPhotos(controller: controller),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      child: SizedBox(
                        width: double.infinity,
                        child: Obx(
                          () {
                            final canPress = controller.canGoNext;
                            return ElevatedButton(
                              onPressed: (canPress && !controller.isLoading.value)
                                  ? () => controller.nextStep(context)
                                  : null,
                              child: controller.isLoading.value
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : Text(
                                      controller.isLastStep
                                          ? 'Profili Oluştur'
                                          : 'Devam Et',
                                    ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
    );
  }
}

class _StepBasicInfo extends StatelessWidget {
  const _StepBasicInfo({required this.controller});

  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          const Text(
            'Merhaba! Seni tanıyalım',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: controller.nameController,
            decoration: const InputDecoration(
              labelText: 'İsim',
              hintText: 'Adın ne?',
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Doğum Tarihi',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 8),
          Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => controller.selectBirthDate(context),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: controller.birthDateError.value.isEmpty
                            ? AppColors.border
                            : AppColors.primary,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          controller.birthDate.value == null
                              ? 'Doğum tarihini seç'
                              : '${controller.birthDate.value!.day.toString().padLeft(2, '0')}.${controller.birthDate.value!.month.toString().padLeft(2, '0')}.${controller.birthDate.value!.year}',
                          style: TextStyle(
                            color: controller.birthDate.value == null
                                ? AppColors.grayText
                                : AppColors.text,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 18,
                          color: AppColors.grayText,
                        ),
                      ],
                    ),
                  ),
                ),
                if (controller.birthDateError.value.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    controller.birthDateError.value,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Cinsiyet',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 10),
          Obx(
            () => Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _GenderChip(
                  label: 'Erkek',
                  value: 'erkek',
                  isSelected: controller.gender.value == 'erkek',
                  onTap: () => controller.gender.value = 'erkek',
                ),
                _GenderChip(
                  label: 'Kadın',
                  value: 'kadin',
                  isSelected: controller.gender.value == 'kadin',
                  onTap: () => controller.gender.value = 'kadin',
                ),
                _GenderChip(
                  label: 'Belirtmek istemiyorum',
                  value: 'none',
                  isSelected: controller.gender.value == 'none',
                  onTap: () => controller.gender.value = 'none',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GenderChip extends StatelessWidget {
  const _GenderChip({
    required this.label,
    required this.value,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.07) : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: 1.4,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.primary : AppColors.text,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _StepIntent extends StatelessWidget {
  const _StepIntent({required this.controller});

  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          const Text(
            'Ne arıyorsun?',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 18),
          _IntentCard(
            icon: '❤️',
            title: 'Ciddi İlişki',
            subtitle: 'Uzun soluklu bir beraberlik',
            value: 'ciddi',
            controller: controller,
          ),
          const SizedBox(height: 12),
          _IntentCard(
            icon: '😊',
            title: 'Arkadaşlık',
            subtitle: 'Yeni insanlarla tanışmak',
            value: 'arkadaslik',
            controller: controller,
          ),
          const SizedBox(height: 12),
          _IntentCard(
            icon: '✨',
            title: 'Eğlence',
            subtitle: 'Takılacak biri arıyorum',
            value: 'eglence',
            controller: controller,
          ),
        ],
      ),
    );
  }
}

class _IntentCard extends StatelessWidget {
  const _IntentCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.controller,
  });

  final String icon;
  final String title;
  final String subtitle;
  final String value;
  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () {
        final selected = controller.intent.value == value;
        return InkWell(
          onTap: () => controller.intent.value = value,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            height: 80,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: selected ? AppColors.primary.withValues(alpha: 0.06) : AppColors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Text(
                  icon,
                  style: const TextStyle(fontSize: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.grayText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StepInterests extends StatelessWidget {
  const _StepInterests({required this.controller});

  final ProfileController controller;

  static const List<String> _tags = [
    '🎵 Müzik',
    '🎬 Sinema',
    '📚 Kitap',
    '🏃 Spor',
    '🎮 Oyun',
    '✈️ Seyahat',
    '🍕 Yemek',
    '🎨 Sanat',
    '🐾 Hayvanlar',
    '💻 Teknoloji',
    '🧘 Yoga/Meditasyon',
    '🏕️ Doğa',
    '📸 Fotoğrafçılık',
    '🎭 Tiyatro',
    '🚴 Bisiklet',
    '🎯 Dans',
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          const Text(
            'İlgi alanlarını seç',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'En az 3 tane seç',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.grayText,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          Obx(
            () => Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _tags.map((tag) {
                final selected = controller.selectedInterests.contains(tag);
                return GestureDetector(
                  onTap: () => controller.toggleInterest(tag),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : AppColors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Text(
                      tag,
                      style: TextStyle(
                        color: selected ? AppColors.white : AppColors.text,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepPhotos extends StatelessWidget {
  const _StepPhotos({required this.controller});

  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          const Text(
            'Fotoğraflarını ekle',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'En az 1, en fazla 6 fotoğraf',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.grayText,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 6,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) {
              return Obx(() {
                final hasPhoto = index < controller.selectedPhotos.length;
                final bool file = hasPhoto;
                return GestureDetector(
                  onTap: () async {
                    if (!hasPhoto) {
                      controller.addPhoto();
                    }
                  },
                  child: Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  file
                                      ? Icons.check_circle_rounded
                                      : Icons.add_a_photo_rounded,
                                  color: AppColors.grayText,
                                  size: 28,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  file
                                      ? (index == 0
                                          ? 'Ana fotoğraf eklendi'
                                          : 'Fotoğraf eklendi')
                                      : (index == 0
                                          ? 'Ana Fotoğraf'
                                          : 'Fotoğraf ekle'),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.grayText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (file)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: GestureDetector(
                            onTap: () => controller.removePhoto(index),
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.5),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              });
            },
          ),
        ],
      ),
    );
  }
}

