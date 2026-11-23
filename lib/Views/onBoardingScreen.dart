
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vpn_app/Constant.dart';
import 'package:vpn_app/Views/SplashScreen.dart';
import 'package:vpn_app/Views/CustomWidget/SimpleButton.dart';
import 'package:vpn_app/Models/SplashScreenContent.dart';

class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({super.key});

  @override
  State<OnBoardingScreen> createState() =>
      _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
  final PageController _pageController = PageController();

  int _currentIndex = 0;
  bool _isFinishing = false;

  // Finish onboarding and navigate to the splash screen.
  Future<void> _finishOnboarding() async {
    if (_isFinishing) return;

    setState(() {
      _isFinishing = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('newUser', true);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const Splashscreen(),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isFinishing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not finish onboarding: $e'),
        ),
      );
    }
  }

  // Move to the next page or finish onboarding.
  Future<void> _handleNext() async {
    if (_isFinishing) return;

    if (_currentIndex < contents.length - 1) {
      await _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      await _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primarycolor,
      body: SafeArea(
        child: Column(
          children: [
            // Onboarding pages
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: contents.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final item = contents[index];

                  return Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Center(
                            child: SvgPicture.asset(
                              item.image,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Title
                        Text(
                          item.title,
                          style: boldStyle,
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 12),

                        // Description
                        Text(
                          item.description,
                          style: mediumStyle,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Page indicator dots
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  contents.length,
                      (index) {
                    final selected = index == _currentIndex;

                    return AnimatedContainer(
                      duration:
                      const Duration(milliseconds: 250),
                      width: selected ? 22 : 10,
                      height: 10,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 6,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white
                            : Colors.white38,
                        borderRadius:
                        BorderRadius.circular(20),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Next / Get Started button
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
              ),
              child: IgnorePointer(
                ignoring: _isFinishing,
                child: Opacity(
                  opacity: _isFinishing ? 0.6 : 1,
                  child: SimpleButton(
                    text: _currentIndex == contents.length - 1
                        ? 'Get Started'
                        : 'Next',
                    onTap: _handleNext,
                  ),
                ),
              ),
            ),

            // Skip button
            TextButton(
              onPressed: _isFinishing
                  ? null
                  : _finishOnboarding,
              child: Text(
                'Skip',
                style: boldStyle.copyWith(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}
