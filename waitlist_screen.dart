import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/primary_button.dart';

/// S-15 Waitlist: shows the position and lets the user leave the list (dialog).
class WaitlistScreen extends StatelessWidget {
  const WaitlistScreen({super.key, required this.pass});
  final Pass pass;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: appBarFor(context, 'Waitlist'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Gap.md),
          child: Column(children: [
            Expanded(
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const CircleAvatar(radius: 40, backgroundColor: AppColors.primaryTint, child: Icon(Icons.hourglass_top, size: 40, color: AppColors.primary)),
                  const SizedBox(height: Gap.lg),
                  Text('You are on the waitlist', style: t.headlineMedium, textAlign: TextAlign.center),
                  const SizedBox(height: Gap.sm),
                  Text(pass.title, style: t.bodyLarge, textAlign: TextAlign.center),
                  const SizedBox(height: Gap.sm),
                  Text('Your position: #${pass.waitlistPos}', style: t.bodyLarge!.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: Gap.sm),
                  Text('We will alert you if a seat opens.', style: t.bodyMedium, textAlign: TextAlign.center),
                ]),
              ),
            ),
            PrimaryButton(
              label: 'View My Passes',
              onPressed: () {
                backToRoot(context);
                AppState.I.tab.value = 2;
              },
            ),
            const SizedBox(height: 12),
            SecondaryButton(
              label: 'Leave waitlist',
              onPressed: () async {
                final ok = await confirmDialog(context,
                    title: 'Leave the waitlist?', text: 'You will lose your place in the queue.', confirmLabel: 'Leave');
                if (!ok || !context.mounted) return;
                final messenger = ScaffoldMessenger.of(context);
                AppState.I.leaveWaitlist(pass);
                backToRoot(context);
                AppState.I.tab.value = 2;
                messenger.showSnackBar(const SnackBar(content: Text('You left the waitlist.')));
              },
            ),
          ]),
        ),
      ),
    );
  }
}
