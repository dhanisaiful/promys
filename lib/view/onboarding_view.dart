
import 'package:flutter/material.dart';

import '../ads/admob_manager.dart';
import '../custom/custom_colors.dart';
import '../helper/check_user.dart';
import '../helper/user_prefs.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> with CheckUser {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  void _completeOnboarding() async {
    UserPrefs.setStatusOnBoarding(true);
    // Navigate to the main screen
    Navigator.pushReplacementNamed(context, '/home');
  }

  bool _statusUser = false;

  Future<void> _checkSubscriptionStatus() async {
    final isSubscribed = await checkUserSubscription(
      forceRefresh: true,
      onSuccess: () {
        if (mounted) setState(() => _statusUser = true);
      },
      onFailed: () {
        if (mounted) setState(() => _statusUser = false);
      },
    );

    if (mounted) {
      setState(() => _statusUser = isSubscribed);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          // Only set something real here like flags or animations
          _currentPage = 0;
        });
      }
    });
    _checkSubscriptionStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.colorBackground,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: NeverScrollableScrollPhysics(), // Disable swipe
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                  // Refresh native ad only for non-premium users
                },
                children: [
                  const OnboardingFirstPage(
                    imagePath: 'assets/top_bar_logo.png',
                    title: 'Welcome to Promys',
                    description:
                    'Prompt Library that build to boost \nyou as a Content Creator',
                  ),
                  const OnboardingPage(
                    imagePath: 'assets/img1.png',
                    title: 'Create Better \nContent, Faster',
                    description:
                    'Access powerful prompts that help \nyou generate ideas, scripts, and viral \nhooks in seconds.',
                  ),
                  OnboardingLastPage(onComplete: _completeOnboarding),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Right Button
                  if (_currentPage == 0)
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: CustomColors.colorBackgroundButtonOnboard,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(45),
                            ),
                          ),
                          onPressed: () {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.ease,
                            );
                          },
                          child: const Text(
                            "Get Started",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    )
                  else if (_currentPage == 1)
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: CustomColors.colorBackgroundButtonOnboard,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(45),
                            ),
                          ),
                          onPressed: () {
                            _statusUser == true
                                ? _pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.ease,
                            )
                                : AdmobManager().showInterstitialAd(
                              onAdShownOrFailed: () =>
                                  _pageController.nextPage(
                                    duration: const Duration(
                                      milliseconds: 300,
                                    ),
                                    curve: Curves.ease,
                                  ),
                            );
                          },
                          child: const Text(
                            "Next",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    )
                  else if (_currentPage == 2)
                      Expanded(
                        child: SizedBox(
                          height: 56,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: CustomColors.colorBackgroundButtonOnboard,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(45),
                              ),
                            ),
                            onPressed: () {
                              _statusUser == true
                                  ? _completeOnboarding()
                                  : AdmobManager().showInterstitialAd(
                                onAdShownOrFailed: () =>
                                    _completeOnboarding(),
                              );
                            },
                            child: const Text(
                              "Done",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 56),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingFirstPage extends StatelessWidget {
  final String imagePath;
  final String title;
  final String description;

  const OnboardingFirstPage({
    super.key,
    required this.imagePath,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          imagePath,
          width: 150,
          fit: BoxFit.fitWidth,
        ),
        const SizedBox(height: 16),
        Column(
          children: [
            ShaderMask(
              shaderCallback: (bounds) {
                return CustomColors.gradientOnboarding.createShader(bounds);
              },
              child: Text(
                title, style: TextStyle( fontSize: 20, fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(
                color: CustomColors.colorTextWhite,
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ],
    );
  }
}

class OnboardingPage extends StatelessWidget {
  final String imagePath;
  final String title;
  final String description;

  const OnboardingPage({
    super.key,
    required this.imagePath,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 1,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ShaderMask(
                shaderCallback: (bounds) {
                  return CustomColors.gradientOnboarding.createShader(bounds);
                },
                child: Text(
                  title, style: TextStyle( fontSize: 32, fontWeight: FontWeight.w800),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: const TextStyle(
                  color: CustomColors.colorTextWhite,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        Expanded(
          flex: 3,
          child: Image.asset(
            imagePath,
            width: double.infinity,
            fit: BoxFit.fitWidth,
          ),
        ),
      ],
    );
  }
}

class OnboardingLastPage extends StatelessWidget {
  final VoidCallback onComplete;

  const OnboardingLastPage({super.key, required this.onComplete});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 1,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ShaderMask(
                shaderCallback: (bounds) {
                  return CustomColors.gradientOnboarding.createShader(bounds);
                },
                child: const Text(
                  'Never Run Out of \nIdeas', style: TextStyle( fontSize: 32, fontWeight: FontWeight.w800),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 10),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  "Discover ready-to-use prompts \ndesigned to boost your creativity and \ngrow your content effortlessly.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: CustomColors.colorTextWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 3,
          child: Image.asset(
            "assets/img2.png",
            width: double.infinity,
            fit: BoxFit.fitWidth,
          ),
        ),
      ],
    );
  }
}
