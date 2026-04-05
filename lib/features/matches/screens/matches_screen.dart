import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:spark_app/features/home/screens/home_screen.dart';
import 'package:spark_app/features/messages/screens/chat_screen.dart';
import '../controllers/matches_controller.dart';
import '../widgets/match_grid_card.dart';

class MatchesScreen extends StatelessWidget {
  const MatchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Controller'ı başlat (yoksa)
    final controller = Get.put(MatchesController());

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: SafeArea(
        child: Column(
          children: [
            // ÜST BAR
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'matches'.tr,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  Obx(() {
                    if (controller.matches.isEmpty) return const SizedBox();
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8445A),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "${controller.matches.length}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),

            // LİSTE ALANI
            Obx(() {
              if (controller.isLoading.value) {
                return const Expanded(
                  child: Center(child: CircularProgressIndicator(color: Color(0xFFE8445A))),
                );
              }

              if (controller.matches.isEmpty) {
                return _buildEmptyState();
              }

              return Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, // yan yana 2
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.72, // kart oranı
                  ),
                  itemCount: controller.matches.length,
                  itemBuilder: (context, i) {
                    final match = controller.matches[i];
                    return MatchGridCard(
                      match: match,
                      onTap: () => Get.to(
                        () => ChatScreen(
                          chatId: match['chatId'] ?? '',
                          matchedUser: match,
                        ),
                        transition: Transition.rightToLeft,
                      ),
                      onDelete: () => controller.deleteMatch(match['matchId'] ?? ''),
                    );
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('💔', style: TextStyle(fontSize: 72)),
            const SizedBox(height: 16),
            Text(
              'no_matches'.tr,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'no_matches_desc'.tr,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                if (Get.isRegistered<HomeController>()) {
                  Get.find<HomeController>().changePage(0);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE8445A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: const StadiumBorder(),
                elevation: 0,
              ),
              child: Text(
                'start_exploring'.tr,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
