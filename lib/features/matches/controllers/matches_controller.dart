import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MatchesController extends GetxController {
  final RxList<Map<String, dynamic>> matches = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadMatches();
  }

  Future<void> loadMatches() async {
    try {
      isLoading.value = true;
      
      final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
      if (uid.isEmpty) return;

      // Eşleşmeleri çek
      final matchesSnap = await FirebaseFirestore.instance
          .collection('matches')
          .where('uids', arrayContains: uid)
          .get();

      List<Map<String, dynamic>> matchList = [];

      for (var match in matchesSnap.docs) {
        final data = match.data();
        final otherUid = data['user1Uid'] == uid ? data['user2Uid'] : data['user1Uid'];

        // Karşı kullanıcı bilgisini çek
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(otherUid)
            .get();

        if (userDoc.exists) {
          final userData = userDoc.data()!;
          matchList.add({
            'matchId': match.id,
            'chatId': data['chatId'],
            'uid': otherUid,
            'name': userData['name'],
            'age': _calcAge(userData['birthDate']),
            'city': userData['city'] ?? 'İstanbul',
            'intent': userData['intent'],
            'photo': (userData['photos'] as List?)?.first ?? '',
            'matchedAt': _formatDate(data['matchedAt']),
            'isOnline': false, // Şimdilik basitleştirilmiş
            'unreadCount': 0,
            'lastMessage': data['lastMessage'] ?? '',
          });
        }
      }

      matches.value = matchList;
    } catch (e) {
      debugPrint('Eşleşme yükleme hatası: $e');
      Get.snackbar(
        'Hata',
        'Eşleşmeler yüklenemedi',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  int _calcAge(dynamic birthDate) {
    if (birthDate == null) return 0;
    final DateTime birth;
    if (birthDate is Timestamp) {
      birth = birthDate.toDate();
    } else if (birthDate is DateTime) {
      birth = birthDate;
    } else {
      return 0;
    }
    
    final now = DateTime.now();
    int age = now.year - birth.year;
    if (now.month < birth.month || (now.month == birth.month && now.day < birth.day)) age--;
    return age;
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return '';
    final date = (timestamp as Timestamp).toDate();
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inHours < 24) return '${diff.inHours} saat önce';
    if (diff.inDays == 1) return 'Dün';
    if (diff.inDays < 7) return '${diff.inDays} gün önce';
    return '${date.day}.${date.month}.${date.year}';
  }

  // Eşleşmeyi sil
  void deleteMatch(String matchId) async {
    try {
      await FirebaseFirestore.instance.collection('matches').doc(matchId).delete();
      matches.removeWhere((m) => m['matchId'] == matchId);
      Get.snackbar('Başarılı', 'Eşleşme silindi');
    } catch (e) {
      Get.snackbar('Hata', 'Silme işlemi başarısız');
    }
  }
}
