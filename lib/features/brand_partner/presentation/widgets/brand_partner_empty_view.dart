import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';

class BrandPartnerEmptyView extends StatelessWidget {
  final Color textSec;
  final VoidCallback onRefresh;

  const BrandPartnerEmptyView({
    super.key,
    required this.textSec,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            'assets/icons-svg/brand_partner_2d.svg',
            width: 84,
            height: 84,
            fit: BoxFit.contain,
            placeholderBuilder: (_) => Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColor.primaryBlue.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.storefront_outlined, size: 36, color: AppColor.primaryBlue),
            ),
          ),
          const SizedBox(height: 20),
          Text('No Brand Applications Yet', style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text(
            'Promote your business across Peers Global Unity. Submit an application to list your brand as an official partner.',
            style: AppTypography.bodySmall.copyWith(color: textSec),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primaryBlue,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
              onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.becomeBrandPartner),
              child: Text('Apply to Become Brand Partner', style: AppTypography.titleSmall.copyWith(color: Colors.white, fontWeight: FontWeight.w500)),
            ),
          ),
        ],
      ),
    );
  }
}
