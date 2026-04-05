import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:spark_app/core/constants/app_colors.dart';
import '../controllers/chat_controller.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_input.dart';
import '../widgets/typing_indicator.dart';

class ChatScreen extends StatelessWidget {
  final String chatId;
  final Map<String, dynamic> matchedUser;

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.matchedUser,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      ChatController(chatId: chatId, matchedUser: matchedUser),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: _buildAppBar(context, controller),
      body: Column(
        children: [
          _buildMatchedBanner(),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator(color: AppColors.primary));
              }
              return ListView.builder(
                controller: controller.scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                itemCount: controller.messages.length + (controller.isTyping.value ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == controller.messages.length) {
                    return TypingIndicator(profilePhoto: matchedUser['photo']);
                  }
                  return MessageBubble(
                    message: controller.messages[index],
                    profilePhoto: matchedUser['photo'],
                  );
                },
              );
            }),
          ),
          _buildQuickReplies(controller),
          ChatInput(controller: controller),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, ChatController controller) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0.5,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1A1A2E), size: 20),
        onPressed: () => Get.back(),
      ),
      titleSpacing: 0,
      title: Row(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.border,
                backgroundImage: CachedNetworkImageProvider(
                  matchedUser['photo'] ?? 'https://picsum.photos/200',
                ),
              ),
              if (matchedUser['isOnline'] == true)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                matchedUser['name'] ?? '',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                ),
              ),
              Obx(() => Text(
                    controller.isTyping.value
                        ? 'typing'.tr
                        : (matchedUser['isOnline'] == true ? 'online'.tr : 'last_seen_unknown'.tr),
                    style: TextStyle(
                      fontSize: 11,
                      color: controller.isTyping.value ? AppColors.primary : AppColors.grayText,
                      fontWeight: controller.isTyping.value ? FontWeight.bold : FontWeight.normal,
                    ),
                  )),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.person_outline, color: Color(0xFF1A1A2E)),
          onPressed: () {
            // Profil detaylarını göster (varsa ilgili screen'e git)
            Get.snackbar('Yakında', 'Profil detayları özelliği yakında eklenecek.');
          },
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Color(0xFF1A1A2E)),
          onSelected: (value) {
            if (value == 'block') _showBlockDialog(context);
            if (value == 'report') _showReportDialog(context);
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'block',
              child: Row(
                children: [
                  const Icon(Icons.block, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Text('block_user'.tr, style: const TextStyle(color: Colors.red)),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'report',
              child: Row(
                children: [
                  const Icon(Icons.flag_outlined, size: 20),
                  const SizedBox(width: 8),
                  Text('report'.tr),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMatchedBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      color: AppColors.primary.withOpacity(0.06),
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundImage: CachedNetworkImageProvider(
              matchedUser['photo'] ?? 'https://picsum.photos/200',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            matchedUser['name'] ?? '',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A2E),
            ),
          ),
          Text(
            '${matchedUser['age'] ?? ''} • ${matchedUser['city'] ?? 'İstanbul'}',
            style: const TextStyle(fontSize: 12, color: AppColors.grayText),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'matched_badge'.tr,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickReplies(ChatController controller) {
    return GetBuilder<ChatController>(
      id: 'chat_input',
      builder: (ctrl) {
        if (ctrl.textController.text.isNotEmpty || ctrl.messages.length > 5) {
          return const SizedBox.shrink();
        }
        return SizedBox(
          height: 48,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: ctrl.quickReplies.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => ctrl.sendQuickReply(ctrl.quickReplies[index]),
                child: Container(
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primary),
                  ),
                  child: Center(
                    child: Text(
                      ctrl.quickReplies[index],
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showBlockDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('block_user'.tr),
        content: Text('${matchedUser['name']} ${'block_confirm'.tr}'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('cancel'.tr, style: const TextStyle(color: AppColors.grayText)),
          ),
          TextButton(
            onPressed: () {
              Get.back(); // Dialog'u kapat
              Get.back(); // Chat ekranından çık
              Get.snackbar(
                'blocked'.tr,
                '${matchedUser['name']} ${'blocked'.tr}',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.grey[800],
                colorText: Colors.white,
              );
            },
            child: Text('block_user'.tr, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showReportDialog(BuildContext context) {
    final reasons = [
      'reason_fake'.tr,
      'reason_inappropriate'.tr,
      'reason_harassment'.tr,
      'reason_other'.tr,
    ];

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('report'.tr),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: reasons
              .map((reason) => ListTile(
                    title: Text(reason),
                    onTap: () {
                      Get.back();
                      Get.snackbar(
                        'report_received'.tr,
                        'report_desc'.tr,
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: AppColors.primary,
                        colorText: Colors.white,
                      );
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }
}
