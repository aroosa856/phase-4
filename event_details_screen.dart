import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/primary_button.dart';
import 'choose_category_screen.dart';
import 'waitlist_screen.dart';

/// S-07 Event Details: default, full, loading, error.
class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarFor(context, 'Event'),
      body: SafeArea(
        child: AsyncBody<Event>(
          load: () => AppState.I.loadEvent(eventId),
          errorText: "Couldn't load this event.",
          builder: (c, e, reload) => _EventBody(event: e),
        ),
      ),
    );
  }
}

class _EventBody extends StatefulWidget {
  const _EventBody({required this.event});
  final Event event;
  @override
  State<_EventBody> createState() => _EventBodyState();
}

class _EventBodyState extends State<_EventBody> {
  bool _rulesOpen = false;

  Future<void> _joinWaitlist() async {
    final e = widget.event;
    final ok = await confirmDialog(context,
        title: 'Join the waitlist?',
        text: 'You will get an alert if a seat opens in ${e.fullTitle}.',
        confirmLabel: 'Join');
    if (!ok || !mounted) return;
    final pass = AppState.I.joinWaitlist(e);
    go(context, WaitlistScreen(pass: pass));
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    final t = Theme.of(context).textTheme;
    return Column(children: [
      Expanded(
        child: ListView(padding: const EdgeInsets.all(Gap.md), children: [
          ArtBanner(art: e.art, radius: 12),
          const SizedBox(height: Gap.md),
          Text(e.fullTitle, style: t.headlineMedium),
          const SizedBox(height: Gap.xs),
          Text('${e.date} | ${e.time} | ${e.venue}', style: t.bodyMedium),
          const SizedBox(height: Gap.md),
          if (e.isFull) ...[
            InfoBanner(text: 'This event is full. ${e.waitlist} people are on the waitlist.', icon: Icons.info_outline),
            const SizedBox(height: 12),
          ],
          InfoCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${e.seatsLeft} of ${e.seatsTotal} seats left', style: t.bodyLarge!.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: Gap.xs),
              Text(e.free ? 'Fee: Free | Team of up to 3' : 'Fee: from Rs 150 | Team of up to 3', style: t.bodySmall),
            ]),
          ),
          const SizedBox(height: 12),
          InfoCard(
            onTap: () => setState(() => _rulesOpen = !_rulesOpen),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text('Rules and Prizes', style: t.bodyLarge!.copyWith(fontWeight: FontWeight.w700))),
                Icon(_rulesOpen ? Icons.expand_less : Icons.expand_more, color: AppColors.textMuted),
              ]),
              const SizedBox(height: Gap.xs),
              Text(
                _rulesOpen
                    ? 'Teams of up to 3. Bring your student card. Arrive 15 minutes early. Top three teams get prizes and certificates.'
                    : 'Tap to read the full rulebook',
                style: t.bodySmall,
              ),
            ]),
          ),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final tag in e.tags)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderStrong),
                ),
                child: Text(tag, style: t.bodySmall!.copyWith(color: AppColors.text)),
              ),
          ]),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.all(Gap.md),
        child: e.isFull
            ? PrimaryButton(label: 'Join Waitlist', onPressed: _joinWaitlist)
            : PrimaryButton(
                label: 'Register Now',
                onPressed: () {
                  AppState.I.startDraft(e);
                  go(context, const ChooseCategoryScreen());
                },
              ),
      ),
    ]);
  }
}
