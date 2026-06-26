import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../state/app_controller.dart';
import '../../widgets/app_button.dart';

class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Delivery addresses')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
        children: [
          ...controller.addresses.map(
            (address) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: address.isDefault ? AppColors.primary : AppColors.border)),
              child: RadioListTile<String>(
                value: address.id,
                groupValue: controller.defaultAddress?.id,
                onChanged: (value) { if (value != null) controller.setDefaultAddress(value); },
                title: Row(
                  children: [
                    Expanded(child: Text(address.label, style: const TextStyle(fontWeight: FontWeight.w900))),
                    if (address.isDefault) const Text('DEFAULT', style: TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.w900)),
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(address.fullAddress, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ),
                secondary: IconButton(onPressed: () => controller.removeAddress(address.id), icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger)),
              ),
            ),
          ),
          AppButton(label: 'Add new address', onPressed: () => _showAddAddress(context), icon: Icons.add_location_alt_rounded),
        ],
      ),
    );
  }

  void _showAddAddress(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final label = TextEditingController(text: 'Home');
    final line = TextEditingController();
    final city = TextEditingController();
    final pincode = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.viewInsetsOf(sheetContext).bottom + 24),
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Add delivery address', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                const SizedBox(height: 16),
                TextFormField(controller: label, decoration: const InputDecoration(labelText: 'Label'), validator: (value) => value == null || value.trim().isEmpty ? 'Enter a label' : null),
                const SizedBox(height: 12),
                TextFormField(controller: line, maxLines: 2, decoration: const InputDecoration(labelText: 'House, street and area'), validator: (value) => value == null || value.trim().length < 5 ? 'Enter a complete address' : null),
                const SizedBox(height: 12),
                TextFormField(controller: city, decoration: const InputDecoration(labelText: 'City'), validator: (value) => value == null || value.trim().isEmpty ? 'Enter your city' : null),
                const SizedBox(height: 12),
                TextFormField(controller: pincode, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Pincode'), validator: (value) => value == null || value.trim().length < 5 ? 'Enter a valid pincode' : null),
                const SizedBox(height: 20),
                AppButton(
                  label: 'Save address',
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    await context.read<AppController>().addAddress(label: label.text, addressLine: line.text, city: city.text, pincode: pincode.text);
                    if (!sheetContext.mounted) return;
                    Navigator.of(sheetContext).pop();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
