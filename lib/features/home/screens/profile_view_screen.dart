// SPARK: Profil görüntüleme ve düzenleme ekranı (Premium Digital Showcase).

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:spark_app/core/constants/app_colors.dart';
import 'package:spark_app/features/home/controllers/profile_view_controller.dart';
import 'package:spark_app/features/settings/screens/language_screen.dart';
import 'package:spark_app/features/premium/screens/premium_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ProfileViewScreen extends GetView<ProfileViewController> {
  const ProfileViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ProfileViewController>()) {
      Get.put(ProfileViewController());
    }

    return Obx(() {
      if (controller.isEditing.value) {
        return _buildEditMode(context);
      }
      return _buildViewMode(context);
    });
  }

  // ═══════════════════════════════════════════
  // VIEW MODE
  // ═══════════════════════════════════════════
  Widget _buildViewMode(BuildContext context) {
    return Obx(() {
      // user verisi henüz yüklenmediyse loading göster
      if (controller.user.value.isEmpty) {
        return const Scaffold(
          backgroundColor: Color(0xFFF8F9FE),
          body: Center(
            child: CircularProgressIndicator(color: Color(0xFFE8445A)),
          ),
        );
      }

      return Scaffold(
        backgroundColor: const Color(0xFFF8F9FE),
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildSliverAppBar(context),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
                child: Column(
                  children: [
                    _buildDashboardRow(),
                    const SizedBox(height: 20),
                    _buildPremiumBanner(),
                    const SizedBox(height: 20),
                    _buildBentoGrid(),
                    const SizedBox(height: 20),
                    _buildPromptsList(),
                    const SizedBox(height: 20),
                    _buildSettingsSection(context),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 400,
      collapsedHeight: 100,
      pinned: true,
      stretch: true,
      backgroundColor: Colors.white,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [
          StretchMode.zoomBackground,
          StretchMode.blurBackground,
        ],
        background: Stack(
          alignment: Alignment.center,
          children: [
            // Mesh Gradient Background
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFFF0F5), Color(0xFFF0F8FF)],
                  ),
                ),
              ),
            ),
            
            // Floating Mesh Gradients (Visual Polish)
            Positioned(
              top: -50,
              right: -50,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFF2D55).withValues(alpha: 0.1),
                ),
              ),
            ),

            // Profile Container
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                Obx(() {
                  final user = controller.user.value;
                  final photos = user['photos'] as List? ?? [];
                  final strength = controller.profileStrength;
                  
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Strength Ring
                      SizedBox(
                        width: 190,
                        height: 190,
                        child: CircularProgressIndicator(
                          value: strength,
                          strokeWidth: 4,
                          backgroundColor: Colors.grey.withValues(alpha: 0.1),
                          color: AppColors.primary,
                        ),
                      ),
                      // Avatar
                      Container(
                        width: 170,
                        height: 170,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 30,
                              offset: const Offset(0, 15),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(85),
                          child: photos.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: photos[0],
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  color: Colors.grey[200],
                                  child: const Icon(LucideIcons.user, size: 60, color: Colors.grey),
                                ),
                        ),
                      ),
                      // Verified Badge
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.verified,
                            color: Color(0xFF00D2FF),
                            size: 28,
                          ),
                        ),
                      ),
                    ],
                  );
                }),
                const SizedBox(height: 20),
                Obx(() {
                  final user = controller.user.value;
                  return Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${user['name'] ?? 'Spark'}, ${user['age'] ?? 24}',
                            style: GoogleFonts.sora(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Active Glow Dot
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: const Color(0xFF00FF00),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF00FF00).withValues(alpha: 0.5),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(LucideIcons.mapPin, size: 14, color: Colors.grey),
                          const SizedBox(width: 6),
                          Text(
                            user['city'] ?? 'İstanbul',
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                }),
              ],
            ),
          ],
        ),
      ),
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CircleAvatar(
          backgroundColor: Colors.white.withValues(alpha: 0.8),
          child: const BackButton(color: Colors.black),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: CircleAvatar(
            backgroundColor: Colors.white.withValues(alpha: 0.8),
            child: IconButton(
              icon: const Icon(LucideIcons.pencil, color: Colors.black, size: 20),
              onPressed: () {
                HapticFeedback.lightImpact();
                controller.isEditing.value = true;
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDashboardRow() {
    return Obx(() {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem('likes'.tr, controller.likeCount.value, LucideIcons.heart),
            Container(width: 1, height: 40, color: Colors.grey.withValues(alpha: 0.1)),
            _buildStatItem('match_count'.tr, controller.matchCount.value, LucideIcons.zap),
          ],
        ),
      );
    });
  }

  Widget _buildStatItem(String label, int value, IconData icon) {
    final bool isZero = value == 0;
    return GestureDetector(
      onTap: isZero ? () => Get.to(() => const PremiumScreen()) : null,
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: isZero ? const Color(0xFF8E44AD) : const Color(0xFFFF2D55),
              ),
              const SizedBox(width: 8),
              Text(
                isZero ? 'Boost' : value.toString(),
                style: GoogleFonts.sora(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: isZero ? const Color(0xFF8E44AD) : Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label.toUpperCase(),
            style: GoogleFonts.outfit(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.grey,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumBanner() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF2D55), Color(0xFF8E44AD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(LucideIcons.sparkles, color: Color(0xFFFF2D55), size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Unlock the Spark',
                    style: GoogleFonts.sora(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Premium Showcase Active',
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {
                HapticFeedback.mediumImpact();
                Get.to(() => const PremiumScreen());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                shape: const StadiumBorder(),
                elevation: 0,
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: Text(
                'Upgrade',
                style: GoogleFonts.outfit(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBentoGrid() {
    return Obx(() {
      final user = controller.user.value;
      final interests = List<String>.from(user['interests'] ?? []);
      
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 1,
            child: Column(
              children: [
                _BentoCard(
                  title: 'about_me'.tr,
                  icon: LucideIcons.user,
                  child: Text(
                    user['bio'] ?? '...',
                    style: GoogleFonts.outfit(fontSize: 14, height: 1.5, color: Colors.black87),
                  ),
                ),
                const SizedBox(height: 16),
                _BentoCard(
                  title: 'what_looking'.tr,
                  icon: LucideIcons.heart,
                  gradient: const LinearGradient(colors: [Color(0xFF2193b0), Color(0xFF6dd5ed)]),
                  contentColor: Colors.white,
                  child: Text(
                    user['intent'] ?? 'Not set',
                    style: GoogleFonts.sora(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 1,
            child: _BentoCard(
              title: 'interests'.tr,
              icon: LucideIcons.palette,
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: interests.take(10).map((tag) => _InterestBadge(tag: tag)).toList(),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildPromptsList() {
    return Obx(() {
      return Column(
        children: controller.prompts.map((p) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _PromptCard(
            question: p['question'] ?? '',
            answer: p['answer'] ?? '',
          ),
        )).toList(),
      );
    });
  }

  Widget _buildSettingsSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 20)],
      ),
      child: Column(
        children: [
          _BentoSettingsTile(
            title: 'language'.tr,
            icon: LucideIcons.languages,
            onTap: () => Get.to(() => const LanguageScreen()),
          ),
          _BentoSettingsTile(
            title: 'notifications'.tr,
            icon: LucideIcons.bell,
            trailing: Obx(() {
              return Switch.adaptive(
                value: controller.user.value['notifications'] ?? true,
                activeTrackColor: AppColors.primary,
                onChanged: (val) {
                  final updated = Map<String, dynamic>.from(controller.user.value);
                  updated['notifications'] = val;
                  controller.user.value = updated;
                },
              );
            }),
          ),
          _BentoSettingsTile(
            title: 'logout'.tr,
            icon: LucideIcons.logOut,
            isDestructive: true,
            onTap: () => _showLogoutDialog(),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('logout'.tr, style: GoogleFonts.sora(fontWeight: FontWeight.w800)),
        content: Text('logout_confirm'.tr, style: GoogleFonts.outfit()),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr, style: const TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () => Get.offAllNamed('/login'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, elevation: 0),
            child: Text('logout'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════
  // EDIT MODE
  // ═══════════════════════════════════════════
  Widget _buildEditMode(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.x, color: Colors.black),
          onPressed: () => controller.cancelEditing(),
        ),
        title: Text('edit_profile'.tr, style: GoogleFonts.sora(fontWeight: FontWeight.w800, color: Colors.black)),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {
              HapticFeedback.mediumImpact();
              controller.saveProfile();
            },
            child: Text('save'.tr, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPhotoGrid(),
            const SizedBox(height: 32),
            _buildEditField('your_name'.tr, controller.nameController, LucideIcons.user),
            const SizedBox(height: 24),
            _buildEditField('about_me'.tr, controller.bioController, LucideIcons.info, maxLines: 4),
            const SizedBox(height: 32),
            Text('what_looking'.tr, style: GoogleFonts.sora(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            _buildIntentWrap(),
            const SizedBox(height: 32),
            Text('interests'.tr, style: GoogleFonts.sora(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            _buildInterestsWrap(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoGrid() {
    return Obx(() {
      final photos = controller.user.value['photos'] as List? ?? [];
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 6,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.8,
        ),
        itemBuilder: (context, index) {
          if (index < photos.length) {
            return Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CachedNetworkImage(imageUrl: photos[index], fit: BoxFit.cover, width: double.infinity, height: double.infinity),
                ),
                Positioned(
                  top: 5,
                  right: 5,
                  child: GestureDetector(
                    onTap: () {
                      final updated = Map<String, dynamic>.from(controller.user.value);
                      final updatedPhotos = List<dynamic>.from(photos)..removeAt(index);
                      updated['photos'] = updatedPhotos;
                      controller.user.value = updated;
                    },
                    child: Container(
                      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.5), shape: BoxShape.circle),
                      child: const Icon(LucideIcons.x, color: Colors.white, size: 16),
                    ),
                  ),
                ),
              ],
            );
          }
          return GestureDetector(
            onTap: () {
              final updated = Map<String, dynamic>.from(controller.user.value);
              final updatedPhotos = List<dynamic>.from(photos)
                ..add('https://picsum.photos/seed/${DateTime.now().millisecondsSinceEpoch}/400/600');
              updated['photos'] = updatedPhotos;
              controller.user.value = updated;
            },
            child: Container(
              decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey[300]!, width: 1, style: BorderStyle.solid)),
              child: const Icon(LucideIcons.plus, color: Colors.grey),
            ),
          );
        },
      );
    });
  }

  Widget _buildEditField(String label, TextEditingController ctr, IconData icon, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: Colors.grey),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: ctr,
          maxLines: maxLines,
          style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }

  Widget _buildIntentWrap() {
    final intents = [
      {'label': 'serious'.tr, 'value': 'serious', 'icon': LucideIcons.heart},
      {'label': 'friendship'.tr, 'value': 'friendship', 'icon': LucideIcons.users},
      {'label': 'fun'.tr, 'value': 'fun', 'icon': LucideIcons.sparkles},
    ];
    return Obx(() {
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: intents.map((i) {
          final selected = controller.selectedIntent.value == i['value'];
          return GestureDetector(
            onTap: () => controller.selectedIntent.value = i['value'] as String,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : Colors.grey[50],
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: selected ? AppColors.primary : Colors.transparent),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(i['icon'] as IconData, size: 14, color: selected ? Colors.white : Colors.black87),
                  const SizedBox(width: 8),
                  Text(i['label'] as String, style: GoogleFonts.outfit(color: selected ? Colors.white : Colors.black87, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  Widget _buildInterestsWrap() {
    final List<String> available = [
      'Music', 'Cinema', 'Books', 'Sports', 'Gaming', 'Travel', 'Food', 'Art', 'Animals', 'Tech', 'Yoga', 'Nature', 'Photo', 'Theatre'
    ];
    return Obx(() {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: available.map((tag) {
          final selected = controller.selectedInterests.contains(tag);
          return GestureDetector(
            onTap: () => selected ? controller.selectedInterests.remove(tag) : controller.selectedInterests.add(tag),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: selected ? AppColors.primary : Colors.grey[300]!),
              ),
              child: Text(tag, style: GoogleFonts.outfit(color: selected ? Colors.white : Colors.black87, fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          );
        }).toList(),
      );
    });
  }
}

// ═══════════════════════════════════════════
// HELPER COMPONENTS
// ═══════════════════════════════════════════

class _BentoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  final Gradient? gradient;
  final Color? contentColor;
  const _BentoCard({required this.title, required this.icon, required this.child, this.gradient, this.contentColor});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: gradient == null ? Colors.white : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: gradient == null ? [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 20)] : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: contentColor ?? Colors.grey),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w800, color: contentColor?.withValues(alpha: 0.8) ?? Colors.grey, letterSpacing: 1.5),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _InterestBadge extends StatelessWidget {
  final String tag;
  const _InterestBadge({required this.tag});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.04), borderRadius: BorderRadius.circular(10)),
      child: Text(tag, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87)),
    );
  }
}

class _PromptCard extends StatelessWidget {
  final String question;
  final String answer;
  const _PromptCard({required this.question, required this.answer});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 24)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question, style: GoogleFonts.outfit(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Text(answer, style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.black, height: 1.3)),
        ],
      ),
    );
  }
}

class _BentoSettingsTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool isDestructive;
  const _BentoSettingsTile({required this.title, required this.icon, this.onTap, this.trailing, this.isDestructive = false});
  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: (isDestructive ? Colors.red : Colors.grey).withValues(alpha: 0.05), shape: BoxShape.circle),
        child: Icon(icon, color: isDestructive ? Colors.red : Colors.black87, size: 18),
      ),
      title: Text(title, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: isDestructive ? Colors.red : Colors.black87)),
      trailing: trailing ?? const Icon(LucideIcons.chevronRight, color: Colors.grey, size: 18),
    );
  }
}
