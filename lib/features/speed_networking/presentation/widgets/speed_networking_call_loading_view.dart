import 'package:flutter/material.dart';
import '../../../../app/app_config.dart';
import '../../../../core/theme/app_color.dart';

class SpeedNetworkingCallLoadingView extends StatefulWidget {
  final String message;

  const SpeedNetworkingCallLoadingView({
    super.key,
    required this.message,
  });

  @override
  State<SpeedNetworkingCallLoadingView> createState() =>
      _SpeedNetworkingCallLoadingViewState();
}

class _SpeedNetworkingCallLoadingViewState
    extends State<SpeedNetworkingCallLoadingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    final logoPath = AppConfig.isInitialized
        ? AppConfig.current.logoPath
        : 'assets/logo/peers_global_logo.png';

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _animController,
              builder: (context, _) {
                final scale = 0.94 + (_animController.value * 0.08);
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 76,
                    height: 76,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColor.white,
                      boxShadow: [
                        BoxShadow(
                          color: AppColor.primaryPink.withValues(
                            alpha: 0.35 + (_animController.value * 0.25),
                          ),
                          blurRadius: 18 + (_animController.value * 8),
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Image.asset(
                      logoPath,
                      fit: BoxFit.contain,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(AppColor.primaryPink),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.message,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: textSecondary,
                letterSpacing: 0.2,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
