import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// S-23 Alerts: default, empty, loading, error.
class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarFor(context, 'Alerts'),
      body: SafeArea(
        child: AsyncBody<List<AlertItem>>(
          load: AppState.I.loadAlerts,
          errorText: "Couldn't load alerts.",
          isEmpty: (l) => l.isEmpty,
          empty: const StateMessage(
            icon: Icons.notifications_none,
            title: 'No alerts yet',
            text: 'Payment, seat and venue updates will show here.',
          ),
          builder: (c, items, reload) => ListView(padding: const EdgeInsets.all(Gap.md), children: [
            for (final a in items) ...[
              _AlertRow(alert: a),
              const SizedBox(height: 12),
            ],
          ]),
        ),
      ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({required this.alert});
  final AlertItem alert;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '${alert.unread ? 'Unread. ' : ''}${alert.title}. ${alert.text}',
      child: InfoCard(
        onTap: () {
          AppState.I.markRead(alert.id);
          backToRoot(context);
          AppState.I.tab.value = alert.target == 'venues' ? 1 : 2;
        },
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SocietyAvatar(code: alert.code, radius: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(alert.title, style: t.bodyLarge!.copyWith(fontWeight: alert.unread ? FontWeight.w700 : FontWeight.w500)),
              const SizedBox(height: 2),
              Text(alert.text, style: t.bodySmall),
            ]),
          ),
          if (alert.unread)
            const Padding(
              padding: EdgeInsets.only(top: 6, left: 8),
              child: Icon(Icons.circle, size: 10, color: AppColors.primary),
            ),
        ]),
      ),
    );
  }
}
