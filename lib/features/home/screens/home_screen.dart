// SPARK: 4 sekmeli alt navigasyonu barındıran ana sayfa.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:spark_app/core/constants/app_colors.dart';

import 'discover_screen.dart';
import '../../matches/screens/matches_screen.dart';
import 'messages_screen.dart';
import 'profile_view_screen.dart';

class HomeController extends GetxController {
  final RxInt currentIndex = 0.obs;

  void changePage(int index) {
    currentIndex.value = index;
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());

    final List<Widget> pages = [
      const DiscoverScreen(),
      const MatchesScreen(),
      const MessagesScreen(),
      const ProfileViewScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Obx(() => IndexedStack(
            index: controller.currentIndex.value,
            children: pages,
          )),
      bottomNavigationBar: Obx(
        () => Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: controller.currentIndex.value,
            onTap: controller.changePage,
            backgroundColor: AppColors.white,
            type: BottomNavigationBarType.fixed,
            elevation: 0,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: const Color(0xFF94A3B8),
            showSelectedLabels: true,
            showUnselectedLabels: true,
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: 11,
            ),
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.local_fire_department_outlined),
                activeIcon: const Icon(Icons.local_fire_department_rounded),
                label: 'discover'.tr,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.favorite_border_rounded),
                activeIcon: const Icon(Icons.favorite_rounded),
                label: 'matches'.tr,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.chat_bubble_outline_rounded),
                activeIcon: const Icon(Icons.chat_bubble_rounded),
                label: 'messages'.tr,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person_outline_rounded),
                activeIcon: const Icon(Icons.person_rounded),
                label: 'profile'.tr,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
