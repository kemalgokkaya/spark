// SPARK: OTP doğrulama ekranı.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:spark_app/core/constants/app_colors.dart';
import 'package:spark_app/features/auth/controllers/auth_controller.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.put(AuthController());
    final controller = Get.put(OtpController(auth));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (Navigator.canPop(context)) {
              Get.back();
            } else {
              Get.offAllNamed('/phone');
            }
          },
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        title: const Text(''),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              const Text(
                'Kodu Gir',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 10),
              Obx(
                () => Text(
                  'Telefon numarana 6 haneli kod gönderdik${auth.phoneNumber.value.isEmpty ? '.' : ': ${auth.phoneNumber.value}'}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.grayText,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (i) {
                  return _OtpBox(
                    controller: controller,
                    index: i,
                  );
                }),
              ),
              const SizedBox(height: 22),
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: auth.isLoading.value
                        ? null
                        : () => auth.verifyOTP(controller.otpCode),
                    child: auth.isLoading.value
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Doğrula'),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: Obx(() {
                  final seconds = controller.secondsLeft.value;
                  final canResend = seconds == 0;
                  return Column(
                    children: [
                      TextButton(
                        onPressed: canResend
                            ? () => controller.resend(context)
                            : null,
                        child: Text(
                          'Kodu tekrar gönder',
                          style: TextStyle(
                            color: canResend
                                ? AppColors.text
                                : AppColors.grayText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        canResend ? 'Yeni kod isteyebilirsin.' : '00:${seconds.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                          color: AppColors.grayText,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  );
                }),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class OtpController extends GetxController {
  OtpController(this._auth);

  final AuthController _auth;
  final List<TextEditingController> textControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> focusNodes = List.generate(6, (_) => FocusNode());

  final RxInt secondsLeft = 60.obs;
  Timer? _timer;
  String? verificationId;
  String? phoneNumber;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null) {
      verificationId = args['verificationId'];
      phoneNumber = args['phoneNumber'];
    }
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    secondsLeft.value = 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      final next = secondsLeft.value - 1;
      secondsLeft.value = next.clamp(0, 60);
      if (secondsLeft.value == 0) t.cancel();
    });
  }

  void onChanged(int index, String value) {
    final v = value.trim();
    if (v.isNotEmpty) {
      textControllers[index].text = v.substring(v.length - 1);
      textControllers[index].selection =
          TextSelection.fromPosition(const TextPosition(offset: 1));

      if (index < 5) {
        focusNodes[index + 1].requestFocus();
      } else {
        focusNodes[index].unfocus();
      }
      return;
    }

    if (index > 0) {
      focusNodes[index - 1].requestFocus();
    }
  }

  void onBackspace(int index) {
    if (textControllers[index].text.isNotEmpty) return;
    if (index > 0) {
      textControllers[index - 1].clear();
      focusNodes[index - 1].requestFocus();
    }
  }

  String get otpCode =>
      textControllers.map((c) => c.text.trim()).join().padRight(6, '');

  void verify(BuildContext context) {
    // Logic moved to AuthController
    _auth.verifyOTP(otpCode);
  }

  void resend(BuildContext context) {
    _startTimer();
    _auth.sendOTP(_auth.phoneNumber.value);
  }

  @override
  void onClose() {
    _timer?.cancel();
    for (final c in textControllers) {
      c.dispose();
    }
    for (final f in focusNodes) {
      f.dispose();
    }
    super.onClose();
  }
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({required this.controller, required this.index});

  final OtpController controller;
  final int index;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 56,
      child: Focus(
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.backspace) {
            controller.onBackspace(index);
          }
          return KeyEventResult.ignored;
        },
        child: TextField(
          controller: controller.textControllers[index],
          focusNode: controller.focusNodes[index],
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(1),
          ],
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.text,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.white,
            counterText: '',
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
            ),
          ),
          onChanged: (v) => controller.onChanged(index, v),
        ),
      ),
    );
  }
}

