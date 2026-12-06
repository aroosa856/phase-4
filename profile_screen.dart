import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// S-24 Profile (basic) + Demo tools to show error / empty states in the demo video.
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SafeArea(
      bottom: false,
      child: Column(children: [
        const TabHeader(title: 'Profile'),
        Expanded(
          child: ListenableBuilder(
            listenable: AppState.I,
            builder: (c, _) {
              final s = AppState.I;
              return ListView(padding: const EdgeInsets.all(Gap.md), children: [
                InfoCard(
                  child: Row(children: [
                    const CircleAvatar(radius: 28, backgroundColor: AppColors.primaryTint, child: Icon(Icons.person, size: 32, color: AppColors.primary)),
                    const SizedBox(width: Gap.md),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(s.user.name, style: t.titleLarge),
                        Text(s.user.roll, style: t.bodySmall),
                      ]),
                    ),
                  ]),
                ),
                const SizedBox(height: Gap.lg),
                Text('Demo tools', style: t.bodyLarge!.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: Gap.xs),
                Text('Use these in the demo video to show the error and empty states. Screens reload when you switch.', style: t.bodySmall),
                const SizedBox(height: 12),
                InfoCard(
                  child: Column(children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Simulate no internet'),
                      subtitle: const Text('Loading, upload and send fail'),
                      value: s.simulateError,
                      onChanged: (v) => s.setDemo(error: v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Simulate empty data'),
                      subtitle: const Text('No events, passes or alerts'),
                      value: s.simulateEmpty,
                      onChanged: (v) => s.setDemo(empty: v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Simulate large receipt'),
                      subtitle: const Text('Receipt over 5 MB is rejected'),
                      value: s.simulateLargeReceipt,
                      onChanged: (v) => s.setDemo(largeReceipt: v),
                    ),
                  ]),
                ),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}
