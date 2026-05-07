// onboarding_screen.dart
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

import '../../features/auth/login_screen.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/theme/app_theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<_OnboardData> _pages = [
    _OnboardData(
      title: "Shop Smarter, Live Better",
      description:
      "Discover the latest trends and hottest products — all from your phone. Your favorite items, just one tap away!",
      asset: "assets/lottie/shopping.json",
    ),
    _OnboardData(
      title: "Exclusive Deals Just for You",
      description:
      "Get amazing discounts and limited-time offers that help you save more on everything you love.",
      asset: "assets/lottie/offer.json",
    ),
    _OnboardData(
      title: "Fast, Reliable Delivery",
      description:
      "Track your order every step of the way — from checkout to doorstep. We deliver happiness, fast.",
      asset: "assets/lottie/delivery.json",
    ),
  ];

  // Helper function to determine if theme is light
  bool _isLightTheme(AppThemeMode mode) {
    return mode == AppThemeMode.cream ||
        mode == AppThemeMode.marble ||
        mode == AppThemeMode.silver ||
        mode == AppThemeMode.pastel ||
        mode == AppThemeMode.pearl ||
        mode == AppThemeMode.lavender;
  }

  void _nextPage() {
    if (_currentIndex < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOut,
      );
    } else {
      _goToLoginScreen();
    }
  }

  void _goToLoginScreen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    if (mounted) {
      Navigator.of(context).pushReplacement(_createFadeRoute(const LoginScreen()));
    }
  }

  Route _createFadeRoute(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 700),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = themeProvider.currentTheme;
    final size = MediaQuery.of(context).size;
    final isLight = _isLightTheme(themeProvider.currentMode);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: themeProvider.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 🌟 Skip Button - Now themed
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 12, right: 16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: _goToLoginScreen,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: themeProvider.buttonGradient,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.skip_next_rounded,
                            color: isLight ? Colors.black87 : Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "Skip",
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isLight ? Colors.black87 : Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // 🛍 Main Page Content
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _currentIndex = i),
                  itemBuilder: (context, i) {
                    final page = _pages[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Lottie Animation
                          Lottie.asset(
                            page.asset,
                            height: size.height * 0.35,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 40),

                          // 💎 Themed Gradient Title
                          ShaderMask(
                            shaderCallback: (Rect bounds) {
                              return themeProvider.accentGradient.createShader(bounds);
                            },
                            child: Text(
                              page.title,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Description text - themed
                          Text(
                            page.description,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: theme.secondaryText,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 25),

              // 🔘 Dot Indicators - Now themed
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                      (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: _currentIndex == index ? 24 : 8,
                    decoration: BoxDecoration(
                      gradient: _currentIndex == index
                          ? themeProvider.accentGradient
                          : null,
                      color: _currentIndex == index
                          ? null
                          : theme.secondaryText.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // 👉 Next / Get Started Button - Now themed
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 100.0),
                child: InkWell(
                  onTap: _nextPage,
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: themeProvider.buttonGradient,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _currentIndex == _pages.length - 1
                          ? "Get Started"
                          : "Next",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isLight ? Colors.black87 : Colors.white,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardData {
  final String title;
  final String description;
  final String asset;

  _OnboardData({
    required this.title,
    required this.description,
    required this.asset,
  });
}