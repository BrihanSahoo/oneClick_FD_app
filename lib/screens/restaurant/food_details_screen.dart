import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/formatters.dart';
import '../../models/food_addon.dart';
import '../../models/food_item.dart';
import '../../state/app_controller.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_image.dart';
import '../../widgets/glass_panel.dart';
import '../../widgets/quantity_stepper.dart';

class FoodDetailsScreen extends StatefulWidget {
  const FoodDetailsScreen({super.key, required this.food});

  final FoodItem food;

  @override
  State<FoodDetailsScreen> createState() => _FoodDetailsScreenState();
}

class _FoodDetailsScreenState extends State<FoodDetailsScreen> {
  int _quantity = 1;
  final Set<String> _selectedAddonIds = <String>{};
  final TextEditingController _noteController = TextEditingController();

  List<FoodAddon> get _selectedAddons => widget.food.addons
      .where((item) => _selectedAddonIds.contains(item.id))
      .toList();

  double get _unitPrice => widget.food.price +
      _selectedAddons.fold<double>(0, (sum, item) => sum + item.price);

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final controller = context.read<AppController>();
    final message = await controller.addToCart(
      widget.food,
      quantity: _quantity,
      addons: _selectedAddons,
      note: _noteController.text.trim(),
    );
    if (!mounted) return;
    if (message == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.food.name} added to cart')),
      );
      Navigator.of(context).pop();
      return;
    }
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Start a new cart?'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Keep cart'),
          ),
          FilledButton(
            onPressed: () async {
              await controller.clearCart();
              await controller.addToCart(
                widget.food,
                quantity: _quantity,
                addons: _selectedAddons,
                note: _noteController.text.trim(),
              );
              if (!mounted) return;
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Clear and add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favourite = context.watch<AppController>().isFavourite(widget.food.id);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final heroHeight = screenHeight.clamp(680.0, 980.0).toDouble() * .43;

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: heroHeight,
            pinned: true,
            stretch: true,
            backgroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: _GlassIconButton(
                icon: Icons.arrow_back_rounded,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            actions: [
              _GlassIconButton(
                icon: favourite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: AppColors.primary,
                onTap: () => context
                    .read<AppController>()
                    .toggleFavourite(widget.food.id),
              ),
              const SizedBox(width: 12),
            ],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'food-${widget.food.id}',
                    child: AppImage(url: widget.food.imageUrl),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x55000000), Colors.transparent, Color(0x33000000)],
                      ),
                    ),
                  ),
                  if (widget.food.offerLabel != null)
                    Positioned(
                      left: 18,
                      bottom: 24,
                      child: GlassPanel(
                        borderRadius: 16,
                        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                        color: const Color(0xB31D1110),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.local_offer_rounded, color: Colors.white, size: 18),
                            const SizedBox(width: 7),
                            Text(
                              widget.food.offerLabel!,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
                            ),
                          ],
                        ),
                      ).animate().fadeIn().slideX(begin: -.18),
                    ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 150),
            sliver: SliverList.list(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.food.name,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              height: 1.05,
                              letterSpacing: -.7,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.food.description,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              height: 1.55,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          Formatters.money(widget.food.price),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        if (widget.food.originalPrice != null)
                          Text(
                            Formatters.money(widget.food.originalPrice!),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              decoration: TextDecoration.lineThrough,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ],
                ).animate().fadeIn().slideY(begin: .08),
                const SizedBox(height: 18),
                _NutritionStrip(food: widget.food),
                const SizedBox(height: 26),
                if (widget.food.addons.isNotEmpty) ...[
                  _SectionTitle(
                    title: 'Make it your own',
                    subtitle: 'Add extras that pair well with this dish',
                  ),
                  const SizedBox(height: 12),
                  ...widget.food.addons.map(
                    (addon) => _AddonTile(
                      addon: addon,
                      selected: _selectedAddonIds.contains(addon.id),
                      onChanged: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedAddonIds.add(addon.id);
                          } else {
                            _selectedAddonIds.remove(addon.id);
                          }
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                const _SectionTitle(
                  title: 'Kitchen note',
                  subtitle: 'Optional instructions for the restaurant',
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _noteController,
                  maxLength: 120,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Example: less spicy, no onion…',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _ReviewsSection(food: widget.food),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: Color(0xF2FFFFFF),
            boxShadow: [
              BoxShadow(color: Color(0x18000000), blurRadius: 28, offset: Offset(0, -8)),
            ],
          ),
          child: Row(
            children: [
              QuantityStepper(
                quantity: _quantity,
                onDecrement: () => setState(() => _quantity = _quantity > 1 ? _quantity - 1 : 1),
                onIncrement: () => setState(() => _quantity++),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  label: 'Add • ${Formatters.money(_unitPrice * _quantity)}',
                  onPressed: _add,
                  icon: Icons.shopping_bag_rounded,
                ),
              ),
            ],
          ).animate().fadeIn().slideY(begin: .25),
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({required this.icon, required this.onTap, this.color = Colors.black87});

  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Material(
          color: Colors.white.withValues(alpha: .78),
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(icon, color: color),
            ),
          ),
        ),
      ),
    );
  }
}

class _NutritionStrip extends StatelessWidget {
  const _NutritionStrip({required this.food});

  final FoodItem food;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFFFF6F4), Color(0xFFFFFBF7)]),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFFFE3DE)),
      ),
      child: Row(
        children: [
          _Metric(icon: Icons.star_rounded, value: '${food.rating}', label: '${food.reviews.length + 124} ratings'),
          _Metric(icon: Icons.schedule_rounded, value: '${food.preparationMinutes} min', label: 'Freshly prepared'),
          _Metric(icon: Icons.local_fire_department_rounded, value: food.calorieLabel, label: food.isVeg ? 'Vegetarian' : 'Non-vegetarian'),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(height: 5),
          FittedBox(
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 8.5, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 3),
        Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ],
    );
  }
}

class _AddonTile extends StatelessWidget {
  const _AddonTile({required this.addon, required this.selected, required this.onChanged});

  final FoodAddon addon;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: selected ? AppColors.primarySoft : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: selected ? AppColors.primary : AppColors.border),
      ),
      child: CheckboxListTile(
        value: selected,
        onChanged: (value) => onChanged(value ?? false),
        controlAffinity: ListTileControlAffinity.trailing,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Flexible(child: Text(addon.name, style: const TextStyle(fontWeight: FontWeight.w800))),
            if (addon.isRecommended) ...[
              const SizedBox(width: 7),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(20)),
                child: const Text('POPULAR', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900)),
              ),
            ],
          ],
        ),
        subtitle: Text('+ ${Formatters.money(addon.price)}'),
      ),
    );
  }
}

class _ReviewsSection extends StatelessWidget {
  const _ReviewsSection({required this.food});

  final FoodItem food;

  @override
  Widget build(BuildContext context) {
    final reviews = food.reviews;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: _SectionTitle(
                title: 'What foodies say',
                subtitle: 'Reviews are stored separately for this dish',
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: const Color(0xFFEAF8EF), borderRadius: BorderRadius.circular(14)),
              child: Text('★ ${food.rating}', style: const TextStyle(color: Color(0xFF147A42), fontWeight: FontWeight.w900)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (reviews.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
            child: const Text('Be the first person to review this dish after ordering it.'),
          )
        else
          ...reviews.map(
            (review) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
                boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 16, offset: Offset(0, 7))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: AppColors.primarySoft,
                        child: Text(review.userName.characters.first, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(review.userName, style: const TextStyle(fontWeight: FontWeight.w900))),
                      Text(review.dateLabel, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('★★★★★'.substring(0, review.rating.round().clamp(1, 5).toInt()), style: const TextStyle(color: Color(0xFFFFA726), letterSpacing: 1.5)),
                  const SizedBox(height: 8),
                  Text(review.comment, style: const TextStyle(height: 1.5, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
