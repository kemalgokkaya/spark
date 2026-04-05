import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:spark_app/core/constants/app_colors.dart';
import '../../messages/screens/chat_screen.dart';

class NewMatchAvatar extends StatelessWidget {
  final Map<String, dynamic> match;

  const NewMatchAvatar({super.key, required this.match});

  @override
  Widget build(BuildContext context) {
    final bool isNew = match['isNew'] == true;

    return GestureDetector(
      onTap: () => Get.to(
        () => ChatScreen(
          chatId: 'new_${match['matchId']}',
          matchedUser: match,
        ),
        transition: Transition.rightToLeft,
      ),
      child: Container(
        width: 80,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            Stack(
              children: [
                // Profil fotoğrafı
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: isNew
                        ? const LinearGradient(
                            colors: [Color(0xFFE8445A), Color(0xFFFF8C69)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    border: !isNew
                        ? Border.all(color: AppColors.border, width: 2)
                        : null,
                  ),
                  child: CircleAvatar(
                    radius: 34,
                    backgroundColor: AppColors.border,
                    backgroundImage: CachedNetworkImageProvider(
                      match['photo'] ?? 'https://picsum.photos/200',
                    ),
                  ),
                ),
                // Yeni eşleşme ise kırmızı nokta
                if (isNew)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8445A),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              match['name'] ?? '',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A2E),
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              textAlign: TextAlign.center,
            ),
            Text(
              match['matchedAt'] ?? '',
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.grayText,
              ),
              textAlign: TextAlign.center,
            )
          ],
        ),
      ),
    );
  }
}
