import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_images.dart';
import '../../core/app_routes.dart';
import '../../models/food_item.dart';
import '../../models/restaurant.dart';
import '../../state/app_controller.dart';
import '../../widgets/app_image.dart';
import '../../widgets/premium_ui.dart';
import '../restaurant/food_details_screen.dart';
import '../restaurant/restaurant_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  List<FoodItem> _foodResults(List<FoodItem> foods) {
    final query = _controller.text.trim().toLowerCase();
    if (query.isEmpty) return const <FoodItem>[];
    return foods.where((food) {
      return food.name.toLowerCase().contains(query) ||
          food.category.toLowerCase().contains(query) ||
          food.description.toLowerCase().contains(query);
    }).toList(growable: false);
  }

  List<Restaurant> _restaurantResults(List<Restaurant> restaurants) {
    final query = _controller.text.trim().toLowerCase();
    if (query.isEmpty) return const <Restaurant>[];
    return restaurants.where((restaurant) {
      return restaurant.name.toLowerCase().contains(query) ||
          restaurant.cuisine.toLowerCase().contains(query);
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final accent = app.accentColor;
    final foodResults = _foodResults(app.foods);
    final restaurantResults = _restaurantResults(app.restaurants);
    final searching = _controller.text.trim().isNotEmpty;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 114),
        physics: const BouncingScrollPhysics(),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Search', style: TextStyle(fontSize: 27, height: 1, fontWeight: FontWeight.w800, letterSpacing: -.7)),
                    SizedBox(height: 5),
                    Text('Find your favorite food and restaurants', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => _showMapSheet(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.border),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  backgroundColor: Colors.white,
                ),
                icon: Icon(Icons.map_outlined, color: accent, size: 20),
                label: const Text('Map', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(21),
              border: Border.all(color: AppColors.border),
              boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 22, offset: Offset(0, 8))],
            ),
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              onChanged: (_) => setState(() {}),
              onSubmitted: (value) => app.addRecentSearch(value),
              decoration: InputDecoration(
                hintText: app.tr('search'),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textPrimary),
                suffixIcon: Padding(
                  padding: const EdgeInsets.all(7),
                  child: InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Voice search is simulated in this local build.')));
                    },
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                      child: const Icon(Icons.mic_rounded, color: Colors.white, size: 21),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (searching) ...[
            const SizedBox(height: 22),
            PremiumSectionHeader(
              title: 'Search results',
              subtitle: '${foodResults.length + restaurantResults.length} matches',
            ),
            const SizedBox(height: 12),
            if (foodResults.isEmpty && restaurantResults.isEmpty)
              SoftCard(
                child: Column(
                  children: [
                    Icon(Icons.search_off_rounded, size: 46, color: accent),
                    const SizedBox(height: 10),
                    const Text('No matches found', style: TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    const Text('Try another dish, cuisine or restaurant.', style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5)),
                  ],
                ),
              )
            else ...[
              for (final restaurant in restaurantResults)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _PopularRestaurantTile(restaurant: restaurant),
                ),
              if (foodResults.isNotEmpty)
                SizedBox(
                  height: 176,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: foodResults.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, index) => _FoodSearchCard(food: foodResults[index]),
                  ),
                ),
            ],
          ] else ...[
            const SizedBox(height: 20),
            Row(
              children: [
                const Expanded(child: Text('Recent Searches', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
                TextButton(onPressed: app.recentSearches.isEmpty ? null : app.clearRecentSearches, child: Text('Clear all', style: TextStyle(color: accent, fontWeight: FontWeight.w700))),
              ],
            ),
            const SizedBox(height: 8),
            if (app.recentSearches.isEmpty)
              const Text('Your recent searches will appear here.', style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5))
            else
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: app.recentSearches.map((value) {
                  return InkWell(
                    onTap: () {
                      _controller.text = value;
                      _controller.selection = TextSelection.collapsed(offset: value.length);
                      app.addRecentSearch(value);
                      setState(() {});
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 120),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(color: app.accentSoft.withOpacity(.65), borderRadius: BorderRadius.circular(14)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.history_rounded, color: accent, size: 18),
                          const SizedBox(width: 8),
                          Flexible(child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600))),
                          const SizedBox(width: 8),
                          GestureDetector(onTap: () => app.removeRecentSearch(value), child: const Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 16)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            const SizedBox(height: 21),
            PremiumSectionHeader(
              title: 'Trending Searches 🔥',
              onViewAll: () => _openTrending(context, app.foods),
              viewAllLabel: 'View all',
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 174,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: app.foods.take(6).length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, index) {
                  final food = app.foods[index];
                  return _TrendingCard(food: food, rank: index + 1);
                },
              ),
            ),
            const SizedBox(height: 25),
            PremiumSectionHeader(
              title: 'Browse by Cuisine',
              onViewAll: () => _showCuisineSheet(context),
              viewAllLabel: 'View all',
            ),
            const SizedBox(height: 12),
            _CuisineRow(onTap: (value) {
              _controller.text = value;
              setState(() {});
              app.addRecentSearch(value);
            }),
            const SizedBox(height: 21),
            const PremiumSectionHeader(title: 'Popular Restaurants'),
            const SizedBox(height: 12),
            SoftCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var index = 0; index < app.restaurants.length; index++) ...[
                    _PopularRestaurantTile(restaurant: app.restaurants[index]),
                    if (index != app.restaurants.length - 1) const Divider(height: 1, indent: 114),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            _ExploreCollectionBanner(accent: accent, onTap: () => _openTrending(context, app.foods)),
          ],
        ],
      ),
    );
  }

  void _showMapSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 174,
              decoration: BoxDecoration(
                color: context.read<AppController>().accentSoft,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(Icons.map_rounded, size: 120, color: context.read<AppController>().accentColor.withOpacity(.18)),
                  Icon(Icons.location_on_rounded, size: 54, color: context.read<AppController>().accentColor),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text('Restaurant map preview', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            const Text('This local build simulates nearby restaurants without a live maps SDK.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  void _showCuisineSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: const ['North Indian', 'Chinese', 'South Indian', 'Fast Food', 'Continental', 'Desserts', 'Japanese', 'Italian']
              .map((item) => Chip(label: Text(item)))
              .toList(),
        ),
      ),
    );
  }

  void _openTrending(BuildContext context, List<FoodItem> foods) {
    AppRoutes.push(context, _SearchFoodList(title: 'Trending food', foods: foods));
  }
}

class _TrendingCard extends StatelessWidget {
  const _TrendingCard({required this.food, required this.rank});
  final FoodItem food;
  final int rank;

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<AppController>().accentColor;
    final colors = <Color>[const Color(0xFFFFECE5), const Color(0xFFFFEAF0), const Color(0xFFEAF7E9), const Color(0xFFF2EAF9)];
    return InkWell(
      onTap: () => AppRoutes.push(context, FoodDetailsScreen(food: food)),
      borderRadius: BorderRadius.circular(17),
      child: Container(
        width: 148,
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 0),
        decoration: BoxDecoration(color: colors[(rank - 1) % colors.length], borderRadius: BorderRadius.circular(17)),
        child: Stack(
          children: [
            Positioned(right: -10, bottom: -8, child: AppImage(url: food.imageUrl, width: 112, height: 104, borderRadius: BorderRadius.circular(52))),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$rank', style: TextStyle(color: accent, fontSize: 23, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(food.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, height: 1.15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Row(children: [Icon(Icons.local_fire_department_rounded, color: accent, size: 14), const SizedBox(width: 3), Text('${12 - rank}K+ searches', style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w600))]),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideX(begin: .08);
  }
}

class _CuisineRow extends StatelessWidget {
  const _CuisineRow({required this.onTap});

  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    const data = <(String, String, Color)>[
      ('North Indian', AppImages.cartoonNorthIndian, Color(0xFFFFF1DF)),
      ('Chinese', AppImages.cartoonChinese, Color(0xFFFFEDE7)),
      ('South Indian', AppImages.cartoonSouthIndian, Color(0xFFFFF4DE)),
      ('Fast Food', AppImages.cartoonFastFood, Color(0xFFFFE9E5)),
      ('Continental', AppImages.cartoonContinental, Color(0xFFEAF3FF)),
      ('Desserts', AppImages.cartoonDessert, Color(0xFFFFEAF1)),
    ];

    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: data.length,
        separatorBuilder: (_, __) => const SizedBox(width: 13),
        itemBuilder: (_, index) {
          final item = data[index];
          return InkWell(
            onTap: () => onTap(item.$1),
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              width: 69,
              child: Column(
                children: [
                  AnimatedCartoonImage(
                    url: item.$2,
                    background: item.$3,
                    size: 56,
                    imageSize: 38,
                    borderRadius: 18,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.$1,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 8.8,
                      height: 1.05,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PopularRestaurantTile extends StatelessWidget {
  const _PopularRestaurantTile({required this.restaurant});
  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<AppController>().accentColor;
    return InkWell(
      onTap: () => AppRoutes.push(context, RestaurantScreen(restaurant: restaurant)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            AppImage(url: restaurant.logoUrl.isEmpty ? restaurant.imageUrl : restaurant.logoUrl, width: 72, height: 72, borderRadius: BorderRadius.circular(15)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [Expanded(child: Text(restaurant.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800))), StatusBadge(label: '${restaurant.rating.toStringAsFixed(1)} ★', color: AppColors.success)]),
                  const SizedBox(height: 4),
                  Text(restaurant.cuisine, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)),
                  const SizedBox(height: 3),
                  Row(children: [const Icon(Icons.schedule_rounded, size: 13, color: AppColors.textSecondary), const SizedBox(width: 4), Text('${restaurant.deliveryMinutes}–${restaurant.deliveryMinutes + 5} min  •  ₹${restaurant.costForOne.toStringAsFixed(0)} for one', style: const TextStyle(color: AppColors.textSecondary, fontSize: 9.5))]),
                  const SizedBox(height: 5),
                  Text(restaurant.offerLabel, style: TextStyle(color: accent, fontSize: 10.5, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _FoodSearchCard extends StatelessWidget {
  const _FoodSearchCard({required this.food});
  final FoodItem food;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => AppRoutes.push(context, FoodDetailsScreen(food: food)),
      borderRadius: BorderRadius.circular(17),
      child: SizedBox(
        width: 150,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppImage(url: food.imageUrl, width: 150, height: 122, borderRadius: BorderRadius.circular(17)),
            const SizedBox(height: 7),
            Text(food.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text('₹${food.price.toStringAsFixed(0)}  •  ${food.rating.toStringAsFixed(1)} ★', style: TextStyle(color: context.read<AppController>().accentColor, fontSize: 10.5, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _ExploreCollectionBanner extends StatelessWidget {
  const _ExploreCollectionBanner({required this.accent, required this.onTap});
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      color: accent.withOpacity(.06),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      child: Row(
        children: [
          Container(width: 55, height: 55, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.shopping_bag_rounded, color: Colors.white, size: 30)),
          const SizedBox(width: 14),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Explore Collections', style: TextStyle(fontWeight: FontWeight.w800)), SizedBox(height: 3), Text('Handpicked meals, combos and cuisines for you.', style: TextStyle(color: AppColors.textSecondary, fontSize: 10.5))])),
          OutlinedButton(onPressed: onTap, style: OutlinedButton.styleFrom(foregroundColor: accent, side: BorderSide(color: accent), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))), child: const Text('Explore Now')),
        ],
      ),
    );
  }
}

class _SearchFoodList extends StatelessWidget {
  const _SearchFoodList({required this.title, required this.foods});
  final String title;
  final List<FoodItem> foods;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
        itemCount: foods.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, index) {
          final food = foods[index];
          return SoftCard(
            onTap: () => AppRoutes.push(context, FoodDetailsScreen(food: food)),
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                AppImage(url: food.imageUrl, width: 86, height: 86, borderRadius: BorderRadius.circular(16)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(food.name, style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 4), Text(food.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5)), const SizedBox(height: 6), Text('₹${food.price.toStringAsFixed(0)}  •  ${food.rating.toStringAsFixed(1)} ★', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700, fontSize: 11))])),
              ],
            ),
          );
        },
      ),
    );
  }
}
