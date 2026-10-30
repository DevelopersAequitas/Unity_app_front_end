import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../bloc/deactivated_posts_bloc.dart';
import '../bloc/deactivated_posts_event.dart';
import '../bloc/deactivated_posts_state.dart';
import '../widgets/deactivated_post_card.dart';

class DeactivatedPostsScreen extends StatefulWidget {
  const DeactivatedPostsScreen({super.key});

  @override
  State<DeactivatedPostsScreen> createState() => _DeactivatedPostsScreenState();
}

class _DeactivatedPostsScreenState extends State<DeactivatedPostsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<DeactivatedPostsBloc>().add(
          const DeactivatedPostsFetchRequested(),
        );
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (currentScroll >= (maxScroll - 200)) {
      context.read<DeactivatedPostsBloc>().add(
            const DeactivatedPostsLoadMoreRequested(),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppCommonBar(
        title: 'Deactivated Posts',
        showBack: true,
        showSearch: false,
        showNotifications: false,
        showProfile: false,
        onBackTap: () => Navigator.of(context).pop(),
      ),
      body: AppGradientBackground(
        child: ResponsiveContainer(
          child: BlocBuilder<DeactivatedPostsBloc, DeactivatedPostsState>(
            builder: (context, state) {
              if (state.status == DeactivatedPostsStatus.loading &&
                  state.items.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColor.primaryBlue,
                    strokeWidth: 2.5,
                  ),
                );
              }

              if (state.status == DeactivatedPostsStatus.failure &&
                  state.items.isEmpty) {
                return AppErrorView(
                  title: 'Unable to Load Deactivated Posts',
                  message: state.errorMessage ?? 'Something went wrong.',
                  onRetry: () => context.read<DeactivatedPostsBloc>().add(
                        const DeactivatedPostsRefreshRequested(),
                      ),
                  screenName: 'Deactivated Posts',
                );
              }

              if (state.items.isEmpty) {
                return RefreshIndicator(
                  color: AppColor.primaryBlue,
                  onRefresh: () async {
                    context.read<DeactivatedPostsBloc>().add(
                          const DeactivatedPostsRefreshRequested(),
                        );
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.65,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF10B981)
                                        .withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.verified_user_outlined,
                                    size: 48,
                                    color: Color(0xFF10B981),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  'No Deactivated Posts',
                                  style: AppTypography.titleMedium.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? AppColor.darkTextPrimary
                                        : AppColor.lightTextPrimary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Great news! All of your published posts are active and compliant with community guidelines.',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: isDark
                                        ? AppColor.darkTextSecondary
                                        : AppColor.lightTextSecondary,
                                    height: 1.4,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                color: AppColor.primaryBlue,
                onRefresh: () async {
                  context.read<DeactivatedPostsBloc>().add(
                        const DeactivatedPostsRefreshRequested(),
                      );
                },
                child: ListView.builder(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(top: 8, bottom: 24),
                  itemCount: state.items.length + (state.isLoadingMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == state.items.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColor.primaryBlue,
                            ),
                          ),
                        ),
                      );
                    }
                    return DeactivatedPostCard(post: state.items[index]);
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
