import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_routes.dart';
import '../../models/app_preferences.dart';
import '../../models/food_item.dart';
import '../../models/restaurant.dart';
import '../../state/app_controller.dart';
import '../../widgets/app_image.dart';
import '../../widgets/premium_ui.dart';
import 'food_details_screen.dart';

class RestaurantScreen extends StatefulWidget {
  const RestaurantScreen({super.key, required this.restaurant});

  final Restaurant restaurant;

  @override
  State<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends State<RestaurantScreen> {
  FoodMode? _selectedMode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _selectedMode ??= context.read<AppController>().foodMode;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final restaurant = widget.restaurant;
    final mode = _selectedMode ?? FoodMode.all;
    final foods = app.restaurantFoods(restaurant.id, mode: mode);
    final accent = mode == FoodMode.veg ? AppColors.veg : app.accentColor;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 305,
            pinned: true,
            backgroundColor: accent,
            foregroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            actions: [
              IconButton.filledTonal(
                onPressed: () {},
                icon: const Icon(Icons.favorite_border_rounded),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  AppImage(url: restaurant.imageUrl),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black12, Colors.black87],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 18,
                    right: 18,
                    bottom: 22,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        AppImage(
                          url: restaurant.logoUrl.isEmpty
                              ? restaurant.imageUrl
                              : restaurant.logoUrl,
                          width: 66,
                          height: 66,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                restaurant.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 25,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                restaurant.cuisine,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
            sliver: SliverList.list(
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    StatusBadge(label: '★ ${restaurant.rating}', color: AppColors.success),
                    StatusBadge(label: '${restaurant.deliveryMinutes} min', color: accent),
                    StatusBadge(label: '${restaurant.distanceKm} km', color: AppColors.orange),
                    StatusBadge(label: restaurant.offerLabel, color: accent),
                  ],
                ),
                const SizedBox(height: 20),
                _ModeSelector(
                  selected: mode,
                  accent: accent,
                  onChanged: (value) => setState(() => _selectedMode = value),
                ),
                const SizedBox(height: 22),
                PremiumSectionHeader(
                  title: mode == FoodMode.veg
                      ? 'Vegetarian Menu'
                      : mode == FoodMode.nonVeg
                          ? 'Non-Veg Menu'
                          : 'Recommended Menu',
                  subtitle: '${foods.length} dishes available',
                ),
                const SizedBox(height: 12),
                if (foods.isEmpty)
                  SoftCard(
                    child: Column(
                      children: [
                        Icon(Icons.no_food_rounded, color: accent, size: 48),
                        const SizedBox(height: 10),
                        const Text(
                          'No dishes in this selection',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  )
                else
                  for (var index = 0; index < foods.length; index++) ...[
                    _RestaurantFoodCard(
                      food: foods[index],
                      accent: accent,
                      onTap: () => AppRoutes.push(
                        context,
                        FoodDetailsScreen(food: foods[index]),
                      ),
                    ).animate(delay: (45 * index).ms).fadeIn().slideY(begin: .05),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeSelector extends StatelessWidget {
  const _ModeSelector({
    required this.selected,
    required this.accent,
    required this.onChanged,
  });

  final FoodMode selected;
  final Color accent;
  final ValueChanged<FoodMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F3F1),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: FoodMode.values.map((mode) {
          final active = selected == mode;
          final label = mode == FoodMode.all
              ? 'All'
              : mode == FoodMode.veg
                  ? 'Veg'
                  : 'Non-Veg';
          return Expanded(
            child: InkWell(
              onTap: () => onChanged(mode),
              borderRadius: BorderRadius.circular(14),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: active ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: active
                      ? const [
                          BoxShadow(
                            color: AppColors.shadow,
                            blurRadius: 12,
                            offset: Offset(0, 5),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  label,
                  style: TextStyle(
                    color: active ? accent : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _RestaurantFoodCard extends StatelessWidget {
  const _RestaurantFoodCard({
    required this.food,
    required this.accent,
    required this.onTap,
  });

  final FoodItem food;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(10),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AppImage(
                url: food.imageUrl,
                width: 112,
                height: 112,
                borderRadius: BorderRadius.circular(18),
              ),
              Positioned(
                left: 8,
                top: 8,
                child: Container(
                  width: 15,
                  height: 15,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(
                      color: food.isVeg ? AppColors.veg : AppColors.primary,
                    ),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: food.isVeg ? AppColors.veg : AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 5),
                Text(
                  food.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10.5,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '₹${food.price.toStringAsFixed(0)}',
                      style: TextStyle(
                        color: accent,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (food.originalPrice != null) ...[
                      const SizedBox(width: 7),
                      Text(
                        '₹${food.originalPrice!.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                    const Spacer(),
                    StatusBadge(
                      label: '${food.rating.toStringAsFixed(1)} ★',
                      color: AppColors.success,
                    ),
                  ],
                ),
                if (food.offerLabel != null) ...[
                  const SizedBox(height: 7),
                  Text(
                    food.offerLabel!,
                    style: TextStyle(
                      color: accent,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
