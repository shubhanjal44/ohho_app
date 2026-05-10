import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../widgets/buttons/ohho_buttons.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late PageController _pageController;
  int _currentPage = 0;

  final List<OnboardingPage> pages = [
    OnboardingPage(
      title: 'Welcome to Ohho',
      description:
          'Experience premium food delivery with futuristic technology',
      icon: Icons.restaurant_menu,
      backgroundColor: AppColors.primaryBlack,
      accentColor: AppColors.neonOrange,
    ),
    OnboardingPage(
      title: 'Fast Delivery',
      description: 'Get your favorite food in minutes with real-time tracking',
      icon: Icons.delivery_dining,
      backgroundColor: AppColors.primaryBlack,
      accentColor: AppColors.neonPink,
    ),
    OnboardingPage(
      title: 'Exclusive Deals',
      description: 'Enjoy loyalty rewards and special discounts every day',
      icon: Icons.local_offer,
      backgroundColor: AppColors.primaryBlack,
      accentColor: AppColors.electricYellow,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      body: Stack(
        children: [
          // PageView
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: pages.length,
            itemBuilder: (context, index) {
              return _buildPage(pages[index]);
            },
          ),
          // Bottom navigation
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primaryBlack.withValues(alpha: 0),
                    AppColors.primaryBlack,
                  ],
                ),
              ),
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Column(
                children: [
                  // Dots indicator
                  SmoothPageIndicator(
                    controller: _pageController,
                    count: pages.length,
                    effect: ExpandingDotsEffect(
                      dotColor: AppColors.darkGrey,
                      activeDotColor: AppColors.neonOrange,
                      dotHeight: 8,
                      dotWidth: 8,
                      spacing: 8,
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Buttons
                  if (_currentPage == pages.length - 1)
                    OhhoButton(
                      label: AppStrings.next.toUpperCase(),
                      onPressed: () {
                        Navigator.of(context).pushReplacementNamed('/login');
                      },
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: OhhoOutlineButton(
                            label: AppStrings.skip.toUpperCase(),
                            onPressed: () {
                              Navigator.of(
                                context,
                              ).pushReplacementNamed('/login');
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: OhhoButton(
                            label: AppStrings.next.toUpperCase(),
                            onPressed: () {
                              _pageController.nextPage(
                                duration: AppDurations.normal,
                                curve: Curves.easeInOut,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(OnboardingPage page) {
    return Stack(
      children: [
        // Background
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                page.backgroundColor,
                page.backgroundColor.withValues(alpha: 0.8),
              ],
            ),
          ),
        ),
        // Animated blobs
        Positioned(
          top: -100,
          right: -100,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: page.accentColor.withValues(alpha: 0.1),
            ),
          ),
        ),
        Positioned(
          bottom: -50,
          left: -50,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: page.accentColor.withValues(alpha: 0.08),
            ),
          ),
        ),
        // Content
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            // Icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    page.accentColor.withValues(alpha: 0.3),
                    page.accentColor.withValues(alpha: 0.1),
                  ],
                ),
                border: Border.all(
                  color: page.accentColor.withValues(alpha: 0.5),
                  width: 2,
                ),
              ),
              child: Icon(page.icon, size: 60, color: page.accentColor),
            ),
            const SizedBox(height: 48),
            // Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Text(
                page.title,
                textAlign: TextAlign.center,
                style: AppTextStyles.displayMedium.copyWith(
                  color: page.accentColor,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Description
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Text(
                page.description,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyLarge.copyWith(
                  color: AppColors.mediumGrey,
                ),
              ),
            ),
            const Spacer(),
          ],
        ),
      ],
    );
  }
}

class OnboardingPage {
  final String title;
  final String description;
  final IconData icon;
  final Color backgroundColor;
  final Color accentColor;

  OnboardingPage({
    required this.title,
    required this.description,
    required this.icon,
    required this.backgroundColor,
    required this.accentColor,
  });
}
