import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme.dart';
import 'common.dart';

class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event, required this.onTap});
  final Event event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final String meta;
    if (event.section == 'today') {
      meta = '${event.time} | ${event.venue} | ${event.free ? 'Free' : 'Paid'}';
    } else if (event.isFull) {
      meta = '${event.date} | Full | Waitlist open';
    } else {
      meta = '${event.date} | ${event.seatsLeft} seats left';
    }
    return Semantics(
      button: true,
      label: '${event.title}, $meta',
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ArtBanner(art: event.art),
            Padding(
              padding: const EdgeInsets.all(Gap.md),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(event.title, style: t.titleLarge!.copyWith(fontSize: 18)),
                const SizedBox(height: 12),
                Row(children: [
                  SocietyAvatar(code: event.societyCode),
                  const SizedBox(width: 12),
                  Expanded(child: Text(meta, style: t.bodySmall)),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
