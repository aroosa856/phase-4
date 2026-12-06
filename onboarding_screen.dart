import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/primary_button.dart';
import 'main_shell.dart';

/// First-use onboarding (Figure 38 a-c): three frames with progress dots.
/// "Next" moves on, "Skip" leaves at once, the last frame shows "Get Started".
/// The report sends the user to S-01 Welcome; that screen is not built in this
/// app, so we continue to the main app instead.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _Page {
  const _Page(this.image, this.icon, this.title, this.text);
  final String image;
  final IconData icon; // fallback if the image file is missing
  final String title, text;
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  // Page 1 text is from the Figma frame. Titles of pages 2 and 3 are from the
  // report (Table 22); their body texts are placeholders to be confirmed.
  static const _pages = <_Page>[
    _Page('assets/images/welcome_hero.png', Icons.event_available, 'Find events on campus',
        'See what your societies are planning this week.'),
    _Page('assets/images/onboarding_2.png', Icons.payments_outlined, 'Register and pay in a few taps',
        'Pick an event, join with your team and pay in the app.'),
    _Page('assets/images/onboarding_3.png', Icons.qr_code_2, 'Show your pass at the gate',
        'Open My Passes and show your QR code at the entrance.'),
  ];

  final _controller = PageController();
  int _index = 0;

  bool get _last => _index == _pages.length - 1;

  void _finish() {
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const MainShell()));
  }

  void _next() {
    if (_last) {
      _finish();
    } else {
      _controller.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          // Skip (hidden on the last frame but keeps its space)
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: Gap.sm, top: Gap.sm),
              child: Visibility(
                visible: !_last,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: TextButton(
                  onPressed: _finish,
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48), foregroundColor: AppColors.primary),
                  child: const Text('Skip', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _pages.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) {
                final p = _pages[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.lg),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const SizedBox(height: Gap.lg),
                    Center(
                      child: ExcludeSemantics(
                        child: Image.asset(
                          p.image,
                          width: 280,
                          height: 280,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 280,
                            height: 280,
                            color: AppColors.primaryTint,
                            child: Icon(p.icon, size: 96, color: AppColors.primary),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: Gap.xl),
                    Text(p.title, style: t.headlineMedium),
                    const SizedBox(height: Gap.sm),
                    Text(p.text, style: t.bodyMedium),
                  ]),
                );
              },
            ),
          ),
          // progress dots
          Semantics(
            label: 'Step ${_index + 1} of ${_pages.length}',
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < _pages.length; i++)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: Gap.xs),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == _index ? AppColors.primary : AppColors.borderStrong,
                  ),
                ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(Gap.lg),
            child: PrimaryButton(label: _last ? 'Get Started' : 'Next', onPressed: _next),
          ),
        ]),
      ),
    );
  }
}
