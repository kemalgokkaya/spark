import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:spark_app/core/constants/app_colors.dart';

class ProfileViewController extends GetxController {
  final Rx<Map<String, dynamic>> user = Rx<Map<String, dynamic>>({});
  final RxBool isLoading = false.obs;
  final RxBool isEditing = false.obs;

  // Text controllers
  final nameController = TextEditingController();
  final bioController = TextEditingController();

  // Stats
  final RxInt likeCount = 0.obs;
  final RxInt matchCount = 0.obs;

  // Selections
  final RxString selectedIntent = ''.obs;
  final RxList<String> selectedInterests = <String>[].obs;
  
  // Prompts (Hinge-style)
  final RxList<Map<String, String>> prompts = <Map<String, String>>[
    {'question': 'My Sunday vibe is...', 'answer': 'Brewing coffee and reading a sci-fi novel.'},
    {'question': 'First date idea...', 'answer': 'A walk in the park with some ice cream.'},
  ].obs;

  // Computed: Profile Strength (0.0 to 1.0)
  double get profileStrength {
    int totalFields = 5; // Name, Bio, Intent, Interests (min 3), Photos (min 1)
    int filledFields = 0;

    if (user.value['name']?.isNotEmpty ?? false) filledFields++;
    if (user.value['bio']?.isNotEmpty ?? false) filledFields++;
    if (user.value['intent']?.isNotEmpty ?? false) filledFields++;
    if (((user.value['interests'] as List?)?.length ?? 0) >= 3) filledFields++;
    if ((user.value['photos'] as List?)?.isNotEmpty ?? false) filledFields++;

    return filledFields / totalFields;
  }

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      isLoading.value = true;
      final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
      if (uid.isEmpty) return;

      final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();

      if (doc.exists) {
        final data = doc.data()!;
        user.value = {...data, 'uid': uid};
        
        // Sync controllers
        nameController.text = data['name'] ?? '';
        bioController.text = data['bio'] ?? '';
        
        // Sync reactive vars
        selectedIntent.value = data['intent'] ?? '';
        selectedInterests.assignAll(List<String>.from(data['interests'] ?? []));
        
        // Stats
        likeCount.value = data['likeCount'] ?? 0;
        matchCount.value = data['matchCount'] ?? 0;
        
        // Prompts
        if (data['prompts'] != null) {
          prompts.assignAll(List<Map<String, String>>.from(
            (data['prompts'] as List).map((e) => Map<String, String>.from(e))
          ));
        }
      }
    } catch (e) {
      debugPrint('Profil yükleme hatası: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveProfile() async {
    try {
      isLoading.value = true;
      final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
      if (uid.isEmpty) return;

      final updatedData = {
        'name': nameController.text.trim(),
        'bio': bioController.text.trim(),
        'intent': selectedIntent.value,
        'interests': selectedInterests.toList(),
        'lastActive': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance.collection('users').doc(uid).update(updatedData);
      
      user.value = {...user.value, ...updatedData};
      isEditing.value = false;
      
      // Feedback
      Get.snackbar(
        '✓ Başarılı',
        'Profilin güncellendi',
        backgroundColor: AppColors.primary,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar('Hata', 'Kaydedilemedi');
    } finally {
      isLoading.value = false;
    }
  }

  void cancelEditing() {
    nameController.text = user.value['name'] ?? '';
    bioController.text = user.value['bio'] ?? '';
    selectedIntent.value = user.value['intent'] ?? '';
    selectedInterests.assignAll(List<String>.from(user.value['interests'] ?? []));
    isEditing.value = false;
  }

  @override
  void onClose() {
    nameController.dispose();
    bioController.dispose();
    super.onClose();
  }
}
