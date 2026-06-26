import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_images.dart';
import '../../core/app_routes.dart';
import '../../models/app_preferences.dart';
import '../../state/app_controller.dart';
import '../../widgets/app_image.dart';
import '../../widgets/premium_ui.dart';
import '../../widgets/one_click_brand.dart';
import 'addresses_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final user = app.user;
    final firstName = user?.name.split(' ').first ?? 'Foodie';

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 114),
        physics: const BouncingScrollPhysics(),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  if (user?.avatarUrl.isNotEmpty == true &&
                      user!.avatarUrl != AppImages.profileAvatar)
                    AppImage(
                      url: user!.avatarUrl,
                      width: 74,
                      height: 74,
                      borderRadius: BorderRadius.circular(37),
                    )
                  else
                    AnimatedCartoonImage(
                      url: AppImages.profileCartoon,
                      background: app.accentSoft,
                      size: 74,
                      imageSize: 50,
                      borderRadius: 37,
                    ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: InkWell(
                      onTap: () => AppRoutes.push(context, const EditProfileScreen()),
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: AppColors.border)),
                        child: Icon(Icons.camera_alt_rounded, color: app.accentColor, size: 14),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Hi, $firstName 👋', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(user?.phone ?? '+91 98765 43210', style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5)),
                      Row(
                        children: [
                          Flexible(child: Text(user?.email ?? 'hello@oneclick.app', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5))),
                          const SizedBox(width: 5),
                          InkWell(onTap: () => AppRoutes.push(context, const EditProfileScreen()), child: Icon(Icons.edit_rounded, color: app.accentColor, size: 14)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              WalletPill(balance: app.walletBalance, onTap: () => _showAddMoney(context)),
            ],
          ),
          const SizedBox(height: 16),
          _MembershipCard(accent: app.accentColor),
          const SizedBox(height: 16),
          _WalletOverview(
            balance: app.walletBalance,
            accent: app.accentColor,
            onAddMoney: () => _showAddMoney(context),
          ),
          const SizedBox(height: 16),
          _PremiumBenefitBanner(accent: app.accentColor, onTap: () => _showBenefits(context)),
          const SizedBox(height: 19),
          PremiumSectionHeader(title: 'My Orders', onViewAll: () => app.setShellIndex(3), viewAllLabel: 'View All Orders  →'),
          const SizedBox(height: 12),
          _OrderQuickRow(accent: app.accentColor, orderCount: app.orders.length, onTap: (index) => app.setShellIndex(3)),
          const SizedBox(height: 19),
          const PremiumSectionHeader(title: 'Quick Actions'),
          const SizedBox(height: 12),
          _QuickActions(
            accent: app.accentColor,
            onAddresses: () => AppRoutes.push(context, const AddressesScreen()),
            onPayment: () => _showPaymentMethods(context),
            onMoney: () => _showAddMoney(context),
            onRefer: () => _showReferral(context),
            onPopular: () => app.setShellIndex(0),
          ),
          const SizedBox(height: 19),
          const PremiumSectionHeader(title: 'Account Settings'),
          const SizedBox(height: 12),
          SoftCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _SettingTile(icon: Icons.person_outline_rounded, label: 'Personal Information', onTap: () => AppRoutes.push(context, const EditProfileScreen())),
                const Divider(height: 1, indent: 52),
                _SettingTile(icon: Icons.language_rounded, label: 'Language', trailingText: app.language.shortCode, onTap: () => _showLanguageSheet(context)),
                const Divider(height: 1, indent: 52),
                _SettingTile(icon: Icons.restaurant_menu_rounded, label: 'Food Preference', trailingText: app.foodMode == FoodMode.veg ? 'Veg' : 'Non-veg', onTap: () => _showFoodMode(context)),
                const Divider(height: 1, indent: 52),
                _SettingTile(icon: Icons.notifications_none_rounded, label: 'Notification Preferences', onTap: () => _showNotifications(context)),
                const Divider(height: 1, indent: 52),
                _SettingTile(icon: Icons.shield_outlined, label: 'Privacy & Security', onTap: () => _showInfo(context, 'Privacy & Security')),
                const Divider(height: 1, indent: 52),
                _SettingTile(icon: Icons.support_agent_rounded, label: 'Help & Support', onTap: () => _showSupport(context)),
                const Divider(height: 1, indent: 52),
                _SettingTile(icon: Icons.info_outline_rounded, label: 'About Us', onTap: () => _showInfo(context, 'About One Click')),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SoftCard(
            color: app.accentSoft.withOpacity(.65),
            padding: const EdgeInsets.all(13),
            child: Row(
              children: [
                AppImage(url: AppImages.supportAvatar, width: 52, height: 52, borderRadius: BorderRadius.circular(26)),
                const SizedBox(width: 12),
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Need help?', style: TextStyle(fontWeight: FontWeight.w800)), SizedBox(height: 2), Text('We are here to help you.', style: TextStyle(color: AppColors.textSecondary, fontSize: 10.5))])),
                OutlinedButton(onPressed: () => _showSupport(context), style: OutlinedButton.styleFrom(foregroundColor: app.accentColor, side: BorderSide(color: app.accentColor), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: const Text('Contact Support')),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              onPressed: () => _confirmLogout(context),
              style: FilledButton.styleFrom(backgroundColor: app.accentSoft, foregroundColor: app.accentColor, padding: const EdgeInsets.symmetric(vertical: 15)),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Logout'),
            ),
          ),
        ],
      ),
    );
  }

  static void _showAddMoney(BuildContext context) {
    final textController = TextEditingController(text: '200');
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(sheetContext).bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add Money', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            TextField(controller: textController, keyboardType: TextInputType.number, decoration: const InputDecoration(prefixText: '₹ ', labelText: 'Amount')),
            const SizedBox(height: 14),
            SizedBox(width: double.infinity, child: FilledButton(onPressed: () async { final amount = double.tryParse(textController.text) ?? 0; await sheetContext.read<AppController>().addWalletMoney(amount); if (sheetContext.mounted) Navigator.of(sheetContext).pop(); }, child: const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Text('Add to wallet')))),
          ],
        ),
      ),
    );
  }

  static void _showPaymentMethods(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const Padding(
        padding: EdgeInsets.fromLTRB(18, 0, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: Icon(Icons.account_balance_wallet_rounded), title: Text('One Click Wallet'), subtitle: Text('Use your One Click wallet at checkout')),
            ListTile(leading: Icon(Icons.payments_outlined), title: Text('Cash on Delivery'), subtitle: Text('Pay when your order arrives')),
            ListTile(leading: Icon(Icons.qr_code_2_rounded), title: Text('UPI demo'), subtitle: Text('Simulated local payment option')),
          ],
        ),
      ),
    );
  }

  static void _showReferral(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Refer & Earn'),
        content: const Text('Share code CLICK125. The referral reward is simulated and stored only in this local demo.'),
        actions: [FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Done'))],
      ),
    );
  }

  static void _showBenefits(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const Padding(
        padding: EdgeInsets.fromLTRB(18, 0, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Premium Benefits', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
            SizedBox(height: 14),
            ListTile(leading: Icon(Icons.delivery_dining_rounded), title: Text('Free delivery on eligible orders')),
            ListTile(leading: Icon(Icons.local_offer_rounded), title: Text('Extra member-only discounts')),
            ListTile(leading: Icon(Icons.flash_on_rounded), title: Text('Priority support and faster delivery')),
          ],
        ),
      ),
    );
  }

  static void _showNotifications(BuildContext context) {
    final app = context.read<AppController>();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
          child: SwitchListTile.adaptive(
            value: app.offerAlerts,
            onChanged: (value) async { await app.setOfferAlerts(value); setState(() {}); },
            title: const Text('Offer notifications'),
            subtitle: const Text('Receive simulated alerts when new local offers appear.'),
          ),
        ),
      ),
    );
  }

  static void _showLanguageSheet(BuildContext context) {
    final app = context.read<AppController>();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: AppLanguage.values.map((language) => RadioListTile<AppLanguage>(value: language, groupValue: app.language, onChanged: (value) async { if (value == null) return; await app.setLanguage(value); if (sheetContext.mounted) Navigator.of(sheetContext).pop(); }, title: Text(language.nativeName), subtitle: Text(language.englishName))).toList(),
        ),
      ),
    );
  }

  static void _showFoodMode(BuildContext context) {
    final app = context.read<AppController>();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const <FoodMode>[FoodMode.veg, FoodMode.nonVeg]
              .map(
                (mode) => RadioListTile<FoodMode>(
                  value: mode,
                  groupValue: app.foodMode,
                  activeColor: mode == FoodMode.veg
                      ? AppColors.veg
                      : AppColors.primary,
                  onChanged: (value) async {
                    if (value == null) return;
                    await app.setFoodMode(value);
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                  },
                  title: Text(
                    mode == FoodMode.veg ? 'Veg mode' : 'Non-veg mode',
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  static void _showInfo(BuildContext context, String title) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800)), const SizedBox(height: 10), const Text('This app is a complete local-first Flutter experience. Accounts, preferences, wallet, searches, cart and orders are stored on this device using SharedPreferences.', style: TextStyle(color: AppColors.textSecondary, height: 1.6))]),
      ),
    );
  }

  static void _showSupport(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const Padding(
        padding: EdgeInsets.fromLTRB(18, 0, 18, 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.support_agent_rounded, color: AppColors.primary, size: 58), SizedBox(height: 10), Text('How can we help?', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)), SizedBox(height: 6), Text('Live support is represented by this local help panel. Connect your support backend later.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5))]),
      ),
    );
  }

  static void _confirmLogout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout?'),
        content: const Text('Your local account and saved data will remain on this device.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          FilledButton(onPressed: () async { Navigator.of(context).pop(); await context.read<AppController>().logout(); }, child: const Text('Logout')),
        ],
      ),
    );
  }
}

class _MembershipCard extends StatelessWidget {
  const _MembershipCard({required this.accent});
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 106,
      padding: const EdgeInsets.fromLTRB(15, 13, 14, 11),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF252525), Color(0xFF070707)]),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 20, offset: Offset(0, 10))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(children: [Icon(Icons.workspace_premium_rounded, color: Colors.white70, size: 18), SizedBox(width: 7), Text('SILVER MEMBER', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800))]),
                const SizedBox(height: 7),
                const Text('You are 450 points away from Gold Member', style: TextStyle(color: Colors.white70, fontSize: 10.5)),
                const Spacer(),
                Row(children: [Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: .55, minHeight: 8, backgroundColor: Colors.white24, valueColor: AlwaysStoppedAnimation(accent)))), const SizedBox(width: 12), const Text('550 / 1000 pts', style: TextStyle(color: Colors.white, fontSize: 10.5))]),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(width: 76, height: 76, decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [Color(0xFFFFE6A7), Color(0xFFFF9A26)]), border: Border.all(color: Colors.white, width: 4)), child: const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 38)),
        ],
      ),
    );
  }
}

class _WalletOverview extends StatelessWidget {
  const _WalletOverview({
    required this.balance,
    required this.accent,
    required this.onAddMoney,
  });

  final double balance;
  final Color accent;
  final VoidCallback onAddMoney;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'My Wallet',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 5),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '₹${balance.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppColors.success,
                          fontSize: 24,
                          height: 1,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Total Balance',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: onAddMoney,
                style: OutlinedButton.styleFrom(
                  foregroundColor: accent,
                  side: BorderSide(color: accent.withOpacity(.75)),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                icon: const Icon(Icons.add_rounded, size: 15),
                label: const Text(
                  'Add Money',
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: const [
              Expanded(
                child: _WalletStat(
                  icon: Icons.account_balance_wallet_rounded,
                  value: '₹120.00',
                  label: 'Cash',
                  color: AppColors.success,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _WalletStat(
                  icon: Icons.percent_rounded,
                  value: '₹85.00',
                  label: 'Coupons',
                  color: AppColors.orange,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _WalletStat(
                  icon: Icons.stars_rounded,
                  value: '₹40.00',
                  label: 'Rewards',
                  color: AppColors.gold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WalletStat extends StatelessWidget {
  const _WalletStat({required this.icon, required this.value, required this.label, required this.color});
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(width: 38, height: 38, decoration: BoxDecoration(color: color.withOpacity(.08), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: color, size: 20)),
        const SizedBox(height: 6),
        FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800))),
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 8.8)),
      ],
    );
  }
}

class _PremiumBenefitBanner extends StatelessWidget {
  const _PremiumBenefitBanner({required this.accent, required this.onTap});

  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFEEE2), Color(0xFFFFF8F2)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const OneClickWordmark(fontSize: 15),
          const SizedBox(width: 7),
          Text(
            'PLUS',
            style: TextStyle(
              color: accent,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: .5,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Free delivery, extra discounts & more!',
              maxLines: 2,
              style: TextStyle(
                fontSize: 9.5,
                height: 1.2,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: accent,
              side: BorderSide(color: accent.withOpacity(.45)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Explore  →',
              style: TextStyle(fontSize: 8.8, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderQuickRow extends StatelessWidget {
  const _OrderQuickRow({
    required this.accent,
    required this.orderCount,
    required this.onTap,
  });

  final Color accent;
  final int orderCount;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    const items = <(String, IconData)>[
      ('All Orders', Icons.shopping_bag_outlined),
      ('Ongoing', Icons.delivery_dining_rounded),
      ('Completed', Icons.inventory_2_outlined),
      ('Cancelled', Icons.cancel_outlined),
      ('Returned', Icons.keyboard_return_rounded),
    ];

    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(items.length, (index) {
          final item = items[index];
          return Expanded(
            child: InkWell(
              onTap: () => onTap(index),
              borderRadius: BorderRadius.circular(13),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: Column(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: accent.withOpacity(.055),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(item.$2, color: AppColors.textPrimary, size: 21),
                        ),
                        if (index == 1 && orderCount > 0)
                          Positioned(
                            right: -5,
                            top: -5,
                            child: Container(
                              constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                color: accent,
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(color: Colors.white, width: 1.5),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${orderCount.clamp(1, 9)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 7.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.$1,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 8,
                        height: 1.05,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.accent,
    required this.onAddresses,
    required this.onPayment,
    required this.onMoney,
    required this.onRefer,
    required this.onPopular,
  });

  final Color accent;
  final VoidCallback onAddresses;
  final VoidCallback onPayment;
  final VoidCallback onMoney;
  final VoidCallback onRefer;
  final VoidCallback onPopular;

  @override
  Widget build(BuildContext context) {
    final actions = <(String, IconData, VoidCallback)>[
      ('Addresses', Icons.location_on_outlined, onAddresses),
      ('Payment Methods', Icons.credit_card_outlined, onPayment),
      ('One Click Money', Icons.account_balance_wallet_outlined, onMoney),
      ('Refer & Earn', Icons.card_giftcard_outlined, onRefer),
      ('Popular Restaurants', Icons.favorite_border_rounded, onPopular),
    ];

    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: actions.map((item) {
          return Expanded(
            child: InkWell(
              onTap: item.$3,
              borderRadius: BorderRadius.circular(13),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: Column(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: accent.withOpacity(.055),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(item.$2, color: accent, size: 21),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.$1,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 7.9,
                        height: 1.05,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({required this.icon, required this.label, required this.onTap, this.trailingText});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: Icon(icon, size: 20),
      title: Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [if (trailingText != null) Text(trailingText!, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)), const SizedBox(width: 4), const Icon(Icons.chevron_right_rounded, size: 20)]),
    );
  }
}
