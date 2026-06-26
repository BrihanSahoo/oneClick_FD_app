import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_routes.dart';
import '../../core/formatters.dart';
import '../../state/app_controller.dart';
import '../../widgets/app_button.dart';
import '../profile/addresses_screen.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _paymentMethod = 'Cash on delivery';
  bool _placing = false;

  Future<void> _placeOrder() async {
    final controller = context.read<AppController>();
    if (controller.defaultAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add a delivery address first.')));
      return;
    }
    setState(() => _placing = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    final order = await controller.placeOrder(paymentMethod: _paymentMethod);
    if (!mounted) return;
    setState(() => _placing = false);
    if (order != null) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => OrderSuccessScreen(order: order)),
        (route) => route.isFirst,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final address = controller.defaultAddress;
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 120),
        children: [
          const Text('Delivery address', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => AppRoutes.push(context, const AddressesScreen()),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
              child: Row(
                children: [
                  const CircleAvatar(backgroundColor: AppColors.primarySoft, child: Icon(Icons.location_on_rounded, color: AppColors.primary)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: address == null
                        ? const Text('Add an address', style: TextStyle(fontWeight: FontWeight.w800))
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(address.label, style: const TextStyle(fontWeight: FontWeight.w900)),
                              const SizedBox(height: 4),
                              Text(address.fullAddress, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            ],
                          ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Payment method', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          _PaymentTile(
            icon: Icons.payments_outlined,
            title: 'Cash on delivery',
            subtitle: 'Pay when your order arrives',
            value: 'Cash on delivery',
            groupValue: _paymentMethod,
            onChanged: (value) => setState(() => _paymentMethod = value),
          ),
          const SizedBox(height: 10),
          _PaymentTile(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Local demo payment',
            subtitle: 'Simulates a successful online payment',
            value: 'Local demo payment',
            groupValue: _paymentMethod,
            onChanged: (value) => setState(() => _paymentMethod = value),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(22)),
            child: Row(
              children: [
                const Icon(Icons.verified_user_rounded, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(child: Text('Your total is ${Formatters.money(controller.grandTotal)}. This local build does not charge real money.', style: const TextStyle(fontSize: 12, height: 1.5))),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
          child: AppButton(
            label: 'Place order • ${Formatters.money(controller.grandTotal)}',
            onPressed: _placeOrder,
            isLoading: _placing,
            icon: Icons.check_circle_rounded,
          ),
        ),
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String value;
  final String groupValue;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    return InkWell(
      onTap: () => onChanged(value),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: selected ? 1.5 : 1),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
            Radio<String>(value: value, groupValue: groupValue, onChanged: (next) { if (next != null) onChanged(next); }),
          ],
        ),
      ),
    );
  }
}
