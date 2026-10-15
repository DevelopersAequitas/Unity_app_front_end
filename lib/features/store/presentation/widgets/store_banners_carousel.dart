import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/utils/media_url_utils.dart';
import '../../domain/entities/store_banner_entity.dart';

class StoreBannersCarousel extends StatefulWidget {
  final List<StoreBannerEntity> banners;
  final ValueChanged<StoreBannerEntity> onBannerTap;

  const StoreBannersCarousel({super.key, required this.banners, required this.onBannerTap});

  @override
  State<StoreBannersCarousel> createState() => _StoreBannersCarouselState();
}

class _StoreBannersCarouselState extends State<StoreBannersCarousel> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.banners.length > 1) {
      _timer = Timer.periodic(const Duration(seconds: 4), (_) {
        if (!mounted) return;
        final next = (_currentPage + 1) % widget.banners.length;
        _pageController.animateToPage(next, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _shift(int delta) {
    if (widget.banners.isEmpty) return;
    final target = (_currentPage + delta).clamp(0, widget.banners.length - 1);
    _pageController.animateToPage(target, duration: const Duration(milliseconds: 250), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final placeholder = isDark ? AppColor.darkBorder.withValues(alpha: 0.3) : AppColor.lightBorder.withValues(alpha: 0.5);

    return Column(
      children: [
        SizedBox(
          height: 165,
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: widget.banners.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (context, index) {
                  final b = widget.banners[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: GestureDetector(
                      onTap: () => widget.onBannerTap(b),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CachedNetworkImage(
                              imageUrl: b.imageUrl,
                              fit: BoxFit.cover,
                              httpHeaders: MediaUrlUtils.authHeaders,
                              placeholder: (_, url) => Container(color: placeholder),
                              errorWidget: (_, url, err) => Container(color: placeholder, child: const Icon(Icons.image_outlined, size: 28)),
                            ),
                            Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withValues(alpha: 0.45)]))),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              if (widget.banners.length > 1) ...[
                Positioned(left: 20, top: 60, child: _navBtn(Icons.chevron_left_rounded, () => _shift(-1))),
                Positioned(right: 20, top: 60, child: _navBtn(Icons.chevron_right_rounded, () => _shift(1))),
              ],
            ],
          ),
        ),
        if (widget.banners.length > 1) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.banners.length, (i) {
              final active = i == _currentPage;
              return Container(
                width: active ? 16 : 4,
                height: 4,
                margin: const EdgeInsets.symmetric(horizontal: 2.5),
                decoration: BoxDecoration(
                  color: active ? Theme.of(context).colorScheme.primary : (isDark ? AppColor.darkBorder : AppColor.lightBorder),
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }

  Widget _navBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), shape: BoxShape.circle),
        child: Icon(icon, size: 18, color: Colors.white),
      ),
    );
  }
}
