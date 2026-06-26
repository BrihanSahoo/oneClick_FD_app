import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_images.dart';

/// Reusable One Click brand treatment.
///
/// The real logo is read from assets/images/one_click_logo.png. When the asset
/// is not bundled yet, a vector fallback keeps the app fully usable.
class OneClickAssetLogo extends StatelessWidget {
  const OneClickAssetLogo({
    super.key,
    this.width = 190,
    this.height = 120,
    this.fit = BoxFit.contain,
    this.showWordmarkFallback = true,
  });

  final double width;
  final double height;
  final BoxFit fit;
  final bool showWordmarkFallback;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Image.asset(
        AppImages.oneClickLogoAsset,
        fit: fit,
        errorBuilder: (_, __, ___) => Image.asset(
          'assets/images/logo.png',
          fit: fit,
          errorBuilder: (_, __, ___) => _OneClickFallbackLogo(
            showWordmark: showWordmarkFallback,
          ),
        ),
      ),
    );
  }
}

class OneClickWordmark extends StatelessWidget {
  const OneClickWordmark({
    super.key,
    this.fontSize = 22,
    this.uppercase = false,
    this.centered = false,
    this.black = AppColors.textPrimary,
    this.orange = AppColors.brandOrange,
  });

  final double fontSize;
  final bool uppercase;
  final bool centered;
  final Color black;
  final Color orange;

  @override
  Widget build(BuildContext context) {
    final one = uppercase ? 'ONE' : 'One';
    final click = uppercase ? 'CLICK' : 'click';
    return RichText(
      textAlign: centered ? TextAlign.center : TextAlign.start,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: TextStyle(
          fontSize: fontSize,
          height: 1,
          fontWeight: FontWeight.w900,
          letterSpacing: -.45,
        ),
        children: [
          TextSpan(text: one, style: TextStyle(color: black)),
          TextSpan(text: ' $click', style: TextStyle(color: orange)),
        ],
      ),
    );
  }
}

class _OneClickFallbackLogo extends StatelessWidget {
  const _OneClickFallbackLogo({required this.showWordmark});

  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.contain,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 94,
                height: 94,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.textPrimary,
                    width: 10,
                  ),
                ),
              ),
              Transform.translate(
                offset: const Offset(-13, -6),
                child: const Text(
                  '1',
                  style: TextStyle(
                    color: AppColors.brandOrange,
                    fontSize: 78,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
              Transform.translate(
                offset: const Offset(18, 18),
                child: const Icon(
                  Icons.touch_app_rounded,
                  size: 42,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          if (showWordmark) ...[
            const SizedBox(height: 8),
            const OneClickWordmark(fontSize: 29, centered: true),
            const SizedBox(height: 3),
            const Text(
              'FOOD DELIVERY',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 3.2,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
