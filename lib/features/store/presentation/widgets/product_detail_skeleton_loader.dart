import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';

class ProductDetailSkeletonLoader extends StatefulWidget {
  const ProductDetailSkeletonLoader({super.key});

  @override
  State<ProductDetailSkeletonLoader> createState() => _ProductDetailSkeletonLoaderState();
}

class _ProductDetailSkeletonLoaderState extends State<ProductDetailSkeletonLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 0.7).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shimmerColor = isDark ? Colors.white : Colors.black;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final opacity = _animation.value * 0.12;
        return Column(
          children: [
            Expanded(
              child: ListView(
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  Container(
                    height: 280,
                    color: shimmerColor.withValues(alpha: opacity),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 20,
                          width: double.infinity,
                          decoration: BoxDecoration(color: shimmerColor.withValues(alpha: opacity), borderRadius: BorderRadius.circular(4)),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          height: 16,
                          width: 120,
                          decoration: BoxDecoration(color: shimmerColor.withValues(alpha: opacity), borderRadius: BorderRadius.circular(4)),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          height: 60,
                          width: double.infinity,
                          decoration: BoxDecoration(color: shimmerColor.withValues(alpha: opacity * 0.7), borderRadius: BorderRadius.circular(12)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 72,
              padding: const EdgeInsets.all(16),
              color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
              child: Container(
                decoration: BoxDecoration(color: shimmerColor.withValues(alpha: opacity), borderRadius: BorderRadius.circular(24)),
              ),
            ),
          ],
        );
      },
    );
  }
}
