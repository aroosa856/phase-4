import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/app_text_field.dart';
import '../widgets/common.dart';
import '../widgets/primary_button.dart';
import 'alerts_screen.dart';

/// S-12 Confirm Payment: default, loading, submitted, error, too large.
class ConfirmPaymentScreen extends StatefulWidget {
  const ConfirmPaymentScreen({super.key, required this.pass});
  final Pass pass;
  @override
  State<ConfirmPaymentScreen> createState() => _ConfirmPaymentScreenState();
}

class _ConfirmPaymentScreenState extends State<ConfirmPaymentScreen> {
  final _txn = TextEditingController();
  final _txnFocus = FocusNode();
  bool _receipt = false;
  bool _loading = false;
  late bool _submitted;
  String? _receiptError;
  String? _txnError;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _submitted = widget.pass.status == 'verifying';
    _txnFocus.addListener(() {
      if (!_txnFocus.hasFocus) setState(() => _txnError = _txnMessage(_txn.text));
    });
  }

  @override
  void dispose() {
    _txn.dispose();
    _txnFocus.dispose();
    super.dispose();
  }

  String? _txnMessage(String v) => v.trim().isEmpty ? 'Enter the Transaction ID from your receipt.' : null;

  bool get _canSubmit => _receipt && _txn.text.trim().isNotEmpty;

  Future<void> _pickReceipt() async {
    final source = await showModalBottomSheet<String>(
      context: context,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: const Icon(Icons.photo_camera_outlined), title: const Text('Take Photo'), onTap: () => Navigator.pop(c, 'camera')),
          ListTile(leading: const Icon(Icons.photo_library_outlined), title: const Text('Choose from Gallery'), onTap: () => Navigator.pop(c, 'gallery')),
        ]),
      ),
    );
    if (source == null || !mounted) return;
    await Future.delayed(const Duration(milliseconds: 500)); // pretend to upload
    if (!mounted) return;
    setState(() {
      if (AppState.I.simulateLargeReceipt) {
        _receipt = false;
        _receiptError = 'Receipt is too large. Upload a photo under 5 MB.';
      } else if (AppState.I.simulateError) {
        _receipt = false;
        _receiptError = 'Upload failed. Check your connection and try again.';
      } else {
        _receipt = true;
        _receiptError = null;
      }
    });
  }

  Future<void> _submit() async {
    final ok = await confirmDialog(context,
        title: 'Submit payment proof?',
        text: 'You cannot change the proof after you send it.',
        confirmLabel: 'Submit');
    if (!ok || !mounted) return;
    setState(() {
      _loading = true;
      _submitError = null;
    });
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    if (AppState.I.simulateError) {
      setState(() {
        _loading = false;
        _submitError = 'Upload failed. Check your connection and try again.';
      });
      return;
    }
    AppState.I.submitProof(widget.pass);
    setState(() {
      _loading = false;
      _submitted = true;
    });
  }

  void _payLater() {
    final messenger = ScaffoldMessenger.of(context);
    backToRoot(context);
    AppState.I.tab.value = 2;
    messenger.showSnackBar(const SnackBar(content: Text('Seat held for 24 hours. Upload your proof from My Passes.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarFor(context, 'Confirm Payment'),
      body: SafeArea(child: _submitted ? _buildSubmitted(context) : _buildForm(context)),
    );
  }

  Widget _buildSubmitted(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(Gap.md),
      child: Column(children: [
        Expanded(
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const CircleAvatar(radius: 40, backgroundColor: AppColors.successBg, child: Icon(Icons.check, size: 48, color: AppColors.success)),
              const SizedBox(height: Gap.lg),
              Text('Payment proof submitted', style: t.headlineMedium, textAlign: TextAlign.center),
              const SizedBox(height: Gap.sm),
              Text("We'll verify it within 2 hours.", style: t.bodyMedium, textAlign: TextAlign.center),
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
    final p = widget.pass;
    return Column(children: [
      Expanded(
        child: ListView(padding: const EdgeInsets.all(Gap.md), children: [
          InfoCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Send Rs ${p.amount} to the ${p.societyCode} Society account', style: t.titleLarge!.copyWith(fontSize: 18)),
              const SizedBox(height: Gap.sm),
              Text('Account name: ${p.societyCode} Society', style: t.bodySmall),
            ]),
          ),
          const SizedBox(height: Gap.md),
          _UploadBox(amount: p.amount, attached: _receipt, error: _receiptError, onTap: _pickReceipt),
          const SizedBox(height: Gap.md),
          AppTextField(
            label: 'Transaction ID',
            controller: _txn,
            focusNode: _txnFocus,
            errorText: _txnError,
            onChanged: (v) => setState(() {
              if (_txnError != null && v.trim().isNotEmpty) _txnError = null;
            }),
          ),
          const SizedBox(height: 12),
          Text('Verified in about 2 hours. Your seat is held for 24 hours.', style: t.bodySmall),
          if (_submitError != null) ...[
            const SizedBox(height: Gap.md),
            ErrorBanner(text: _submitError!),
          ],
        ]),
      ),
      Padding(
        padding: const EdgeInsets.all(Gap.md),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          PrimaryButton(
            label: 'Submit for Verification',
            loading: _loading,
            loadingLabel: 'Submitting...',
            onPressed: _canSubmit ? _submit : null,
          ),
          const SizedBox(height: 12),
          SecondaryButton(label: 'Pay Later', onPressed: _loading ? null : _payLater),
        ]),
      ),
    ]);
  }
}

class _UploadBox extends StatelessWidget {
  const _UploadBox({required this.amount, required this.attached, required this.error, required this.onTap});
  final int amount;
  final bool attached;
  final String? error;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final hasError = error != null;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Semantics(
        button: true,
        label: attached ? 'Receipt added. Tap to change.' : 'Upload Receipt',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 112),
            padding: const EdgeInsets.all(Gap.md),
            decoration: BoxDecoration(
              color: attached ? AppColors.primaryTint : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: hasError ? AppColors.error : AppColors.borderStrong, width: hasError ? 2 : 1.5),
            ),
            child: attached
                ? Column(children: [
                    const Icon(Icons.receipt_long, size: 40, color: AppColors.primaryDark),
                    const SizedBox(height: 4),
                    Text('Payment Receipt | Rs $amount', style: t.bodyLarge!.copyWith(fontWeight: FontWeight.w700)),
                    Text('Receipt added. Tap to change.', style: t.bodySmall),
                  ])
                : Column(children: [
                    const Icon(Icons.upload_file, size: 36, color: AppColors.textMuted),
                    const SizedBox(height: 4),
                    Text('Upload Receipt', style: t.bodyLarge!.copyWith(fontWeight: FontWeight.w700)),
                    Text('Photo under 5 MB', style: t.bodySmall),
                  ]),
          ),
        ),
      ),
      if (hasError)
        Padding(
          padding: const EdgeInsets.only(top: Gap.sm),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.warning_rounded, size: 16, color: AppColors.error)),
            const SizedBox(width: 6),
            Expanded(child: Text(error!, style: t.bodySmall!.copyWith(color: AppColors.error))),
          ]),
        ),
    ]);
  }
}
