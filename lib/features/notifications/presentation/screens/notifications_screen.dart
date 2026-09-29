import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../domain/entities/notification_entity.dart';
import '../bloc/notifications_bloc.dart';
import '../bloc/notifications_event.dart';
import '../bloc/notifications_state.dart';
import '../widgets/notification_empty_view.dart';
import '../widgets/notification_group_header.dart';
import '../widgets/notification_item_card.dart';
import '../widgets/notification_router_helper.dart';
import '../widgets/notification_skeleton.dart';
import '../widgets/notification_type_helper.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<NotificationsBloc>().add(const NotificationsFetchRequested());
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
      context.read<NotificationsBloc>().add(
        const NotificationsLoadMoreRequested(),
      );
    }
  }

  void _handleNotificationTap(NotificationEntity notification) {
    // ── Log full notification details for debugging ──
    debugPrint('═══════════════════════════════════════════════════════');
    debugPrint('[Notification Tap] id: ${notification.id}');
    debugPrint('[Notification Tap] type: ${notification.type}');
    debugPrint('[Notification Tap] category: ${notification.category}');
    debugPrint('[Notification Tap] title: ${notification.title}');
    debugPrint('[Notification Tap] body: ${notification.body}');
    debugPrint('[Notification Tap] message: ${notification.message}');
    debugPrint('[Notification Tap] screen: ${notification.screen}');
    debugPrint(
      '[Notification Tap] tapDestination: ${notification.tapDestination}',
    );
    debugPrint(
      '[Notification Tap] referenceType: ${notification.referenceType}',
    );
    debugPrint('[Notification Tap] referenceId: ${notification.referenceId}');
    debugPrint('[Notification Tap] channel: ${notification.channel}');
    debugPrint('[Notification Tap] priority: ${notification.priority}');
    debugPrint('[Notification Tap] isRead: ${notification.isRead}');
    debugPrint('[Notification Tap] metaData: ${notification.metaData}');
    debugPrint('═══════════════════════════════════════════════════════');

    context.read<NotificationsBloc>().add(
      NotificationMarkReadRequested(notification.id),
    );
    NotificationRouterHelper.handleNotificationTap(context, notification);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppCommonBar(
        title: 'Notifications',
        showBack: true,
        showSearch: false,
        showNotifications: false,
        showProfile: false,
        onBackTap: () => Navigator.of(context).pop(),
        actions: [
          BlocBuilder<NotificationsBloc, NotificationsState>(
            builder: (context, state) {
              final isDark = Theme.of(context).brightness == Brightness.dark;
              final isEnabled = state.unreadCount > 0;
              final color = isEnabled
                  ? AppColor.primaryBlue
                  : (isDark
                        ? AppColor.darkTextDisabled
                        : AppColor.lightTextDisabled);

              return Center(
                child: InkWell(
                  onTap: isEnabled
                      ? () {
                          context.read<NotificationsBloc>().add(
                            const NotificationsMarkAllReadRequested(),
                          );
                        }
                      : null,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.done_all_rounded, size: 16, color: color),
                        const SizedBox(width: 4),
                        Text(
                          'Mark all read',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: AppGradientBackground(
        child: ResponsiveContainer(
          child: BlocBuilder<NotificationsBloc, NotificationsState>(
            builder: (context, state) {
              return RefreshIndicator(
                color: AppColor.primaryBlue,
                onRefresh: () async {
                  context.read<NotificationsBloc>().add(
                    const NotificationsRefreshRequested(),
                  );
                },
                child: CustomScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    const SliverToBoxAdapter(child: SizedBox(height: 8)),
                    if (state.status == NotificationsStatus.loading &&
                        state.notifications.isEmpty)
                      const SliverToBoxAdapter(child: NotificationSkeleton())
                    else if (state.status == NotificationsStatus.error &&
                        state.notifications.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: AppErrorView(
                          title: 'Unable to Load Notifications',
                          message: state.errorMessage,
                          onRetry: () => context.read<NotificationsBloc>().add(
                            const NotificationsRefreshRequested(),
                          ),
                          screenName: 'Notifications',
                        ),
                      )
                    else if (state.filteredNotifications.isEmpty)
                      SliverToBoxAdapter(
                        child: NotificationEmptyView(
                          onRefresh: () {
                            context.read<NotificationsBloc>().add(
                              const NotificationsFetchRequested(),
                            );
                          },
                        ),
                      )
                    else
                      ..._buildGroupedNotificationSlivers(
                        state.filteredNotifications,
                      ),
                    if (state.isLoadingMore)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ),
                      ),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 24 + MediaQuery.of(context).padding.bottom,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _buildGroupedNotificationSlivers(
    List<NotificationEntity> notifications,
  ) {
    final Map<String, List<NotificationEntity>> groups = {
      'Today': [],
      'Yesterday': [],
      'Earlier': [],
    };
    for (final notif in notifications) {
      final date = notif.createdAt ?? notif.sentAt;
      final group = NotificationTypeHelper.formatGroupDate(date);
      groups[group]?.add(notif);
    }

    final slivers = <Widget>[];
    for (final entry in groups.entries) {
      if (entry.value.isEmpty) continue;
      final firstDate = entry.value.first.createdAt ?? entry.value.first.sentAt;
      final headerSubtitle = NotificationTypeHelper.formatHeaderDateString(
        firstDate,
      );

      slivers.add(
        SliverToBoxAdapter(
          child: NotificationGroupHeader(
            title: entry.key,
            dateSubtitle: headerSubtitle,
          ),
        ),
      );
      slivers.add(
        SliverList.builder(
          itemCount: entry.value.length,
          itemBuilder: (context, index) {
            final item = entry.value[index];
            return NotificationItemCard(
              notification: item,
              onTap: () => _handleNotificationTap(item),
            );
          },
        ),
      );
    }
    return slivers;
  }
}
