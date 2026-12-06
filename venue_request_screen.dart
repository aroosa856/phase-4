import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/common.dart';
import '../widgets/primary_button.dart';
import 'alerts_screen.dart';

/// S-18 Venue Request: default, error, loading, success.
class VenueRequestScreen extends StatefulWidget {
  const VenueRequestScreen({super.key, required this.venue, required this.slot});
  final Venue venue;
  final Slot slot;
  @override
  State<VenueRequestScreen> createState() => _VenueRequestScreenState();
}

class _VenueRequestScreenState extends State<VenueRequestScreen> {
  final _name = TextEditingController();
  final _society = TextEditingController();
  final _audience = TextEditingController();
  final _advisor = TextEditingController();
  final Set<String> _equipment = {};

  String? _nameErr, _societyErr, _audienceErr, _advisorErr, _sendErr;
  bool _loading = false;
  bool _sent = false;
  String? _alertId;

  @override
  void dispose() {
    for (final c in [_name, _society, _audience, _advisor]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _nameErr = Validators.notEmpty(_name.text, 'Enter the event name.');
      _societyErr = Validators.notEmpty(_society.text, 'Enter your society name.');
      _audienceErr = Validators.audience(_audience.text, widget.venue.seats);
      _advisorErr = Validators.notEmpty(_advisor.text, "Enter your faculty advisor's name.");
      _sendErr = null;
    });
    if (_nameErr != null || _societyErr != null || _audienceErr != null || _advisorErr != null) return;

    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    if (AppState.I.simulateError) {
      setState(() {
        _loading = false;
        _sendErr = "Couldn't send the request. Check your connection and try again.";
      });
      return;
    }
    _alertId = AppState.I.requestSlot(widget.venue, widget.slot, _society.text.trim(), _name.text.trim());
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _loading = false;
      _sent = true;
    });
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: const Text('Request sent'),
      action: SnackBarAction(label: 'Undo', onPressed: () => _undo(messenger)),
    ));
  }

  void _undo(ScaffoldMessengerState messenger) {
    if (_alertId != null) AppState.I.undoRequest(widget.slot, _alertId!);
    _alertId = null;
    if (mounted) setState(() => _sent = false);
    messenger.showSnackBar(const SnackBar(content: Text('Request undone. The slot is free again.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarFor(context, 'Venue Request'),
      body: SafeArea(child: _sent ? _buildSuccess(context) : _buildForm(context)),
    );
  }

  Widget _buildSuccess(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(Gap.md),
      child: Column(children: [
        Expanded(
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              ExcludeSemantics(
                child: Image.asset(
                  'assets/images/request_sent.png',
                  height: 140,
                  errorBuilder: (_, __, ___) => const CircleAvatar(radius: 40, backgroundColor: AppColors.successBg, child: Icon(Icons.check, size: 48, color: AppColors.success)),
                ),
              ),
              const SizedBox(height: Gap.lg),
              Text('Request sent', style: t.headlineMedium, textAlign: TextAlign.center),
              const SizedBox(height: Gap.sm),
              Text("Approval usually takes 1 day. We'll alert you.", style: t.bodyMedium, textAlign: TextAlign.center),
              const SizedBox(height: Gap.sm),
              Text('${widget.venue.name} | ${widget.slot.time}', style: t.bodySmall, textAlign: TextAlign.center),
            ]),
          ),
        ),
        PrimaryButton(
          label: 'Back to Venues',
          onPressed: () {
            backToRoot(context);
            AppState.I.tab.value = 1;
          },
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          label: 'See Alerts',
          onPressed: () {
            final nav = Navigator.of(context);
            nav.popUntil((r) => r.isFirst);
            AppState.I.tab.value = 0;
            nav.push(MaterialPageRoute<void>(builder: (_) => const AlertsScreen()));
          },
        ),
      ]),
    );
  }

  Widget _buildForm(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(children: [
      Expanded(
        child: ListView(padding: const EdgeInsets.all(Gap.md), children: [
          InfoBanner(text: '${widget.venue.name} | ${widget.slot.time} | 22 Nov 2026', icon: Icons.event_available),
          const SizedBox(height: Gap.md),
          AppTextField(
            label: 'Event name',
            controller: _name,
            errorText: _nameErr,
            onChanged: (_) => setState(() => _nameErr = null),
          ),
          const SizedBox(height: Gap.md),
          AppTextField(
            label: 'Society',
            controller: _society,
            errorText: _societyErr,
            onChanged: (_) => setState(() => _societyErr = null),
          ),
          const SizedBox(height: Gap.md),
          AppTextField(
            label: 'Expected audience',
            controller: _audience,
            errorText: _audienceErr,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(5)],
            onChanged: (_) => setState(() => _audienceErr = null),
          ),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final e in const ['Mic', 'Projector', 'Chairs', 'Stage'])
              _EquipChip(
                label: e,
                selected: _equipment.contains(e),
                onTap: () => setState(() {
                  if (!_equipment.add(e)) _equipment.remove(e);
                }),
              ),
          ]),
          const SizedBox(height: Gap.md),
          AppTextField(
            label: 'Faculty advisor',
            controller: _advisor,
            errorText: _advisorErr,
            onChanged: (_) => setState(() => _advisorErr = null),
          ),
          const SizedBox(height: 12),
          Text('Clash check passed. Approval usually takes 1 day.', style: t.bodySmall),
          if (_sendErr != null) ...[
            const SizedBox(height: Gap.md),
            ErrorBanner(text: _sendErr!),
          ],
        ]),
      ),
      Padding(
        padding: const EdgeInsets.all(Gap.md),
        child: PrimaryButton(label: 'Send Request', loading: _loading, loadingLabel: 'Sending...', onPressed: _send),
      ),
    ]);
  }
}

class _EquipChip extends StatelessWidget {
  const _EquipChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? AppColors.primaryTint : AppColors.surface,
        shape: StadiumBorder(side: BorderSide(color: selected ? AppColors.primary : AppColors.borderStrong, width: selected ? 2 : 1)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (selected) ...[const Icon(Icons.check, size: 16, color: AppColors.primaryDark), const SizedBox(width: 4)],
                Text(label, style: TextStyle(fontSize: 14, fontWeight: selected ? FontWeight.w700 : FontWeight.w500, color: selected ? AppColors.primaryDark : AppColors.text)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
