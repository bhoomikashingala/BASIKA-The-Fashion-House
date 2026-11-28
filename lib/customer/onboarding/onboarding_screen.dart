
import 'package:flutter/material.dart';

import '../auth/login_screen.dart';
import 'luxuryTexturePainter.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() =>
      _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController =
  PageController(viewportFraction: 0.88);

  int currentPage = 0;

  // ONBOARDING SLIDES
  final List<Map<String, String>> slides = [
    {
      'image': 'assets/images/onboading_01.jpg',
      'title': 'Discover Your Style',
      'description':
      'Explore timeless fashion, elegant outfits, and the latest trends curated for your unique style.',
    },
    {
      'image': 'assets/images/onboading_02.jpg',
      'title': 'Choose Your Favorites',
      'description':
      'Find your perfect look with premium clothing, accessories, and styles you will love.',
    },
    {
      'image': 'assets/images/onboading_03.jpg',
      'title': 'Elevate Your Wardrobe',
      'description':
      'Shop your favorite pieces and enjoy a seamless fashion experience with BASIKA.',
    },
  ];

  // NEXT PAGE
  void nextPage() {
    if (currentPage < slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      finishOnboarding();
    }
  }

  // FINISH ONBOARDING
  void finishOnboarding() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    // BASIKA LUXURY COLORS
    final backgroundColor = isDark
        ? const Color(0xFF080808)
        : const Color(0xFFF6F3EC);

    final goldColor = isDark
        ? const Color(0xFFD3BD96)
        : const Color(0xFFC6A15B);

    final textColor = isDark
        ? Colors.white
        : const Color(0xFF171717);

    // BUTTON COLORS
    final buttonColor = isDark
        ? const Color(0xFFD3BD96)
        : const Color(0xFF3B3028);

    final buttonTextColor = isDark
        ? const Color(0xFF171717)
        : Colors.white;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: LuxuryBackground(
        isDark: isDark,
        child: SafeArea(
          child: Column(
            children: [
              // TOP HEADER - SKIP BUTTON
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                child: Align(
                  alignment: Alignment.topRight,
                  child: TextButton(
                    onPressed: finishOnboarding,
                    child: Text(
                      'Skip',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: goldColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),

              // IMAGE CAROUSEL
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: slides.length,
                  onPageChanged: (index) {
                    setState(() {
                      currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final slide = slides[index];

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // BACKGROUND IMAGE
                            Image.asset(
                              slide['image']!,
                              fit: BoxFit.cover,
                              alignment: Alignment.center,
                              errorBuilder: (
                                  context,
                                  error,
                                  stackTrace,
                                  ) {
                                return Container(
                                  color: isDark
                                      ? const Color(0xFF171717)
                                      : const Color(0xFFE8E0D2),
                                  child: Icon(
                                    Icons.image_outlined,
                                    size: 60,
                                    color: goldColor,
                                  ),
                                );
                              },
                            ),

                            // BOTTOM GRADIENT
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.transparent,
                                    Color(0x55000000),
                                    Color(0xEE000000),
                                  ],
                                  stops: [
                                    0.0,
                                    0.40,
                                    0.65,
                                    1.0,
                                  ],
                                ),
                              ),
                            ),

                            // SLIDE TEXT
                            Positioned(
                              left: 24,
                              right: 24,
                              bottom: 36,
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  // SLIDE NUMBER
                                  Text(
                                    '0${index + 1} / 0${slides.length}',
                                    style: TextStyle(
                                      color: goldColor,
                                      fontSize: 12,
                                      letterSpacing: 2,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),

                                  const SizedBox(height: 16),

                                  // TITLE
                                  Text(
                                    slide['title']!,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w700,
                                      height: 1.2,
                                      letterSpacing: 0.2,
                                    ),
                                  ),

                                  const SizedBox(height: 14),

                                  // DESCRIPTION
                                  Text(
                                    slide['description']!,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 15,
                                      height: 1.6,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              // PAGE INDICATORS
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  slides.length,
                      (index) {
                    final isActive = currentPage == index;

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(
                        horizontal: 4,
                      ),
                      height: 7,
                      width: isActive ? 28 : 7,
                      decoration: BoxDecoration(
                        color: isActive
                            ? goldColor
                            : goldColor.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 28),

              // NEXT / GET STARTED BUTTON
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonColor,
                      foregroundColor: buttonTextColor,
                      elevation: 0,

                      // BUTTON BORDER
                      side: BorderSide(
                        color: goldColor,
                        width: 1.2,
                      ),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          currentPage == slides.length - 1
                              ? 'Get Started'
                              : 'Next',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),

                        const SizedBox(width: 12),

                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 22),
            ],
          ),
        ),
      ),
    );
  }
}
