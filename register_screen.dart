import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/common.dart';
import '../widgets/primary_button.dart';
import 'add_teammates_screen.dart';
import 'payment_screen.dart';
import 'registered_screen.dart';

/// S-09 Register (step 1 of 3).
/// States: default, focused, filled, error (inline, under field), loading ("Saving...").
/// Arrives from S-08 Choose Category (Continue). Next -> S-10 Add Teammates.
/// Back arrow returns to S-08.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Figma gap between "Step 1 of 3: Details" and the first label (~12 dp).
  // 12 is NOT a Gap token, so it is isolated here to be confirmed in Dev Mode.
  static const double _stepGap = 12;

  final _team = TextEditingController();
  final _leader = TextEditingController(text: AppState.I.user.name);
  final _roll = TextEditingController(text: AppState.I.user.roll);
  final _phone = TextEditingController();
  final _notes = TextEditingController();
  final _teamFocus = FocusNode();
  final _phoneFocus = FocusNode();

  String? _teamErr, _rollErr, _phoneErr;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final d = AppState.I.draft!;
    _team.text = d.team;
    _phone.text = d.phone;
    _notes.text = d.notes;
    // Validate a field when the user leaves it (message under the field on blur).
    _teamFocus.addListener(() {
      if (!_teamFocus.hasFocus) setState(() => _teamErr = Validators.teamName(_team.text));
    });
    _phoneFocus.addListener(() {
      if (!_phoneFocus.hasFocus) setState(() => _phoneErr = Validators.phone(_phone.text));
    });
  }

  @override
  void dispose() {
    for (final c in [_team, _leader, _roll, _phone, _notes]) {
      c.dispose();
    }
    _teamFocus.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  bool get _hasError => _teamErr != null || _rollErr != null || _phoneErr != null;

  /// "Saved automatically as a draft" is shown in the default (empty) state only;
  /// it is hidden in the error and filled states, as in Figure 22.
  bool get _showDraftHint =>
      !_hasError && !(_team.text.trim().isNotEmpty && _phone.text.trim().isNotEmpty);

  /// Draft is saved automatically on every change.
  void _saveDraft() {
    final d = AppState.I.draft!;
    d.team = _team.text.trim();
    d.phone = _phone.text.trim();
    d.notes = _notes.text.trim();
  }

  Future<void> _next() async {
    setState(() {
      _teamErr = Validators.teamName(_team.text);
      _rollErr = Validators.roll(_roll.text);
      _phoneErr = Validators.phone(_phone.text);
    });
    if (_teamErr != null) {
      _teamFocus.requestFocus();
      return;
    }
    if (_rollErr != null) return; // read-only field: nothing to focus
    if (_phoneErr != null) {
      _phoneFocus.requestFocus();
      return;
    }
    _saveDraft();
    final d = AppState.I.draft!;

    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 600)); // "saves a draft"
    if (!mounted) return;
    setState(() => _loading = false);

    if (d.category == Category.solo) {
      // Solo has no teammates: skip S-10.
      if (d.event.free) {
        final pass = d.pass ?? AppState.I.registerFromDraft();
        go(context, RegisteredScreen(pass: pass));
      } else {
        go(context, const PaymentScreen());
      }
    } else {
      go(context, const AddTeammatesScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: appBarFor(context, 'Register'),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.all(Gap.md), children: [
              Text('Step 1 of 3: Details', style: t.bodySmall),
              const SizedBox(height: _stepGap),
              AppTextField(
                label: 'Team name',
                controller: _team,
                focusNode: _teamFocus,
                errorText: _teamErr,
                textInputAction: TextInputAction.next,
                onChanged: (v) {
                  _saveDraft();
                  setState(() {
                    if (_teamErr != null && Validators.teamName(v) == null) _teamErr = null;
                  });
                },
              ),
              const SizedBox(height: Gap.md),
              AppTextField(label: 'Leader name (auto-filled)', controller: _leader, readOnly: true),
              const SizedBox(height: Gap.md),
              AppTextField(
                label: 'Roll number (auto-filled)',
                controller: _roll,
                readOnly: true,
                errorText: _rollErr,
              ),
              const SizedBox(height: Gap.md),
              AppTextField(
                label: 'Phone number',
                controller: _phone,
                focusNode: _phoneFocus,
                errorText: _phoneErr,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(11)],
                onChanged: (v) {
                  _saveDraft();
                  setState(() {
                    if (_phoneErr != null && Validators.phone(v) == null) _phoneErr = null;
                  });
                },
              ),
              const SizedBox(height: Gap.md),
              AppTextField(
                label: 'Anything we should know? (optional)',
                controller: _notes,
                maxLines: 1,
                onChanged: (_) => _saveDraft(),
              ),
              if (_showDraftHint) ...[
                const SizedBox(height: Gap.lg),
                Text('Saved automatically as a draft', style: t.bodySmall),
              ],
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(Gap.md),
            child: PrimaryButton(label: 'Next', loading: _loading, loadingLabel: 'Saving...', onPressed: _next),
          ),
        ]),
      ),
    );
  }
}
