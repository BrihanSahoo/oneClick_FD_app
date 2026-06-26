import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_images.dart';
import '../../core/formatters.dart';
import '../../models/food_order.dart';
import '../../state/app_controller.dart';
import '../../widgets/app_image.dart';
import '../../widgets/premium_ui.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _tab = 'All Orders';

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final orders = app.orders;
    final ongoing = orders.where((order) => !_isDelivered(order) && !_isCancelled(order)).toList();
    final completed = orders.where(_isDelivered).toList();
    final cancelled = orders.where(_isCancelled).toList();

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
                    Text('My Orders', style: TextStyle(fontSize: 30, height: 1, fontWeight: FontWeight.w800, letterSpacing: -.7)),
                    SizedBox(height: 5),
                    Text('Track, reorder and enjoy your favorite meals', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              WalletPill(balance: app.walletBalance, onTap: () => _showWallet(context)),
            ],
          ),
          const SizedBox(height: 22),
          _OrderTabs(
            selected: _tab,
            ongoingCount: ongoing.length,
            onChanged: (value) => setState(() => _tab = value),
          ),
          const SizedBox(height: 18),
          _FreeDeliveryBanner(
            accent: app.accentColor,
            onExplore: () => app.setShellIndex(2),
          ),
          const SizedBox(height: 19),
          if (_tab == 'All Orders' || _tab == 'Ongoing') ...[
            PremiumSectionHeader(
              title: 'Ongoing Orders',
              onViewAll: ongoing.isEmpty ? null : () => setState(() => _tab = 'Ongoing'),
              viewAllLabel: 'View all →',
            ),
            const SizedBox(height: 12),
            if (ongoing.isEmpty)
              const _EmptyOrderState(label: 'No ongoing orders right now.')
            else
              for (final order in ongoing) ...[
                _OngoingOrderCard(
                  order: order,
                  onTrack: () => _showTracking(context, order),
                  onCancel: () => _confirmCancel(context, order),
                ),
                const SizedBox(height: 13),
              ],
            const SizedBox(height: 10),
          ],
          if (_tab == 'All Orders' || _tab == 'Completed') ...[
            PremiumSectionHeader(
              title: 'Completed Orders',
              onViewAll: completed.isEmpty ? null : () => setState(() => _tab = 'Completed'),
              viewAllLabel: 'View all →',
            ),
            const SizedBox(height: 12),
            if (completed.isEmpty)
              const _EmptyOrderState(label: 'Completed orders will appear here.')
            else
              for (final order in completed) ...[
                _HistoryOrderCard(
                  order: order,
                  accent: app.accentColor,
                  onReorder: () => _reorder(context, order),
                  onReview: () => _showReview(context, order),
                ),
                const SizedBox(height: 11),
              ],
            const SizedBox(height: 10),
          ],
          if (_tab == 'All Orders' || _tab == 'Cancelled') ...[
            PremiumSectionHeader(
              title: 'Cancelled Orders',
              onViewAll: cancelled.isEmpty ? null : () => setState(() => _tab = 'Cancelled'),
              viewAllLabel: 'View all →',
            ),
            const SizedBox(height: 12),
            if (cancelled.isEmpty)
              const _EmptyOrderState(label: 'No cancelled orders.')
            else
              for (final order in cancelled) ...[
                _CancelledOrderCard(order: order, onDetails: () => _showOrderDetails(context, order)),
                const SizedBox(height: 11),
              ],
          ],
          if (_tab == 'Returned')
            const _EmptyOrderState(label: 'You have no returned orders.'),
          const SizedBox(height: 18),
          SoftCard(
            color: app.accentSoft.withOpacity(.7),
            onTap: () => _showSupport(context),
            child: Row(
              children: [
                Icon(Icons.support_agent_rounded, color: app.accentColor, size: 32),
                const SizedBox(width: 12),
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Need help with your order?', style: TextStyle(fontWeight: FontWeight.w800)), SizedBox(height: 2), Text('Chat with our local support demo', style: TextStyle(color: AppColors.textSecondary, fontSize: 10.5))])),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _isDelivered(FoodOrder order) => order.status.toLowerCase() == 'delivered';
  bool _isCancelled(FoodOrder order) => order.status.toLowerCase() == 'cancelled';

  Future<void> _reorder(BuildContext context, FoodOrder order) async {
    final error = await context.read<AppController>().reorder(order);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error ?? 'Items added to your cart')));
  }

  void _confirmCancel(BuildContext context, FoodOrder order) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel this order?'),
        content: const Text('The local order status will be changed to Cancelled.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Keep order')),
          FilledButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await context.read<AppController>().cancelOrder(order.id);
            },
            child: const Text('Cancel order'),
          ),
        ],
      ),
    );
  }

  void _showTracking(BuildContext context, FoodOrder order) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 176,
              decoration: BoxDecoration(color: context.read<AppController>().accentSoft, borderRadius: BorderRadius.circular(24)),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(Icons.map_rounded, size: 140, color: context.read<AppController>().accentColor.withOpacity(.14)),
                  Positioned(left: 55, bottom: 48, child: Icon(Icons.restaurant_rounded, color: context.read<AppController>().accentColor, size: 35)),
                  Positioned(right: 55, top: 48, child: Icon(Icons.home_rounded, color: AppColors.success, size: 35)),
                  Icon(Icons.delivery_dining_rounded, color: context.read<AppController>().accentColor, size: 45),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(order.status, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('${order.restaurantName} • Order #${order.id}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
            const SizedBox(height: 16),
            _ProgressTrack(status: order.status),
          ],
        ),
      ),
    );
  }

  void _showReview(BuildContext context, FoodOrder order) {
    int rating = 5;
    showDialog<void>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Rate ${order.restaurantName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) => IconButton(onPressed: () => setDialogState(() => rating = index + 1), icon: Icon(index < rating ? Icons.star_rounded : Icons.star_border_rounded, color: AppColors.gold))),
              ),
              const TextField(maxLines: 3, decoration: InputDecoration(hintText: 'Share your experience')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Later')),
            FilledButton(onPressed: () { Navigator.of(context).pop(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Review saved locally for this session.'))); }, child: const Text('Submit')),
          ],
        ),
      ),
    );
  }

  void _showOrderDetails(BuildContext context, FoodOrder order) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(order.restaurantName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(order.items.map((item) => '${item.quantity} × ${item.food.name}').join('\n'), style: const TextStyle(height: 1.6)),
            const Divider(height: 24),
            Text('Total: ${Formatters.money(order.total)}', style: const TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }

  void _showSupport(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const Padding(
        padding: EdgeInsets.fromLTRB(18, 0, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.support_agent_rounded, size: 56, color: AppColors.primary),
            SizedBox(height: 10),
            Text('Local Support', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
            SizedBox(height: 6),
            Text('This offline demo stores support actions locally. Connect a backend later for live chat.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5)),
          ],
        ),
      ),
    );
  }

  void _showWallet(BuildContext context) {
    final app = context.read<AppController>();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Wallet balance: ₹${app.walletBalance.toStringAsFixed(0)}')));
  }
}

class _OrderTabs extends StatelessWidget {
  const _OrderTabs({required this.selected, required this.ongoingCount, required this.onChanged});
  final String selected;
  final int ongoingCount;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    const tabs = <String>['All Orders', 'Ongoing', 'Completed', 'Cancelled', 'Returned'];
    final accent = context.watch<AppController>().accentColor;
    return SizedBox(
      height: 45,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 20),
        itemBuilder: (_, index) {
          final item = tabs[index];
          final active = selected == item;
          return InkWell(
            onTap: () => onChanged(item),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(item, style: TextStyle(color: active ? accent : AppColors.textSecondary, fontSize: 11.5, fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
                    if (item == 'Ongoing' && ongoingCount > 0) ...[
                      const SizedBox(width: 5),
                      Container(width: 18, height: 18, decoration: BoxDecoration(color: accent, shape: BoxShape.circle), alignment: Alignment.center, child: Text('$ongoingCount', style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w800))),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                AnimatedContainer(duration: const Duration(milliseconds: 220), width: active ? 58 : 0, height: 3, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(2))),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FreeDeliveryBanner extends StatelessWidget {
  const _FreeDeliveryBanner({required this.accent, required this.onExplore});

  final Color accent;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: accent.withOpacity(.075),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          AnimatedCartoonImage(
            url: AppImages.cartoonGift,
            background: Colors.white.withOpacity(.92),
            size: 48,
            imageSize: 33,
            borderRadius: 15,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Unlimited Free Delivery!',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Get free delivery on your next 3 orders.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 5),
                InkWell(
                  onTap: onExplore,
                  child: Text(
                    'Explore Offers  →',
                    style: TextStyle(
                      color: accent,
                      fontSize: 10.2,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AnimatedCartoonImage(
            url: AppImages.cartoonFastDelivery,
            background: Colors.white.withOpacity(.72),
            size: 55,
            imageSize: 39,
            borderRadius: 18,
          ),
        ],
      ),
    );
  }
}

class _OngoingOrderCard extends StatelessWidget {
  const _OngoingOrderCard({required this.order, required this.onTrack, required this.onCancel});
  final FoodOrder order;
  final VoidCallback onTrack;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<AppController>().accentColor;
    final image = order.items.isEmpty ? '' : order.items.first.food.imageUrl;
    final arriving = order.status.toLowerCase().contains('way') ? 10 : 20;
    return SoftCard(
      padding: const EdgeInsets.all(13),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppImage(url: image, width: 92, height: 92, borderRadius: BorderRadius.circular(16)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.restaurantName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text('Order ID: #${order.id}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 9.5)),
                    const SizedBox(height: 5),
                    Text('${order.items.length} Items  •  ${Formatters.money(order.total)}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 7),
                    StatusBadge(label: order.status, color: AppColors.success, icon: Icons.delivery_dining_rounded),
                    const SizedBox(height: 4),
                    Text(order.status.toLowerCase().contains('way') ? 'Your partner is on the way to you' : 'Your order will be ready in 15–20 mins', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textSecondary, fontSize: 9.5)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 98,
                child: Column(
                  children: [
                    Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 9), decoration: BoxDecoration(color: AppColors.vegSoft, borderRadius: BorderRadius.circular(13)), child: Column(children: [const Text('Arriving in', style: TextStyle(fontSize: 8.5)), Text('$arriving mins', style: const TextStyle(color: AppColors.success, fontSize: 18, fontWeight: FontWeight.w800))])),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(onPressed: onTrack, style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9), side: BorderSide(color: accent), foregroundColor: accent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), icon: const Icon(Icons.map_outlined, size: 15), label: const FittedBox(child: Text('Track Order', style: TextStyle(fontSize: 9.5)))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _ProgressTrack(status: order.status),
          const SizedBox(height: 8),
          Align(alignment: Alignment.centerRight, child: TextButton(onPressed: onCancel, child: const Text('Cancel order', style: TextStyle(fontSize: 10.5)))),
        ],
      ),
    );
  }
}

class _ProgressTrack extends StatelessWidget {
  const _ProgressTrack({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<AppController>().accentColor;
    final current = status.toLowerCase().contains('way') ? 3 : status.toLowerCase().contains('pickup') ? 2 : 1;
    const labels = ['Confirmed', 'Preparing', 'Picked Up', 'On the Way', 'Delivered'];
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        children: [
          SizedBox(
            height: 27,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(left: 18, right: 18, child: Container(height: 2, color: AppColors.border)),
                Positioned(left: 18, child: Container(width: (constraints.maxWidth - 36) * current / 4, height: 2, color: accent)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(5, (index) {
                    final active = index <= current;
                    return Container(width: 25, height: 25, decoration: BoxDecoration(color: active ? accent : const Color(0xFFE7E7E7), shape: BoxShape.circle), child: Icon(index == 0 ? Icons.shopping_bag_rounded : index == 1 ? Icons.restaurant_rounded : index < 4 ? Icons.delivery_dining_rounded : Icons.check_rounded, color: active ? Colors.white : AppColors.textSecondary, size: 13));
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: labels.map((label) => SizedBox(width: constraints.maxWidth / 5, child: Text(label, textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(fontSize: 7.5, height: 1.05, color: AppColors.textSecondary)))).toList(),
          ),
        ],
      ),
    );
  }
}

class _HistoryOrderCard extends StatelessWidget {
  const _HistoryOrderCard({required this.order, required this.accent, required this.onReorder, required this.onReview});
  final FoodOrder order;
  final Color accent;
  final VoidCallback onReorder;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final image = order.items.isEmpty ? '' : order.items.first.food.imageUrl;
    return SoftCard(
      padding: const EdgeInsets.all(11),
      child: Row(
        children: [
          AppImage(url: image, width: 84, height: 84, borderRadius: BorderRadius.circular(15)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [Expanded(child: Text(order.restaurantName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800))), Text(Formatters.money(order.total), style: const TextStyle(fontWeight: FontWeight.w800))]),
                const SizedBox(height: 2),
                Text('Order ID: #${order.id}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 9.5)),
                Text('${order.items.length} Item${order.items.length == 1 ? '' : 's'}  •  ${Formatters.money(order.total)}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 9.5)),
                const SizedBox(height: 3),
                Row(children: [const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 13), const SizedBox(width: 4), const Text('Delivered', style: TextStyle(color: AppColors.success, fontSize: 9.5, fontWeight: FontWeight.w700)), const Spacer(), Text(Formatters.shortDate(order.createdAt), style: const TextStyle(color: AppColors.textSecondary, fontSize: 8.5))]),
                const SizedBox(height: 8),
                Row(children: [Expanded(child: OutlinedButton.icon(onPressed: onReorder, style: OutlinedButton.styleFrom(foregroundColor: accent, side: BorderSide(color: accent), padding: const EdgeInsets.symmetric(vertical: 8)), icon: const Icon(Icons.replay_rounded, size: 15), label: const Text('Reorder', style: TextStyle(fontSize: 9.5)))), const SizedBox(width: 8), Expanded(child: OutlinedButton.icon(onPressed: onReview, style: OutlinedButton.styleFrom(foregroundColor: AppColors.textPrimary, side: const BorderSide(color: AppColors.border), padding: const EdgeInsets.symmetric(vertical: 8)), icon: const Icon(Icons.star_border_rounded, size: 15), label: const FittedBox(child: Text('Rate & Review', style: TextStyle(fontSize: 9.5)))))]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CancelledOrderCard extends StatelessWidget {
  const _CancelledOrderCard({required this.order, required this.onDetails});
  final FoodOrder order;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final image = order.items.isEmpty ? '' : order.items.first.food.imageUrl;
    return SoftCard(
      padding: const EdgeInsets.all(11),
      child: Row(
        children: [
          AppImage(url: image, width: 78, height: 78, borderRadius: BorderRadius.circular(14)),
          const SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(order.restaurantName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text('Order ID: #${order.id}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 9.5)), Text('${order.items.length} Item  •  ${Formatters.money(order.total)}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 9.5)), const SizedBox(height: 4), Text('Cancelled on ${Formatters.shortDate(order.createdAt)}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 8.5))])),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text(Formatters.money(order.total), style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 5), const StatusBadge(label: 'Cancelled', color: AppColors.danger, icon: Icons.cancel_rounded), const SizedBox(height: 8), OutlinedButton(onPressed: onDetails, style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)), child: const Text('View Details', style: TextStyle(fontSize: 9.5)))]),
        ],
      ),
    );
  }
}

class _EmptyOrderState extends StatelessWidget {
  const _EmptyOrderState({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return SoftCard(child: Center(child: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5))));
  }
}
