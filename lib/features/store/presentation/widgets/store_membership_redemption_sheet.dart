import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile_event.dart';
import '../../domain/entities/store_membership_entity.dart';
import '../../domain/entities/store_product_entity.dart';
import '../bloc/membership/store_membership_bloc.dart';
import '../bloc/membership/store_membership_event.dart';
import '../bloc/membership/store_membership_state.dart';
import '../bloc/store_home/store_home_bloc.dart';
import '../bloc/store_home/store_home_event.dart';
import 'store_membership_action_button.dart';
import 'store_membership_plan_tile.dart';
import 'store_membership_success_dialog.dart';

class StoreMembershipRedemptionSheet extends StatefulWidget {
  final StoreProductEntity? product;
  final StoreMembershipPlanEntity? plan;
  final int? definedPriceCoins;

  const StoreMembershipRedemptionSheet({
    super.key,
    this.product,
    this.plan,
    this.definedPriceCoins,
  });

  static Future<void> show(
    BuildContext context, {
    StoreProductEntity? product,
    StoreMembershipPlanEntity? plan,
    int? definedPriceCoins,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StoreMembershipRedemptionSheet(
        product: product,
        plan: plan,
        definedPriceCoins: definedPriceCoins,
      ),
    );
  }

  @override
  State<StoreMembershipRedemptionSheet> createState() =>
      _StoreMembershipRedemptionSheetState();
}

class _StoreMembershipRedemptionSheetState
    extends State<StoreMembershipRedemptionSheet> {
  @override
  void initState() {
    super.initState();
    final bloc = context.read<StoreMembershipBloc>();
    bloc.add(const StoreMembershipFetchRequested());
    final planId =
        widget.plan?.id ??
        widget.product?.variants.firstOrNull?.id ??
        widget.product?.id;
    if (planId != null && planId.isNotEmpty) {
      bloc.add(StoreMembershipQuoteRequested(planId));
    }
  }

  void _onSuccess(BuildContext context, StoreMembershipState state) {
    context.read<StoreHomeBloc>().add(const StoreHomeRefreshRequested());
    context.read<ProfileBloc>().add(const ProfileFetchRequested());
    Navigator.of(context).pop();
    if (state.renewResult != null) {
      StoreMembershipSuccessDialog.show(
        context,
        result: state.renewResult!,
        onClose: () {},
      );
    }
  }

  StoreMembershipPlanEntity _resolveTargetPlan(StoreMembershipState state) {
    if (widget.plan != null) return widget.plan!;
    if (widget.product != null) {
      final p = widget.product!;
      final duration = _parseDuration(p.name);
      final coins = widget.definedPriceCoins ?? p.coinPrice;
      final id = p.variants.firstOrNull?.id ?? p.id;
      final matched = state.plans
          .where(
            (pl) =>
                pl.id == id ||
                pl.durationMonths == duration ||
                pl.priceCoins == coins,
          )
          .firstOrNull;
      return StoreMembershipPlanEntity(
        id: matched?.id ?? id,
        name: p.name,
        durationMonths: matched?.durationMonths ?? duration,
        priceCoins: coins,
      );
    }
    return state.selectedPlan ??
        (state.plans.isNotEmpty
            ? state.plans.first
            : const StoreMembershipPlanEntity(
                id: 'default',
                name: '12 Months VIP Membership',
                durationMonths: 12,
                priceCoins: 250000,
              ));
  }

  int _parseDuration(String text) {
    final lower = text.toLowerCase();
    final m = RegExp(
      r'(\d+)\s*(month|year|yr|mo)',
      caseSensitive: false,
    ).firstMatch(lower);
    if (m != null) {
      final n = int.tryParse(m.group(1) ?? '1') ?? 1;
      return (m.group(2)?.toLowerCase().startsWith('y') ?? false) ? n * 12 : n;
    }
    return (lower.contains('annual') || lower.contains('year')) ? 12 : 1;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final textPri = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final textSec = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;
    final wallet =
        context.watch<StoreHomeBloc>().state.data?.wallet?.balance ?? 0;
    final isSpecific = widget.product != null || widget.plan != null;

    return BlocConsumer<StoreMembershipBloc, StoreMembershipState>(
      listener: (context, state) {
        if (state.isRenewed) _onSuccess(context, state);
      },
      builder: (context, state) {
        final plan = _resolveTargetPlan(state);
        final price =
            widget.definedPriceCoins ??
            (plan.priceCoins > 0
                ? plan.priceCoins
                : (state.quote?.priceCoins ?? 0));
        final canPay = wallet >= price && price > 0;
        final shortfall = wallet < price ? price - wallet : 0;

        return Container(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.88,
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                math.max(
                  MediaQuery.of(context).viewInsets.bottom,
                  math.max(
                    MediaQuery.viewPaddingOf(context).bottom,
                    MediaQuery.paddingOf(context).bottom,
                  ),
                ) + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: textSec.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Redeem VIP Membership',
                          style: AppTypography.titleMedium.copyWith(
                            fontWeight: FontWeight.w500,
                            color: textPri,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _balanceBadge(wallet, isDark),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Digital account upgrade. Extends your validity by ${plan.durationMonths} ${plan.durationMonths == 1 ? "month" : "months"} with zero shipping fees.',
                    style: TextStyle(
                      fontSize: 12,
                      color: textSec,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (state.isLoading && state.plans.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else if (isSpecific) ...[
                    StoreMembershipPlanTile(
                      plan: plan,
                      isSelected: true,
                      onSelect: () {},
                    ),
                    const SizedBox(height: 14),
                    StoreMembershipActionButton(
                      state: state,
                      plan: plan,
                      canPay: canPay,
                      shortfall: shortfall,
                    ),
                  ] else ...[
                    ...state.plans.map(
                      (p) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: StoreMembershipPlanTile(
                          plan: p,
                          isSelected: plan.id == p.id,
                          onSelect: () => context
                              .read<StoreMembershipBloc>()
                              .add(StoreMembershipQuoteRequested(p.id)),
                        ),
                      ),
                    ),
                    if (state.plans.isEmpty)
                      StoreMembershipPlanTile(
                        plan: plan,
                        isSelected: true,
                        onSelect: () {},
                      ),
                    const SizedBox(height: 14),
                    StoreMembershipActionButton(
                      state: state,
                      plan: plan,
                      canPay: canPay,
                      shortfall: shortfall,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _balanceBadge(int wallet, bool isDark) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: const Color(0xFFF59E0B).withValues(alpha: isDark ? 0.16 : 0.10),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(
        color: const Color(0xFFF59E0B).withValues(alpha: 0.25),
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset('assets/images/coin.png', width: 13, height: 13),
        const SizedBox(width: 4),
        Text(
          '$wallet Coins',
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: Color(0xFFD97706),
          ),
        ),
      ],
    ),
  );
}
