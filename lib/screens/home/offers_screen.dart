import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_images.dart';
import '../../models/app_preferences.dart';
import '../../models/food_item.dart';
import '../../models/offer.dart';
import '../../state/app_controller.dart';
import '../../widgets/app_image.dart';
import '../../widgets/premium_ui.dart';
import '../cart/cart_screen.dart';

class OffersScreen extends StatefulWidget {
  const OffersScreen({super.key});

  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _timer;
  Duration _remaining = const Duration(hours: 10, minutes: 24, seconds: 56);
  String _category = 'All Offers';

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _remaining = _remaining.inSeconds <= 1
            ? const Duration(hours: 12)
            : Duration(seconds: _remaining.inSeconds - 1);
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  List<AppOffer> _filteredOffers(List<AppOffer> source) {
    final query = _searchController.text.trim().toLowerCase();
    return source.where((offer) {
      final matchesSearch = query.isEmpty ||
          offer.title.toLowerCase().contains(query) ||
          offer.description.toLowerCase().contains(query) ||
          offer.code.toLowerCase().contains(query);
      final matchesCategory = _category == 'All Offers' ||
          (_category == 'Free Delivery' && offer.code == 'FREEDEL') ||
          (_category == 'New User' && offer.code == 'FIRST120') ||
          (_category == 'Food Offers' && offer.code != 'FREEDEL');
      return matchesSearch && matchesCategory;
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final accent = app.accentColor;
    final offers = _filteredOffers(app.offers);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 116),
        physics: const BouncingScrollPhysics(),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Offers', style: TextStyle(fontSize: 30, height: 1, fontWeight: FontWeight.w800, letterSpacing: -.7)),
                    SizedBox(height: 5),
                    Text('Best deals & savings for you', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              WalletPill(balance: app.walletBalance, onTap: () => _showWalletInfo(context)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'Search for offers, restaurants or cuisines',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () => _showFilters(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.border),
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                icon: Icon(Icons.tune_rounded, color: accent, size: 19),
                label: const Text('Filters', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _MegaBanner(accent: accent, remaining: _remaining, mode: app.foodMode, onCopy: () => _copy(context, app.isVegMode ? 'GREEN80' : 'MEGA60')),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 20, height: 6, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(4))),
              for (var i = 0; i < 4; i++)
                Container(width: 7, height: 7, margin: const EdgeInsets.only(left: 6), decoration: const BoxDecoration(color: AppColors.border, shape: BoxShape.circle)),
            ],
          ),
          const SizedBox(height: 19),
          PremiumSectionHeader(title: 'Top Offers For You', onViewAll: () => _showAllOffers(context, app.offers)),
          const SizedBox(height: 12),
          if (offers.isEmpty)
            SoftCard(
              child: Column(
                children: [
                  Icon(Icons.local_offer_outlined, size: 45, color: accent),
                  const SizedBox(height: 8),
                  const Text('No matching offers', style: TextStyle(fontWeight: FontWeight.w800)),
                ],
              ),
            )
          else
            SizedBox(
              height: 168,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: offers.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, index) => _OfferCouponCard(
                  offer: offers[index],
                  index: index,
                  onCopy: () => _copy(context, offers[index].code),
                ).animate(delay: (45 * index).ms).fadeIn().slideX(begin: .08),
              ),
            ),
          const SizedBox(height: 20),
          PremiumSectionHeader(title: 'Bank & Payment Offers', onViewAll: () => _showBankOffers(context)),
          const SizedBox(height: 12),
          const _BankOfferRow(),
          const SizedBox(height: 20),
          const PremiumSectionHeader(title: 'Offer Categories'),
          const SizedBox(height: 12),
          _OfferCategories(
            selected: _category,
            accent: accent,
            onChanged: (value) => setState(() => _category = value),
          ),
          const SizedBox(height: 20),
          PremiumSectionHeader(title: 'Exclusive Combos', onViewAll: () => _showCombos(context, app.foods)),
          const SizedBox(height: 12),
          _ComboRow(foods: app.foods, accent: accent, onOrder: () => app.setShellIndex(0)),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: accent.withOpacity(.055),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: accent.withOpacity(.08)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.local_offer_rounded,
                    color: Colors.white,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 11),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Can't find an offer?",
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        "We'll notify you when new offers drop!",
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 9.5,
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => app.setOfferAlerts(!app.offerAlerts),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: accent,
                    side: BorderSide(color: accent.withOpacity(.42)),
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: Icon(
                    app.offerAlerts
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_none_rounded,
                    size: 15,
                  ),
                  label: Text(
                    app.offerAlerts ? 'On' : 'Notify Me',
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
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

  Future<void> _copy(BuildContext context, String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$code copied')));
  }

  void _showFilters(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Filter offers', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            for (final item in const ['All Offers', 'Food Offers', 'Free Delivery', 'New User'])
              RadioListTile<String>(
                value: item,
                groupValue: _category,
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _category = value);
                  Navigator.of(sheetContext).pop();
                },
                title: Text(item),
              ),
          ],
        ),
      ),
    );
  }

  void _showWalletInfo(BuildContext context) {
    final app = context.read<AppController>();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.account_balance_wallet_rounded, color: app.accentColor, size: 52),
            const SizedBox(height: 10),
            Text('₹${app.walletBalance.toStringAsFixed(0)}', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
            const Text('Wallet balance available for local checkout', style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5)),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CartScreen())), child: const Text('Go to cart'))),
          ],
        ),
      ),
    );
  }

  void _showAllOffers(BuildContext context, List<AppOffer> offers) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => SizedBox(
        height: MediaQuery.sizeOf(context).height * .72,
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 30),
          itemCount: offers.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, index) => SoftCard(
            child: Row(
              children: [
                Container(width: 48, height: 48, decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary.withOpacity(.1), borderRadius: BorderRadius.circular(15)), child: Icon(Icons.local_offer_rounded, color: Theme.of(context).colorScheme.primary)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(offers[index].title, style: const TextStyle(fontWeight: FontWeight.w800)), Text(offers[index].description, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5))])),
                TextButton(onPressed: () => _copy(context, offers[index].code), child: Text(offers[index].code)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showBankOffers(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Text('ICICI10, SBICARD10, AXIS10 and PAYTM50 are demo bank offer codes for this local app.', style: TextStyle(height: 1.6)),
      ),
    );
  }

  void _showCombos(BuildContext context, List<FoodItem> foods) {
    context.read<AppController>().setShellIndex(0);
  }
}

class _MegaBanner extends StatelessWidget {
  const _MegaBanner({required this.accent, required this.remaining, required this.mode, required this.onCopy});
  final Color accent;
  final Duration remaining;
  final FoodMode mode;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    String two(int value) => value.toString().padLeft(2, '0');
    final veg = mode == FoodMode.veg;
    final nonVeg = mode == FoodMode.nonVeg;
    final bannerImage = veg ? AppImages.heroVeg : nonVeg ? AppImages.heroNonVeg : AppImages.heroBurger;
    final headline = veg ? 'Up to 50% OFF\n+ Green Delivery' : nonVeg ? 'Up to 60% OFF\n+ Free Delivery' : 'Up to 60% OFF\n+ Free Delivery';
    final code = veg ? 'GREEN80' : 'MEGA60';
    return Container(
      height: 166,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(colors: [accent, Color.lerp(accent, AppColors.orange, .75)!]),
        boxShadow: [BoxShadow(color: accent.withOpacity(.2), blurRadius: 24, offset: const Offset(0, 10))],
      ),
      child: Stack(
        children: [
          Positioned(right: -28, bottom: -18, child: AppImage(url: bannerImage, width: 220, height: 164, borderRadius: BorderRadius.circular(90))),
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              width: 102,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.only(topRight: Radius.circular(24), bottomLeft: Radius.circular(18))),
              child: Column(
                children: [
                  Text('ENDS IN', style: TextStyle(color: accent, fontSize: 8, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Text('${two(remaining.inHours)} : ${two(remaining.inMinutes.remainder(60))} : ${two(remaining.inSeconds.remainder(60))}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 12, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4), decoration: BoxDecoration(color: Colors.white.withOpacity(.22), borderRadius: BorderRadius.circular(8)), child: const Text('MEGA SAVER', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w800))),
                const SizedBox(height: 11),
                Text(headline, style: TextStyle(color: Colors.white, fontSize: 23, height: 1.02, fontWeight: FontWeight.w800)),
                const SizedBox(height: 7),
                const Text('On orders above ₹149', style: TextStyle(color: Colors.white, fontSize: 11)),
                const Spacer(),
                InkWell(
                  onTap: onCopy,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(border: Border.all(color: Colors.white.withOpacity(.8)), borderRadius: BorderRadius.circular(10)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [Text('USE CODE   $code', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)), const SizedBox(width: 8), const Icon(Icons.copy_rounded, color: Colors.white, size: 14)]),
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

class _OfferCouponCard extends StatelessWidget {
  const _OfferCouponCard({
    required this.offer,
    required this.index,
    required this.onCopy,
  });

  final AppOffer offer;
  final int index;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final colors = <Color>[
      const Color(0xFFFFE8E4),
      const Color(0xFFE9F7E9),
      const Color(0xFFF2EAF9),
      const Color(0xFFFFF0D9),
    ];
    final images = <String>[
      AppImages.burgerOne,
      AppImages.paneerOne,
      AppImages.cartoonFastDelivery,
      AppImages.pizzaOne,
    ];
    final tag = index == 2
        ? 'FREE DELIVERY'
        : index == 0
            ? 'FLAT'
            : '30% OFF';

    return Container(
      width: 164,
      padding: const EdgeInsets.fromLTRB(11, 10, 8, 8),
      decoration: BoxDecoration(
        color: colors[index % colors.length],
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -19,
            bottom: -10,
            child: AppImage(
              url: images[index % images.length],
              width: 91,
              height: 82,
              borderRadius: BorderRadius.circular(50),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.75),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  tag,
                  style: const TextStyle(
                    fontSize: 7.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                offer.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.03,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              SizedBox(
                width: 120,
                child: Text(
                  offer.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 9.6, height: 1.2),
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: onCopy,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.90),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        offer.code,
                        style: const TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(Icons.copy_rounded, size: 11),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Valid till 31 May',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 7.7,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BankOfferRow extends StatelessWidget {
  const _BankOfferRow();

  @override
  Widget build(BuildContext context) {
    const banks = <_BankOfferData>[
      _BankOfferData(
        name: 'ICICI Bank',
        code: 'ICICI10',
        asset: AppImages.bankIciciAsset,
        remote: AppImages.bankIciciLogo,
        type: _BankLogoType.icici,
        brand: Color(0xFFF58220),
        background: Color(0xFFFFFAF2),
        description: '10% Instant Discount*',
        detail: 'On ICICI Credit Cards',
      ),
      _BankOfferData(
        name: 'SBI Card',
        code: 'SBICARD10',
        asset: AppImages.bankSbiAsset,
        remote: AppImages.bankSbiLogo,
        type: _BankLogoType.sbi,
        brand: Color(0xFF00A8E0),
        background: Color(0xFFF2FBFF),
        description: '10% Instant Discount*',
        detail: 'On SBI Credit Cards',
      ),
      _BankOfferData(
        name: 'AXIS BANK',
        code: 'AXIS10',
        asset: AppImages.bankAxisAsset,
        remote: AppImages.bankAxisLogo,
        type: _BankLogoType.axis,
        brand: Color(0xFF97144D),
        background: Color(0xFFFFF6F9),
        description: '10% Instant Discount*',
        detail: 'On Axis Bank Cards',
      ),
      _BankOfferData(
        name: 'paytm',
        code: 'PAYTM50',
        asset: AppImages.bankPaytmAsset,
        remote: AppImages.bankPaytmLogo,
        type: _BankLogoType.paytm,
        brand: Color(0xFF00B9F5),
        background: Color(0xFFF3FBFF),
        description: 'Flat ₹50 Cashback',
        detail: 'On Paytm Wallet',
      ),
    ];

    return SizedBox(
      height: 132,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: banks.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, index) {
          final bank = banks[index];
          return Container(
            width: 166,
            padding: const EdgeInsets.fromLTRB(11, 10, 10, 9),
            decoration: BoxDecoration(
              color: bank.background,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: bank.brand.withOpacity(.16)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BankBrandLogo(data: bank),
                const SizedBox(height: 9),
                Text(
                  bank.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.3,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  bank.detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 8.1,
                  ),
                ),
                const Text(
                  'Min. order ₹299',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 7.8,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    const Text(
                      'CODE',
                      style: TextStyle(
                        fontSize: 7.4,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      bank.code,
                      style: TextStyle(
                        color: bank.brand,
                        fontSize: 8.4,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.copy_rounded, color: bank.brand, size: 11),
                  ],
                ),
              ],
            ),
          ).animate(delay: (55 * index).ms).fadeIn().slideX(begin: .08);
        },
      ),
    );
  }
}

enum _BankLogoType { icici, sbi, axis, paytm }

class _BankBrandLogo extends StatelessWidget {
  const _BankBrandLogo({required this.data});

  final _BankOfferData data;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 28,
      child: Image.network(
        data.remote,
        fit: BoxFit.contain,
        alignment: Alignment.centerLeft,
        errorBuilder: (_, __, ___) => Image.asset(
          data.asset,
          fit: BoxFit.contain,
          alignment: Alignment.centerLeft,
          errorBuilder: (_, __, ___) => _BankLogoFallback(data: data),
        ),
      ),
    );
  }
}

class _BankLogoFallback extends StatelessWidget {
  const _BankLogoFallback({required this.data});

  final _BankOfferData data;

  @override
  Widget build(BuildContext context) {
    switch (data.type) {
      case _BankLogoType.icici:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: const Color(0xFFB51E2D),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: const Text(
                'i',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            const SizedBox(width: 7),
            Text(
              'ICICI Bank',
              style: TextStyle(
                color: data.brand,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        );
      case _BankLogoType.sbi:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 23,
              height: 23,
              decoration: const BoxDecoration(
                color: Color(0xFF00A8E0),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.circle_outlined,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 7),
            const Text(
              'SBI Card',
              style: TextStyle(
                color: Color(0xFF1670B8),
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        );
      case _BankLogoType.axis:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.change_history_rounded,
              color: Color(0xFF97144D),
              size: 25,
            ),
            const SizedBox(width: 5),
            const Text(
              'AXIS BANK',
              style: TextStyle(
                color: Color(0xFF97144D),
                fontSize: 10.3,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        );
      case _BankLogoType.paytm:
        return const Text.rich(
          TextSpan(
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
            children: [
              TextSpan(text: 'pay', style: TextStyle(color: Color(0xFF20336B))),
              TextSpan(text: 'tm', style: TextStyle(color: Color(0xFF00B9F5))),
            ],
          ),
        );
    }
  }
}

class _BankOfferData {
  const _BankOfferData({
    required this.name,
    required this.code,
    required this.asset,
    required this.remote,
    required this.type,
    required this.brand,
    required this.background,
    required this.description,
    required this.detail,
  });

  final String name;
  final String code;
  final String asset;
  final String remote;
  final _BankLogoType type;
  final Color brand;
  final Color background;
  final String description;
  final String detail;
}

class _OfferCategories extends StatelessWidget {
  const _OfferCategories({
    required this.selected,
    required this.accent,
    required this.onChanged,
  });

  final String selected;
  final Color accent;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    const data = <(String, String, Color)>[
      ('All Offers', AppImages.cartoonGift, Color(0xFFFFE8E4)),
      ('Food Offers', AppImages.cartoonBurger, Color(0xFFFFF0E5)),
      ('Free Delivery', AppImages.cartoonFastDelivery, Color(0xFFFFEDEA)),
      ('Bank Offers', AppImages.cartoonCard, Color(0xFFEAF3FF)),
      ('Wallet Offers', AppImages.cartoonWallet, Color(0xFFFFF3DF)),
      ('New User', AppImages.cartoonGift, Color(0xFFFFEAF2)),
    ];

    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: data.length,
        separatorBuilder: (_, __) => const SizedBox(width: 15),
        itemBuilder: (_, index) {
          final item = data[index];
          final active = selected == item.$1;
          return InkWell(
            onTap: () => onChanged(item.$1),
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              width: 67,
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: active ? accent.withOpacity(.10) : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: active ? accent.withOpacity(.34) : Colors.transparent,
                      ),
                    ),
                    child: AnimatedCartoonImage(
                      url: item.$2,
                      background: item.$3,
                      size: 44,
                      imageSize: 30,
                      borderRadius: 16,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.$1,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: active ? accent : AppColors.textPrimary,
                      fontSize: 8.5,
                      height: 1.05,
                      fontWeight: active ? FontWeight.w800 : FontWeight.w600,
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

class _ComboRow extends StatelessWidget {
  const _ComboRow({required this.foods, required this.accent, required this.onOrder});
  final List<FoodItem> foods;
  final Color accent;
  final VoidCallback onOrder;

  @override
  Widget build(BuildContext context) {
    final selected = foods.take(3).toList(growable: false);
    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: selected.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, index) {
          final food = selected[index];
          final colors = <Color>[const Color(0xFFFFE6C2), const Color(0xFFFFE8DE), const Color(0xFFE6F4DF)];
          return Container(
            width: 184,
            padding: const EdgeInsets.fromLTRB(13, 11, 8, 9),
            decoration: BoxDecoration(color: colors[index % colors.length], borderRadius: BorderRadius.circular(20)),
            child: Stack(
              children: [
                Positioned(right: -8, bottom: 6, child: AppImage(url: food.imageUrl, width: 96, height: 96, borderRadius: BorderRadius.circular(55))),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4), decoration: BoxDecoration(color: Colors.white.withOpacity(.65), borderRadius: BorderRadius.circular(7)), child: Text(index == 0 ? 'BEST VALUE' : index == 1 ? 'SUPER SAVER' : 'MEAL DEAL', style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w800))),
                    const SizedBox(height: 8),
                    SizedBox(width: 110, child: Text('${food.name} Combo', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, height: 1.1, fontWeight: FontWeight.w800))),
                    const SizedBox(height: 5),
                    const Text('+ Side + Drink', style: TextStyle(fontSize: 10.5)),
                    const Spacer(),
                    Text('₹${(food.price + 50).toStringAsFixed(0)}', style: TextStyle(color: accent, fontSize: 17, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 5),
                    SizedBox(height: 29, child: FilledButton(onPressed: onOrder, style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 13), backgroundColor: Colors.white, foregroundColor: accent), child: const Text('Order Now', style: TextStyle(fontSize: 10)))),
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
