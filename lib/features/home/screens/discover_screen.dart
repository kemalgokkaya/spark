// SPARK: Ana keşif sayfası — Premium Digital Showcase.
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:get/get.dart';
import 'package:spark_app/core/constants/app_colors.dart';
import 'package:spark_app/features/home/controllers/discover_controller.dart';
import 'package:spark_app/features/home/widgets/action_buttons.dart';
import 'package:spark_app/features/home/widgets/profile_card.dart';
import 'package:spark_app/features/premium/screens/premium_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> with TickerProviderStateMixin {
  final DiscoverController controller = Get.put(DiscoverController());
  Worker? _freemiumWorker;

  late AnimationController _backgroundController;
  late Animation<double> _backgroundAnim;

  @override
  void initState() {
    super.initState();
    _freemiumWorker = ever(controller.showFreemiumModal, (bool show) {
      if (show) {
        _showLimitModal();
        controller.showFreemiumModal.value = false;
      }
    });

    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _backgroundAnim = CurvedAnimation(
      parent: _backgroundController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _backgroundController.dispose();
    _freemiumWorker?.dispose();
    super.dispose();
  }

  // ═══════════════════════════════════════════
  // PROFILE DETAIL SHEET
  // ═══════════════════════════════════════════
  void _showProfileDetail(BuildContext context, Map<String, dynamic> user) {
    final photos = user['photos'] as List<dynamic>? ?? [];
    final name = user['name'] ?? 'İsimsiz';
    final age = user['age'] ?? 25;
    final city = user['city'] ?? '';
    final intent = user['intent'] ?? '';
    final interests = user['interests'] as List<dynamic>? ?? [];
    final bio = user['bio'] ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Stack(
        children: [
          // Blur backdrop
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(color: Colors.black.withValues(alpha: 0.3)),
              ),
            ),
          ),

          // Draggable sheet
          DraggableScrollableSheet(
            initialChildSize: 0.6,
            minChildSize: 0.4,
            maxChildSize: 0.95,
            builder: (_, scrollController) => Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: CustomScrollView(
                controller: scrollController,
                slivers: [
                  // Handle bar
                  SliverToBoxAdapter(
                    child: Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(top: 12, bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),

                  // Photo gallery
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 280,
                      child: PageView.builder(
                        itemCount: photos.isNotEmpty ? photos.length : 1,
                        itemBuilder: (ctx, i) {
                          if (photos.isEmpty) {
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 20),
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(Icons.person, size: 80, color: Colors.grey),
                            );
                          }
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: CachedNetworkImage(
                                imageUrl: photos[i].toString(),
                                fit: BoxFit.cover,
                                width: double.infinity,
                                placeholder: (_, __) => Container(
                                  color: Colors.grey[200],
                                  child: const Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.primary,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                                errorWidget: (_, __, ___) => Container(
                                  color: Colors.grey[200],
                                  child: const Icon(Icons.broken_image, size: 60, color: Colors.grey),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // Page indicator dots
                  if (photos.length > 1)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            photos.length,
                            (i) => Container(
                              width: 6,
                              height: 6,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                color: i == 0 ? AppColors.primary : Colors.grey[300],
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Profile info
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Name & Age
                          Text(
                            '$name, $age',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                          const SizedBox(height: 4),

                          // Location
                          if (city.toString().isNotEmpty)
                            Row(
                              children: [
                                const Icon(Icons.location_on_rounded, size: 14, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text(
                                  city.toString(),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 12),

                          // Intent badge
                          if (intent.toString().isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                intent.toString(),
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          const SizedBox(height: 20),

                          // Bio
                          if (bio.toString().isNotEmpty) ...[
                            const Text(
                              'Hakkında',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1A1A2E),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              bio.toString(),
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey[600],
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],

                          // Interests
                          if (interests.isNotEmpty) ...[
                            const Text(
                              'İlgi Alanları',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1A1A2E),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: interests
                                  .map((i) => Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withValues(alpha: 0.08),
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(
                                            color: AppColors.primary.withValues(alpha: 0.2),
                                          ),
                                        ),
                                        child: Text(
                                          i.toString(),
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ))
                                  .toList(),
                            ),
                          ],
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom action buttons
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.pop(context);
                          final uid = user['uid'] as String? ?? '';
                          if (uid.isNotEmpty) controller.pass(uid);
                        },
                        icon: const Icon(Icons.close_rounded, color: Color(0xFFFF4458)),
                        label: const Text(
                          'Geç',
                          style: TextStyle(
                            color: Color(0xFFFF4458),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFFF4458)),
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          Navigator.pop(context);
                          final uid = user['uid'] as String? ?? '';
                          if (uid.isNotEmpty) controller.like(uid);
                        },
                        icon: const Icon(Icons.favorite_rounded, color: Colors.white),
                        label: const Text(
                          'Beğen',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: const StadiumBorder(),
                          elevation: 0,
                          minimumSize: Size.zero,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════
  // LIMIT MODAL
  // ═══════════════════════════════════════════
  void _showLimitModal() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text(
              'daily_limit'.tr,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              'upgrade_premium'.tr,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.grayText, fontSize: 16),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                  minimumSize: Size.zero,
                ),
                onPressed: () {
                  Get.back();
                  Get.to(() => const PremiumScreen(), transition: Transition.downToUp);
                },
                child: Text(
                  'explore_premium'.tr,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Get.back(),
              child: Text(
                'try_tomorrow'.tr,
                style: const TextStyle(
                  color: AppColors.grayText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════
  // BUILD
  // ═══════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. CUSTOM PAINTER BACKGROUND (Anti-Gravity Auras)
          AnimatedBuilder(
            animation: _backgroundAnim,
            builder: (_, __) => RepaintBoundary(
              child: CustomPaint(
                painter: SparkBackgroundPainter(
                  primaryColor: const Color(0xFFE8445A),
                  animValue: _backgroundAnim.value,
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),

          // 2. MAIN SCROLL VIEW & APP BAR
          CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                floating: false,
                backgroundColor: Colors.transparent,
                elevation: 0,
                // SliverAppBar'ın yüksekliğini ayarlamak için:
                collapsedHeight: 60,
                toolbarHeight: 60,
                flexibleSpace: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      color: Colors.white.withValues(alpha: 0.8),
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'SPARK',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFE8445A),
                                  letterSpacing: -0.5,
                                ),
                              ),
                              Row(
                                children: [
                                  // Konum pill
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[100],
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.location_on_outlined, size: 12, color: Colors.grey[600]),
                                        const SizedBox(width: 3),
                                        Text(
                                          'İstanbul',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[700],
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  // Filtre Butonu
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: Colors.grey[100],
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(Icons.tune_rounded, color: Colors.grey[700], size: 18),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // 3. CARD AREA
              SliverFillRemaining(
                child: Column(
                  children: [
                    Expanded(
                      child: Obx(() {
                        final userList = controller.users.toList();

                        if (controller.isLoading.value) {
                          return const Center(
                            child: CircularProgressIndicator(color: AppColors.primary),
                          );
                        }

                        if (userList.isEmpty || controller.noMoreUsers.value) {
                          return _buildEmptyState();
                        }

                        // Feed Kartı
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: CardSwiper(
                            key: ValueKey(userList.length),
                            controller: controller.cardSwiperController,
                            cardsCount: userList.length,
                            duration: const Duration(milliseconds: 350), // smoother transition
                            onSwipeDirectionChange: (h, v) {
                              final dir = h == CardSwiperDirection.right
                                  ? 'right'
                                  : h == CardSwiperDirection.left
                                      ? 'left'
                                      : v == CardSwiperDirection.top
                                          ? 'super'
                                          : 'none';
                              controller.swipeDirection.value = dir;
                            },
                            onSwipe: (prevIndex, currentIndex, direction) {
                              HapticFeedback.mediumImpact();
                              controller.handleSwipe(prevIndex, direction);
                              return true;
                            },
                            onEnd: () => controller.noMoreUsers.value = true,
                            allowedSwipeDirection: const AllowedSwipeDirection.only(
                              left: true,
                              right: true,
                              up: true,
                              down: false,
                            ),
                            numberOfCardsDisplayed: userList.length == 1 ? 1 : 2,
                            backCardOffset: const Offset(0, 40),
                            padding: const EdgeInsets.all(0),
                            cardBuilder: (context, index, percentX, percentY) {
                              if (index >= userList.length) {
                                return const SizedBox.shrink();
                              }
                              return ProfileCard(
                                user: userList[index],
                                swiperPercent: percentX.toDouble(),
                                onInfoTap: () => _showProfileDetail(context, userList[index]),
                              );
                            },
                          ),
                        );
                      }),
                    ),

                    // 4. ACTION BUTTONS (Neumorphic)
                    ActionButtons(
                      onPass: () => controller.swipeLeft(),
                      onSuperLike: () => controller.swipeUp(),
                      onLike: () => controller.swipeRight(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════
  // EMPTY STATE
  // ═══════════════════════════════════════════
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🎉', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            'thats_all'.tr,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'new_tomorrow'.tr,
            style: const TextStyle(fontSize: 14, color: AppColors.grayText),
          ),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: () => controller.loadUsers(),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
            ),
            child: Text('refresh'.tr),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════
// CUSTOM PAINTER BACKGROUND (Auras)
// ═══════════════════════════════════════════
class SparkBackgroundPainter extends CustomPainter {
  final Color primaryColor;
  final double animValue;

  SparkBackgroundPainter({
    required this.primaryColor,
    required this.animValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Sol üst aura
    paint.shader = RadialGradient(
      colors: [
        primaryColor.withValues(alpha: 0.06 + animValue * 0.02),
        Colors.transparent,
      ],
    ).createShader(Rect.fromCircle(
      center: const Offset(-30, -30),
      radius: 200,
    ));
    canvas.drawCircle(const Offset(-30, -30), 200, paint);

    // Sağ alt aura
    paint.shader = RadialGradient(
      colors: [
        primaryColor.withValues(alpha: 0.04 + animValue * 0.02),
        Colors.transparent,
      ],
    ).createShader(Rect.fromCircle(
      center: Offset(size.width + 40, size.height + 40),
      radius: 250,
    ));
    canvas.drawCircle(Offset(size.width + 40, size.height + 40), 250, paint);
  }

  @override
  bool shouldRepaint(SparkBackgroundPainter old) => old.animValue != animValue;
}
