import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_images.dart';
import '../../state/app_controller.dart';
import '../../widgets/app_image.dart';
import '../cart/cart_screen.dart';
import '../orders/orders_screen.dart';
import '../profile/profile_screen.dart';
import 'home_screen.dart';
import 'offers_screen.dart';
import 'search_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const pages = <Widget>[
    HomeScreen(),
    SearchScreen(),
    OffersScreen(),
    OrdersScreen(),
    ProfileScreen(),
  ];

  Timer? _launchTimer;
  bool _promoMounted = false;
  bool _promoVisible = false;
  Offset? _cartPosition;

  @override
  void initState() {
    super.initState();
    _launchTimer = Timer(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      setState(() {
        _promoMounted = true;
        _promoVisible = true;
      });
    });
  }

  @override
  void dispose() {
    _launchTimer?.cancel();
    super.dispose();
  }

  void _dismissPromo() {
    if (!_promoMounted) return;
    setState(() => _promoVisible = false);
    Future<void>.delayed(const Duration(milliseconds: 460), () {
      if (!mounted) return;
      setState(() => _promoMounted = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();

    return Scaffold(
      extendBody: true,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxCartX = math.max(12.0, constraints.maxWidth - 164).toDouble();
          final maxCartY = math.max(96.0, constraints.maxHeight - 178).toDouble();
          final defaultCartPosition = Offset(maxCartX, 116);
          final cartPosition = _cartPosition ?? defaultCartPosition;
          final safeCartPosition = Offset(
            cartPosition.dx.clamp(12.0, maxCartX).toDouble(),
            cartPosition.dy.clamp(82.0, maxCartY).toDouble(),
          );

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Stack(
                  children: List.generate(pages.length, (index) {
                    final selected = controller.shellIndex == index;
                    return Positioned.fill(
                      child: IgnorePointer(
                        ignoring: !selected,
                        child: AnimatedOpacity(
                          opacity: selected ? 1 : 0,
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOutCubic,
                          child: AnimatedScale(
                            scale: selected ? 1 : .985,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                            child: pages[index],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              if (controller.shellIndex == 0 && controller.cartCount > 0)
                Positioned(
                  left: safeCartPosition.dx,
                  top: safeCartPosition.dy,
                  child: _FloatingCartPill(
                    count: controller.cartCount,
                    total: controller.grandTotal,
                    imageUrl: controller.cart.first.food.imageUrl,
                    accent: controller.accentColor,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const CartScreen(),
                      ),
                    ),
                    onDrag: (delta) {
                      setState(() {
                        _cartPosition = Offset(
                          (safeCartPosition.dx + delta.dx)
                              .clamp(12.0, maxCartX)
                              .toDouble(),
                          (safeCartPosition.dy + delta.dy)
                              .clamp(82.0, maxCartY)
                              .toDouble(),
                        );
                      });
                    },
                  ),
                ),
              if (_promoMounted && controller.shellIndex == 0)
                Positioned.fill(
                  child: _LaunchOfferOverlay(
                    visible: _promoVisible,
                    isVeg: controller.isVegMode,
                    accent: controller.accentColor,
                    onClose: _dismissPromo,
                    onClaim: () {
                      _dismissPromo();
                      controller.setShellIndex(2);
                    },
                  ),
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: IgnorePointer(
        ignoring: !controller.navBarVisible,
        child: AnimatedSlide(
          offset: controller.navBarVisible
              ? Offset.zero
              : const Offset(0, 1.15),
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: controller.navBarVisible ? 1 : 0,
            duration: const Duration(milliseconds: 220),
            child: const _ReferenceBottomNavigation(),
          ),
        ),
      ),
    );
  }
}

class _FloatingCartPill extends StatelessWidget {
  const _FloatingCartPill({
    required this.count,
    required this.total,
    required this.imageUrl,
    required this.accent,
    required this.onTap,
    required this.onDrag,
  });

  final int count;
  final double total;
  final String imageUrl;
  final Color accent;
  final VoidCallback onTap;
  final ValueChanged<Offset> onDrag;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (details) => onDrag(details.delta),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            width: 152,
            height: 58,
            padding: const EdgeInsets.fromLTRB(7, 6, 10, 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.97),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: accent.withOpacity(.25)),
              boxShadow: [
                BoxShadow(
                  color: accent.withOpacity(.22),
                  blurRadius: 22,
                  offset: const Offset(0, 9),
                ),
              ],
            ),
            child: Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AppImage(
                      url: imageUrl,
                      width: 44,
                      height: 44,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        constraints:
                            const BoxConstraints(minWidth: 18, minHeight: 18),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$count',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'View cart',
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '₹${total.toStringAsFixed(0)} • drag me',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 8.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: accent, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LaunchOfferOverlay extends StatelessWidget {
  const _LaunchOfferOverlay({
    required this.visible,
    required this.isVeg,
    required this.accent,
    required this.onClose,
    required this.onClaim,
  });

  final bool visible;
  final bool isVeg;
  final Color accent;
  final VoidCallback onClose;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final gold = isVeg ? const Color(0xFFC89A24) : const Color(0xFFE0A11A);
    final deep = isVeg ? const Color(0xFF0C6A3C) : const Color(0xFF8E211A);

    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 430),
        curve: Curves.easeInOutCubic,
        padding: EdgeInsets.fromLTRB(14, 0, 14, visible ? 103 : 8),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: AnimatedSlide(
            offset: visible ? Offset.zero : const Offset(0, 1.85),
            duration: const Duration(milliseconds: 430),
            curve: Curves.easeInOutCubic,
            child: AnimatedScale(
              scale: visible ? 1 : .12,
              duration: const Duration(milliseconds: 430),
              curve: Curves.easeInOutCubic,
              child: AnimatedOpacity(
                opacity: visible ? 1 : 0,
                duration: const Duration(milliseconds: 300),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 390),
                  child: Container(
                    height: 142,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFFFFF4C9),
                          Color.lerp(gold, Colors.white, .52)!,
                          Color.lerp(accent, Colors.white, .78)!,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: gold.withOpacity(.65)),
                      boxShadow: [
                        BoxShadow(
                          color: gold.withOpacity(.27),
                          blurRadius: 30,
                          offset: const Offset(0, 13),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      children: [
                        Positioned(
                          right: -20,
                          bottom: -20,
                          child: AppImage(
                            url: isVeg
                                ? AppImages.paneerOne
                                : AppImages.heroBurger,
                            width: 165,
                            height: 132,
                            borderRadius: BorderRadius.circular(70),
                          ),
                        ),
                        Positioned(
                          right: 10,
                          top: 9,
                          child: InkWell(
                            onTap: onClose,
                            customBorder: const CircleBorder(),
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(.86),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close_rounded, size: 18),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 16, 122, 13),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.workspace_premium_rounded,
                                      color: gold, size: 18),
                                  const SizedBox(width: 5),
                                  Text(
                                    'ONE CLICK GOLD DEAL',
                                    style: TextStyle(
                                      color: deep,
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: .6,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 7),
                              Text(
                                isVeg
                                    ? 'Green picks, golden savings'
                                    : 'Your first click is on us',
                                maxLines: 2,
                                style: TextStyle(
                                  color: deep,
                                  fontSize: 17.5,
                                  height: 1.08,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -.3,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isVeg
                                    ? 'Extra ₹100 off selected veg kitchens'
                                    : 'Extra ₹120 off selected non-veg kitchens',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Spacer(),
                              SizedBox(
                                height: 31,
                                child: FilledButton.icon(
                                  onPressed: onClaim,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: deep,
                                    foregroundColor: Colors.white,
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: const Icon(Icons.local_offer_rounded,
                                      size: 15),
                                  label: const Text(
                                    'Claim now',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReferenceBottomNavigation extends StatefulWidget {
  const _ReferenceBottomNavigation();

  @override
  State<_ReferenceBottomNavigation> createState() =>
      _ReferenceBottomNavigationState();
}

class _ReferenceBottomNavigationState extends State<_ReferenceBottomNavigation> {
  static const offerIcons = <IconData>[
    Icons.percent_rounded,
    Icons.local_offer_rounded,
    Icons.redeem_rounded,
  ];

  Timer? timer;
  int iconIndex = 0;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(milliseconds: 1400), (_) {
      if (mounted) {
        setState(() => iconIndex = (iconIndex + 1) % offerIcons.length);
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final controller = context.watch<AppController>();
    final accent = controller.accentColor;

    return SizedBox(
      height: 86 + bottomInset,
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 14,
            right: 14,
            bottom: 6,
            child: Container(
              height: 68 + bottomInset,
              padding: EdgeInsets.only(bottom: bottomInset),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.98),
                borderRadius: BorderRadius.circular(27),
                border: Border.all(color: AppColors.border),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1F3D221C),
                    blurRadius: 28,
                    offset: Offset(0, 11),
                  ),
                ],
              ),
              child: const Row(
                children: [
                  _NavItem(index: 0, icon: Icons.home_rounded, label: 'Home'),
                  _NavItem(index: 1, icon: Icons.search_rounded, label: 'Search'),
                  SizedBox(width: 74),
                  _NavItem(
                    index: 3,
                    icon: Icons.shopping_bag_outlined,
                    label: 'Orders',
                  ),
                  _NavItem(
                    index: 4,
                    icon: Icons.person_outline_rounded,
                    label: 'Profile',
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: -8,
            child: GestureDetector(
              onTap: () => controller.setShellIndex(2),
              child: SizedBox(
                width: 82,
                height: 82,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedScale(
                      scale: controller.shellIndex == 2 ? 1.08 : 1,
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutBack,
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color.lerp(accent, Colors.white, .12)!,
                              accent,
                            ],
                          ),
                          border: Border.all(color: Colors.white, width: 5),
                          boxShadow: [
                            BoxShadow(
                              color: accent.withOpacity(.32),
                              blurRadius: 22,
                              offset: const Offset(0, 9),
                            ),
                          ],
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 420),
                          transitionBuilder: (child, animation) =>
                              RotationTransition(
                            turns: Tween<double>(begin: .7, end: 1)
                                .animate(animation),
                            child: ScaleTransition(
                              scale: animation,
                              child: child,
                            ),
                          ),
                          child: Icon(
                            offerIcons[iconIndex],
                            key: ValueKey(iconIndex),
                            color: Colors.white,
                            size: 27,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Offers',
                      style: TextStyle(
                        color: controller.shellIndex == 2
                            ? accent
                            : AppColors.textSecondary,
                        fontSize: 10.2,
                        height: 1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.index,
    required this.icon,
    required this.label,
  });

  final int index;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final selected = controller.shellIndex == index;
    final accent = controller.accentColor;

    return Expanded(
      child: InkWell(
        onTap: () => controller.setShellIndex(index),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(2, 7, 2, 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: selected ? 1 : 0),
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutBack,
                builder: (context, value, child) => Transform.scale(
                  scale: 1 + value * .12,
                  child: Transform.rotate(angle: value * .05, child: child),
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  width: 36,
                  height: 29,
                  decoration: BoxDecoration(
                    color: selected
                        ? controller.accentSoft
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    icon,
                    color: selected ? accent : AppColors.textSecondary,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    color: selected ? accent : AppColors.textSecondary,
                    fontSize: 9.7,
                    height: 1,
                    fontWeight:
                        selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
