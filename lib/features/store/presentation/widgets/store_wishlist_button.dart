import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../domain/entities/store_product_entity.dart';
import '../bloc/wishlist/store_wishlist_bloc.dart';
import '../bloc/wishlist/store_wishlist_event.dart';
import '../bloc/wishlist/store_wishlist_state.dart';

class StoreWishlistButton extends StatelessWidget {
  final StoreProductEntity product;
  final double size;
  final bool showBackground;
  final bool showNotification;

  const StoreWishlistButton({
    super.key,
    required this.product,
    this.size = 20,
    this.showBackground = true,
    this.showNotification = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<StoreWishlistBloc, StoreWishlistState>(
      buildWhen: (prev, curr) =>
          prev.isWishlisted(product.id) != curr.isWishlisted(product.id),
      builder: (context, state) {
        final isWishlisted = state.isWishlisted(product.id);

        final btn = IconButton(
          padding: EdgeInsets.zero,
          constraints: BoxConstraints(minWidth: size + 12, minHeight: size + 12),
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
            child: Icon(
              isWishlisted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              key: ValueKey<bool>(isWishlisted),
              size: size,
              color: isWishlisted
                  ? AppColor.primaryPink
                  : (isDark ? Colors.white70 : Colors.black54),
            ),
          ),
          onPressed: () {
            context.read<StoreWishlistBloc>().add(StoreWishlistToggleRequested(product));
            if (showNotification) {
              if (isWishlisted) {
                AppSnackBar.showInfo(context, 'Removed from wishlist');
              } else {
                AppSnackBar.showSuccess(context, 'Added to wishlist');
              }
            }
          },
        );

        if (!showBackground) return btn;

        return Container(
          decoration: BoxDecoration(
            color: isDark ? Colors.black.withValues(alpha: 0.45) : Colors.white.withValues(alpha: 0.85),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: btn,
        );
      },
    );
  }
}
