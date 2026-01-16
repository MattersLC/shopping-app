import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/carousel_dot.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    
    final List<Map<String, dynamic>> slides = [
      {
        "title": localizations.welcomeTitle,
        "subtitle": localizations.welcomeSubtitle,
        "icon": Icons.sync,
        "secondaryIcons": true,
      },
      {
        "title": localizations.slide2Title,
        "subtitle": localizations.slide2Subtitle,
        "icon": Icons.category_outlined,
        "secondaryIcons": false,
      },
      {
        "title": localizations.slide3Title,
        "subtitle": localizations.slide3Subtitle,
        "icon": Icons.notifications_active_outlined,
        "secondaryIcons": false,
      },
    ];

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: slides.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final slide = slides[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),
                          Expanded(
                            flex: 5,
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: AppColors.actionGreen.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                   Icon(slide["icon"] as IconData, size: 100, color: AppColors.actionGreen.withValues(alpha: 0.8)),
                                   if (slide["secondaryIcons"] == true) ...[
                                     Positioned(
                                       bottom: 60,
                                       right: 60,
                                       child: Icon(Icons.smartphone, size: 60, color: AppColors.softSlate.withValues(alpha: 0.5)),
                                     ),
                                     Positioned(
                                       top: 60,
                                       left: 60,
                                       child: Icon(Icons.smartphone, size: 60, color: AppColors.softSlate.withValues(alpha: 0.5)),
                                     ),
                                   ]
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 40),
                          Text(
                            slide["title"] as String,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.pureWhite,
                              fontSize: 28,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            slide["subtitle"] as String,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppColors.softSlate,
                              height: 1.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    );
                  },
                ),
              ),
              
              // Dots Indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  slides.length,
                  (index) => CarouselDot(isActive: index == _currentPage),
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Bottom Action Area
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  children: [
                    ElevatedButton(
                      onPressed: () {
                         Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen()));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.actionGreen,
                        foregroundColor: Colors.black,
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        localizations.getStarted,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                    const SizedBox(height: 24),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
                      },
                      child: RichText(
                        text: TextSpan(
                          text: "${localizations.alreadyHaveAccount} ",
                          style: const TextStyle(color: AppColors.softSlate, fontSize: 14),
                          children: [
                            TextSpan(
                              text: localizations.login,
                              style: const TextStyle(
                                color: AppColors.actionGreen,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                                decorationColor: AppColors.actionGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}