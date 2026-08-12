import 'package:flutter/material.dart';
import '../../models/order.dart';
import '../../theme/app_theme.dart';
import '../dashboard/dashboard_shell.dart';
import '../cart/checkout_screen.dart';
import 'orders_screen.dart';

class OrderSuccessScreen extends StatelessWidget {
  final Order order;
  final PaymentMethod paymentMethod;
  const OrderSuccessScreen({super.key, required this.order, required this.paymentMethod});

  String get _methodLabel {
    switch (paymentMethod) {
      case PaymentMethod.upi:
        return 'UPI';
      case PaymentMethod.card:
        return 'Card';
      case PaymentMethod.cashOnDelivery:
        return 'Cash on Delivery';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 96,
                  width: 96,
                  decoration: const BoxDecoration(color: AppColors.lightGreen, shape: BoxShape.circle),
                  child: const Icon(Icons.check_rounded, color: AppColors.primaryGreenDark, size: 56),
                ),
                const SizedBox(height: 24),
                const Text('Order Placed!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(
                  paymentMethod == PaymentMethod.cashOnDelivery
                      ? 'Your order #${order.id.substring(order.id.length - 6)} has been placed successfully.'
                      : 'Payment of ₹${order.total.toStringAsFixed(0)} via $_methodLabel was successful. Order #${order.id.substring(order.id.length - 6)} is confirmed.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OrdersScreen())),
                    child: const Text('View My Orders'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const DashboardShell()),
                      (route) => false,
                    ),
                    child: const Text('Continue Shopping'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
