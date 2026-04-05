import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:spark_app/core/constants/app_colors.dart';
import '../../messages/screens/chat_screen.dart';

class MatchCard extends StatelessWidget {
  final Map<String, dynamic> conversation;
  final VoidCallback onDelete;

  const MatchCard({
    super.key,
    required this.conversation,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(conversation['matchId'].toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        return await Get.dialog<bool>(
          AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text('delete_match_title'.tr),
            content: Text(
              '${conversation['name']} ${'delete_match_confirm'.tr}',
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                child: Text('cancel'.tr, style: const TextStyle(color: AppColors.grayText)),
              ),
              TextButton(
                onPressed: () => Get.back(result: true),
                child: Text('delete'.tr, style: const TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => onDelete(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 1),
        color: Colors.white,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Stack(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.border,
                backgroundImage: CachedNetworkImageProvider(
                  conversation['photo'] ?? 'https://picsum.photos/200',
                ),
              ),
              if (conversation['isOnline'] == true)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
            ],
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                conversation['name'] ?? '',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                ),
              ),
              Text(
                conversation['lastMessageTime'] ?? '',
                style: const TextStyle(fontSize: 12, color: AppColors.grayText),
              ),
            ],
          ),
          subtitle: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  conversation['lastMessage'] ?? '',
                  style: const TextStyle(fontSize: 13, color: AppColors.grayText),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              if ((conversation['unreadCount'] ?? 0) > 0)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8445A),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    "${conversation['unreadCount']}",
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          onTap: () => Get.to(
            () => ChatScreen(
              chatId: conversation['chatId'] ?? 'mock_chat_id',
              matchedUser: conversation,
            ),
            transition: Transition.rightToLeft,
          ),
        ),
      ),
    );
  }
}
