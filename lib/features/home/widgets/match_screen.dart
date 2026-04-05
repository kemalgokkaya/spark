// SPARK: Eşleşme ekranı efekti.

import 'dart:async';
import 'dart:math';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:spark_app/core/constants/app_colors.dart';

class MatchScreen extends StatefulWidget {
  final Map<String, dynamic> matchedUser;

  const MatchScreen({super.key, required this.matchedUser});

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnim;
  Timer? _timer;

  // Konfeti parçacıkları
  final List<_ConfettiPiece> _confetti = [];
  final _random = Random();

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();

    _scaleAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.elasticOut,
    );

    // Konfeti parçacıkları oluştur
    for (int i = 0; i < 20; i++) {
      _confetti.add(_ConfettiPiece(
        left: _random.nextDouble(),
        top: _random.nextDouble() * 0.6,
        size: _random.nextDouble() * 10 + 6,
        color: [
          Colors.white,
          Colors.yellow,
          Colors.pinkAccent,
          Colors.lightBlueAccent,
          Colors.orangeAccent,
        ][_random.nextInt(5)],
      ));
    }

    // 5 saniye sonra otomatik dön
    _timer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        Get.back();
      }
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final matchedName = widget.matchedUser['name'] ?? 'Harika Biri';
    final matchedPhotos =
        widget.matchedUser['photos'] as List<dynamic>? ?? [];
    final matchedPhotoUrl =
        matchedPhotos.isNotEmpty ? matchedPhotos.first.toString() : '';

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Stack(
          children: [
            // Konfeti
            ..._confetti.map((piece) => Positioned(
                  left: piece.left * MediaQuery.of(context).size.width,
                  top: piece.top * MediaQuery.of(context).size.height,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: Duration(
                      milliseconds: 800 + _random.nextInt(600),
                    ),
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: (1 - value).clamp(0.3, 1.0),
                        child: Transform.translate(
                          offset: Offset(0, value * 100),
                          child: child,
                        ),
                      );
                    },
                    child: Container(
                      width: piece.size,
                      height: piece.size,
                      decoration: BoxDecoration(
                        color: piece.color.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(piece.size / 4),
                      ),
                    ),
                  ),
                )),

            // Ana içerik
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Çift fotoğraf
                  ScaleTransition(
                    scale: _scaleAnim,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Current user fotoğrafı placeholder
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            color: Colors.white24,
                          ),
                          child: const ClipOval(
                            child: Icon(
                              Icons.person,
                              color: Colors.white70,
                              size: 40,
                            ),
                          ),
                        ),
                        // Kalp ikonu ortada
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          child: const Icon(
                            Icons.favorite,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                        // Eşleşen kullanıcı fotoğrafı
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: ClipOval(
                            child: matchedPhotoUrl.isNotEmpty
                                ? CachedNetworkImage(
                                    imageUrl: matchedPhotoUrl,
                                    fit: BoxFit.cover,
                                    placeholder: (c1, u1) => Container(
                                      color: Colors.white24,
                                      child: const Icon(
                                        Icons.person,
                                        color: Colors.white70,
                                        size: 40,
                                      ),
                                    ),
                                    errorWidget: (c2, u2, e2) => Container(
                                      color: Colors.white24,
                                      child: const Icon(
                                        Icons.person,
                                        color: Colors.white70,
                                        size: 40,
                                      ),
                                    ),
                                  )
                                : Container(
                                    color: Colors.white24,
                                    child: const Icon(
                                      Icons.person,
                                      color: Colors.white70,
                                      size: 40,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Eşleştiniz! 🎉',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '$matchedName ile eşleştin',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 60),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28),
                              ),
                            ),
                            onPressed: () {
                              _timer?.cancel();
                              Get.back();
                              // Ana sayfada mesajlar tabına geçilebilir.
                            },
                            child: const Text(
                              'Mesaj Gönder',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(
                                color: Colors.white,
                                width: 2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28),
                              ),
                            ),
                            onPressed: () {
                              _timer?.cancel();
                              Get.back();
                            },
                            child: const Text(
                              'Keşfetmeye Devam Et',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfettiPiece {
  final double left;
  final double top;
  final double size;
  final Color color;

  _ConfettiPiece({
    required this.left,
    required this.top,
    required this.size,
    required this.color,
  });
}
