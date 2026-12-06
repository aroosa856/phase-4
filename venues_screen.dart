import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/app_text_field.dart';
import '../widgets/common.dart';
import '../widgets/primary_button.dart';
import 'venue_slots_screen.dart';

/// S-16 Book a Venue: default, loading, no results, error.
class VenuesTab extends StatefulWidget {
  const VenuesTab({super.key});
  @override
  State<VenuesTab> createState() => _VenuesTabState();
}

class _VenuesTabState extends State<VenuesTab> {
  final _search = TextEditingController();
  String? _type;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Venue> _filter(List<Venue> all) {
    final q = _search.text.trim().toLowerCase();
    return all.where((v) {
      final okType = _type == null || v.type == _type;
      final okText = q.isEmpty || v.name.toLowerCase().contains(q);
      return okType && okText;
    }).toList();
  }

  void _clear() => setState(() {
        _search.clear();
        _type = null;
      });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SafeArea(
      bottom: false,
      child: Column(children: [
        const TabHeader(title: 'Book a Venue'),
        Expanded(
          child: AsyncBody<List<Venue>>(
            load: AppState.I.loadVenues,
            errorText: "Couldn't load venues.",
            builder: (c, all, reload) {
              final shown = _filter(all);
              return ListView(padding: const EdgeInsets.all(Gap.md), children: [
                AppTextField(
                  label: 'Search venues',
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final type in const ['Auditorium', 'Seminar Hall', 'CS Lab', 'Open Ground'])
                    _TypeChip(
                      label: type,
                      selected: _type == type,
                      onTap: () => setState(() => _type = _type == type ? null : type),
                    ),
                ]),
                const SizedBox(height: Gap.md),
                if (shown.isEmpty) ...[
                  const SizedBox(height: Gap.lg),
                  Text('No venues match your search.', style: t.titleLarge, textAlign: TextAlign.center),
                  const SizedBox(height: Gap.md),
                  Center(child: SizedBox(width: 220, child: PrimaryButton(label: 'Clear search', onPressed: _clear))),
                ] else
                  for (final v in shown) ...[
                    _VenueCard(venue: v, onTap: () => go(context, VenueSlotsScreen(venue: v))),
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

class _TypeChip extends StatelessWidget {
  const _TypeChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$label venue type',
      child: Material(
        color: selected ? AppColors.primaryTint : AppColors.surface,
        shape: StadiumBorder(side: BorderSide(color: selected ? AppColors.primary : AppColors.borderStrong, width: selected ? 2 : 1)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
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

class _VenueCard extends StatelessWidget {
  const _VenueCard({required this.venue, required this.onTap});
  final Venue venue;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final status = venue.freeSlots > 0 ? 'Free on 22 Nov' : 'Busy on 22 Nov';
    return Semantics(
      button: true,
      label: '${venue.name}, ${venue.seats} seats, $status',
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ArtBanner(art: venue.art, height: 120),
            Padding(
              padding: const EdgeInsets.all(Gap.md),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(venue.name, style: t.titleLarge!.copyWith(fontSize: 18)),
                const SizedBox(height: Gap.sm),
                Text('${venue.seats} seats | $status', style: t.bodySmall),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
