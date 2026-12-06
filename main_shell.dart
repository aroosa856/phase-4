import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../widgets/app_bottom_nav.dart';
import 'home_screen.dart';
import 'passes_screen.dart';
import 'profile_screen.dart';
import 'venues_screen.dart';

/// Holds the four tabs: Home (S-04), Events = Book a Venue (S-16), My Passes (S-14), Profile (S-24).
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppState.I;
    return ListenableBuilder(
      listenable: Listenable.merge([s, s.tab]),
      builder: (context, _) {
        final i = s.tab.value;
        return Scaffold(
          body: IndexedStack(index: i, children: [
            KeyedSubtree(key: ValueKey('home-${s.demoVersion}'), child: const HomeTab()),
            KeyedSubtree(key: ValueKey('venues-${s.demoVersion}'), child: const VenuesTab()),
            KeyedSubtree(key: ValueKey('passes-${s.demoVersion}-${s.passVersion}'), child: const PassesTab()),
            const ProfileTab(),
          ]),
          bottomNavigationBar: AppBottomNav(index: i, onSelect: (v) => s.tab.value = v),
        );
      },
    );
  }
}
