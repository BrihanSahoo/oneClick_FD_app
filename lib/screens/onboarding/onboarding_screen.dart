import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_images.dart';
import '../../state/app_controller.dart';
import '../../widgets/app_image.dart';
import '../../widgets/glass_panel.dart';
import '../../widgets/one_click_brand.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  static const _pages = <_OnboardingData>[
    _OnboardingData(
      imageUrl: AppImages.indiaTajMahal,
      accentImage: AppImages.cartoonThali,
      eyebrow: 'INDIA ON YOUR PLATE',
      title: 'Flavours from every corner of India',
      body: 'Explore trusted local kitchens, iconic regional dishes and food stories inspired by India.',
      icon: Icons.temple_hindu_rounded,
    ),
    _OnboardingData(
      imageUrl: AppImages.indiaGateway,
      accentImage: AppImages.cartoonFastDelivery,
      eyebrow: 'FAST, CLEAR, RELIABLE',
      title: 'From favourite stalls to your doorstep',
      body: 'Choose from real restaurants, customise your meal and follow a smooth local delivery flow.',
      icon: Icons.delivery_dining_rounded,
    ),
    _OnboardingData(
      imageUrl: AppImages.biryaniOne,
      accentImage: AppImages.cartoonBiryani,
      eyebrow: 'ONE CLICK, MANY CRAVINGS',
      title: 'Offers, add-ons and meals made your way',
      body: 'Save favourites, use local coupons and build the perfect order with premium add-ons.',
      icon: Icons.local_offer_rounded,
    ),
  ];

  Future<void> _next() async {
    if (_index < _pages.length - 1) {
      await _controller.nextPage(
        duration: const Duration(milliseconds: 560),
        curve: Curves.easeInOutCubic,
      );
      return;
    }
    await context.read<AppController>().completeOnboarding();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_index];
    return Scaffold(
      backgroundColor: const Color(0xFF160F0D),
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: _pages.length,
            onPageChanged: (value) => setState(() => _index = value),
            itemBuilder: (context, index) {
              final current = _pages[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  AppImage(url: current.imageUrl, fit: BoxFit.cover),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x25000000),
                          Color(0x64000000),
                          Color(0xF5160F0D),
                        ],
                        stops: [0, .48, 1],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
              child: Column(
                children: [
                  Row(
                    children: [
                      GlassPanel(
                        borderRadius: 20,
                        padding: const EdgeInsets.fromLTRB(9, 7, 12, 7),
                        color: const Color(0x4DFFFFFF),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            OneClickAssetLogo(
                              width: 34,
                              height: 34,
                              showWordmarkFallback: false,
                            ),
                            SizedBox(width: 7),
                            OneClickWordmark(
                              fontSize: 15,
                              black: Colors.white,
                              orange: AppColors.brandOrange,
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => context.read<AppController>().completeOnboarding(),
                        child: const Text('Skip', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                  const Spacer(),
                  GlassPanel(
                    borderRadius: 30,
                    blur: 25,
                    color: const Color(0xB31A1110),
                    borderColor: const Color(0x33FFFFFF),
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 19),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 420),
                      child: Column(
                        key: ValueKey(_index),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(17),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x66FF4B3A),
                                      blurRadius: 24,
                                      offset: Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Icon(page.icon, color: Colors.white),
                              ),
                              const Spacer(),
                              AppImage(
                                url: page.accentImage,
                                width: 58,
                                height: 58,
                                fit: BoxFit.contain,
                              ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                                    begin: const Offset(.92, .92),
                                    end: const Offset(1.05, 1.05),
                                    duration: 1400.ms,
                                  ),
                            ],
                          ),
                          const SizedBox(height: 17),
                          Text(
                            page.eyebrow,
                            style: const TextStyle(
                              color: Color(0xFFFFB8AE),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.35,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            page.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              height: 1.06,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -.7,
                            ),
                          ),
                          const SizedBox(height: 11),
                          Text(
                            page.body,
                            style: const TextStyle(
                              color: Colors.white70,
                              height: 1.5,
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              ...List.generate(
                                _pages.length,
                                (dotIndex) => AnimatedContainer(
                                  duration: const Duration(milliseconds: 280),
                                  width: dotIndex == _index ? 28 : 8,
                                  height: 8,
                                  margin: const EdgeInsets.only(right: 6),
                                  decoration: BoxDecoration(
                                    color: dotIndex == _index
                                        ? AppColors.primary
                                        : Colors.white24,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                              ),
                              const Spacer(),
                              FilledButton.icon(
                                onPressed: _next,
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(17),
                                  ),
                                ),
                                icon: Icon(
                                  _index == _pages.length - 1
                                      ? Icons.restaurant_rounded
                                      : Icons.arrow_forward_rounded,
                                ),
                                label: Text(
                                  _index == _pages.length - 1
                                      ? 'Start ordering'
                                      : 'Continue',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ).animate().fadeIn().slideY(begin: .08),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingData {
  const _OnboardingData({
    required this.imageUrl,
    required this.accentImage,
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.icon,
  });

  final String imageUrl;
  final String accentImage;
  final String eyebrow;
  final String title;
  final String body;
  final IconData icon;
}
