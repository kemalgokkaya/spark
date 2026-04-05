import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

final List<OnboardingPage> pages = [
  OnboardingPage(
    lottieAsset: 'assets/lottie/heart.json',
    fallbackEmoji: '💜',
    title: 'Gerçek Bağlantılar',
    subtitle: 'Sahte profil yok.\nSadece gerçek insanlar, gerçek anlar.',
    gradientColors: [
      const Color(0xFFFFE4E8),
      const Color(0xFFFFF0F3),
    ],
    accentColor: const Color(0xFFE8445A),
  ),
  OnboardingPage(
    lottieAsset: 'assets/lottie/star.json',
    fallbackEmoji: '⭐',
    title: 'Akıllı Eşleşme',
    subtitle: 'Ortak ilgi alanlarına göre\nseni doğru kişiyle buluşturuyoruz.',
    gradientColors: [
      const Color(0xFFE8F4FF),
      const Color(0xFFF0F8FF),
    ],
    accentColor: const Color(0xFF4A90D9),
  ),
  OnboardingPage(
    lottieAsset: 'assets/lottie/lock.json',
    fallbackEmoji: '🔓',
    title: 'Güvenli Ortam',
    subtitle: 'Sadece eşleştiğin kişilerden\nmesaj al. Her zaman güvende hisset.',
    gradientColors: [
      const Color(0xFFE8FFF4),
      const Color(0xFFF0FFF8),
    ],
    accentColor: const Color(0xFF00C48C),
  ),
];

class OnboardingPage {
  final String lottieAsset;
  final String fallbackEmoji;
  final String title;
  final String subtitle;
  final List<Color> gradientColors;
  final Color accentColor;

  OnboardingPage({
    required this.lottieAsset,
    required this.fallbackEmoji,
    required this.title,
    required this.subtitle,
    required this.gradientColors,
    required this.accentColor,
  });
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(
      begin: 0.95,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      Get.offAllNamed('/phone');
    }
  }

  void _skip() {
    Get.offAllNamed('/phone');
  }

  Widget _buildBackgroundShapes() {
    final color = pages[_currentPage].accentColor;
    return Stack(
      children: [
        Positioned(
          top: -60,
          left: -60,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.08),
            ),
          ),
        ),
        Positioned(
          bottom: -80,
          right: -40,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.06),
            ),
          ),
        ),
        Positioned(
          top: 200,
          right: 20,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.1),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'SPARK',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xFFE8445A),
              letterSpacing: -0.5,
            ),
          ),
          if (_currentPage < pages.length - 1)
            GestureDetector(
              onTap: _skip,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Geç',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            )
          else
            const SizedBox(width: 60),
        ],
      ),
    );
  }

  Widget _buildLottieOrFallback(OnboardingPage page) {
    try {
      return Lottie.asset(
        page.lottieAsset,
        width: 140,
        height: 140,
        fit: BoxFit.contain,
        repeat: true,
        errorBuilder: (context, error, stackTrace) {
          return Text(
            page.fallbackEmoji,
            style: const TextStyle(fontSize: 80),
          );
        },
      );
    } catch (e) {
      return Text(
        page.fallbackEmoji,
        style: const TextStyle(fontSize: 80),
      );
    }
  }

  Widget _buildAnimation(OnboardingPage page) {
    return ScaleTransition(
      scale: _pulseAnimation,
      child: Container(
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          color: page.accentColor.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: _buildLottieOrFallback(page),
        ),
      ),
    );
  }

  Widget _buildPage(OnboardingPage page) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildAnimation(page),
          const SizedBox(height: 48),
          Text(
            page.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1A2E),
              letterSpacing: -0.5,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            page.subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF1A1A2E).withValues(alpha: 0.6),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        pages.length,
        (i) {
          final isActive = i == _currentPage;
          final color = pages[_currentPage].accentColor;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: isActive ? 28 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: isActive ? color : color.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(4),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottom() {
    final isLast = _currentPage == pages.length - 1;
    final accentColor = pages[_currentPage].accentColor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      child: Column(
        children: [
          _buildPaginationDots(),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              child: ElevatedButton(
                onPressed: _nextPage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isLast ? const Color(0xFFE8445A) : accentColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: const StadiumBorder(),
                  shadowColor: (isLast ? const Color(0xFFE8445A) : accentColor).withValues(alpha: 0.3),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isLast ? 'Başla 🚀' : 'Sonraki',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                    if (!isLast) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, size: 20),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (!isLast)
            TextButton(
              onPressed: _skip,
              child: Text(
                'Zaten hesabım var',
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: pages[_currentPage].gradientColors,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              _buildBackgroundShapes(),
              Column(
                children: [
                  _buildTopBar(),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      onPageChanged: (i) {
                        setState(() {
                          _currentPage = i;
                        });
                      },
                      itemCount: pages.length,
                      itemBuilder: (_, i) => _buildPage(pages[i]),
                    ),
                  ),
                  _buildBottom(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
