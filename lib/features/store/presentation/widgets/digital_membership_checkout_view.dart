import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile_event.dart';
import '../../domain/entities/store_cart_entity.dart';
import '../../domain/entities/store_membership_entity.dart';
import '../bloc/cart/cart_bloc.dart';
import '../bloc/cart/cart_event.dart';
import '../bloc/membership/store_membership_bloc.dart';
import '../bloc/membership/store_membership_event.dart';
import '../bloc/membership/store_membership_state.dart';
import '../bloc/store_home/store_home_bloc.dart';
import '../bloc/store_home/store_home_event.dart';
import 'digital_membership_summary_card.dart';
import 'digital_membership_validity_card.dart';
import 'store_membership_success_dialog.dart';

class DigitalMembershipCheckoutView extends StatefulWidget {
  final StoreCartItemEntity membershipItem;

  const DigitalMembershipCheckoutView({
    super.key,
    required this.membershipItem,
  });

  @override
  State<DigitalMembershipCheckoutView> createState() =>
      _DigitalMembershipCheckoutViewState();
}

class _DigitalMembershipCheckoutViewState
    extends State<DigitalMembershipCheckoutView> {
  @override
  void initState() {
    super.initState();
    final item = widget.membershipItem;
    final duration = _parseDuration(item.title);
    final id = item.productVariantId.isNotEmpty
        ? item.productVariantId
        : item.productId;
    final bloc = context.read<StoreMembershipBloc>();
    bloc.add(
      StoreMembershipFetchRequested(
        preferredPlanId: id,
        preferredDurationMonths: duration,
      ),
    );
  }

  void _onSuccess(BuildContext context, StoreMembershipState state) {
    context.read<CartBloc>().add(
      CartItemRemoveRequested(widget.membershipItem.id),
    );
    context.read<StoreHomeBloc>().add(const StoreHomeRefreshRequested());
    context.read<ProfileBloc>().add(const ProfileFetchRequested());
    final res = state.renewResult ??
        StoreMembershipRenewResultEntity(
          coinsPaid: _resolvePlan(state).priceCoins,
          endDate: state.quote?.newEndDate ?? '',
          status: 'ACTIVE',
        );
    StoreMembershipSuccessDialog.show(
      context,
      result: res,
      onClose: () {
        Navigator.of(context).popUntil(
          (route) =>
              route.settings.name == AppRoutes.storeHome || route.isFirst,
        );
      },
    );
  }

  StoreMembershipPlanEntity _resolvePlan(StoreMembershipState state) {
    final item = widget.membershipItem;
    final duration = _parseDuration(item.title);
    final coins = item.unitCoinPrice > 0
        ? item.unitCoinPrice
        : (item.totalCoins > 0 ? item.totalCoins : 0);
    final id = item.productVariantId.isNotEmpty
        ? item.productVariantId
        : item.productId;
    final matched = state.plans
        .where((p) => p.id == id || p.durationMonths == duration)
        .firstOrNull;
    final planId = matched?.id ?? id;
    final planPrice = (coins > 0)
        ? coins
        : ((matched != null && matched.priceCoins > 0)
            ? matched.priceCoins
            : (state.quote?.priceCoins ?? 0));
    return StoreMembershipPlanEntity(
      id: planId,
      name: (matched?.name.isNotEmpty == true) ? matched!.name : item.title,
      durationMonths: matched?.durationMonths ?? duration,
      priceCoins: planPrice,
    );
  }

  int _parseDuration(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('one month') ||
        lower.contains('1 month') ||
        lower.contains('1month') ||
        lower.contains('monthly')) {
      return 1;
    }
    if (lower.contains('three month') ||
        lower.contains('3 month') ||
        lower.contains('quarterly')) {
      return 3;
    }
    if (lower.contains('six month') ||
        lower.contains('6 month') ||
        lower.contains('half year')) {
      return 6;
    }
    if (lower.contains('one year') ||
        lower.contains('1 year') ||
        lower.contains('12 month') ||
        lower.contains('annual') ||
        lower.contains('yearly')) {
      return 12;
    }
    final m = RegExp(
      r'(\d+)\s*(month|year|yr|mo)',
      caseSensitive: false,
    ).firstMatch(lower);
    if (m != null) {
      final n = int.tryParse(m.group(1) ?? '1') ?? 1;
      return (m.group(2)?.toLowerCase().startsWith('y') ?? false) ? n * 12 : n;
    }
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final wallet =
        context.watch<StoreHomeBloc>().state.data?.wallet?.balance ?? 0;

    return BlocConsumer<StoreMembershipBloc, StoreMembershipState>(
      listener: (context, state) {
        if (state.isRenewed) _onSuccess(context, state);
        if (state.errorMessage?.isNotEmpty == true) {
          final err = state.errorMessage!;
          final plan = _resolvePlan(state);
          if (err.contains('INSUFFICIENT_COINS') ||
              err.toLowerCase().contains('coin')) {
            final reqPrice = state.quote?.priceCoins ?? (plan.priceCoins > 0 ? plan.priceCoins : 3600);
            final bal = state.quote?.walletBalance ?? wallet;
            final shortfall = reqPrice > bal ? reqPrice - bal : 0;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: AppColor.error,
                behavior: SnackBarBehavior.floating,
                content: Text(
                  shortfall > 0
                      ? 'Insufficient coins: Renewal requires $reqPrice Coins on dev, your balance has $bal Coins ($shortfall needed).'
                      : 'Insufficient coins in wallet to complete membership extension.',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          } else {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(err)));
          }
        }
      },
      builder: (context, state) {
        if (state.isLoading && state.plans.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }

        final plan = _resolvePlan(state);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: AppColor.primaryBlue.withValues(
                    alpha: isDark ? 0.16 : 0.08,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColor.primaryBlue.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.bolt_rounded,
                      size: 20,
                      color: AppColor.primaryBlue,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Digital Membership Checkout: Extends account validity by ${plan.durationMonths} ${plan.durationMonths == 1 ? "month" : "months"} with zero physical delivery.',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColor.primaryBlue,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              DigitalMembershipValidityCard(
                currentStatus: state.membershipStatus,
                plan: plan,
                quote: state.quote,
              ),
              const SizedBox(height: 16),
              DigitalMembershipSummaryCard(
                plan: plan,
                quote: state.quote,
                walletBalance: wallet,
                isRenewing: state.isRenewing,
                onConfirm: () => context.read<StoreMembershipBloc>().add(
                  StoreMembershipRenewRequested(
                    plan.id,
                    coins: plan.priceCoins,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}
