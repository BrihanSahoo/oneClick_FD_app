import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_routes.dart';
import '../../core/formatters.dart';
import '../../state/app_controller.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_image.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/quantity_stepper.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your cart'),
        actions: [
          if (controller.cart.isNotEmpty)
            TextButton(onPressed: controller.clearCart, child: const Text('Clear', style: TextStyle(color: AppColors.danger))),
        ],
      ),
      body: controller.cart.isEmpty
          ? EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Your cart is empty',
              message: 'Add something delicious and it will appear here.',
              buttonLabel: 'Browse food',
              onPressed: () => Navigator.of(context).pop(),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 130),
              physics: const BouncingScrollPhysics(),
              children: [
                ...controller.cart.map(
                  (item) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
                    child: Row(
                      children: [
                        AppImage(url: item.food.imageUrl, width: 80, height: 80, borderRadius: BorderRadius.circular(15)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.food.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)),
                              const SizedBox(height: 5),
                              Text(Formatters.money(item.total), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900)),
                            ],
                          ),
                        ),
                        QuantityStepper(
                          quantity: item.quantity,
                          onDecrement: () => controller.setCartQuantity(item.food.id, item.quantity - 1),
                          onIncrement: () => controller.setCartQuantity(item.food.id, item.quantity + 1),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _CouponBox(),
                const SizedBox(height: 18),
                _BillSummary(),
              ],
            ),
      bottomNavigationBar: controller.cart.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
                child: AppButton(
                  label: 'Proceed to checkout • ${Formatters.money(controller.grandTotal)}',
                  onPressed: () => AppRoutes.push(context, const CheckoutScreen()),
                  icon: Icons.arrow_forward_rounded,
                ),
              ),
            ),
    );
  }
}

class _CouponBox extends StatefulWidget {
  @override
  State<_CouponBox> createState() => _CouponBoxState();
}

class _CouponBoxState extends State<_CouponBox> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    if (app.appliedOfferCode != null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(18)),
        child: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.success),
            const SizedBox(width: 10),
            Expanded(child: Text('${app.appliedOfferCode} applied', style: const TextStyle(fontWeight: FontWeight.w800))),
            TextButton(onPressed: app.removeOffer, child: const Text('Remove')),
          ],
        ),
      );
    }
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(hintText: 'Coupon code', prefixIcon: Icon(Icons.local_offer_outlined)),
          ),
        ),
        const SizedBox(width: 10),
        FilledButton(
          onPressed: () {
            final error = app.applyOffer(_controller.text);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error ?? 'Coupon applied successfully')));
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }
}

class _BillSummary extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.border)),
      child: Column(
        children: [
          const Align(alignment: Alignment.centerLeft, child: Text('Bill details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900))),
          const SizedBox(height: 14),
          _row('Item total', controller.subtotal),
          _row('Delivery fee', controller.deliveryFee),
          _row('Taxes and charges', controller.tax),
          if (controller.discount > 0) _row('Coupon discount', -controller.discount, valueColor: AppColors.success),
          const Divider(height: 26),
          _row('To pay', controller.grandTotal, bold: true),
        ],
      ),
    );
  }

  Widget _row(String label, double value, {bool bold = false, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w500, color: bold ? AppColors.textPrimary : AppColors.textSecondary))),
          Text(Formatters.money(value), style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.w600, color: valueColor)),
        ],
      ),
    );
  }
}
