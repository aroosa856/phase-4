import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/primary_button.dart';

/// S-13 Registered: default (QR pass), loading, error.
class RegisteredScreen extends StatelessWidget {
  const RegisteredScreen({super.key, required this.pass});
  final Pass pass;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarFor(context, 'Registered'),
      body: SafeArea(
        child: AsyncBody<Pass>(
          load: () => AppState.I.loadPass(pass.id),
          errorText: "Couldn't load your pass.",
          builder: (c, p, reload) => _PassBody(pass: p),
        ),
      ),
    );
  }
}

class _PassBody extends StatelessWidget {
  const _PassBody({required this.pass});
  final Pass pass;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final code = 'CLUBSYNC-${pass.id.toUpperCase()}';
    return Column(children: [
      Expanded(
        child: ListView(padding: const EdgeInsets.all(Gap.md), children: [
          const SizedBox(height: Gap.sm),
          const Center(child: CircleAvatar(radius: 36, backgroundColor: AppColors.successBg, child: Icon(Icons.check_circle, size: 48, color: AppColors.success))),
          const SizedBox(height: Gap.md),
          Text('You are in!', style: t.headlineMedium, textAlign: TextAlign.center),
          const SizedBox(height: Gap.md),
          Center(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
              child: Semantics(label: 'QR code for gate check-in, pass code $code', child: QrImageView(data: code, size: 200)),
            ),
          ),
          const SizedBox(height: Gap.md),
          Text(pass.team, style: t.bodyLarge!.copyWith(fontWeight: FontWeight.w700), textAlign: TextAlign.center),
          const SizedBox(height: Gap.xs),
          Text('${pass.title} | ${pass.date} | ${pass.venue}', style: t.bodySmall, textAlign: TextAlign.center),
          const SizedBox(height: Gap.xs),
          Text('Pass code: $code', style: t.bodySmall, textAlign: TextAlign.center),
          const SizedBox(height: Gap.xs),
          Text('Works offline. Show it at the gate.', style: t.bodySmall, textAlign: TextAlign.center),
          const SizedBox(height: Gap.md),
          Row(children: [
            Expanded(child: SecondaryButton(label: 'Add to Calendar', onPressed: () => toast(context, '${pass.title} added to your calendar.'))),
            const SizedBox(width: 12),
            Expanded(
              child: SecondaryButton(
                label: 'Share',
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: code));
                  if (context.mounted) toast(context, 'Pass code copied. Paste it to share.');
                },
              ),
            ),
          ]),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.all(Gap.md),
        child: PrimaryButton(
          label: 'View My Passes',
          onPressed: () {
            backToRoot(context);
            AppState.I.tab.value = 2;
          },
        ),
      ),
    ]);
  }
}
