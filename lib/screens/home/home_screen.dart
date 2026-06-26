import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_images.dart';
import '../../core/app_routes.dart';
import '../../models/app_preferences.dart';
import '../../models/food_item.dart';
import '../../models/offer.dart';
import '../../models/restaurant.dart';
import '../../state/app_controller.dart';
import '../../widgets/app_image.dart';
import '../../widgets/premium_ui.dart';
import '../../widgets/one_click_brand.dart';
import '../restaurant/food_details_screen.dart';
import '../restaurant/restaurant_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _heroController = PageController();
  Timer? _heroTimer;
  int _heroIndex = 0;
  final Set<String> _savedRestaurants = <String>{};

  @override
  void initState() {
    super.initState();
    _heroTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_heroController.hasClients) return;
      final next = (_heroIndex + 1) % 3;
      _heroController.animateToPage(
        next,
        duration: const Duration(milliseconds: 620),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _heroTimer?.cancel();
    _heroController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final foods = app.foods;
    final restaurants = app.restaurants;
    final accent = app.accentColor;
    final preferredOfferCodes = app.foodMode == FoodMode.veg
        ? const <String>{'GREEN80', 'SAVE150', 'FREEDEL'}
        : const <String>{'FIRST120', 'PARTY100', 'FREEDEL'};
    final preferredOffers = app.offers
        .where((offer) => preferredOfferCodes.contains(offer.code))
        .take(3)
        .toList(growable: false);
    final topOffers = preferredOffers.isNotEmpty
        ? preferredOffers
        : app.offers.take(3).toList(growable: false);

    return SafeArea(
      bottom: false,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          // React only to direct vertical user scrolling. Horizontal carousels
          // and the automatic hero PageView must never move the navigation bar.
          if (notification.depth != 0 ||
              notification.metrics.axis != Axis.vertical) {
            return false;
          }

          if (notification is UserScrollNotification) {
            context.read<AppController>().setNavBarVisible(
                  notification.direction == ScrollDirection.idle,
                );
          } else if (notification is ScrollEndNotification) {
            context.read<AppController>().setNavBarVisible(true);
          }
          return false;
        },
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 118),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  _LocationHeader(
                    accent: accent,
                    walletBalance: app.walletBalance,
                    language: app.language,
                    onWalletTap: () => _showWalletSheet(context),
                    onLanguageTap: () => _showLanguageSheet(context),
                  ),
                  const SizedBox(height: 18),
                  _SearchModeRow(
                    hint: app.tr('search'),
                    accent: accent,
                    mode: app.foodMode,
                    onSearchTap: () => app.setShellIndex(1),
                    onModeTap: () {
                      HapticFeedback.selectionClick();
                      _showModeSheet(context);
                    },
                  ),
                  const SizedBox(height: 18),
                  _HeroArea(
                    controller: _heroController,
                    index: _heroIndex,
                    accent: accent,
                    mode: app.foodMode,
                    onChanged: (value) {
                      if (!mounted) return;
                      setState(() => _heroIndex = value);
                    },
                    onOfferTap: () {
                      HapticFeedback.selectionClick();
                      app.setShellIndex(2);
                    },
                    onCopyCode: (code) => _copyCode(context, code),
                  ),
                  const SizedBox(height: 18),
                  _QuickCategories(
                    foods: foods,
                    accent: accent,
                    onTap: (category) => _openFoodCollection(
                      context,
                      category,
                      foods.where((food) =>
                          category == 'Fast Delivery' ||
                          category == 'More' ||
                          food.category.toLowerCase().contains(
                                category.toLowerCase().replaceAll('s', ''),
                              )).toList(),
                    ),
                  ),
                  const SizedBox(height: 23),
                  PremiumSectionHeader(
                    title: app.tr('mind'),
                    onViewAll: () => _openFoodCollection(context, 'Food collections', foods),
                  ),
                  const SizedBox(height: 12),
                  _MindCollections(
                    accent: accent,
                    onTap: (title) => _openFoodCollection(context, title, foods),
                  ),
                  const SizedBox(height: 23),
                  PremiumSectionHeader(
                    title: 'Top Offers For You',
                    onViewAll: () => app.setShellIndex(2),
                  ),
                  const SizedBox(height: 12),
                  _TopOfferRow(
                    offers: topOffers,
                    accent: accent,
                    onCopy: (offer) => _copyCoupon(context, offer),
                  ),
                  const SizedBox(height: 23),
                  PremiumSectionHeader(
                    title: app.tr('popular'),
                    onViewAll: () => _openRestaurantCollection(context, restaurants),
                  ),
                  const SizedBox(height: 12),
                  if (restaurants.isEmpty)
                    const _PremiumEmptyState(
                      icon: Icons.storefront_rounded,
                      title: 'No outlets available nearby',
                      subtitle: 'We will show outlets here as soon as they are available.',
                    )
                  else
                    SizedBox(
                      height: 224,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: restaurants.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final restaurant = restaurants[index];
                          return _PopularRestaurantCard(
                            restaurant: restaurant,
                            saved: _savedRestaurants.contains(restaurant.id),
                            onSave: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                if (!_savedRestaurants.add(restaurant.id)) {
                                  _savedRestaurants.remove(restaurant.id);
                                }
                              });
                            },
                            onTap: () {
                              HapticFeedback.selectionClick();
                              AppRoutes.push(
                                context,
                                RestaurantScreen(restaurant: restaurant),
                              );
                            },
                          )
                              .animate(delay: (50 * index).ms)
                              .fadeIn()
                              .slideX(begin: .08);
                        },
                      ),
                    ),
                  const SizedBox(height: 26),
                  PremiumSectionHeader(
                    title: 'Popular Foods Near You',
                    subtitle: 'Fresh picks loved around your neighbourhood',
                    onViewAll: () => _openFoodCollection(
                      context,
                      'Popular foods near you',
                      foods,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _PopularFoodsNearYou(foods: foods, accent: accent),
                  const SizedBox(height: 24),
                  _ProfessionalHomeFooter(
                    accent: accent,
                    isVeg: app.foodMode == FoodMode.veg,
                    onExplore: () => app.setShellIndex(1),
                  ),
                  const SizedBox(height: 18),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _copyCoupon(BuildContext context, AppOffer offer) =>
      _copyCode(context, offer.code);

  Future<void> _copyCode(BuildContext context, String code) async {
    final normalizedCode = code.trim();
    if (normalizedCode.isEmpty) return;

    HapticFeedback.mediumImpact();
    await Clipboard.setData(ClipboardData(text: normalizedCode));
    if (!context.mounted) return;

    final accent = context.read<AppController>().accentColor;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          backgroundColor: AppColors.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accent.withOpacity(.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check_rounded, color: accent, size: 20),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  '$normalizedCode copied to clipboard',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  void _openFoodCollection(
    BuildContext context,
    String title,
    List<FoodItem> source,
  ) {
    AppRoutes.push(
      context,
      _FoodCollectionScreen(title: title, foods: source),
    );
  }

  void _openRestaurantCollection(
    BuildContext context,
    List<Restaurant> restaurants,
  ) {
    AppRoutes.push(
      context,
      _RestaurantCollectionScreen(restaurants: restaurants),
    );
  }

  void _showWalletSheet(BuildContext context) {
    final amountController = TextEditingController(text: '100');
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          22,
          4,
          22,
          MediaQuery.viewInsetsOf(sheetContext).bottom + 24,
        ),
        child: Consumer<AppController>(
          builder: (context, app, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'My Wallet',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Available balance ₹${app.walletBalance.toStringAsFixed(0)}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Amount to add',
                  prefixText: '₹ ',
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final amount = double.tryParse(amountController.text) ?? 0;
                    await app.addWalletMoney(amount);
                    if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Add money'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Notifications', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            _NotificationTile(
              icon: Icons.local_offer_rounded,
              title: '60% OFF is live',
              subtitle: 'Use FIRST120 on your next local order.',
              color: context.read<AppController>().accentColor,
            ),
            const SizedBox(height: 10),
            const _NotificationTile(
              icon: Icons.delivery_dining_rounded,
              title: 'Faster delivery nearby',
              subtitle: 'Selected restaurants can deliver in 20–30 minutes.',
              color: AppColors.orange,
            ),
          ],
        ),
      ),
    );
  }

  void _showModeSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        final app = sheetContext.watch<AppController>();
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Food preference', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              const Text(
                'Every food, restaurant and offer section follows this selection.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
              ),
              const SizedBox(height: 16),
              for (final mode in FoodMode.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: RadioListTile<FoodMode>(
                    value: mode,
                    groupValue: app.foodMode,
                    onChanged: (value) async {
                      if (value == null) return;
                      await app.setFoodMode(value);
                      if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                    },
                    activeColor: mode == FoodMode.veg ? AppColors.veg : AppColors.primary,
                    tileColor: mode == app.foodMode ? app.accentSoft : const Color(0xFFFFFBFA),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(color: mode == app.foodMode ? app.accentColor : AppColors.border),
                    ),
                    title: Text(
                      mode == FoodMode.all
                          ? 'All food'
                          : mode == FoodMode.veg
                              ? 'Veg only'
                              : 'Non-veg only',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      mode == FoodMode.all
                          ? 'Show complete menus'
                          : mode == FoodMode.veg
                              ? 'Green theme and vegetarian items'
                              : 'Red theme and non-vegetarian items',
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _showLanguageSheet(BuildContext context) {
    final imageByLanguage = <AppLanguage, String>{
      AppLanguage.english: AppImages.languageEnglish,
      AppLanguage.hindi: AppImages.languageHindi,
      AppLanguage.punjabi: AppImages.languagePunjabi,
      AppLanguage.bengali: AppImages.languageBengali,
      AppLanguage.telugu: AppImages.languageTelugu,
      AppLanguage.tamil: AppImages.languageTamil,
    };
    AppLanguage selected = context.read<AppController>().language;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          top: false,
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * .78,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text('Select Language', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
                      ),
                      IconButton(onPressed: () => Navigator.of(sheetContext).pop(), icon: const Icon(Icons.close_rounded)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      itemCount: AppLanguage.values.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, index) {
                        final language = AppLanguage.values[index];
                        final active = selected == language;
                        return InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => setSheetState(() => selected = language),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            height: 92,
                            decoration: BoxDecoration(
                              color: active ? context.read<AppController>().accentSoft : const Color(0xFFFFFBFA),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: active ? context.read<AppController>().accentColor : AppColors.border,
                              ),
                            ),
                            child: Row(
                              children: [
                                const SizedBox(width: 14),
                                Icon(
                                  active ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                                  color: active ? context.read<AppController>().accentColor : AppColors.textSecondary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(language.nativeName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                                      Text(language.englishName, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                    ],
                                  ),
                                ),
                                ClipRRect(
                                  borderRadius: const BorderRadius.horizontal(right: Radius.circular(19)),
                                  child: AppImage(
                                    url: imageByLanguage[language]!,
                                    width: 130,
                                    height: 92,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ).animate(delay: (45 * index).ms).fadeIn().slideX(begin: .08);
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () async {
                        await context.read<AppController>().setLanguage(selected);
                        if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 15),
                        child: Text('Apply language'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LocationHeader extends StatelessWidget {
  const _LocationHeader({
    required this.accent,
    required this.walletBalance,
    required this.language,
    required this.onWalletTap,
    required this.onLanguageTap,
  });

  final Color accent;
  final double walletBalance;
  final AppLanguage language;
  final VoidCallback onWalletTap;
  final VoidCallback onLanguageTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 360;
        return SizedBox(
          height: compact ? 80 : 88,
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: compact ? 58 : 64,
                    height: compact ? 58 : 64,
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: accent.withOpacity(.16)),
                      boxShadow: [
                        BoxShadow(
                          color: accent.withOpacity(.15),
                          blurRadius: 22,
                          offset: const Offset(0, 9),
                        ),
                      ],
                    ),
                    child: const OneClickAssetLogo(
                      width: 50,
                      height: 50,
                      showWordmarkFallback: false,
                    ),
                  ),
                  Positioned(
                    right: -4,
                    bottom: -3,
                    child: Container(
                      width: 23,
                      height: 23,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2.5),
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: Colors.white,
                        size: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const OneClickWordmark(fontSize: 13.5),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Flexible(
                          child: Text(
                            'Salt Lake City',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 17.5,
                              height: 1,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -.35,
                            ),
                          ),
                        ),
                        const SizedBox(width: 3),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: accent,
                          size: 19,
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'BD Block, Sector 1, Kolkata',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onLanguageTap,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: compact ? 42 : 46,
                  height: compact ? 42 : 46,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.shadow,
                        blurRadius: 14,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    language.shortCode,
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w900,
                      fontSize: 10.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (compact)
                InkWell(
                  onTap: onWalletTap,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 50,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.account_balance_wallet_rounded,
                          color: accent,
                          size: 17,
                        ),
                        Text(
                          '₹${walletBalance.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 7.5,
                            height: 1,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                WalletPill(balance: walletBalance, onTap: onWalletTap),
            ],
          ),
        );
      },
    );
  }
}

class _SearchModeRow extends StatelessWidget {
  const _SearchModeRow({
    required this.hint,
    required this.accent,
    required this.mode,
    required this.onSearchTap,
    required this.onModeTap,
  });

  final String hint;
  final Color accent;
  final FoodMode mode;
  final VoidCallback onSearchTap;
  final VoidCallback onModeTap;

  @override
  Widget build(BuildContext context) {
    final isVeg = mode == FoodMode.veg;
    final isAll = mode == FoodMode.all;
    final modeColor = isVeg
        ? AppColors.veg
        : isAll
            ? accent
            : AppColors.primary;
    final modeLabel = isVeg
        ? 'VEG\nMODE'
        : isAll
            ? 'ALL\nFOOD'
            : 'NON-VEG\nMODE';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            child: InkWell(
              onTap: onSearchTap,
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 56,
                padding: const EdgeInsets.fromLTRB(15, 0, 11, 0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 18,
                      offset: Offset(0, 7),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      color: AppColors.textPrimary,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        hint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.3,
                        ),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 24,
                      color: AppColors.border,
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.mic_none_rounded, color: accent, size: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Semantics(
          button: true,
          label: 'Open food preference selector',
          child: InkWell(
            onTap: onModeTap,
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 62,
              height: 56,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    modeLabel,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(
                      color: modeColor,
                      fontSize: 8.2,
                      height: .94,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    width: 38,
                    height: 20,
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      color: modeColor.withOpacity(.18),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: modeColor.withOpacity(.22)),
                    ),
                    alignment: isVeg
                        ? Alignment.centerRight
                        : isAll
                            ? Alignment.center
                            : Alignment.centerLeft,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      width: 15,
                      height: 15,
                      decoration: BoxDecoration(
                        color: modeColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: modeColor.withOpacity(.28),
                            blurRadius: 7,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroArea extends StatelessWidget {
  const _HeroArea({
    required this.controller,
    required this.index,
    required this.accent,
    required this.mode,
    required this.onChanged,
    required this.onOfferTap,
    required this.onCopyCode,
  });

  final PageController controller;
  final int index;
  final Color accent;
  final FoodMode mode;
  final ValueChanged<int> onChanged;
  final VoidCallback onOfferTap;
  final ValueChanged<String> onCopyCode;

  @override
  Widget build(BuildContext context) {
    final isVeg = mode == FoodMode.veg;
    final banners = <_HeroData>[
      _HeroData(
        image: isVeg ? AppImages.heroVeg : AppImages.heroNonVeg,
        eyebrow: isVeg ? 'GREEN EXCLUSIVE' : 'EXCLUSIVE OFFER',
        title: isVeg ? '50% OFF\nUP TO ₹120' : '60% OFF\nUP TO ₹120',
        subtitle: isVeg
            ? 'On your first 3 vegetarian orders'
            : 'On your first 3 non-veg orders',
        code: isVeg ? 'GREEN80' : 'FIRST120',
      ),
      _HeroData(
        image: isVeg ? AppImages.healthyMind : AppImages.offerPizza,
        eyebrow: isVeg ? 'FRESH VEG PICKS' : 'PIZZA PARTY',
        title: isVeg ? 'FLAT ₹80\nOFF TODAY' : 'FLAT ₹100\nOFF TONIGHT',
        subtitle:
            isVeg ? 'On healthy orders above ₹249' : 'On orders above ₹299',
        code: isVeg ? 'FRESH80' : 'PARTY100',
      ),
      _HeroData(
        image: isVeg ? AppImages.paneerOne : AppImages.offerBiryani,
        eyebrow: isVeg ? 'PLANT POWER' : 'ROYAL PICKS',
        title: 'UP TO ₹150\nOFF',
        subtitle: isVeg
            ? 'On selected vegetarian kitchens'
            : 'On selected kitchens',
        code: 'SAVE150',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 355;
        final height = compact ? 148.0 : 160.0;

        return Column(
          children: [
            SizedBox(
              height: height,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: compact ? 69 : 68,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: PageView.builder(
                        controller: controller,
                        onPageChanged: onChanged,
                        itemCount: banners.length,
                        itemBuilder: (_, bannerIndex) => _HeroBanner(
                          data: banners[bannerIndex],
                          accent: accent,
                          onTap: onOfferTap,
                          onCopyCode: onCopyCode,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    flex: compact ? 31 : 32,
                    child: _DeliveryInfoCard(
                      accent: accent,
                      compact: compact,
                      onTap: onOfferTap,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 9),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                banners.length,
                (dotIndex) => AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  width: dotIndex == index ? 20 : 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: dotIndex == index ? accent : AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DeliveryInfoCard extends StatelessWidget {
  const _DeliveryInfoCard({
    required this.accent,
    required this.compact,
    required this.onTap,
  });

  final Color accent;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final backgroundTint = Color.alphaBlend(
      accent.withOpacity(.028),
      Colors.white,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: backgroundTint,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: accent.withOpacity(.10),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2D160F).withOpacity(.07),
                blurRadius: 20,
                offset: const Offset(0, 9),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = constraints.maxWidth;
              final cardHeight = constraints.maxHeight;
              final riderWidth = (cardWidth * .56).clamp(48.0, 70.0);

              return Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white,
                            backgroundTint,
                            accent.withOpacity(.035),
                          ],
                          stops: const [0, .58, 1],
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _DeliveryMapPainter(accent),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    right: 8,
                    top: 11,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Delivery in',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textPrimary.withOpacity(.90),
                            fontSize: compact ? 9.4 : 10.4,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -.12,
                          ),
                        ),
                        const SizedBox(height: 3),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '25–30 min',
                            style: TextStyle(
                              color: accent,
                              fontSize: compact ? 16.4 : 18.4,
                              height: 1,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -.55,
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                'Live tracking',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.textSecondary.withOpacity(.92),
                                  fontSize: compact ? 7.9 : 8.6,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 3),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 13,
                              color: accent.withOpacity(.72),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 6,
                    bottom: 4,
                    child: AppImage(
                      url: AppImages.cartoonFastDelivery,
                      width: riderWidth,
                      height: riderWidth * .72,
                      fit: BoxFit.contain,
                    )
                        .animate(
                          onPlay: (controller) =>
                              controller.repeat(reverse: true),
                        )
                        .moveY(
                          begin: 0,
                          end: -2,
                          duration: 1600.ms,
                          curve: Curves.easeInOutSine,
                        ),
                  ),
                  Positioned(
                    right: 8,
                    bottom: 7,
                    child: Container(
                      width: compact ? 20 : 22,
                      height: compact ? 20 : 22,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(.94),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: accent.withOpacity(.12),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: accent.withOpacity(.10),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: compact ? 11 : 12,
                        color: accent,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DeliveryMapPainter extends CustomPainter {
  const _DeliveryMapPainter(this.accent);

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final shortest = size.shortestSide;
    final globeRadius = shortest * .34;
    final globeCenter = Offset(
      size.width * .77,
      size.height * .73,
    );

    final globeFill = Paint()
      ..color = accent.withOpacity(.025)
      ..style = PaintingStyle.fill;
    final globeStroke = Paint()
      ..color = accent.withOpacity(.13)
      ..strokeWidth = 1.15
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final globeDetail = Paint()
      ..color = accent.withOpacity(.075)
      ..strokeWidth = .85
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(globeCenter, globeRadius, globeFill);
    canvas.drawCircle(globeCenter, globeRadius, globeStroke);

    final globeRect = Rect.fromCircle(
      center: globeCenter,
      radius: globeRadius,
    );

    canvas.save();
    canvas.clipPath(Path()..addOval(globeRect));

    canvas.drawOval(
      Rect.fromCenter(
        center: globeCenter,
        width: globeRadius * .74,
        height: globeRadius * 2.05,
      ),
      globeDetail,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: globeCenter,
        width: globeRadius * 1.46,
        height: globeRadius * 2.05,
      ),
      globeDetail,
    );

    for (final factor in <double>[-.42, 0, .42]) {
      final y = globeCenter.dy + globeRadius * factor;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(globeCenter.dx, y),
          width: globeRadius * (factor == 0 ? 1.90 : 1.58),
          height: globeRadius * .40,
        ),
        globeDetail,
      );
    }

    final landPaint = Paint()
      ..color = accent.withOpacity(.035)
      ..style = PaintingStyle.fill;

    final landOne = Path()
      ..moveTo(globeCenter.dx - globeRadius * .62,
          globeCenter.dy - globeRadius * .25)
      ..cubicTo(
        globeCenter.dx - globeRadius * .34,
        globeCenter.dy - globeRadius * .52,
        globeCenter.dx - globeRadius * .18,
        globeCenter.dy - globeRadius * .30,
        globeCenter.dx - globeRadius * .05,
        globeCenter.dy - globeRadius * .04,
      )
      ..cubicTo(
        globeCenter.dx - globeRadius * .30,
        globeCenter.dy + globeRadius * .08,
        globeCenter.dx - globeRadius * .52,
        globeCenter.dy + globeRadius * .08,
        globeCenter.dx - globeRadius * .62,
        globeCenter.dy - globeRadius * .25,
      )
      ..close();

    final landTwo = Path()
      ..moveTo(globeCenter.dx + globeRadius * .04,
          globeCenter.dy - globeRadius * .48)
      ..cubicTo(
        globeCenter.dx + globeRadius * .30,
        globeCenter.dy - globeRadius * .50,
        globeCenter.dx + globeRadius * .52,
        globeCenter.dy - globeRadius * .20,
        globeCenter.dx + globeRadius * .38,
        globeCenter.dy + globeRadius * .02,
      )
      ..cubicTo(
        globeCenter.dx + globeRadius * .22,
        globeCenter.dy + globeRadius * .20,
        globeCenter.dx + globeRadius * .02,
        globeCenter.dy + globeRadius * .04,
        globeCenter.dx + globeRadius * .04,
        globeCenter.dy - globeRadius * .48,
      )
      ..close();

    canvas.drawPath(landOne, landPaint);
    canvas.drawPath(landTwo, landPaint);
    canvas.restore();

    final routePaint = Paint()
      ..color = accent.withOpacity(.26)
      ..strokeWidth = 1.55
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final route = Path()
      ..moveTo(size.width * .28, size.height * .84)
      ..cubicTo(
        size.width * .42,
        size.height * .70,
        size.width * .52,
        size.height * .83,
        size.width * .62,
        size.height * .68,
      )
      ..cubicTo(
        size.width * .70,
        size.height * .55,
        size.width * .67,
        size.height * .42,
        size.width * .73,
        size.height * .32,
      );

    canvas.drawPath(route, routePaint);

    final start = Offset(size.width * .28, size.height * .84);
    canvas.drawCircle(
      start,
      3.1,
      Paint()..color = accent.withOpacity(.38),
    );
    canvas.drawCircle(
      start,
      6.4,
      Paint()
        ..color = accent.withOpacity(.075)
        ..style = PaintingStyle.fill,
    );

    final pinCenter = Offset(
      size.width * .75,
      size.height * .25,
    );
    final pinWidth = shortest * .105;
    final pinHeight = shortest * .145;

    final pinPath = Path()
      ..moveTo(pinCenter.dx, pinCenter.dy + pinHeight * .62)
      ..cubicTo(
        pinCenter.dx - pinWidth * .22,
        pinCenter.dy + pinHeight * .30,
        pinCenter.dx - pinWidth * .52,
        pinCenter.dy,
        pinCenter.dx - pinWidth * .52,
        pinCenter.dy - pinHeight * .26,
      )
      ..cubicTo(
        pinCenter.dx - pinWidth * .52,
        pinCenter.dy - pinHeight * .60,
        pinCenter.dx - pinWidth * .25,
        pinCenter.dy - pinHeight * .78,
        pinCenter.dx,
        pinCenter.dy - pinHeight * .78,
      )
      ..cubicTo(
        pinCenter.dx + pinWidth * .25,
        pinCenter.dy - pinHeight * .78,
        pinCenter.dx + pinWidth * .52,
        pinCenter.dy - pinHeight * .60,
        pinCenter.dx + pinWidth * .52,
        pinCenter.dy - pinHeight * .26,
      )
      ..cubicTo(
        pinCenter.dx + pinWidth * .52,
        pinCenter.dy,
        pinCenter.dx + pinWidth * .22,
        pinCenter.dy + pinHeight * .30,
        pinCenter.dx,
        pinCenter.dy + pinHeight * .62,
      )
      ..close();

    canvas.drawShadow(
      pinPath,
      accent.withOpacity(.20),
      4,
      false,
    );
    canvas.drawPath(
      pinPath,
      Paint()
        ..color = accent.withOpacity(.74)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      Offset(pinCenter.dx, pinCenter.dy - pinHeight * .28),
      pinWidth * .16,
      Paint()..color = Colors.white.withOpacity(.98),
    );

    final halo = Paint()
      ..color = accent.withOpacity(.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(pinCenter, pinWidth * .82, halo);
    canvas.drawCircle(pinCenter, pinWidth * 1.06, halo);
  }

  @override
  bool shouldRepaint(covariant _DeliveryMapPainter oldDelegate) =>
      oldDelegate.accent != accent;
}

class _HeroData {
  const _HeroData({
    required this.image,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.code,
  });

  final String image;
  final String eyebrow;
  final String title;
  final String subtitle;
  final String code;
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.data,
    required this.accent,
    required this.onTap,
    required this.onCopyCode,
  });

  final _HeroData data;
  final Color accent;
  final VoidCallback onTap;
  final ValueChanged<String> onCopyCode;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 235;
          return Stack(
            fit: StackFit.expand,
            children: [
              AppImage(url: data.image),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      accent.withOpacity(.96),
                      accent.withOpacity(.72),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  narrow ? 14 : 17,
                  14,
                  10,
                  12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.eyebrow,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 7.8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: narrow ? 18 : 21,
                        height: .98,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      data.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                      ),
                    ),
                    const Spacer(),
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        onTap: () => onCopyCode(data.code),
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                data.code,
                                style: TextStyle(
                                  color: accent,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(Icons.copy_rounded, color: accent, size: 12),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QuickCategories extends StatelessWidget {
  const _QuickCategories({
    required this.foods,
    required this.accent,
    required this.onTap,
  });

  final List<FoodItem> foods;
  final Color accent;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final categories = <_QuickCategory>[
      _QuickCategory(
        'Fast Delivery',
        AppImages.cartoonFastDelivery,
        '20–30 mins',
        accent.withOpacity(.10),
      ),
      const _QuickCategory('Burgers', AppImages.cartoonBurger, '', Color(0xFFFFEEE8)),
      const _QuickCategory('Pizza', AppImages.cartoonPizza, '', Color(0xFFFFF0E8)),
      const _QuickCategory('Biryani', AppImages.cartoonBiryani, '', Color(0xFFFFF4DE)),
      const _QuickCategory('Desserts', AppImages.cartoonDessert, '', Color(0xFFFFEAF1)),
      const _QuickCategory('Thali', AppImages.cartoonThali, '', Color(0xFFFFF3D9)),
      const _QuickCategory('Rolls', AppImages.cartoonRolls, '', Color(0xFFEAF7EE)),
      const _QuickCategory('Chinese', AppImages.cartoonChineseBowl, '', Color(0xFFFFEEE1)),
      const _QuickCategory('More', '', '', Color(0xFFF4F1EF)),
    ];

    final visibleCategories = categories.where((category) {
      if (category.title == 'Fast Delivery' || category.title == 'More') {
        return true;
      }
      final normalized = category.title.toLowerCase().replaceAll('s', '');
      return foods.any(
        (food) => food.category.toLowerCase().contains(normalized),
      );
    }).toList(growable: false);

    return SizedBox(
      height: 88,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: visibleCategories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, index) {
          final category = visibleCategories[index];
          return InkWell(
            onTap: () => onTap(category.title),
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              width: 60,
              child: Column(
                children: [
                  if (category.title == 'More')
                    const _SoftMoreDots()
                  else
                    AnimatedCartoonImage(
                      url: category.image,
                      background: category.background,
                      size: 50,
                      imageSize: 35,
                      borderRadius: 17,
                    ),
                  const SizedBox(height: 5),
                  Text(
                    category.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 9,
                      height: 1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (category.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      category.subtitle,
                      maxLines: 1,
                      style: TextStyle(
                        color: accent,
                        fontSize: 7.2,
                        height: 1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SoftMoreDots extends StatelessWidget {
  const _SoftMoreDots();

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<AppController>().accentColor;
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: accent.withOpacity(.075),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: accent.withOpacity(.12)),
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          3,
          (index) => Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: accent.withOpacity(.82),
              shape: BoxShape.circle,
            ),
          )
              .animate(
                delay: (index * 120).ms,
                onPlay: (controller) => controller.repeat(reverse: true),
              )
              .scale(
                begin: const Offset(.72, .72),
                end: const Offset(1.18, 1.18),
              ),
        ),
      ),
    );
  }
}

class _QuickCategory {
  const _QuickCategory(
    this.title,
    this.image,
    this.subtitle,
    this.background,
  );

  final String title;
  final String image;
  final String subtitle;
  final Color background;
}

class _MindCollections extends StatelessWidget {
  const _MindCollections({required this.accent, required this.onTap});

  final Color accent;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    const cards = <_MindData>[
      _MindData(
        'Healthy',
        '& Nutrition',
        AppImages.healthyMind,
        Color(0xFFE9F6E1),
        Color(0xFF1AA64A),
      ),
      _MindData(
        'Luxury',
        'Dining',
        AppImages.luxuryDining,
        Color(0xFFFFECCC),
        Color(0xFFFFA000),
      ),
      _MindData(
        'Late Night',
        'Cravings',
        AppImages.lateNight,
        Color(0xFFFFE6EE),
        Color(0xFFE33763),
      ),
      _MindData(
        'Party',
        'Time',
        AppImages.partyTime,
        Color(0xFFE8F2FF),
        Color(0xFF5A92D6),
      ),
    ];

    return SizedBox(
      height: 145,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: cards.length,
        separatorBuilder: (_, __) => const SizedBox(width: 11),
        itemBuilder: (_, index) {
          final card = cards[index];
          return InkWell(
            onTap: () => onTap(card.title),
            borderRadius: BorderRadius.circular(19),
            child: Container(
              width: 137,
              padding: const EdgeInsets.fromLTRB(12, 12, 7, 7),
              decoration: BoxDecoration(
                color: card.background,
                borderRadius: BorderRadius.circular(19),
              ),
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned(
                    right: -12,
                    bottom: -12,
                    child: AppImage(
                      url: card.image,
                      width: 96,
                      height: 86,
                      borderRadius: BorderRadius.circular(48),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        card.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.05,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        card.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.05,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: 27,
                        height: 27,
                        decoration: BoxDecoration(
                          color: card.buttonColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 15,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ).animate(delay: (50 * index).ms).fadeIn().slideX(begin: .08);
        },
      ),
    );
  }
}

class _MindData {
  const _MindData(
    this.title,
    this.subtitle,
    this.image,
    this.background,
    this.buttonColor,
  );

  final String title;
  final String subtitle;
  final String image;
  final Color background;
  final Color buttonColor;
}

class _TopOfferRow extends StatelessWidget {
  const _TopOfferRow({
    required this.offers,
    required this.accent,
    required this.onCopy,
  });

  final List<AppOffer> offers;
  final Color accent;
  final ValueChanged<AppOffer> onCopy;

  @override
  Widget build(BuildContext context) {
    if (offers.isEmpty) {
      return const _PremiumEmptyState(
        icon: Icons.local_offer_outlined,
        title: 'Fresh offers are coming soon',
        subtitle: 'New outlet and delivery offers will appear here automatically.',
        compact: true,
      );
    }

    final isVeg = accent == AppColors.veg;
    final secondary = isVeg ? const Color(0xFF52C77E) : const Color(0xFFFF7A43);
    final colors = <Color>[
      isVeg ? const Color(0xFFEAF8EF) : const Color(0xFFFFEAE6),
      isVeg ? const Color(0xFFF0FAF3) : const Color(0xFFFFF0E5),
      Colors.white,
    ];
    String imageFor(AppOffer offer, int index) {
      if (offer.code == 'FREEDEL') return AppImages.cartoonFastDelivery;
      if (offer.code == 'FIRST120') return AppImages.happyUser;
      if (offer.code == 'GREEN80') return AppImages.saladOne;
      if (offer.code == 'SAVE150') return isVeg ? AppImages.paneerOne : AppImages.biryaniOne;
      return isVeg ? AppImages.paneerOne : AppImages.burgerOne;
    }

    return SizedBox(
      height: 128,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: offers.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, index) {
          final offer = offers[index];
          final isFreeDelivery = offer.code == 'FREEDEL';
          return Container(
            width: 176,
            padding: const EdgeInsets.fromLTRB(11, 11, 7, 8),
            decoration: BoxDecoration(
              color: isFreeDelivery ? Colors.white : colors[index % colors.length],
              borderRadius: BorderRadius.circular(17),
              border: Border.all(
                color: isFreeDelivery
                    ? accent.withOpacity(.18)
                    : Colors.transparent,
              ),
              boxShadow: isFreeDelivery
                  ? const [
                      BoxShadow(
                        color: AppColors.shadow,
                        blurRadius: 14,
                        offset: Offset(0, 5),
                      ),
                    ]
                  : null,
            ),
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  right: -13,
                  bottom: -14,
                  child: AppImage(
                    url: imageFor(offer, index),
                    width: 94,
                    height: 80,
                    borderRadius: BorderRadius.circular(46),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 106,
                      child: _ModeGradientText(
                        offer.title,
                        colors: [accent, secondary],
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    SizedBox(
                      width: 108,
                      child: Text(
                        offer.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 8.5,
                          height: 1.2,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () => onCopy(offer),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.9),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              offer.code,
                              style: const TextStyle(
                                fontSize: 8.2,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Icon(Icons.copy_rounded, size: 10.5),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ModeGradientText extends StatelessWidget {
  const _ModeGradientText(
    this.text, {
    required this.colors,
    this.fontSize = 14,
  });

  final String text;
  final List<Color> colors;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => LinearGradient(colors: colors).createShader(bounds),
      child: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          height: 1.05,
          fontWeight: FontWeight.w900,
          letterSpacing: -.2,
        ),
      ),
    );
  }
}

class _PopularRestaurantCard extends StatelessWidget {
  const _PopularRestaurantCard({required this.restaurant, required this.saved, required this.onSave, required this.onTap});
  final Restaurant restaurant;
  final bool saved;
  final VoidCallback onSave;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 236,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AppImage(url: restaurant.imageUrl, width: 236, height: 137, borderRadius: BorderRadius.circular(18)),
                Positioned(
                  right: 10,
                  top: 10,
                  child: InkWell(
                    onTap: onSave,
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(color: Colors.black.withOpacity(.26), shape: BoxShape.circle),
                      child: Icon(saved ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: Colors.white, size: 21),
                    ),
                  ),
                ),
                Positioned(
                  right: 9,
                  top: 101,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                    child: Text('${restaurant.deliveryMinutes} mins', style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                AppImage(url: restaurant.logoUrl.isEmpty ? restaurant.imageUrl : restaurant.logoUrl, width: 34, height: 34, borderRadius: BorderRadius.circular(11)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(restaurant.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800))),
                          const Icon(Icons.star_rounded, color: AppColors.success, size: 15),
                          Text(restaurant.rating.toStringAsFixed(1), style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700)),
                        ],
                      ),
                      Text(restaurant.cuisine, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9.5, color: AppColors.textSecondary)),
                      Text('₹${restaurant.costForOne.toStringAsFixed(0)} for one', style: const TextStyle(fontSize: 9.5, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PopularFoodsNearYou extends StatelessWidget {
  const _PopularFoodsNearYou({required this.foods, required this.accent});

  final List<FoodItem> foods;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final visibleFoods = foods.take(8).toList(growable: false);
    if (visibleFoods.isEmpty) {
      return const _PremiumEmptyState(
        icon: Icons.restaurant_menu_rounded,
        title: 'No foods for this preference yet',
        subtitle: 'Try another food preference or check again shortly.',
        compact: true,
      );
    }

    return SizedBox(
      height: 218,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: visibleFoods.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final food = visibleFoods[index];
          return _NearbyFoodCard(food: food, accent: accent)
              .animate(delay: (45 * index).ms)
              .fadeIn(duration: 360.ms)
              .slideX(begin: .06, end: 0);
        },
      ),
    );
  }
}

class _NearbyFoodCard extends StatelessWidget {
  const _NearbyFoodCard({required this.food, required this.accent});

  final FoodItem food;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final favourite = app.isFavourite(food.id);

    return SizedBox(
      width: 176,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: () => AppRoutes.push(
            context,
            FoodDetailsScreen(food: food),
          ),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    AppImage(
                      url: food.imageUrl,
                      width: 176,
                      height: 122,
                    ),
                    Positioned(
                      left: 9,
                      bottom: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(.68),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          food.offerLabel ?? 'POPULAR',
                          maxLines: 1,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 8,
                      top: 8,
                      child: InkWell(
                        onTap: () => app.toggleFavourite(food.id),
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 31,
                          height: 31,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            favourite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: accent,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          food.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          food.category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 9.2,
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '₹${food.price.toStringAsFixed(0)}',
                                maxLines: 1,
                                style: TextStyle(
                                  color: accent,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.star_rounded,
                              color: AppColors.gold,
                              size: 14,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              food.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Icon(
                              Icons.schedule_rounded,
                              color: AppColors.textSecondary,
                              size: 13,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '${food.preparationMinutes}m',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 8.8,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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

class _ProfessionalHomeFooter extends StatefulWidget {
  const _ProfessionalHomeFooter({
    required this.accent,
    required this.isVeg,
    required this.onExplore,
  });

  final Color accent;
  final bool isVeg;
  final VoidCallback onExplore;

  @override
  State<_ProfessionalHomeFooter> createState() =>
      _ProfessionalHomeFooterState();
}

class _ProfessionalHomeFooterState extends State<_ProfessionalHomeFooter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4500),
    )..repeat(reverse: true);
    _glow = CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Indian Classical & Premium Modern Palette
    final deep = widget.isVeg
        ? const Color(0xFF0F3B24) // Deep Emerald
        : const Color(0xFF4A1515); // Rich Maroon
    final mid = widget.isVeg
        ? const Color(0xFF2E7D4C)
        : const Color(0xFF8B2525);
    final soft = widget.isVeg
        ? const Color(0xFFE8F5E9)
        : const Color(0xFFFCEEED);
    final gold = const Color(0xFFD4AF37); // Classic Indian Gold Accent

    return AnimatedContainer(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      height: 336,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: deep.withOpacity(.10)),
        boxShadow: [
          BoxShadow(
            color: deep.withOpacity(.08),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            soft.withOpacity(.25),
            mid.withOpacity(.10),
            deep.withOpacity(.15),
          ],
          stops: const [0, .35, .70, 1],
        ),
      ),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // Image highlighted at the lower half, dimming upwards
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 180,
            child: AnimatedBuilder(
              animation: _glow,
              builder: (context, child) => Opacity(
                opacity: .45 + (_glow.value * .15), // Elegant, breathing glow
                child: child,
              ),
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.white12,
                    Colors.white60,
                    Colors.white,
                  ],
                  stops: [0.0, 0.4, 0.75, 1.0],
                ).createShader(bounds),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColorFiltered(
                      colorFilter: ColorFilter.mode(
                        deep.withOpacity(0.35),
                        BlendMode.srcATop,
                      ),
                      child: const AppImage(
                        url: "https://plus.unsplash.com/premium_photo-1697729441569-f706fdd1f71c?w=900&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8dGFqJTIwbWFoYWwlMjBvdXRsaW5lfGVufDB8fDB8fHww",
                        fit: BoxFit.cover,
                      ),
                    ),
                    // Premium Indian Classical Gold Accent Line
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 1.5,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              gold.withOpacity(0.5),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Content overlay
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 0),
            child: Column(
              children: [
                const OneClickWordmark(fontSize: 29, centered: true),
                const SizedBox(height: 9),
                Text(
                  widget.isVeg
                      ? 'Pure vegetarian food, prepared with care.'
                      : 'Classic Indian flavours, delivered with care.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: deep,
                    fontSize: 14,
                    height: 1.3,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.15,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Trusted kitchens  •  Quality checks  •  Reliable delivery',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    _ClassicFooterPoint(
                      icon: Icons.verified_rounded,
                      label: 'Quality checked',
                      color: deep,
                    ),
                    _ClassicFooterPoint(
                      icon: Icons.restaurant_rounded,
                      label: 'Freshly prepared',
                      color: gold, // Indian gold accent
                    ),
                    _ClassicFooterPoint(
                      icon: Icons.delivery_dining_rounded,
                      label: 'Delivered efficiently',
                      color: deep,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: gold.withOpacity(0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      )
                    ]
                  ),
                  child: TextButton.icon(
                    onPressed: widget.onExplore,
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.85),
                      foregroundColor: deep,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(color: gold.withOpacity(0.3)),
                      )
                    ),
                    icon: Icon(Icons.explore_rounded, color: gold, size: 24),
                    label: const Text(
                      'Explore food near you',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ClassicFooterPoint extends StatelessWidget {
  const _ClassicFooterPoint({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withOpacity(.09),
              shape: BoxShape.circle,
              border: Border.all(color: color.withOpacity(.18)),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 8,
              height: 1.1,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterFeature extends StatelessWidget {
  const _FooterFeature({
    required this.width,
    required this.image,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final double width;
  final String image;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Row(
        children: [
          AnimatedCartoonImage(
            url: image,
            background: color.withOpacity(.09),
            size: 36,
            imageSize: 25,
            borderRadius: 12,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 9.1,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 7.6,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class _PremiumEmptyState extends StatelessWidget {
  const _PremiumEmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<AppController>().accentColor;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 16 : 20,
        vertical: compact ? 15 : 22,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withOpacity(.12)),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: compact ? 42 : 48,
            height: compact ? 42 : 48,
            decoration: BoxDecoration(
              color: accent.withOpacity(.09),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: accent, size: compact ? 21 : 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.icon, required this.title, required this.subtitle, required this.color});
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(13),
      child: Row(
        children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: color)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 2), Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11))])),
        ],
      ),
    );
  }
}

class _FoodCollectionScreen extends StatelessWidget {
  const _FoodCollectionScreen({required this.title, required this.foods});
  final String title;
  final List<FoodItem> foods;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: foods.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(18),
              child: Center(
                child: _PremiumEmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No matching foods found',
                  subtitle: 'Try another collection or explore all available foods.',
                ),
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 760
                    ? 4
                    : constraints.maxWidth >= 520
                        ? 3
                        : 2;
                return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
            physics: const BouncingScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: columns == 2 ? .72 : .78,
            ),
                  itemCount: foods.length,
                  itemBuilder: (_, index) {
                    final food = foods[index];
                    return InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        AppRoutes.push(
                          context,
                          FoodDetailsScreen(food: food),
                        );
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: SoftCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: AppImage(
                                url: food.imageUrl,
                                width: double.infinity,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(20),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(11),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    food.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '₹${food.price.toStringAsFixed(0)}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.star_rounded,
                                        color: AppColors.success,
                                        size: 15,
                                      ),
                                      const SizedBox(width: 2),
                                      Text(
                                        food.rating.toStringAsFixed(1),
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}

class _RestaurantCollectionScreen extends StatelessWidget {
  const _RestaurantCollectionScreen({required this.restaurants});
  final List<Restaurant> restaurants;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Popular restaurants')),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
        itemCount: restaurants.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (_, index) {
          final restaurant = restaurants[index];
          return SoftCard(
            padding: const EdgeInsets.all(10),
            onTap: () {
              HapticFeedback.selectionClick();
              AppRoutes.push(
                context,
                RestaurantScreen(restaurant: restaurant),
              );
            },
            child: Row(
              children: [
                AppImage(url: restaurant.imageUrl, width: 94, height: 94, borderRadius: BorderRadius.circular(16)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(restaurant.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(restaurant.cuisine, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                      const SizedBox(height: 7),
                      Wrap(
                        spacing: 10,
                        runSpacing: 5,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.schedule_rounded,
                                size: 14,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${restaurant.deliveryMinutes}–${restaurant.deliveryMinutes + 5} min',
                                style: const TextStyle(fontSize: 10.5),
                              ),
                            ],
                          ),
                          Text(
                            '₹${restaurant.costForOne.toStringAsFixed(0)} for one',
                            style: const TextStyle(fontSize: 10.5),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Text(restaurant.offerLabel, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 11, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          );
        },
      ),
    );
  }
}