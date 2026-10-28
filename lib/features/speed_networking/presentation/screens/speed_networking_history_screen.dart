import 'package:flutter/material.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../domain/entities/peer_profile_entity.dart';
import '../widgets/speed_networking_completed_view.dart';

class SpeedNetworkingHistoryScreen extends StatefulWidget {
  const SpeedNetworkingHistoryScreen({super.key});

  @override
  State<SpeedNetworkingHistoryScreen> createState() =>
      _SpeedNetworkingHistoryScreenState();
}

class _SpeedNetworkingHistoryScreenState
    extends State<SpeedNetworkingHistoryScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _historyEvents = [];

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items = await AppDependencies.instance
          .getSpeedNetworkingHistoryUseCase(page: 1, perPage: 25);
      if (!mounted) return;
      setState(() {
        _historyEvents = items;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return '';
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final month = months[dt.month - 1];
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$month ${dt.day}, ${dt.year} • $hour:$minute $ampm';
  }

  void _openEventSummary(Map<String, dynamic> item) {
    final summary = item['summary'] is Map<String, dynamic>
        ? item['summary'] as Map<String, dynamic>
        : <String, dynamic>{};

    final rawPeers = summary['interacted_peers'];
    final List<PeerProfileEntity> peers = [];
    if (rawPeers is List) {
      for (final p in rawPeers) {
        if (p is Map<String, dynamic>) {
          peers.add(PeerProfileEntity(
            id: p['id']?.toString() ?? '',
            name: p['name']?.toString() ?? p['display_name']?.toString() ?? 'Peer',
            designation: p['designation']?.toString() ?? '',
            company: p['company']?.toString() ?? '',
            avatarUrl: p['avatar_url']?.toString() ?? '',
            city: p['city']?.toString() ?? '',
            bio: p['bio']?.toString() ?? '',
            industry: p['industry']?.toString() ?? '',
            skills: (p['skills'] is List)
                ? (p['skills'] as List).map((e) => e.toString()).toList()
                : const [],
            connectionStatus: p['connection_status']?.toString() ?? 'none',
            creativeUrl: p['creative_url']?.toString(),
            p2pMeetingId: p['p2p_meeting_id']?.toString(),
            p2pLogged: p['p2p_logged'] == true,
            round: (p['round'] is num) ? (p['round'] as num).toInt() : 1,
            interactionDurationSeconds: (p['interaction_duration_seconds'] is num)
                ? (p['interaction_duration_seconds'] as num).toInt()
                : 0,
          ));
        }
      }
    }

    final roundsCompleted = summary['rounds_completed'] is int
        ? summary['rounds_completed'] as int
        : (item['peers_met_count'] is int ? item['peers_met_count'] as int : peers.length);

    final message = summary['message']?.toString() ??
        'Past speed networking session summary and connections made.';

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          body: SpeedNetworkingCompletedView(
            message: message,
            roundsCompleted: roundsCompleted,
            interactedPeers: peers,
            onExit: () => Navigator.of(context).pop(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppCommonBar(
          title: 'Speed Networking History',
          showBack: true,
          onBackTap: () => Navigator.of(context).pop(),
          showSearch: false,
          showChat: false,
          showNotifications: false,
          showProfile: false,
        ),
        body: ResponsiveContainer(
          child: _buildBody(isDark, textPrimary, textSecondary),
        ),
      ),
    );
  }

  Widget _buildBody(bool isDark, Color textPrimary, Color textSecondary) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }

    if (_errorMessage != null) {
      return AppErrorView(
        title: 'Unable to Load History',
        message: _errorMessage!,
        onRetry: _fetchHistory,
        screenName: 'SpeedNetworkingHistory',
      );
    }

    if (_historyEvents.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColor.primaryBlue.withValues(alpha: 0.1),
                ),
                child: const Center(
                  child: Icon(
                    Icons.history_rounded,
                    color: AppColor.primaryBlue,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'No Past Sessions Yet',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Completed speed networking sessions and the peers you met will appear here.',
                style: TextStyle(
                  fontSize: 14,
                  color: textSecondary,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchHistory,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        itemCount: _historyEvents.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final item = _historyEvents[index];
          return _buildHistoryCard(item, isDark, textPrimary, textSecondary);
        },
      ),
    );
  }

  Widget _buildHistoryCard(
    Map<String, dynamic> item,
    bool isDark,
    Color textPrimary,
    Color textSecondary,
  ) {
    final title = item['title']?.toString() ?? 'Speed Networking Session';
    final date = _formatDate(
      item['actual_start_time']?.toString() ??
          item['scheduled_start_time']?.toString() ??
          '',
    );
    final peersMetCount = item['peers_met_count'] ??
        (item['summary'] is Map ? (item['summary']['rounds_completed'] ?? 0) : 0);

    final summary = item['summary'] is Map ? item['summary'] as Map : null;
    final lifeImpact = summary?['life_impact_earned'] ?? summary?['life_impact']?['earned'];
    final coins = summary?['coins_earned'] ?? summary?['coins']?['earned'];

    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openEventSummary(item),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColor.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'COMPLETED',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColor.success,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (date.isNotEmpty)
                    Text(
                      date,
                      style: TextStyle(
                        fontSize: 12,
                        color: textSecondary,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildStatBadge(
                    icon: Icons.people_alt_rounded,
                    label: '$peersMetCount Peers Met',
                    color: AppColor.primaryBlue,
                    isDark: isDark,
                  ),
                  if (lifeImpact != null) ...[
                    const SizedBox(width: 8),
                    _buildStatBadge(
                      icon: Icons.favorite_rounded,
                      label: '+$lifeImpact Impact',
                      color: AppColor.primaryPink,
                      isDark: isDark,
                    ),
                  ],
                  if (coins != null) ...[
                    const SizedBox(width: 8),
                    _buildStatBadge(
                      icon: Icons.monetization_on_rounded,
                      label: '+$coins Coins',
                      color: const Color(0xFFEAB308),
                      isDark: isDark,
                    ),
                  ],
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: textSecondary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatBadge({
    required IconData icon,
    required String label,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.15 : 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

