import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'confirm_payment_screen.dart';
import 'registered_screen.dart';
import 'waitlist_screen.dart';

/// S-14 My Passes: default, empty, loading, error.
class PassesTab extends StatefulWidget {
  const PassesTab({super.key});
  @override
  State<PassesTab> createState() => _PassesTabState();
}

class _PassesTabState extends State<PassesTab> {
  String? _filter; // Confirmed / Pending / Waitlist, or null = all

  bool _matches(Pass p) {
    switch (_filter) {
      case 'Confirmed':
        return p.status == 'confirmed';
      case 'Pending':
        return p.status == 'pending' || p.status == 'verifying';
      case 'Waitlist':
        return p.status == 'waitlist';
      default:
        return true;
    }
  }

  void _open(Pass p) {
    if (p.status == 'confirmed') {
      go(context, RegisteredScreen(pass: p));
    } else if (p.status == 'waitlist') {
      go(context, WaitlistScreen(pass: p));
    } else {
      go(context, ConfirmPaymentScreen(pass: p));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(children: [
        const TabHeader(title: 'My Passes'),
        Expanded(
          child: AsyncBody<List<Pass>>(
            load: AppState.I.loadPasses,
            errorText: "Couldn't load your passes.",
            isEmpty: (l) => l.isEmpty,
            empty: const _NoPasses(),
            builder: (c, passes, reload) {
              final shown = passes.where(_matches).toList();
              return ListView(padding: const EdgeInsets.all(Gap.md), children: [
                Row(children: [
                  for (final f in const ['Confirmed', 'Pending', 'Waitlist']) ...[
                    Expanded(
                      child: _FilterChip(
                        label: f,
                        selected: _filter == f,
                        onTap: () => setState(() => _filter = _filter == f ? null : f),
                      ),
                    ),
                    if (f != 'Waitlist') const SizedBox(width: 8),
                  ],
                ]),
                const SizedBox(height: Gap.md),
                if (shown.isEmpty)
                  const Padding(padding: EdgeInsets.only(top: Gap.xl), child: _NoPasses())
                else
                  for (final p in shown) ...[
                    _PassCard(pass: p, onTap: () => _open(p)),
                    const SizedBox(height: Gap.md),
                  ],
              ]);
            },
          ),
        ),
      ]),
    );
  }
}

class _NoPasses extends StatelessWidget {
  const _NoPasses();
  @override
  Widget build(BuildContext context) => const StateMessage(
        icon: Icons.confirmation_number_outlined,
        image: 'assets/images/no_passes.png',
        title: 'No passes yet',
        text: 'Register for an event and your pass will appear here.',
      );
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$label filter',
      child: Material(
        color: selected ? AppColors.primaryTint : AppColors.surface,
        shape: StadiumBorder(side: BorderSide(color: selected ? AppColors.primary : AppColors.borderStrong, width: selected ? 2 : 1)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: 40,
            child: Center(
              child: Text(label,
                  style: TextStyle(fontSize: 14, fontWeight: selected ? FontWeight.w700 : FontWeight.w500, color: selected ? AppColors.primaryDark : AppColors.text)),
            ),
          ),
        ),
      ),
    );
  }
}

class _PassCard extends StatelessWidget {
  const _PassCard({required this.pass, required this.onTap});
  final Pass pass;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    IconData icon;
    Color color;
    String text;
    switch (pass.status) {
      case 'confirmed':
        icon = Icons.check_circle;
        color = AppColors.success;
        text = 'Confirmed | Tap to show QR';
        break;
      case 'verifying':
        icon = Icons.schedule;
        color = AppColors.textMuted;
        text = 'Pending | Verification in progress';
        break;
      case 'waitlist':
        icon = Icons.hourglass_top;
        color = AppColors.textMuted;
        text = 'Waitlist #${pass.waitlistPos}';
        break;
      default:
        icon = Icons.schedule;
        color = AppColors.textMuted;
        text = 'Payment pending | Upload proof';
    }
    final showImage = pass.status != 'waitlist';
    return Semantics(
      button: true,
      label: '${pass.title}, $text',
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (showImage) ArtBanner(art: pass.art, height: 112),
            Padding(
              padding: const EdgeInsets.all(Gap.md),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(pass.title, style: t.titleLarge!.copyWith(fontSize: 18)),
                const SizedBox(height: 8),
                Row(children: [
                  SocietyAvatar(code: pass.societyCode),
                  const SizedBox(width: 12),
                  Expanded(child: StatusLine(icon: icon, color: color, text: text)),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
