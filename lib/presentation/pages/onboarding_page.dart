import 'package:flutter/material.dart';
import '../widgets/primary_button.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingContent> _contents = [
    OnboardingContent(
      title: "Privacy by Default, With Zero\nAds or Hidden Tracking",
      description: "No ads. No trackers. No third-party analytics.",
      image: "assets/images/cover.png",
    ),
    OnboardingContent(
      title: "Insights That Help You Spend\nBetter Without Complexity",
      description: "See category-wise spending, recent activity.",
      image: "assets/images/cover.png",
    ),
    OnboardingContent(
      title: "Local-First Tracking That\nStays Fully On Your Device",
      description: "Your finances stay on your phone.",
      image: "assets/images/cover.png",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: _contents.length,
            itemBuilder: (context, index) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    _contents[index].image,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.8),
                          Colors.black,
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: List.generate(
                            _contents.length,
                                (i) => Expanded(
                                  child: Container(
                                                                margin: const EdgeInsets.only(right: 8),
                                                                height: 4,
                                                                decoration: BoxDecoration(
                                  color: i == _currentPage
                                      ? Colors.white
                                      : Colors.grey.withValues(alpha: 0.3),
                                  borderRadius: BorderRadius.circular(2),
                                                                ),
                                                              ),
                                ),
                          ),
                        ),
                        SizedBox(height: 40,),
                        Text(
                          _contents[index].title,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          _contents[index].description,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 36),


                        Row(
                          children: [
                            if (_currentPage > 0)
                              Padding(
                                padding: const EdgeInsets.only(right: 16),
                                child: IconButton(
                                  onPressed: () {
                                    _pageController.previousPage(
                                      duration: const Duration(milliseconds: 300),
                                      curve: Curves.easeInOut,
                                    );
                                  },
                                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.all(16),
                                    shape: const CircleBorder(),
                                    side: const BorderSide(color: Colors.white),
                                  ),
                                ),
                              ),

                            Expanded(
                              child: PrimaryButton(
                                onPressed: () {
                                  if (_currentPage < _contents.length - 1) {
                                    _pageController.nextPage(
                                      duration: const Duration(milliseconds: 300),
                                      curve: Curves.easeInOut,
                                    );
                                  } else {
                                    Navigator.pushReplacementNamed(context, '/login');
                                  }
                                },
                                text: _currentPage == _contents.length - 1
                                    ? "Get Started"
                                    : "Next",
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          Positioned(
            top: 44,
            right: 16,
            child: _currentPage < _contents.length - 1
                ? TextButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                    child: const Text("SKIP", style: TextStyle(color: Colors.white)),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class OnboardingContent {
  final String title;
  final String description;
  final String image;

  OnboardingContent({
    required this.title,
    required this.description,
    required this.image,
  });
}
