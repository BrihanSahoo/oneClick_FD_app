import 'package:flutter/material.dart';

import '../core/app_colors.dart';

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(onPressed: onDecrement, icon: const Icon(Icons.remove_rounded), iconSize: 18),
          Text('$quantity', style: const TextStyle(fontWeight: FontWeight.w800)),
          IconButton(onPressed: onIncrement, icon: const Icon(Icons.add_rounded), iconSize: 18),
        ],
      ),
    );
  }
}
