import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:chopchain/features/auth/presentation/screens/onboarding_screen.dart';

class OnboardingSlidesScreen extends StatefulWidget {
  final VoidCallback? onCompleted;

  const OnboardingSlidesScreen({super.key, this.onCompleted});

  @override
  State<OnboardingSlidesScreen> createState() => _OnboardingSlidesScreenState();
}

class _OnboardingSlidesScreenState extends State<OnboardingSlidesScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _agreedToTerms = false;

  final List<Map<String, dynamic>> _slides = [
    {
      'title': 'Wholesale Made Easy',
      'desc':
          'Chop Bar owners can browse and procure fresh wholesale farm produce at optimal prices directly from suppliers.',
      'icon': Icons.restaurant_menu,
      'color': const Color(0xFF3182CE),
    },
    {
      'title': 'Fulfill Orders Swiftly',
      'desc':
          'Suppliers can easily manage warehouse inventory batches, adjust real-time pricing, and track incoming business demands.',
      'icon': Icons.inventory_2,
      'color': const Color(0xFF3182CE),
    },
    {
      'title': 'Seamless Logistics',
      'desc':
          'Verified logistics drivers accept transit runs and verify handshakes upon cargo drop-off with safe financial tracking.',
      'icon': Icons.local_shipping,
      'color': const Color(0xFF3182CE),
    },
  ];

  void _navigateToRegister() {
    if (widget.onCompleted != null) {
      widget.onCompleted!();
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const OnboardingScreen()),
    );
  }

  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Terms and Conditions',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1A365D),
          ),
        ),
        content: const SingleChildScrollView(
          child: Text(
            'Welcome to ChopChain. By checking this box, you agree to comply with our localized B2B supply chain ledger terms, procurement clearing settlement cycles, and default peer-to-peer escrow conditions governing regional agribusiness distribution networks.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _navigateToRegister,
            child: Text(
              'Skip',
              style: TextStyle(
                color: const Color(0xFF64748B),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemCount: _slides.length,
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                        side: BorderSide(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              slide['icon'] as IconData,
                              size: 80,
                              color: slide['color'] as Color,
                            ),
                            const SizedBox(height: 40),
                            Text(
                              slide['title'] as String,
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF1A365D),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              slide['desc'] as String,
                              textAlign: TextAlign.start,
                              style: TextStyle(
                                fontSize: 15,
                                color: const Color(0xFF64748B),
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _slides.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: _currentPage == index ? 24 : 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? const Color(0xFF1A365D)
                        : const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                children: [
                  if (_currentPage == _slides.length - 1)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Row(
                        children: [
                          Checkbox(
                            value: _agreedToTerms,
                            activeColor: const Color(0xFF1A365D),
                            onChanged: (val) =>
                                setState(() => _agreedToTerms = val ?? false),
                          ),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  color: const Color(0xFF64748B),
                                  fontSize: 13,
                                ),
                                children: [
                                  const TextSpan(text: 'I accept the '),
                                  TextSpan(
                                    text: 'Terms and Conditions',
                                    style: const TextStyle(
                                      color: Color(
                                        0xFF3182CE,
                                      ), // High-visibility blue link
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = _showTermsDialog,
                                  ),
                                  const TextSpan(text: ' of ChopChain.'),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed:
                          (_currentPage == _slides.length - 1 &&
                              !_agreedToTerms)
                          ? null
                          : (_currentPage == _slides.length - 1
                                ? _navigateToRegister
                                : () => _pageController.nextPage(
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                  )),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A365D),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        _currentPage == _slides.length - 1
                            ? 'Get Started'
                            : 'Continue',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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
