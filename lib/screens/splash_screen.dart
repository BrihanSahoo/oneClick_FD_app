import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../core/app_colors.dart';
import '../core/app_images.dart';
import '../widgets/app_image.dart';
import '../widgets/one_click_brand.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF8),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFFCFA),
                  Color(0xFFFFF2E9),
                  Color(0xFFFFFAF6),
                ],
              ),
            ),
          ),
          Positioned(
            top: -90,
            right: -85,
            child: _GlowCircle(
              size: 260,
              color: AppColors.brandOrange.withOpacity(.16),
            ),
          ),
          Positioned(
            bottom: -110,
            left: -90,
            child: _GlowCircle(
              size: 300,
              color: AppColors.primary.withOpacity(.12),
            ),
          ),
          Positioned(
            top: 90,
            left: -30,
            child: Opacity(
              opacity: .08,
              child: AppImage(
                url: AppImages.cartoonBurger,
                width: 118,
                height: 118,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Positioned(
            right: -20,
            bottom: 120,
            child: Opacity(
              opacity: .08,
              child: AppImage(
                url: AppImages.cartoonPizza,
                width: 112,
                height: 112,
                fit: BoxFit.contain,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 36, 24, 28),
              child: Column(
                children: [
                  const Spacer(),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 230,
                        height: 230,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.brandOrange.withOpacity(.15),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      )
                          .animate(
                            onPlay: (controller) =>
                                controller.repeat(reverse: true),
                          )
                          .scale(
                            begin: const Offset(.86, .86),
                            end: const Offset(1.08, 1.08),
                            duration: 1700.ms,
                          ),
                      Container(
                        width: 210,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 20,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.92),
                          borderRadius: BorderRadius.circular(34),
                          border: Border.all(
                            color: AppColors.brandOrange.withOpacity(.16),
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x1FFF5A16),
                              blurRadius: 34,
                              offset: Offset(0, 16),
                            ),
                          ],
                        ),
                        child: const OneClickAssetLogo(
                          width: 176,
                          height: 132,
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 480.ms)
                          .scale(
                            duration: 850.ms,
                            curve: Curves.elasticOut,
                          ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const OneClickWordmark(
                    fontSize: 37,
                    centered: true,
                  ).animate().fadeIn(delay: 260.ms).slideY(begin: .15),
                  const SizedBox(height: 8),
                  const Text(
                    'One tap. Endless cravings.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: .2,
                    ),
                  ).animate().fadeIn(delay: 440.ms),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.78),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: AppColors.brandOrange,
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Preparing One Click',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 650.ms),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, Colors.transparent]),
      ),
    )
        .animate(onPlay: (controller) => controller.repeat(reverse: true))
        .scale(
          begin: const Offset(.88, .88),
          end: const Offset(1.12, 1.12),
          duration: 2200.ms,
        );
  }
}
