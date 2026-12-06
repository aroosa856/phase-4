import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/primary_button.dart';
import 'confirm_payment_screen.dart';

/// S-11 Payment (step 3 of 3): default, selected, error.
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  static const _methods = ['JazzCash', 'Easypaisa', 'Bank Transfer'];
  String? _method;
  bool _error = false;

  void _select(String m) => setState(() {
        _method = m;
        _error = false;
      });

  void _continue() {
    if (_method == null) {
      setState(() => _error = true);
      return;
    }
    final d = AppState.I.draft!;
    d.method = _method;
    final pass = d.pass ?? AppState.I.registerFromDraft();
    go(context, ConfirmPaymentScreen(pass: pass));
  }

  void _split() {
    final d = AppState.I.draft!;
    final size = d.category!.size;
    final each = d.total ~/ size;
    final names = <String>[AppState.I.user.name, ...d.teammates.map((s) => s.name)];
    showModalBottomSheet<void>(
      context: context,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Gap.md),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Split fee with teammates', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: Gap.sm),
            Text('Each member pays Rs $each of Rs ${d.total}.', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: Gap.md),
            for (final n in names)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person_outline),
                title: Text(n),
                trailing: Text('Rs $each'),
              ),
            const SizedBox(height: Gap.sm),
            PrimaryButton(label: 'Done', onPressed: () => Navigator.pop(c)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = AppState.I.draft!;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: appBarFor(context, 'Payment'),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.all(Gap.md), children: [
              Text('Step 3 of 3: Pay', style: t.bodySmall),
              const SizedBox(height: 12),
              InfoCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Total: Rs ${d.total}', style: t.bodyLarge!.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: Gap.xs),
                  Text('${d.category!.label} | ${d.event.title}', style: t.bodySmall),
                ]),
              ),
              const SizedBox(height: 12),
              for (final m in _methods) ...[
                SelectCard(
                  title: m,
                  selected: _method == m,
                  centered: true,
                  accent: AppColors.secondary,
                  onTap: () => _select(m),
                ),
                const SizedBox(height: 12),
              ],
              SelectCard(
                title: 'Pay at Society Desk',
                subtitle: 'Seat held until 20 Nov',
                selected: _method == 'Pay at Society Desk',
                onTap: () => _select('Pay at Society Desk'),
              ),
              if (d.category!.size > 1) ...[
                const SizedBox(height: 12),
                SecondaryButton(label: 'Split fee with teammates', onPressed: _split),
              ],
              if (_error) ...[
                const SizedBox(height: Gap.md),
                const ErrorBanner(text: 'Choose a payment method to continue.'),
              ],
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(Gap.md),
            child: PrimaryButton(label: 'Continue', onPressed: _continue),
          ),
        ]),
      ),
    );
  }
}
