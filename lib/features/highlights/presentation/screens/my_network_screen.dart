import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../bloc/my_network/my_network_bloc.dart';
import '../bloc/my_network/my_network_event.dart';
import '../bloc/my_network/my_network_state.dart';
import '../widgets/invite_code_card.dart';
import '../widgets/network_member_tile.dart';

class MyNetworkScreen extends StatefulWidget {
  const MyNetworkScreen({super.key});

  @override
  State<MyNetworkScreen> createState() => _MyNetworkScreenState();
}

class _MyNetworkScreenState extends State<MyNetworkScreen> {
  int _selectedTabIndex = 0; // 0: Joined Peers, 1: Event Visitors

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppCommonBar(
        title: 'Invite Friends',
        showBack: Navigator.canPop(context),
        onBackTap: Navigator.canPop(context)
            ? () => Navigator.pop(context)
            : null,
      ),
      body: AppGradientBackground(
        child: ResponsiveContainer(
          child: BlocBuilder<MyNetworkBloc, MyNetworkState>(
            builder: (context, state) {
              if (state.status == MyNetworkStatus.loading &&
                  state.members.isEmpty) {
                return const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColor.primaryBlue,
                    ),
                  ),
                );
              }

              if (state.status == MyNetworkStatus.failure &&
                  state.members.isEmpty) {
                return _buildErrorState(context, state.errorMessage);
              }

              final joinedPeers = state.members
                  .where((m) =>
                      m.referralType != 'event_visitor' &&
                      m.referralType != 'visitor' &&
                      m.referralType != 'app_user_visitor')
                  .toList();

              final eventVisitors = state.members
                  .where((m) =>
                      m.referralType == 'event_visitor' ||
                      m.referralType == 'visitor' ||
                      m.referralType == 'app_user_visitor')
                  .toList();

              final currentList =
                  _selectedTabIndex == 0 ? joinedPeers : eventVisitors;

              return RefreshIndicator(
                color: AppColor.primaryBlue,
                onRefresh: () async {
                  context.read<MyNetworkBloc>().add(
                        const FetchMyNetworkDataEvent(isRefresh: true),
                      );
                },
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: InviteCodeCard(
                        referralCode: state.stats.referralCode,
                        referralLink: state.stats.referralLink,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // --- SUB-TAB BAR ---
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColor.darkSurface
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark
                                ? AppColor.darkBorder
                                : const Color(0xFFE2E8F0),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildSubTabItem(
                                title: 'Joined Peers',
                                count: joinedPeers.length,
                                isSelected: _selectedTabIndex == 0,
                                icon: Icons.people_alt_rounded,
                                onTap: () =>
                                    setState(() => _selectedTabIndex = 0),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: _buildSubTabItem(
                                title: 'Event Visitors',
                                count: eventVisitors.length,
                                isSelected: _selectedTabIndex == 1,
                                icon: Icons.confirmation_number_rounded,
                                onTap: () =>
                                    setState(() => _selectedTabIndex = 1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _selectedTabIndex == 0
                                ? 'Peers Joined via Invite Code'
                                : 'Visitors Registered via Event Links',
                            style: AppTypography.titleSmall,
                          ),
                          Text(
                            _selectedTabIndex == 0
                                ? '${joinedPeers.length} Joined'
                                : '${eventVisitors.length} Visitors',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColor.primaryBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (currentList.isEmpty)
                      _selectedTabIndex == 0
                          ? _buildEmptyState(
                              icon: Icons.people_outline_rounded,
                              title: 'No joined peers yet',
                              subtitle:
                                  'Share your invite code to bring peers to Peers Global Unity.',
                            )
                          : _buildEmptyState(
                              icon: Icons.confirmation_number_outlined,
                              title: 'No event visitors yet',
                              subtitle:
                                  'Share your event links. Anyone who registers as a visitor will appear right here!',
                              actionButtonText: 'Explore & Share Events',
                              onActionTap: () => Navigator.pushNamed(
                                  context, AppRoutes.events),
                            )
                    else
                      ...currentList
                          .map((m) => NetworkMemberTile(member: m)),
                    const SizedBox(height: 24),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSubTabItem({
    required String title,
    required int count,
    required bool isSelected,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColor.primaryBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColor.primaryBlue.withValues(alpha: 0.28),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? Colors.white : AppColor.lightTextSecondary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSmall.copyWith(
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color:
                      isSelected ? Colors.white : AppColor.lightTextSecondary,
                ),
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.24)
                      : AppColor.primaryBlue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: AppTypography.labelSmall.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? Colors.white : AppColor.primaryBlue,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    String? actionButtonText,
    VoidCallback? onActionTap,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(
            icon,
            size: 44,
            color: AppColor.lightTextSecondary.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: AppTypography.titleSmall.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: AppColor.lightTextSecondary,
              height: 1.4,
            ),
          ),
          if (actionButtonText != null && onActionTap != null) ...[
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: onActionTap,
              icon: const Icon(Icons.share_outlined, size: 16),
              label: Text(actionButtonText),
              style: TextButton.styleFrom(
                foregroundColor: AppColor.primaryBlue,
                textStyle: AppTypography.labelMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String? error) {
    return AppErrorView(
      title: 'Unable to Load Network Data',
      message: error,
      onRetry: () =>
          context.read<MyNetworkBloc>().add(const FetchMyNetworkDataEvent()),
      screenName: 'My Network',
    );
  }
}
