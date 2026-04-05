// SPARK: Telefon numarası giriş ekranı.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:spark_app/core/constants/app_colors.dart';
import 'package:spark_app/core/routes/app_router.dart';
import 'package:spark_app/features/auth/controllers/auth_controller.dart';

class PhoneInputScreen extends StatelessWidget {
  const PhoneInputScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.put(AuthController());
    final controller = Get.put(PhoneInputController(auth));

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (Navigator.canPop(context)) {
              Get.back();
            } else {
              Get.offAllNamed(AppRouter.onboarding);
            }
          },
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        title: const Text(''),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 18),
              const Text(
                'Telefon Numaranı Gir',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 26),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Text('🇹🇷', style: TextStyle(fontSize: 22)),
                    const SizedBox(width: 10),
                    const Text(
                      '+90',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(width: 1, height: 28, color: AppColors.border),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: controller.phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          hintText: '5XX XXX XX XX',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: auth.isLoading.value
                        ? null
                        : () => auth.sendOTP(controller.phoneController.text.trim()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE8445A),
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                      elevation: 0,
                    ),
                    child: auth.isLoading.value
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Devam Et',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Devam ederek kullanım şartlarını kabul etmiş olursun.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.grayText,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PhoneInputController extends GetxController {
  PhoneInputController(this._auth);

  final AuthController _auth;
  final TextEditingController phoneController = TextEditingController();

  void savePhone() {
    // This is no longer needed as sendOTP handles it, but keeping it for compatibility if needed.
    final raw = phoneController.text.replaceAll(RegExp(r'\s+'), '');
    _auth.phoneNumber.value = '+90$raw';
  }

  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }
}

