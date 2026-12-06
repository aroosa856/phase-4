import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/primary_button.dart';
import 'venue_request_screen.dart';

/// S-17 Main Auditorium (any venue): default, slot selected, error.
class VenueSlotsScreen extends StatefulWidget {
  const VenueSlotsScreen({super.key, required this.venue});
  final Venue venue;
  @override
  State<VenueSlotsScreen> createState() => _VenueSlotsScreenState();
}

class _VenueSlotsScreenState extends State<VenueSlotsScreen> {
  Slot? _selected;
  bool _error = false;

  void _tap(Slot s) {
    if (s.status == 'free') {
      setState(() {
        _selected = s;
        _error = false;
      });
    } else {
      // Only Free slots can be chosen (Golden Rule 5: prevent errors).
      setState(() {
        _selected = null;
        _error = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.venue;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: appBarFor(context, v.name),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.all(Gap.md), children: [
              ArtBanner(art: v.art, height: 110, radius: 8),
              const SizedBox(height: Gap.md),
              Text('22 Nov 2026', style: t.titleLarge),
              const SizedBox(height: 12),
              if (_error) ...[
                const ErrorBanner(text: 'This slot was just booked by another society. Choose a different time.'),
                const SizedBox(height: 12),
              ],
              for (final s in v.slots) ...[
                SelectCard(
                  title: s.time,
                  subtitle: s.status == 'free' ? 'Free' : (s.status == 'booked' ? 'Booked: ${s.by}' : 'Pending: ${s.by}'),
                  leadingIcon: s.status == 'free' ? Icons.check_circle_outline : (s.status == 'booked' ? Icons.lock_outline : Icons.hourglass_top),
                  selected: identical(_selected, s),
                  onTap: () => _tap(s),
                ),
                const SizedBox(height: 12),
              ],
              Text(_selected == null ? 'Select a Free Slot' : 'Clash check runs before you send a request.', style: t.bodySmall),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(Gap.md),
            child: PrimaryButton(
              label: 'Request Slot',
              onPressed: _selected == null ? null : () => go(context, VenueRequestScreen(venue: v, slot: _selected!)),
            ),
          ),
        ]),
      ),
    );
  }
}
