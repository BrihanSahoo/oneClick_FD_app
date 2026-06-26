import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/formatters.dart';
import '../../models/food_order.dart';
import '../../state/app_controller.dart';
import '../../widgets/app_button.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.order});

  final FoodOrder order;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 126,
                height: 126,
                decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
                child: const Icon(Icons.check_circle_rounded, size: 76, color: AppColors.success),
              ).animate().scale(duration: 650.ms, curve: Curves.elasticOut).fadeIn(),
              const SizedBox(height: 26),
              const Text('Order placed!', textAlign: TextAlign.center, style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              Text('Your food from ${order.restaurantName} is being prepared.', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary, height: 1.5)),
              const SizedBox(height: 22),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.border)),
                child: Column(
                  children: [
                    _row('Order ID', order.id),
                    _row('Payment', order.paymentMethod),
                    _row('Total', Formatters.money(order.total)),
                    _row('Estimated delivery', '25–35 minutes'),
                  ],
                ),
              ),
              const Spacer(),
              AppButton(
                label: 'View my orders',
                onPressed: () {
                  context.read<AppController>().setShellIndex(3);
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                icon: Icons.receipt_long_rounded,
              ),
              const SizedBox(height: 10),
              AppButton(
                label: 'Back to home',
                outlined: true,
                onPressed: () {
                  context.read<AppController>().setShellIndex(0);
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.textSecondary))),
          Flexible(child: Text(value, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w800))),
        ],
      ),
    );
  }
}
