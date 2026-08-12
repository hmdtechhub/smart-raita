import 'package:flutter/material.dart';
import '../../widgets/empty_state.dart';

/// Placeholder screen -- push notifications (order updates, price alerts,
/// weather warnings) are on the roadmap; wiring this up needs Firebase
/// Cloud Messaging, which needs your own Firebase project (see README).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: const EmptyState(
        icon: Icons.notifications_none_rounded,
        title: 'Notifications are coming soon',
        subtitle: 'Order updates, mandi price alerts and weather warnings will appear here in a future update.',
      ),
    );
  }
}
