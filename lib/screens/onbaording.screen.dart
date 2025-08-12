import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const _kOnboardingKey = 'onboarding_done';

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingKey, true);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pages = const [
      OnboardingStep(
        title: "Bienvenue",
        description: "Découvrez notre application de routing commercial.",
        imageAsset: "assets/images/onboarding1.png",
      ),
      OnboardingStep(
        title: "Planifiez vos visites",
        description: "Organisez vos visites commerciales de manière efficace.",
        imageAsset: "assets/images/onboarding2.png",
      ),
      OnboardingStep(
        title: "Suivez vos performances",
        description: "Analysez vos résultats et progressez au quotidien.",
        imageAsset: "assets/images/onboarding3.png",
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Fond optionnel (dégradé, s’adaptera au thème)
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    theme.colorScheme.surface,
                    theme.colorScheme.surface.withOpacity(0.92),
                  ],
                ),
              ),
            ),
            PageView.builder(
              controller: _pageController,
              itemCount: pages.length,
              onPageChanged: (page) => setState(() => _currentPage = page),
              itemBuilder: (_, i) => pages[i],
            ),
            // Barre d’action
            Positioned(
              left: 16,
              right: 16,
              bottom: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _completeOnboarding,
                    child: const Text("Passer"),
                  ),
                  // Dots
                  Row(
                    children: List.generate(
                      pages.length,
                      (i) => _Dot(
                        active: _currentPage == i,
                        activeColor: theme.colorScheme.primary,
                        inactiveColor: theme.colorScheme.outlineVariant,
                      ),
                    ),
                  ),
                  FilledButton(
                    onPressed: () {
                      if (_currentPage == pages.length - 1) {
                        _completeOnboarding();
                      } else {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOut,
                        );
                      }
                    },
                    child: Text(
                      _currentPage == pages.length - 1
                          ? "Commencer"
                          : "Suivant",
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

class _Dot extends StatelessWidget {
  final bool active;
  final Color activeColor;
  final Color inactiveColor;

  const _Dot({
    required this.active,
    required this.activeColor,
    required this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      margin: const EdgeInsets.symmetric(horizontal: 5),
      height: 10,
      width: active ? 22 : 10,
      decoration: BoxDecoration(
        color: active ? activeColor : inactiveColor,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}

class OnboardingStep extends StatelessWidget {
  final String title;
  final String description;
  final String imageAsset;

  const OnboardingStep({
    super.key,
    required this.title,
    required this.description,
    required this.imageAsset,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Image responsive
          Flexible(
            child: Image.asset(imageAsset, fit: BoxFit.contain),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(
              color: textTheme.bodyLarge?.color?.withOpacity(0.8),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
