import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/glass_container.dart';
import '../../theme/app_theme.dart';
import '../auth/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingData> _pages = [
    OnboardingData(
      title: "HomeSkillFinder",
      subtitle: "Find skilled workers for home services",
      imagePath: "assets/welcome/f0a1d727-a2fb-481e-ab58-4c01e64ea40c.png",
      color: AppTheme.primaryAccent,
    ),
    OnboardingData(
      title: "Book Instantly",
      subtitle: "Schedule services at your convenience with lightning speed",
      icon: Icons.flash_on_rounded,
      color: AppTheme.electricalColor,
    ),
    OnboardingData(
      title: "Trusted & Verified",
      subtitle: "All workers are verified professionals you can trust",
      icon: Icons.verified_rounded,
      color: AppTheme.plumbingColor,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedGradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    return _buildPage(_pages[index], index);
                  },
                ),
              ),
              _buildBottomSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPage(OnboardingData data, int index) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Hero Image/Icon Section
          Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(40),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  data.color.withOpacity(0.1),
                  data.color.withOpacity(0.05),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: data.color.withOpacity(0.2),
                  blurRadius: 30,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            child: data.imagePath != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(40),
                    child: Image.asset(
                      data.imagePath!,
                      fit: BoxFit.contain,
                      width: 200,
                      height: 200,
                    ),
                  )
                : Icon(
                    data.icon,
                    size: 120,
                    color: data.color,
                  ),
          ).animate().scale(
            duration: 200.ms,
            delay: (index * 50).ms,
            curve: Curves.easeOutBack,
          ).then().shimmer(
            duration: 250.ms,
            color: data.color.withOpacity(0.3),
          ),
          
          const SizedBox(height: 60),
          
          // Title
          Text(
            data.title,
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              color: data.color,
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(
            duration: 150.ms,
            delay: (index * 50 + 100).ms,
          ).slideY(begin: 0.5, end: 0, curve: Curves.easeOutQuart),
          
          const SizedBox(height: 24),
          
          // Subtitle
          Text(
            data.subtitle,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppTheme.textSecondary,
              fontSize: 18,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(
            duration: 150.ms,
            delay: (index * 50 + 150).ms,
          ).slideY(begin: 0.3, end: 0, curve: Curves.easeOutQuart),
        ],
      ),
    );
  }

  Widget _buildBottomSection() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        children: [
          SmoothPageIndicator(
            controller: _pageController,
            count: _pages.length,
            effect: ExpandingDotsEffect(
              dotHeight: 12,
              dotWidth: 12,
              expansionFactor: 4,
              spacing: 16,
              activeDotColor: AppTheme.primaryAccent,
              dotColor: AppTheme.primaryAccent.withOpacity(0.3),
            ),
          ).animate().fadeIn(duration: 150.ms, delay: 100.ms).scale(),
          
          const SizedBox(height: 48),
          
          Row(
            children: [
              if (_currentPage > 0)
                Expanded(
                  child: Container(
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: AppTheme.primaryAccent.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(30),
                        onTap: () {
                          _pageController.previousPage(
                            duration: const Duration(milliseconds: 150),
                            curve: Curves.easeOutQuart,
                          );
                        },
                        child: Center(
                          child: Text(
                            'Back',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryAccent,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ).animate().fadeIn(duration: 100.ms).slideX(begin: -0.3, end: 0),
                ),
              if (_currentPage > 0) const SizedBox(width: 20),
              
              Expanded(
                flex: _currentPage == 0 ? 1 : 2,
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: LinearGradient(
                      colors: [AppTheme.gradientStart, AppTheme.gradientEnd],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryAccent.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(30),
                      onTap: () {
                        if (_currentPage == _pages.length - 1) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                          );
                        } else {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 150),
                            curve: Curves.easeOutQuart,
                          );
                        }
                      },
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _currentPage == _pages.length - 1 ? 'Get Started' : 'Next',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ).animate().fadeIn(duration: 100.ms).slideX(begin: 0.3, end: 0),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class OnboardingData {
  final String title;
  final String subtitle;
  final IconData? icon;
  final String? imagePath;
  final Color color;

  OnboardingData({
    required this.title,
    required this.subtitle,
    this.icon,
    this.imagePath,
    required this.color,
  });
}