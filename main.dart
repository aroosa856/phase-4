import 'package:flutter/material.dart';
import 'screens/onboarding_screen.dart';
import 'state/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppState.I.init();
  runApp(const ClubSyncApp());
}

class ClubSyncApp extends StatelessWidget {
  const ClubSyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClubSync',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const OnboardingScreen(),
    );
  }
}
