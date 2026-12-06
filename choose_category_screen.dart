import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/primary_button.dart';
import 'register_screen.dart';

/// S-08 Choose Category: default (Continue disabled) and selected.
class ChooseCategoryScreen extends StatefulWidget {
  const ChooseCategoryScreen({super.key});
  @override
  State<ChooseCategoryScreen> createState() => _ChooseCategoryScreenState();
}

class _ChooseCategoryScreenState extends State<ChooseCategoryScreen> {
  Category? _selected;

  @override
  Widget build(BuildContext context) {
    final draft = AppState.I.draft!;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: appBarFor(context, 'Choose Category'),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.all(Gap.md), children: [
              for (final c in Category.values) ...[
                SelectCard(
                  title: c.label,
                  subtitle: draft.event.free ? 'Free' : 'Rs ${c.fee}',
                  selected: _selected == c,
                  onTap: () => setState(() => _selected = c),
                ),
                const SizedBox(height: 12),
              ],
              if (!draft.event.free)
                const InfoCard(
                  child: _EarlyBird(),
                ),
              if (_selected == null) ...[
                const SizedBox(height: Gap.lg),
                Text('Choose one option to continue.', style: t.bodyLarge),
              ],
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(Gap.md),
            child: PrimaryButton(
              label: 'Continue',
              onPressed: _selected == null
                  ? null
                  : () {
                      draft.category = _selected;
                      go(context, const RegisterScreen());
                    },
            ),
          ),
        ]),
      ),
    );
  }
}

class _EarlyBird extends StatelessWidget {
  const _EarlyBird();
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Early bird price ends in 2 days', style: t.bodyLarge!.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: Gap.xs),
      Text('Register now to save Rs 50', style: t.bodySmall),
    ]);
  }
}
