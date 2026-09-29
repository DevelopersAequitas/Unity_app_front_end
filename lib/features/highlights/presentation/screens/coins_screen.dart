import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../bloc/coins/coins_bloc.dart';
import '../bloc/coins/coins_event.dart';
import '../bloc/coins/coins_state.dart';
import '../widgets/claim_request_status_tile.dart';
import '../widgets/coin_transaction_tile.dart';
import '../widgets/coins_balance_card.dart';
import 'claim_coins_form_screen.dart';

class CoinsScreen extends StatelessWidget {
  const CoinsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColor.darkBackground : AppColor.lightBackground,
      appBar: const AppCommonBar(
        title: 'My Coins',
        showBack: true,
        showSearch: false,
        showNotifications: false,
        showProfile: false,
      ),
      floatingActionButton: Container(
        height: 42,
        decoration: BoxDecoration(
          gradient: AppColor.brandGradient,
          borderRadius: BorderRadius.circular(21),
          boxShadow: [
            BoxShadow(
              color: AppColor.primaryBlue.withValues(alpha: 0.35),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _openClaimForm(context),
            borderRadius: BorderRadius.circular(21),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.add_task_rounded, color: Colors.white, size: 17),
                  SizedBox(width: 6),
                  Text(
                    'Claim Coins',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: BlocBuilder<CoinsBloc, CoinsState>(
        builder: (context, state) {
          if (state.status == CoinsStatus.loading && state.wallet.transactions.isEmpty) {
            return const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          }

          if (state.status == CoinsStatus.failure && state.wallet.transactions.isEmpty) {
            return _buildError(context, state.errorMessage);
          }

          return RefreshIndicator(
            color: AppColor.primaryBlue,
            onRefresh: () async {
              context.read<CoinsBloc>().add(const FetchCoinsWalletEvent(isRefresh: true));
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 76),
              children: [
                CoinsBalanceCard(balance: state.wallet.balance),
                const SizedBox(height: 12),
                _buildClaimCtaCard(context),
                if (state.claims.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'My Claims',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: AppColor.primaryBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${state.claims.length}',
                          style: const TextStyle(
                            color: AppColor.primaryBlue,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...state.claims.map((c) => ClaimRequestStatusTile(claim: c)),
                ],
                const SizedBox(height: 16),
                Text(
                  'Transaction History',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                if (state.wallet.transactions.isEmpty)
                  _buildEmpty()
                else
                  ...state.wallet.transactions.map((t) => CoinTransactionTile(transaction: t)),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openClaimForm(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ClaimCoinsFormScreen()),
    );
  }

  Widget _buildClaimCtaCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: () => _openClaimForm(context),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColor.primaryBlue.withValues(alpha: 0.25),
            width: 0.9,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Image.asset('assets/images/coin.png', width: 18, height: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Did an offline activity?',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 1.5),
                  Text(
                    'Submit a claim to earn coins for your contributions',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 13,
              color: AppColor.primaryBlue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(Icons.history_rounded, size: 32, color: AppColor.lightTextSecondary),
          const SizedBox(height: 5),
          Text(
            'No coin transactions yet',
            style: AppTypography.bodySmall.copyWith(
              color: AppColor.lightTextSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, String? message) {
    return AppErrorView(
      title: 'Unable to Load Coin History',
      message: message,
      onRetry: () =>
          context.read<CoinsBloc>().add(const FetchCoinsWalletEvent()),
      screenName: 'My Coins',
    );
  }
}
