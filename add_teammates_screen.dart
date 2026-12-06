import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/common.dart';
import '../widgets/primary_button.dart';
import 'payment_screen.dart';
import 'registered_screen.dart';

/// S-10 Add Teammates (step 2 of 3): default, error, added, duplicate.
class AddTeammatesScreen extends StatefulWidget {
  const AddTeammatesScreen({super.key});
  @override
  State<AddTeammatesScreen> createState() => _AddTeammatesScreenState();
}

class _AddTeammatesScreenState extends State<AddTeammatesScreen> {
  final _search = TextEditingController();
  String? _error;

  Draft get _d => AppState.I.draft!;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _add() {
    final roll = _search.text.trim();
    final formatErr = Validators.roll(roll);
    if (formatErr != null) {
      setState(() => _error = formatErr);
      return;
    }
    final student = AppState.I.findStudent(roll);
    if (student == null) {
      setState(() => _error = 'No student found with this roll number. Check and try again.');
      return;
    }
    final already = student.roll.toUpperCase() == AppState.I.user.roll.toUpperCase() ||
        _d.teammates.any((s) => s.roll == student.roll);
    if (already) {
      setState(() => _error = 'This student is already in your team.');
      return;
    }
    if (_d.teammates.length >= _d.category!.size - 1) {
      setState(() => _error = 'Your team is already full.');
      return;
    }
    setState(() {
      _d.teammates.add(student);
      _error = null;
      _search.clear();
    });
    toast(context, 'Invite sent to ${student.name}');
  }

  void _remove(Student s) {
    final index = _d.teammates.indexOf(s);
    setState(() => _d.teammates.remove(s));
    toast(context, '${s.name} removed', actionLabel: 'Undo', onAction: () {
      if (!mounted) return;
      final at = index > _d.teammates.length ? _d.teammates.length : index;
      setState(() => _d.teammates.insert(at, s));
    });
  }

  void _next() {
    if (_d.event.free) {
      final pass = _d.pass ?? AppState.I.registerFromDraft();
      go(context, RegisteredScreen(pass: pass));
    } else {
      go(context, const PaymentScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: appBarFor(context, 'Add Teammates'),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.all(Gap.md), children: [
              Text('Step 2 of 3: Team', style: t.bodySmall),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Search by roll number',
                controller: _search,
                errorText: _error,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _add(),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                suffix: IconButton(tooltip: 'Add teammate', icon: const Icon(Icons.person_add_alt, color: AppColors.primary), onPressed: _add),
              ),
              const SizedBox(height: Gap.md),
              for (final s in _d.teammates) ...[
                _TeammateRow(student: s, onRemove: () => _remove(s)),
                const SizedBox(height: 12),
              ],
              SecondaryButton(
                label: 'Find a teammate on the Looking for Team board',
                onPressed: () => toast(context, 'Your team is posted on the Looking for Team board.'),
              ),
              const SizedBox(height: 12),
              Text('Invites expire in 24 hours', style: t.bodySmall),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(Gap.md),
            child: PrimaryButton(label: 'Next', onPressed: _next),
          ),
        ]),
      ),
    );
  }
}

class _TeammateRow extends StatelessWidget {
  const _TeammateRow({required this.student, required this.onRemove});
  final Student student;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final status = student.accepted ? 'Accepted' : 'Invited';
    return InfoCard(
      child: Row(children: [
        const CircleAvatar(radius: 20, backgroundColor: AppColors.primaryTint, child: Icon(Icons.person, color: AppColors.primary)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(student.name, style: t.bodyLarge!.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Row(children: [
              Icon(student.accepted ? Icons.check_circle : Icons.schedule, size: 16, color: student.accepted ? AppColors.success : AppColors.textMuted),
              const SizedBox(width: 4),
              Expanded(child: Text('${student.roll} | $status', style: t.bodySmall)),
            ]),
          ]),
        ),
        TextButton(onPressed: onRemove, child: const Text('Remove')),
      ]),
    );
  }
}
