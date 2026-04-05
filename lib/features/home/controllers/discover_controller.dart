import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:spark_app/core/services/mock_service.dart';
import 'package:spark_app/features/home/widgets/match_screen.dart';
import 'package:spark_app/features/matches/controllers/matches_controller.dart';
import 'package:spark_app/features/home/widgets/native_ad_card.dart';
import 'package:spark_app/core/services/notification_service.dart';

class DiscoverController extends GetxController {
  // STATE
  final RxList<Map<String, dynamic>> users = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;
  final RxInt likeCount = 0.obs;
  final RxBool showFreemiumModal = false.obs;
  final RxBool noMoreUsers = false.obs;

  // Swipe overlay direction: 'none', 'right', 'left', 'super'
  final RxString swipeDirection = 'none'.obs;

  int _profileSwipeCounter = 0;
  // Randomized ad interval: 10-15 swipes
  late int _nextAdAt;

  final int dailyLikeLimit = 20;
  final GetStorage _storage = GetStorage();
  late CardSwiperController cardSwiperController;

  @override
  void onInit() {
    super.onInit();
    cardSwiperController = CardSwiperController();
    _nextAdAt = 10 + Random().nextInt(6);

    // Her girişte swipe geçmişini sıfırla
    _storage.remove('swipedUids');
    _storage.write('likeCount', 0);
    likeCount.value = 0;

    _loadDailyLikeCount();
    loadUsers();
  }

  @override
  void onClose() {
    cardSwiperController.dispose();
    super.onClose();
  }

  void _loadDailyLikeCount() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final savedDate = _storage.read<String>('likeDate') ?? '';
    if (savedDate != today) {
      _storage.write('likeDate', today);
      _storage.write('likeCount', 0);
      likeCount.value = 0;
    } else {
      likeCount.value = _storage.read<int>('likeCount') ?? 0;
    }
  }

  Future<void> loadUsers() async {
    try {
      isLoading.value = true;
      noMoreUsers.value = false;

      final swipedUids =
          _storage.read<List>('swipedUids')?.cast<String>() ?? [];

      final userList = MockService.discoverUsers
          .where((u) => !swipedUids.contains(u['uid']))
          .toList()
        ..shuffle();

      users.value = userList;
      noMoreUsers.value = userList.isEmpty;
      _profileSwipeCounter = 0;
    } catch (e) {
      debugPrint('Kullanıcı yükleme hatası: $e');
      Get.snackbar(
        'Hata',
        'Profiller yüklenemedi',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _checkAndShowAd() {
    _profileSwipeCounter++;
    if (_profileSwipeCounter >= _nextAdAt) {
      _profileSwipeCounter = 0;
      _nextAdAt = 10 + Random().nextInt(6);
      _showNativeAdCard();
    }
  }

  Future<void> like(String toUid) async {
    if (likeCount.value >= dailyLikeLimit) {
      showFreemiumModal.value = true;
      return;
    }

    HapticFeedback.mediumImpact();

    try {
      likeCount.value++;
      _storage.write('likeCount', likeCount.value);

      _checkAndShowAd();

      // Swipe kaydını sakla
      final swipedUids =
          _storage.read<List>('swipedUids')?.cast<String>() ?? [];
      if (!swipedUids.contains(toUid)) {
        swipedUids.add(toUid);
        _storage.write('swipedUids', swipedUids);
      }

      // Mock eşleşme — %40 ihtimalle eşleş
      final random = Random();
      final isMatch = random.nextInt(10) < 4;

      if (isMatch) {
        final matchedUser = users.firstWhere(
          (u) => u['uid'] == toUid,
          orElse: () => <String, dynamic>{},
        );

        if (matchedUser.isNotEmpty) {
          _addToMatches(matchedUser);

          try {
            Get.find<NotificationService>().sendMatchNotification(
              matchedUserName: matchedUser['name'] ?? 'Biri',
            );
          } catch (e) {
            debugPrint('Bildirim gönderilemedi: $e');
          }

          HapticFeedback.vibrate();
          await Future.delayed(const Duration(milliseconds: 600));
          Get.to(
            () => MatchScreen(matchedUser: matchedUser),
            transition: Transition.fadeIn,
          );
        }
      }

      users.removeWhere((u) => u['uid'] == toUid);
      if (users.isEmpty) noMoreUsers.value = true;
    } catch (e) {
      debugPrint('Like hatası: $e');
    }
  }

  void _addToMatches(Map<String, dynamic> user) {
    try {
      final matchesController = Get.find<MatchesController>();

      final newMatch = {
        'matchId': 'match_${DateTime.now().millisecondsSinceEpoch}',
        'chatId': 'chat_${DateTime.now().millisecondsSinceEpoch}',
        'uid': user['uid'],
        'name': user['name'],
        'age': user['age'],
        'city': user['city'],
        'intent': user['intent'],
        'photo': (user['photos'] as List?)?.first ?? '',
        'matchedAt': 'Az önce',
        'isOnline': user['isOnline'] ?? false,
        'unreadCount': 0,
      };

      matchesController.matches.insert(0, newMatch);
    } catch (e) {
      debugPrint('Matches controller bulunamadı: $e');
    }
  }

  Future<void> pass(String toUid) async {
    HapticFeedback.lightImpact();

    try {
      _checkAndShowAd();

      final swipedUids =
          _storage.read<List>('swipedUids')?.cast<String>() ?? [];
      if (!swipedUids.contains(toUid)) {
        swipedUids.add(toUid);
        _storage.write('swipedUids', swipedUids);
      }

      users.removeWhere((u) => u['uid'] == toUid);
      if (users.isEmpty) noMoreUsers.value = true;
    } catch (e) {
      debugPrint('Pass hatası: $e');
    }
  }

  Future<void> superLike(String toUid) async {
    HapticFeedback.heavyImpact();

    _checkAndShowAd();

    Get.snackbar(
      '⭐ Süper Like!',
      'Harika bir seçim!',
      backgroundColor: const Color(0xFFFFD700),
      colorText: Colors.black,
      duration: const Duration(seconds: 2),
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(12),
      borderRadius: 12,
      icon: const Icon(Icons.star, color: Colors.black),
    );

    final matchedUser = users.firstWhere(
      (u) => u['uid'] == toUid,
      orElse: () => <String, dynamic>{},
    );

    if (matchedUser.isNotEmpty) {
      _addToMatches(matchedUser);

      final swipedUids =
          _storage.read<List>('swipedUids')?.cast<String>() ?? [];
      if (!swipedUids.contains(toUid)) {
        swipedUids.add(toUid);
        _storage.write('swipedUids', swipedUids);
      }

      HapticFeedback.vibrate();
      await Future.delayed(const Duration(milliseconds: 800));
      Get.to(
        () => MatchScreen(matchedUser: matchedUser),
        transition: Transition.fadeIn,
      );

      users.removeWhere((u) => u['uid'] == toUid);
      if (users.isEmpty) noMoreUsers.value = true;
    }
  }

  void _showNativeAdCard() {
    if (_storage.read('isPremium') == true) return;

    // Use Mock Native Ad card wrapper for feed if adService not fully implemented in snippet,
    // or just show our bottom sheet directly.
    Get.bottomSheet(
      Container(
        height: MediaQuery.of(Get.context!).size.height * 0.75,
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A2E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white12,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('Sponsorlu',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        letterSpacing: 0.5,
                      )),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                  child: NativeAdCard(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE8445A),
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Keşfetmeye Devam Et',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    )),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      backgroundColor: Colors.transparent,
      isDismissible: false,
      enableDrag: false,
    );
  }

  void removeAdsFromFeed() {
    _profileSwipeCounter = 0;
  }

  void swipeLeft() =>
      cardSwiperController.swipe(CardSwiperDirection.left);
  void swipeRight() =>
      cardSwiperController.swipe(CardSwiperDirection.right);
  void swipeUp() =>
      cardSwiperController.swipe(CardSwiperDirection.top);

  void handleSwipe(int prevIndex, CardSwiperDirection direction) {
    if (prevIndex >= users.length) return;
    final uid = users[prevIndex]['uid'] as String? ?? '';
    
    // Yön değişim efekti resetlendiği an
    swipeDirection.value = 'none';

    if (direction == CardSwiperDirection.right) {
      like(uid);
    } else if (direction == CardSwiperDirection.left) {
      pass(uid);
    } else if (direction == CardSwiperDirection.top) {
      superLike(uid);
    }
  }
}
