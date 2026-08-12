import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/orders_provider.dart';
import '../../theme/app_theme.dart';
import '../orders/order_success_screen.dart';

enum PaymentMethod { upi, card, cashOnDelivery }

/// Replaces the checkout step of CheckoutFragment/PaymentActivity.
/// Payment is simulated -- see README "Connecting a real payment
/// gateway" for wiring Razorpay/Stripe with your own merchant keys.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  final _localityCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  late final TextEditingController _mobileCtrl;
  final _upiCtrl = TextEditingController();

  PaymentMethod _method = PaymentMethod.upi;
  bool _placing = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _nameCtrl = TextEditingController(text: user?.name ?? '');
    _mobileCtrl = TextEditingController(text: user?.phone ?? '');
    _stateCtrl.text = user?.state ?? '';
    _cityCtrl.text = user?.district ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _localityCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pincodeCtrl.dispose();
    _mobileCtrl.dispose();
    _upiCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    if (_method == PaymentMethod.upi && _upiCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a UPI ID to continue')));
      return;
    }

    setState(() => _placing = true);
    final cart = context.read<CartProvider>();
    final orders = context.read<OrdersProvider>();

    // Simulated payment processing delay -- swap for a real gateway call.
    await Future.delayed(const Duration(milliseconds: 900));

    final order = await orders.placeOrder(
      name: _nameCtrl.text.trim(),
      locality: _localityCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      state: _stateCtrl.text.trim(),
      pincode: _pincodeCtrl.text.trim(),
      mobile: _mobileCtrl.text.trim(),
      items: cart.items,
      itemCost: cart.subtotal,
      deliveryCost: cart.deliveryTotal,
    );
    cart.clear();

    if (!mounted) return;
    setState(() => _placing = false);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => OrderSuccessScreen(order: order, paymentMethod: _method)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Delivery Address', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _mobileCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Mobile Number'),
              validator: (v) => (v == null || v.trim().length < 10) ? 'Enter a valid mobile number' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _localityCtrl,
              decoration: const InputDecoration(labelText: 'House No, Village / Locality'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _cityCtrl,
                    decoration: const InputDecoration(labelText: 'District / City'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _pincodeCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Pincode'),
                    validator: (v) => (v == null || v.trim().length < 6) ? 'Enter 6-digit pincode' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _stateCtrl,
              decoration: const InputDecoration(labelText: 'State'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 24),
            const Text('Payment Method', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            _paymentTile(PaymentMethod.upi, Icons.qr_code_2_rounded, 'UPI', 'Pay via Google Pay, PhonePe, Paytm & more'),
            if (_method == PaymentMethod.upi)
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 10),
                child: TextFormField(
                  controller: _upiCtrl,
                  decoration: const InputDecoration(labelText: 'Enter UPI ID (e.g. name@bank)'),
                ),
              ),
            _paymentTile(PaymentMethod.card, Icons.credit_card_rounded, 'Credit / Debit Card', 'Visa, Mastercard, RuPay'),
            _paymentTile(PaymentMethod.cashOnDelivery, Icons.payments_outlined, 'Cash on Delivery', 'Pay when your order arrives'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.sandBg, borderRadius: BorderRadius.circular(10)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Amount Payable', style: TextStyle(fontWeight: FontWeight.w600)),
                  Text('₹${cart.grandTotal.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppColors.primaryGreenDark)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _placing ? null : _placeOrder,
              child: _placing
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(_method == PaymentMethod.cashOnDelivery ? 'Place Order' : 'Pay & Place Order'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paymentTile(PaymentMethod method, IconData icon, String title, String subtitle) {
    final selected = _method == method;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? AppColors.primaryGreen : Colors.transparent, width: 1.4),
      ),
      child: RadioListTile<PaymentMethod>(
        value: method,
        groupValue: _method,
        onChanged: (v) => setState(() => _method = v!),
        secondary: Icon(icon, color: AppColors.primaryGreen),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
      ),
    );
  }
}
