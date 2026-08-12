import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/order.dart';
import '../../providers/orders_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../dashboard/dashboard_shell.dart';

/// Replaces MyOrdersFragment/MyOrdersAdapter -- adds a "Contact Seller"
/// action per order line, opening the device's mail app.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrdersProvider>().load();
    });
  }

  Future<void> _contactSeller(BuildContext context, String orderId, String retailer) async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'support@smartraita.demo',
      query: 'subject=${Uri.encodeComponent('Query about order #$orderId')}&'
          'body=${Uri.encodeComponent('Hi $retailer,\n\nI have a question about my order #$orderId.\n\n')}',
    );
    final launched = await canLaunchUrl(uri) && await launchUrl(uri);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No mail app available on this device/browser to open.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: orders.orders.isEmpty
          ? EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No orders yet',
              subtitle: 'Orders you place from the Shop will show up here.',
              action: ElevatedButton(
                onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const DashboardShell()),
                  (route) => false,
                ),
                child: const Text('Start Shopping'),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: orders.orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final order = orders.orders[i];
                return _OrderCard(order: order, onContactSeller: () => _contactSeller(context, order.id, order.items.isNotEmpty ? order.items.first.product.retailer : 'the seller'));
              },
            ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback onContactSeller;
  const _OrderCard({required this.order, required this.onContactSeller});

  Color _statusColor(DeliveryStatus s) {
    switch (s) {
      case DeliveryStatus.delivered:
        return AppColors.success;
      case DeliveryStatus.cancelled:
        return AppColors.danger;
      default:
        return AppColors.amberAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Order #${order.id.substring(order.id.length - 6)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: _statusColor(order.deliveryStatus).withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
                  child: Text(order.deliveryStatus.label, style: TextStyle(color: _statusColor(order.deliveryStatus), fontWeight: FontWeight.w700, fontSize: 11.5)),
                ),
              ],
            ),
            Text(DateFormat('d MMM yyyy, h:mm a').format(order.time), style: TextStyle(color: Colors.grey.shade500, fontSize: 11.5)),
            const Divider(height: 20),
            ...order.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(child: Text('${item.product.title} × ${item.quantity}', style: const TextStyle(fontSize: 12.5), maxLines: 1, overflow: TextOverflow.ellipsis)),
                    Text('₹${item.lineTotal.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total: ₹${order.total.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryGreenDark)),
                OutlinedButton.icon(
                  onPressed: onContactSeller,
                  icon: const Icon(Icons.mail_outline, size: 16),
                  label: const Text('Contact Seller', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
