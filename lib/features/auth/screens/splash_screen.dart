// SPARK: Splash ekranı.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:spark_app/core/constants/app_colors.dart';
import 'package:spark_app/core/routes/app_router.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SplashController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.startIfNeeded(context);
    });

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Center(
          child: AnimatedBuilder(
            animation: controller.logoAnimation,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, controller.logoAnimation.value),
                child: child,
              );
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  'SPARK',
                  style: TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Bir kıvılcım yeter.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.grayText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SplashController extends GetxController
    with GetSingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> logoAnimation;
  bool _started = false;
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    logoAnimation = Tween<double>(begin: -90, end: 0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
  }

  void startIfNeeded(BuildContext context) {
    if (_started) return;
    _started = true;

    _animController.forward();
    _timer = Timer(const Duration(seconds: 2), () {
      Get.offAllNamed(AppRouter.onboarding);
    });
  }

  @override
  void onClose() {
    _timer?.cancel();
    _animController.dispose();
    super.onClose();
  }
}

