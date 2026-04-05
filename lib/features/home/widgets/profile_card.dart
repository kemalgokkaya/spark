import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ProfileCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final VoidCallback onInfoTap;
  final double swiperPercent; // -1.0 to 1.0

  const ProfileCard({
    super.key,
    required this.user,
    required this.onInfoTap,
    this.swiperPercent = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    // Swipe progress overlay opacity
    final likeOpacity = swiperPercent > 0 ? swiperPercent.clamp(0.0, 1.0) : 0.0;
    final passOpacity = swiperPercent < 0 ? (-swiperPercent).clamp(0.0, 1.0) : 0.0;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          // Arka plan rengine karışan çift kademeli yumuşak Anti-Gravity gölgesi.
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 30,
            spreadRadius: 0,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 60,
            spreadRadius: 10,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // === HERO PHOTO ===
            _buildPhoto(),

            // === VIGNETTE GRADIENT (top and bottom blend) ===
            Container(decoration: const BoxDecoration(color: Colors.black12)),

            // === SWIPE OVERLAYS ===
            _buildSwipeIndicators(likeOpacity, passOpacity),

            // === BOTTOM INFO OVERLAY (Frosted Glass) ===
            _buildFrostedGlassOverlay(context),

            // === TAP TO EXPAND OVERLAY ===
            _buildTapToExpand(context),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoto() {
    final photos = user['photos'] as List? ?? [];
    final name = user['name'] ?? 'İsimsiz';

    return Positioned.fill(
      child: CachedNetworkImage(
        imageUrl: photos.isNotEmpty ? photos[0].toString() : '',
        fit: BoxFit.cover,
        placeholder: (_, __) => const _ShimmerPlaceholder(),
        errorWidget: (_, __, ___) => Container(
          color: const Color(0xFFE8E8E8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person, size: 80, color: Color(0xFFAAAAAA)),
              const SizedBox(height: 8),
              Text(
                name.toString(),
                style: const TextStyle(
                  color: Color(0xFFAAAAAA),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwipeIndicators(double likeOpacity, double passOpacity) {
    return Positioned.fill(
      child: RepaintBoundary(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (likeOpacity > 0.05)
              Opacity(
                opacity: likeOpacity,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFF00D4B8), width: 4),
                  ),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Transform.rotate(
                        angle: -0.3,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFF00D4B8), width: 3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            '❤️ BEĞEN',
                            style: TextStyle(
                              color: Color(0xFF00D4B8),
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (passOpacity > 0.05)
              Opacity(
                opacity: passOpacity,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFFF4458), width: 4),
                  ),
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Transform.rotate(
                        angle: 0.3,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFFF4458), width: 3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            '✕ GEÇ',
                            style: TextStyle(
                              color: Color(0xFFFF4458),
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFrostedGlassOverlay(BuildContext context) {
    final name = user['name'] ?? 'İsimsiz';
    final age = user['age'] ?? 25;
    final city = user['city'] ?? 'Belirtilmedi';
    final isOnline = user['isOnline'] ?? false;

    // Uzaklık mockup olarak oluşturuluyor, gerekirse controller/model'den alınır.
    final int distance = 5;

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: RepaintBoundary(
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.85),
                    Colors.white.withValues(alpha: 0.0),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // İsim, Yaş ve Badge
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '$name, $age',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1A1A2E),
                            fontFamily: 'Outfit',
                            letterSpacing: -0.3,
                            height: 1.1,
                          ),
                        ),
                      ),
                      _PulseStatusBadge(isOnline: isOnline),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Konum
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 13,
                        color: const Color(0xFF1A1A2E).withValues(alpha: 0.5),
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          '$city • ${distance}km uzakta',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF1A1A2E).withValues(alpha: 0.55),
                            letterSpacing: 1.0,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Micro Glassmorphism Chips
                  _buildVibeChips(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVibeChips() {
    final interests = (user['interests'] as List? ?? []).take(3).toList();

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: interests.map((interest) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.4),
                  width: 1,
                ),
              ),
              child: Text(
                interest.toString(),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1A1A2E),
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTapToExpand(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      height: MediaQuery.of(context).size.height * 0.25,
      child: GestureDetector(
        onTap: onInfoTap,
        behavior: HitTestBehavior.translucent,
        child: Container(color: Colors.transparent),
      ),
    );
  }
}

// ═══════════════════════════════════════════
// PULSE STATUS BADGE
// ═══════════════════════════════════════════
class _PulseStatusBadge extends StatefulWidget {
  final bool isOnline;

  const _PulseStatusBadge({required this.isOnline});

  @override
  State<_PulseStatusBadge> createState() => _PulseStatusBadgeState();
}

class _PulseStatusBadgeState extends State<_PulseStatusBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool online = widget.isOnline;
    final color = online ? Colors.green : Colors.blue;
    final text = online ? 'Çevrimiçi' : 'Onaylı';

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _pulseAnim,
        builder: (context, child) {
          return Opacity(
            opacity: _pulseAnim.value,
            child: child,
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: color.withValues(alpha: 0.4),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                text,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color == Colors.green ? Colors.green[700] : Colors.blue[700],
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════
// SHIMMER PLACEHOLDER
// ═══════════════════════════════════════════
class _ShimmerPlaceholder extends StatefulWidget {
  const _ShimmerPlaceholder();

  @override
  State<_ShimmerPlaceholder> createState() => _ShimmerPlaceholderState();
}

class _ShimmerPlaceholderState extends State<_ShimmerPlaceholder>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [
                Colors.grey[300]!,
                Colors.grey[100]!,
                Colors.grey[300]!,
              ],
              stops: const [0.0, 0.5, 1.0],
              begin: Alignment(-1.0 + 2.0 * _controller.value, -0.3),
              end: Alignment(1.0 + 2.0 * _controller.value, 0.3),
            ),
          ),
        );
      },
    );
  }
}
