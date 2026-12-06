import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/event_card.dart';
import 'alerts_screen.dart';
import 'event_details_screen.dart';

/// S-04 Home: default, loading, empty, error.
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(children: [
        ListenableBuilder(
          listenable: AppState.I,
          builder: (c, _) {
            final n = AppState.I.unreadCount;
            return TabHeader(
              title: 'Home',
              trailing: IconButton(
                tooltip: 'Alerts',
                onPressed: () => go(c, const AlertsScreen()),
                icon: Badge(
                  isLabelVisible: n > 0,
                  label: Text('$n'),
                  child: const Icon(Icons.notifications_none, color: AppColors.text),
                ),
              ),
            );
          },
        ),
        Expanded(
          child: AsyncBody<HomeData>(
            load: AppState.I.loadHome,
            errorText: 'Could not load events',
            isEmpty: (d) => d.events.isEmpty,
            empty: const StateMessage(
              icon: Icons.event_busy,
              title: 'No events yet',
              text: 'New events from your societies will show up here.',
            ),
            builder: (c, d, reload) => _HomeList(data: d, reload: reload),
          ),
        ),
      ]),
    );
  }
}

class _HomeList extends StatelessWidget {
  const _HomeList({required this.data, required this.reload});
  final HomeData data;
  final VoidCallback reload;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final today = data.events.where((e) => e.section == 'today').toList();
    final forYou = data.events.where((e) => e.section == 'forYou').toList();

    List<Widget> section(String title, List<Event> list) => [
          const SizedBox(height: Gap.md),
          Text(title, style: t.bodyLarge!.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          for (final e in list) ...[
            EventCard(event: e, onTap: () => go(context, EventDetailsScreen(eventId: e.id))),
            const SizedBox(height: Gap.md),
          ],
        ];

    return RefreshIndicator(
      onRefresh: () async => reload(),
      child: ListView(
        padding: const EdgeInsets.all(Gap.md),
        children: [
          if (data.clashAlert != null)
            InfoCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Clash alert', style: t.bodyLarge!.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: Gap.xs),
                Text(data.clashAlert!, style: t.bodyMedium),
              ]),
            ),
          if (today.isNotEmpty) ...section('Today', today),
          if (forYou.isNotEmpty) ...section('For You', forYou),
        ],
      ),
    );
  }
}
