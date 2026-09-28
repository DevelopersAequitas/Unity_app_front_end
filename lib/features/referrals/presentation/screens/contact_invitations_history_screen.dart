import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../domain/entities/contact_invitation_entity.dart';
import '../../domain/usecases/get_contact_invitation_history_usecase.dart';
import '../../domain/usecases/get_contact_invitation_stats_usecase.dart';
import '../../domain/usecases/send_contact_invitations_usecase.dart';
import '../bloc/contact_invitations_bloc.dart';
import '../bloc/contact_invitations_event.dart';
import '../bloc/contact_invitations_state.dart';

class ContactInvitationsHistoryScreen extends StatelessWidget {
  const ContactInvitationsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) {
        final profile = ctx.read<ProfileBloc>().state.profile;
        final userId = profile?.userId ?? profile?.id;
        final bloc = ContactInvitationsBloc(
          sendContactInvitationsUseCase:
              ctx.read<SendContactInvitationsUseCase>(),
          getContactInvitationHistoryUseCase:
              ctx.read<GetContactInvitationHistoryUseCase>(),
          getContactInvitationStatsUseCase:
              ctx.read<GetContactInvitationStatsUseCase>(),
        );

        bloc.add(LoadContactInvitationHistoryEvent(
          userId: userId,
          status: 'all',
        ));

        if (userId != null && userId.isNotEmpty) {
          bloc.add(LoadContactInvitationStatsEvent(userId: userId));
        }

        return bloc;
      },
      child: const _ContactInvitationsHistoryView(),
    );
  }
}

class _ContactInvitationsHistoryView extends StatefulWidget {
  const _ContactInvitationsHistoryView();

  @override
  State<_ContactInvitationsHistoryView> createState() =>
      _ContactInvitationsHistoryViewState();
}

class _ContactInvitationsHistoryViewState
    extends State<_ContactInvitationsHistoryView> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _selectedStatus = 'all';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final profile = context.read<ProfileBloc>().state.profile;
      final userId = profile?.userId ?? profile?.id;
      context
          .read<ContactInvitationsBloc>()
          .add(LoadMoreContactInvitationHistoryEvent(userId: userId));
    }
  }

  void _onFilterChanged(String status) {
    setState(() {
      _selectedStatus = status;
    });
    _fetchHistory(isRefresh: false);
  }

  void _onSearchSubmitted(String query) {
    _fetchHistory(isRefresh: false);
  }

  void _fetchHistory({bool isRefresh = false}) {
    final profile = context.read<ProfileBloc>().state.profile;
    final userId = profile?.userId ?? profile?.id;
    context.read<ContactInvitationsBloc>().add(
          LoadContactInvitationHistoryEvent(
            userId: userId,
            status: _selectedStatus,
            search: _searchController.text.trim(),
            isRefresh: isRefresh,
          ),
        );
    if (userId != null && userId.isNotEmpty) {
      context
          .read<ContactInvitationsBloc>()
          .add(LoadContactInvitationStatsEvent(userId: userId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,
      appBar: const AppCommonBar(
        title: 'Invitation History',
      ),
      body: ResponsiveContainer(
        child: RefreshIndicator(
          color: AppColor.primary,
          onRefresh: () async {
            _fetchHistory(isRefresh: true);
          },
          child: Column(
            children: [
              _buildStatsDashboard(),
              _buildFilterAndSearchSection(),
              Expanded(child: _buildHistoryList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsDashboard() {
    return BlocBuilder<ContactInvitationsBloc, ContactInvitationsState>(
      builder: (context, state) {
        final stats = state.stats;
        final history = state.history;

        final total = stats?.totalInvitations ?? history?.totalInvitations ?? 0;
        final completed = stats?.completed ?? history?.totalCompleted ?? 0;
        final notCompleted = stats?.notCompleted ?? history?.totalNotCompleted ?? 0;

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: _HistoryStatCard(
                  title: 'Total Sent',
                  value: total.toString(),
                  icon: Icons.send_rounded,
                  color: AppColor.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HistoryStatCard(
                  title: 'Completed',
                  value: completed.toString(),
                  icon: Icons.check_circle_rounded,
                  color: AppColor.success,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HistoryStatCard(
                  title: 'Pending/Failed',
                  value: notCompleted.toString(),
                  icon: Icons.error_outline_rounded,
                  color: const Color(0xFFF59E0B),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterAndSearchSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            style: AppTypography.bodyMedium.copyWith(color: AppColor.textPrimary),
            textInputAction: TextInputAction.search,
            onSubmitted: _onSearchSubmitted,
            decoration: InputDecoration(
              hintText: 'Search by name, phone or email...',
              hintStyle: AppTypography.bodyMedium.copyWith(
                color: AppColor.textSecondary.withValues(alpha: 0.6),
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColor.textSecondary,
                size: 20,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        _fetchHistory(isRefresh: false);
                      },
                    )
                  : null,
              filled: true,
              fillColor: AppColor.lightSurface,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColor.lightBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColor.lightBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColor.primary),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _StatusFilterChip(
                  label: 'All',
                  isSelected: _selectedStatus == 'all',
                  onTap: () => _onFilterChanged('all'),
                ),
                const SizedBox(width: 8),
                _StatusFilterChip(
                  label: 'Completed',
                  isSelected: _selectedStatus == 'completed',
                  onTap: () => _onFilterChanged('completed'),
                ),
                const SizedBox(width: 8),
                _StatusFilterChip(
                  label: 'Not Completed',
                  isSelected: _selectedStatus == 'not_completed',
                  onTap: () => _onFilterChanged('not_completed'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList() {
    return BlocBuilder<ContactInvitationsBloc, ContactInvitationsState>(
      builder: (context, state) {
        if (state.historyStatus == ContactHistoryStatus.loading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColor.primary),
          );
        }

        if (state.historyStatus == ContactHistoryStatus.failure &&
            state.history == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_rounded,
                      size: 48, color: AppColor.textSecondary),
                  const SizedBox(height: 12),
                  Text(
                    state.historyErrorMessage ?? 'Failed to load invitations history',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMedium
                        .copyWith(color: AppColor.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _fetchHistory(isRefresh: false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            ),
          );
        }

        final items = state.history?.items ?? [];
        if (items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.mark_email_read_outlined,
                    size: 54,
                    color: AppColor.textSecondary.withValues(alpha: 0.4),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'No Invitations Found',
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColor.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'You have not sent any WhatsApp contact invitations yet, or no items match your search filter.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColor.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          controller: _scrollController,
          itemCount: items.length + (state.isLoadingMoreHistory ? 1 : 0),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            if (index == items.length) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColor.primary,
                    ),
                  ),
                ),
              );
            }

            final item = items[index];
            return _InvitationCard(item: item);
          },
        );
      },
    );
  }
}

class _HistoryStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _HistoryStatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: AppColor.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColor.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTypography.titleLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatusFilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        label,
        style: AppTypography.bodySmall.copyWith(
          color: isSelected ? Colors.white : AppColor.textPrimary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: AppColor.primary,
      backgroundColor: AppColor.lightSurface,
      side: BorderSide(
        color: isSelected ? AppColor.primary : AppColor.lightBorder,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}

class _InvitationCard extends StatelessWidget {
  final ContactInvitationItemEntity item;

  const _InvitationCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final isCompleted = item.isCompleted;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColor.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: isCompleted
                    ? AppColor.success.withValues(alpha: 0.12)
                    : const Color(0xFFF59E0B).withValues(alpha: 0.12),
                child: Text(
                  item.contactName.isNotEmpty
                      ? item.contactName[0].toUpperCase()
                      : '?',
                  style: AppTypography.titleSmall.copyWith(
                    color: isCompleted ? AppColor.success : const Color(0xFFF59E0B),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.contactName,
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColor.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.contactPhone,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColor.textSecondary,
                      ),
                    ),
                    if (item.contactEmail != null &&
                        item.contactEmail!.isNotEmpty) ...[
                      const SizedBox(height: 1),
                      Text(
                        item.contactEmail!,
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColor.textSecondary.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              _buildStatusBadge(isCompleted),
            ],
          ),
          if (item.errorMessage != null && item.errorMessage!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColor.error.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded,
                      size: 14, color: AppColor.error),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      item.errorMessage!,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColor.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          const Divider(height: 1, color: AppColor.lightBorder),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.access_time_rounded,
                  size: 12, color: AppColor.textSecondary),
              const SizedBox(width: 4),
              Text(
                item.whatsappSentAt ?? item.createdAt,
                style: AppTypography.labelSmall.copyWith(
                  color: AppColor.textSecondary.withValues(alpha: 0.8),
                ),
              ),
              const Spacer(),
              if (item.mobileNormalized != null &&
                  item.mobileNormalized!.isNotEmpty)
                Text(
                  'Normalized: ${item.mobileNormalized}',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColor.textSecondary.withValues(alpha: 0.6),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(bool isCompleted) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isCompleted
            ? AppColor.success.withValues(alpha: 0.12)
            : const Color(0xFFF59E0B).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCompleted ? Icons.check_circle_rounded : Icons.pending_rounded,
            size: 13,
            color: isCompleted ? AppColor.success : const Color(0xFFF59E0B),
          ),
          const SizedBox(width: 4),
          Text(
            isCompleted ? 'Completed' : 'Pending',
            style: AppTypography.labelSmall.copyWith(
              color: isCompleted ? AppColor.success : const Color(0xFFF59E0B),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
