import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChatController extends GetxController {
  final String chatId;
  final Map<String, dynamic> matchedUser;

  ChatController({
    required this.chatId,
    required this.matchedUser,
  });

  RxList<Map<String, dynamic>> messages = <Map<String, dynamic>>[].obs;
  RxBool isTyping = false.obs;
  RxBool isLoading = false.obs;
  final TextEditingController textController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  StreamSubscription? _messagesSub;
  final String currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';
  final List<String> quickReplies = [
    '😊 Merhaba!',
    '☕ Kahve içelim mi?',
    '📍 Neredesin?',
    '🎵 Müzik dinliyor musun?',
    '😄 Nasıl geçiyor günün?',
  ];

  @override
  void onInit() {
    super.onInit();
    _listenMessages();
    textController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    update(['chat_input']);
  }

  void _listenMessages() {
    isLoading.value = true;
    _messagesSub = FirebaseFirestore.instance
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .listen((snap) {
      isLoading.value = false;
      messages.value = snap.docs.map((d) {
        final data = d.data();
        return {
          'id': d.id,
          'senderUid': data['senderUid'],
          'text': data['text'],
          'time': _formatTime((data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now()),
          'isMe': data['senderUid'] == currentUid,
          'status': data['status'] ?? 'delivered',
        };
      }).toList();

      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    }, onError: (err) {
      debugPrint('Mesaj dinleme hatası: $err');
      isLoading.value = false;
    });
  }

  Future<void> sendMessage() async {
    final text = textController.text.trim();
    if (text.isEmpty) return;
    textController.clear();

    try {
      await FirebaseFirestore.instance
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .add({
        'senderUid': currentUid,
        'text': text,
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'delivered',
      });

      // Son mesajı güncelle
      await _updateLastMessage(text);
    } catch (e) {
       Get.snackbar('Hata', 'Mesaj gönderilemedi');
    }
  }

  Future<void> _updateLastMessage(String text) async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('matches')
          .where('chatId', isEqualTo: chatId)
          .get();

      for (var doc in snap.docs) {
        await doc.reference.update({
          'lastMessage': text,
          'lastMessageTime': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      debugPrint('Son mesaj güncelleme hatası: $e');
    }
  }

  void sendQuickReply(String text) {
    textController.text = text;
    sendMessage();
  }

  void _scrollToBottom() {
    if (scrollController.hasClients) {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent + 100,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  void onClose() {
    _messagesSub?.cancel();
    textController.removeListener(_onTextChanged);
    textController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}
