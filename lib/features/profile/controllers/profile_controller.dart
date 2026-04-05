// Removed dart:io as it is no longer used
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
// Removed firebase_storage as it is no longer used
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class ProfileController extends GetxController {
  final PageController pageController = PageController();
  final RxInt currentStep = 0.obs; // 0..3
  final RxBool isLoading = false.obs;

  // Step 1 - Basic Info
  late TextEditingController nameController;
  late TextEditingController bioController;
  final Rx<DateTime?> birthDate = Rx<DateTime?>(null);
  final RxString birthDateError = ''.obs;
  final RxString gender = ''.obs; // 'erkek', 'kadin', 'none'

  // Step 2 - Intent
  final RxString intent = ''.obs; // 'ciddi', 'arkadaslik', 'eglence'

  // Step 3 - Interests
  final RxList<String> selectedInterests = <String>[].obs;

  // Step 4 - Photos
  final RxList<XFile> selectedPhotos = <XFile>[].obs;
  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    nameController = TextEditingController();
    bioController = TextEditingController();
  }

  void setStep(int index) {
//...
    currentStep.value = index;
    pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  bool get isLastStep => currentStep.value == 3;

  bool get canGoNext {
    switch (currentStep.value) {
      case 0:
        return _validateStep1(showErrors: false);
      case 1:
        return intent.value.isNotEmpty;
      case 2:
        return selectedInterests.length >= 3;
      case 3:
        return true; // Fotoğraf yükleme atlanabilir
      default:
        return false;
    }
  }

  Future<void> addPhoto() async {
    if (selectedPhotos.length < 6) {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        selectedPhotos.add(image);
      }
    }
  }

  void removePhoto(int index) {
    if (index >= 0 && index < selectedPhotos.length) {
      selectedPhotos.removeAt(index);
    }
  }

  bool _validateStep1({required bool showErrors}) {
    final nameValid = nameController.text.trim().isNotEmpty;
    final date = birthDate.value;

    String error = '';
    if (date == null) {
      error = 'Doğum tarihini seçmelisin';
    } else {
      final today = DateTime.now();
      final age = today.year - date.year -
          ((today.month < date.month ||
                  (today.month == date.month && today.day < date.day))
              ? 1
              : 0);
      if (age < 18) {
        error = '18 yaşından büyük olmalısın';
      }
    }

    if (showErrors) {
      birthDateError.value = error;
    }

    return nameValid && error.isEmpty && gender.value.isNotEmpty;
  }

  Future<void> selectBirthDate(BuildContext context) async {
    final now = DateTime.now();
    final earliest = DateTime(now.year - 80, now.month, now.day);
    final latest = DateTime(now.year - 18, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: latest,
      firstDate: earliest,
      lastDate: latest,
      helpText: 'Doğum tarihini seç',
      cancelText: 'İptal',
      confirmText: 'Tamam',
    );

    if (picked != null) {
      birthDate.value = picked;
      birthDateError.value = '';
    }
  }

  void toggleInterest(String tag) {
    if (selectedInterests.contains(tag)) {
      selectedInterests.remove(tag);
    } else {
      selectedInterests.add(tag);
    }
  }

  void nextStep(BuildContext context) {
    if (currentStep.value == 0 && !_validateStep1(showErrors: true)) {
      return;
    }
    if (!canGoNext) return;

    if (isLastStep) {
      saveProfileToFirestore();
    } else {
      setStep(currentStep.value + 1);
    }
  }

  void previousStep() {
    if (currentStep.value > 0) {
      setStep(currentStep.value - 1);
    }
  }

  Future<void> saveProfileToFirestore() async {
    try {
      isLoading.value = true;
      
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        Get.snackbar('Hata', 'Oturum açılmış bir kullanıcı bulunamadı');
        return;
      }

      // Fotoğrafları Storage'a yükle (Storage şu an devre dışı)
      List<String> photoUrls = [];
      /*
      for (int i = 0; i < selectedPhotos.length; i++) {
        final url = await _uploadPhoto(selectedPhotos[i], uid, i);
        photoUrls.add(url);
      }
      */

      // Firestore'a kaydet
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid': uid,
        'name': nameController.text.trim(),
        'birthDate': birthDate.value != null ? Timestamp.fromDate(birthDate.value!) : null,
        'gender': gender.value,
        'intent': intent.value,
        'interests': selectedInterests.toList(),
        'photos': photoUrls,
        'bio': bioController.text.trim(),
        'city': 'İstanbul', // konum sonra eklenecek
        'premium': false,
        'createdAt': FieldValue.serverTimestamp(),
        'lastActive': FieldValue.serverTimestamp(),
      });

      Get.offAllNamed('/premium-onboarding');
    } catch (e) {
      debugPrint('Profil kaydetme hatası: $e');
      Get.snackbar(
        'Hata',
        'Profil kaydedilemedi, tekrar dene',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    pageController.dispose();
    nameController.dispose();
    bioController.dispose();
    super.onClose();
  }
}

