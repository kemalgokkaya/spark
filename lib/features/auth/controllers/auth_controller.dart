import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  RxBool isLoading = false.obs;
  RxString verificationId = ''.obs;
  RxString phoneNumber = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _checkAuthState();
  }

  void _checkAuthState() {
    _auth.authStateChanges().listen((User? user) {
      if (user != null) {
        // Kullanıcı giriş yapmış, profil kontrolü
        _checkUserProfile(user.uid);
      }
    });
  }

  Future<void> _checkUserProfile(String uid) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      
      if (doc.exists) {
        // Profil var, ana sayfaya git
        Get.offAllNamed('/home');
      } else {
        // Profil yok, oluşturmaya git
        Get.offAllNamed('/create-profile');
      }
    } catch (e) {
      debugPrint('Profil kontrol hatası: $e');
      Get.offAllNamed('/create-profile');
    }
  }

  // Telefon numarasına kod gönder
  Future<void> sendOTP(String phone) async {
    try {
      isLoading.value = true;
      phoneNumber.value = phone;

      // GELİŞTİRME MODU: SMS göndermeyi atla, direkt ana sayfaya git
      await Future.delayed(const Duration(milliseconds: 800));
      Get.offAllNamed('/home');
      
      /* İleride tekrar aktif edilecek Firebase Auth kodları:
      await _auth.verifyPhoneNumber(
        phoneNumber: '+90$phone',
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _auth.signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          isLoading.value = false;
          Get.snackbar('Hata', 'Kod gönderilemedi: ${e.message}', backgroundColor: Colors.red, colorText: Colors.white);
        },
        codeSent: (String verId, int? resendToken) {
          isLoading.value = false;
          verificationId.value = verId;
          Get.toNamed('/otp', arguments: {'verificationId': verId, 'phoneNumber': phoneNumber.value});
        },
        codeAutoRetrievalTimeout: (String verId) {
          verificationId.value = verId;
        },
      );
      */
    } catch (e) {
      Get.snackbar(
        'Hata',
        'Bir sorun oluştu, tekrar dene',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // OTP doğrula
  Future<void> verifyOTP(String otp) async {
    try {
      isLoading.value = true;

      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId.value,
        smsCode: otp,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      
      if (userCredential.user != null) {
        await _checkUserProfile(userCredential.user!.uid);
      }

    } on FirebaseAuthException catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Hata',
        e.code == 'invalid-verification-code'
            ? 'Hatalı kod, tekrar dene'
            : 'Doğrulama başarısız: ${e.message}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Hata',
        'Bir sorun oluştu',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Çıkış yap
  Future<void> signOut() async {
    await _auth.signOut();
    Get.offAllNamed('/onboarding'); // or whatever your login entry is
  }

  // Mevcut kullanıcı uid
  String get currentUid => _auth.currentUser?.uid ?? '';
}
