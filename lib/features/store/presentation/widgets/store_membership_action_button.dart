import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../bloc/membership/store_membership_bloc.dart';
import '../bloc/membership/store_membership_event.dart';
import '../bloc/membership/store_membership_state.dart';
import 'insufficient_coins_dialog.dart';

class StoreMembershipActionButton extends StatelessWidget {
  final StoreMembershipState state;
  final dynamic plan;
  final bool canPay;
  final int shortfall;

  const StoreMembershipActionButton({
    super.key,
    required this.state,
    required this.plan,
    required this.canPay,
    required this.shortfall,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Container(
      height: 48,
      decoration: BoxDecoration(
        gradient: canPay ? AppColor.brandGradient : null,
        color: canPay ? null : (isDark ? AppColor.darkBorder : AppColor.lightBorder),
        borderRadius: BorderRadius.circular(24),
        boxShadow: canPay ? [BoxShadow(color: AppColor.primaryPink.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 4))] : null,
      ),
      child: ElevatedButton(
        onPressed: (state.isRenewing || plan == null)
            ? null
            : () => canPay
                ? context.read<StoreMembershipBloc>().add(StoreMembershipRenewRequested(plan.id))
                : InsufficientCoinsDialog.show(context, message: 'You need $shortfall more Unity Coins to redeem this VIP Membership.', shortfall: shortfall),
        style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
        child: state.isRenewing
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  canPay ? 'Confirm & Redeem with Coins' : 'Insufficient Coins ($shortfall needed)',
                  maxLines: 1,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: canPay ? Colors.white : sec),
                ),
              ),
      ),
    );
  }
}
