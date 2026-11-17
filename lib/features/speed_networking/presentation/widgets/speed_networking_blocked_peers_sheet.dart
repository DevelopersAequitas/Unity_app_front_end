import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../peers/domain/entities/peer_entity.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../domain/entities/peer_profile_entity.dart';
import '../bloc/speed_networking_blocked_peers_bloc.dart';

typedef LoadDirectoryPeersFn = Future<List<PeerEntity>> Function({
  String? search,
});

class SpeedNetworkingBlockedPeersSheet extends StatelessWidget {
  final void Function(String peerId)? onPeerUnblocked;
  final VoidCallback? onChanged;
  final LoadDirectoryPeersFn? loadPeersOverride;

  const SpeedNetworkingBlockedPeersSheet({
    super.key,
    this.onPeerUnblocked,
    this.onChanged,
    this.loadPeersOverride,
  });

  static Future<void> show(
    BuildContext context, {
    void Function(String peerId)? onPeerUnblocked,
    VoidCallback? onChanged,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) =>
              AppDependencies.speedNetworkingBlockedPeersBloc
                ..add(const LoadBlockedPeers()),
          child: SpeedNetworkingBlockedPeersSheet(
            onPeerUnblocked: onPeerUnblocked,
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  Future<void> _openBlockMorePeersSheet(
    BuildContext context,
    Set<String> alreadyBlockedIds,
  ) async {
    final blockedBloc = context.read<SpeedNetworkingBlockedPeersBloc>();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => BlocProvider<SpeedNetworkingBlockedPeersBloc>.value(
        value: blockedBloc,
        child: _BlockMorePeersBottomSheet(
          alreadyBlockedIds: alreadyBlockedIds,
          onChanged: onChanged,
          loadPeersOverride: loadPeersOverride,
        ),
      ),
    );
  }

  Future<void> _confirmUnblockAll(
    BuildContext context,
    List<PeerProfileEntity> peers,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Unblock All Peers'),
        content: Text(
          'Unblock all ${peers.length} ${peers.length == 1 ? 'peer' : 'peers'} so they can match with you again in Speed Collaboration events?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton.icon(
            onPressed: () => Navigator.of(ctx).pop(true),
            icon: const Icon(Icons.lock_open_rounded, size: 18),
            label: const Text('Unblock All Peers'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    HapticFeedback.mediumImpact();
    for (final p in peers) {
      onPeerUnblocked?.call(p.id);
    }
    context.read<SpeedNetworkingBlockedPeersBloc>().add(
      const UnblockAllPeers(),
    );
    onChanged?.call();
    AppSnackBar.showSuccess(
      context,
      'All peers unblocked from Speed Collaboration events.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;

    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const AppCommonBar(
          title: 'Blocked Peers',
          showBack: true,
          showSearch: false,
          showFilter: false,
          showChat: false,
          showNotifications: false,
          showProfile: false,
        ),
        body: SafeArea(
          child: BlocBuilder<SpeedNetworkingBlockedPeersBloc,
              SpeedNetworkingBlockedPeersState>(
            builder: (context, state) {
              final peers = state is BlockedPeersLoaded
                  ? state.peers
                  : const <PeerProfileEntity>[];
              final blockedIds = peers.map((p) => p.id).toSet();

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderColor, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColor.error.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.block_outlined,
                                  size: 20,
                                  color: AppColor.error,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Blocked from Speed Collaborations',
                                      style: AppTypography.titleSmall.copyWith(
                                        color: textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Blocked peers will never appear in your current or future Speed Collaboration events.',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: textSecondary,
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => _openBlockMorePeersSheet(
                                    context,
                                    blockedIds,
                                  ),
                                  icon: const Icon(
                                    Icons.person_off_outlined,
                                    size: 18,
                                  ),
                                  label: const Text(
                                    'Block More Peers',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColor.error,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                              if (peers.isNotEmpty) ...[
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () =>
                                        _confirmUnblockAll(context, peers),
                                    icon: const Icon(
                                      Icons.lock_open_rounded,
                                      size: 18,
                                    ),
                                    label: const Text(
                                      'Unblock All Peers',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColor.primaryBlue,
                                      side: BorderSide(
                                        color: AppColor.primaryBlue
                                            .withValues(alpha: 0.45),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: state is BlockedPeersLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: AppColor.primaryBlue,
                            ),
                          )
                        : state is BlockedPeersError
                            ? AppErrorView(
                                title: 'Unable to Load Blocked Peers',
                                message: state.message,
                                onRetry: () => context
                                    .read<SpeedNetworkingBlockedPeersBloc>()
                                    .add(const LoadBlockedPeers()),
                                screenName: 'Blocked Peers',
                              )
                            : peers.isEmpty
                                ? _EmptyBlockedState(
                                    isDark: isDark,
                                    textPrimary: textPrimary,
                                    textSecondary: textSecondary,
                                    onBlockMore: () => _openBlockMorePeersSheet(
                                      context,
                                      blockedIds,
                                    ),
                                  )
                                : RefreshIndicator(
                                    color: AppColor.primaryBlue,
                                    onRefresh: () async {
                                      context
                                          .read<
                                              SpeedNetworkingBlockedPeersBloc>()
                                          .add(const LoadBlockedPeers());
                                    },
                                    child: ListView.separated(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        8,
                                        16,
                                        24,
                                      ),
                                      itemCount: peers.length,
                                      separatorBuilder: (_, _) =>
                                          const SizedBox(height: 10),
                                      itemBuilder: (context, index) {
                                        final peer = peers[index];
                                        return _BlockedPeerRow(
                                          peer: peer,
                                          isDark: isDark,
                                          textPrimary: textPrimary,
                                          textSecondary: textSecondary,
                                          borderColor: borderColor,
                                          onUnblock: () {
                                            HapticFeedback.lightImpact();
                                            context
                                                .read<
                                                    SpeedNetworkingBlockedPeersBloc>()
                                                .add(
                                                  UnblockSinglePeer(peer.id),
                                                );
                                            onPeerUnblocked?.call(peer.id);
                                            onChanged?.call();
                                            AppSnackBar.showSuccess(
                                              context,
                                              '${peer.name} unblocked from Speed Collaboration events.',
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _EmptyBlockedState extends StatelessWidget {
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;
  final VoidCallback onBlockMore;

  const _EmptyBlockedState({
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
    required this.onBlockMore,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColor.darkSurfaceSubtle
                    : AppColor.lightSurfaceSubtle,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.verified_user_outlined,
                size: 36,
                color: textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'No Blocked Peers',
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'You can pre-block peers from your directory or block someone during live matching so they never match with you in current or future events.',
              style: AppTypography.bodySmall.copyWith(
                color: textSecondary,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: onBlockMore,
              icon: const Icon(Icons.person_off_outlined, size: 18),
              label: const Text('Block Peers from Directory'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColor.error,
                side: BorderSide(color: AppColor.error.withValues(alpha: 0.45)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 11,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlockedPeerRow extends StatelessWidget {
  final PeerProfileEntity peer;
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;
  final Color borderColor;
  final VoidCallback onUnblock;

  const _BlockedPeerRow({
    required this.peer,
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
    required this.borderColor,
    required this.onUnblock,
  });

  @override
  Widget build(BuildContext context) {
    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final subtitle = [
      if (peer.designation.isNotEmpty) peer.designation,
      if (peer.company.isNotEmpty) peer.company,
    ].join(' • ');

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        children: [
          AppAvatar(imageUrl: peer.avatarUrl, name: peer.name, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  peer.name,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle.isNotEmpty
                      ? subtitle
                      : 'Blocked from Speed Collaboration events',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (peer.city.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 12,
                        color: textSecondary,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          peer.city,
                          style: TextStyle(fontSize: 11.5, color: textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: onUnblock,
            icon: const Icon(Icons.lock_open_rounded, size: 15),
            label: const Text(
              'Unblock Peer',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColor.primaryBlue,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              side: BorderSide(
                color: AppColor.primaryBlue.withValues(alpha: 0.4),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlockMorePeersBottomSheet extends StatefulWidget {
  final Set<String> alreadyBlockedIds;
  final VoidCallback? onChanged;
  final LoadDirectoryPeersFn? loadPeersOverride;

  const _BlockMorePeersBottomSheet({
    required this.alreadyBlockedIds,
    this.onChanged,
    this.loadPeersOverride,
  });

  @override
  State<_BlockMorePeersBottomSheet> createState() =>
      _BlockMorePeersBottomSheetState();
}

class _BlockMorePeersBottomSheetState
    extends State<_BlockMorePeersBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selectedIds = <String>{};
  final Map<String, PeerEntity> _peerById = <String, PeerEntity>{};

  List<PeerEntity> _visiblePeers = const <PeerEntity>[];
  bool _isLoading = true;
  String? _errorMessage;
  Timer? _searchDebounce;
  String _currentUserId = '';

  @override
  void initState() {
    super.initState();
    try {
      _currentUserId = context.read<ProfileBloc>().state.profile?.id ?? '';
    } catch (_) {}
    _loadInitialPeers();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  List<PeerEntity> _filterEligible(List<PeerEntity> raw) {
    final seen = <String>{};
    final out = <PeerEntity>[];
    for (final p in raw) {
      if (p.id.isEmpty) continue;
      if (p.id == _currentUserId) continue;
      if (widget.alreadyBlockedIds.contains(p.id)) continue;
      if (!seen.add(p.id)) continue;
      _peerById[p.id] = p;
      out.add(p);
    }
    return out;
  }

  Future<List<PeerEntity>> _fetchPeers({String? search}) {
    if (widget.loadPeersOverride != null) {
      return widget.loadPeersOverride!(search: search);
    }
    return AppDependencies.instance.getAllPeersUseCase(
      page: 1,
      limit: 100,
      search: search,
    );
  }

  Future<void> _loadInitialPeers() async {
    if (widget.loadPeersOverride == null) {
      try {
        final cached =
            await AppDependencies.instance.getAllPeersUseCase.getCached();
        if (mounted && cached.isNotEmpty) {
          setState(() {
            _visiblePeers = _filterEligible(cached);
            _isLoading = false;
          });
        }
      } catch (_) {}
    }

    try {
      final fresh = await _fetchPeers();
      if (!mounted) return;
      setState(() {
        _visiblePeers = _filterEligible(fresh);
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        if (_visiblePeers.isEmpty) {
          _errorMessage = e.toString();
        }
      });
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    final query = value.trim();
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () async {
      if (!mounted) return;
      try {
        final results = await _fetchPeers(
          search: query.isEmpty ? null : query,
        );
        if (!mounted) return;
        setState(() {
          _visiblePeers = _filterEligible(results);
          _errorMessage = null;
        });
      } catch (e) {
        if (!mounted) return;
        // Fall back to filtering loaded peers in memory if remote search fails
        final q = query.toLowerCase();
        setState(() {
          _visiblePeers = _peerById.values
              .where((p) {
                if (q.isEmpty) return true;
                return p.displayName.toLowerCase().contains(q) ||
                    (p.companyName?.toLowerCase().contains(q) ?? false) ||
                    (p.designation?.toLowerCase().contains(q) ?? false) ||
                    (p.city?.toLowerCase().contains(q) ?? false);
              })
              .toList();
        });
      }
    });
  }

  void _togglePeer(String peerId) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_selectedIds.contains(peerId)) {
        _selectedIds.remove(peerId);
      } else {
        _selectedIds.add(peerId);
      }
    });
  }

  void _toggleSelectAllVisible() {
    HapticFeedback.lightImpact();
    final visibleIds = _visiblePeers.map((p) => p.id).toSet();
    final allVisibleSelected =
        visibleIds.isNotEmpty && visibleIds.every(_selectedIds.contains);
    setState(() {
      if (allVisibleSelected) {
        _selectedIds.removeAll(visibleIds);
      } else {
        _selectedIds.addAll(visibleIds);
      }
    });
  }

  void _confirmBlockSelected() {
    if (_selectedIds.isEmpty) return;
    HapticFeedback.mediumImpact();
    final selectedProfiles = <PeerProfileEntity>[];
    for (final id in _selectedIds) {
      final p = _peerById[id];
      if (p == null) continue;
      selectedProfiles.add(
        PeerProfileEntity(
          id: p.id,
          name: p.displayName,
          designation: p.designation ?? '',
          company: p.companyName ?? '',
          avatarUrl: p.profilePhotoUrl ?? '',
          city: p.city ?? '',
          bio: '',
          industry: p.category ?? '',
          skills: const [],
          connectionStatus: p.connectionStatus,
          impactScore: p.lifeImpactedCount ?? 0,
        ),
      );
    }
    if (selectedProfiles.isEmpty) return;

    context.read<SpeedNetworkingBlockedPeersBloc>().add(
      BlockSelectedPeers(selectedProfiles),
    );
    widget.onChanged?.call();
    Navigator.of(context).pop();
    AppSnackBar.showSuccess(
      context,
      '${selectedProfiles.length} ${selectedProfiles.length == 1 ? 'peer' : 'peers'} blocked from current and future Speed Collaborations.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final surface = isDark ? AppColor.darkSurface : AppColor.white;
    final subtle =
        isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle;

    final visibleIds = _visiblePeers.map((p) => p.id).toSet();
    final allVisibleSelected =
        visibleIds.isNotEmpty && visibleIds.every(_selectedIds.contains);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 540,
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          child: Material(
            color: surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: borderColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColor.error.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.person_off_outlined,
                            size: 20,
                            color: AppColor.error,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Block Peers from Directory',
                                style: AppTypography.titleSmall.copyWith(
                                  color: textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Blocked peers will never match with you in Speed Collaborations',
                                style: AppTypography.bodySmall.copyWith(
                                  color: textSecondary,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close',
                          onPressed: () => Navigator.of(context).pop(),
                          icon: Icon(Icons.close_rounded, color: textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: TextField(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      style: TextStyle(color: textPrimary, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Search peers by name, role, company, or city...',
                        hintStyle: TextStyle(color: textSecondary, fontSize: 13),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: textSecondary,
                          size: 20,
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  _onSearchChanged('');
                                  setState(() {});
                                },
                                icon: Icon(
                                  Icons.close_rounded,
                                  color: textSecondary,
                                  size: 18,
                                ),
                              )
                            : null,
                        filled: true,
                        fillColor: subtle,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: borderColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColor.primaryBlue,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedIds.isEmpty
                              ? '${_visiblePeers.length} available peers'
                              : '${_selectedIds.length} ${_selectedIds.length == 1 ? 'peer' : 'peers'} selected',
                          style: AppTypography.labelSmall.copyWith(
                            color: textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (_visiblePeers.isNotEmpty)
                          TextButton.icon(
                            onPressed: _toggleSelectAllVisible,
                            icon: Icon(
                              allVisibleSelected
                                  ? Icons.deselect_rounded
                                  : Icons.select_all_rounded,
                              size: 16,
                            ),
                            label: Text(
                              allVisibleSelected ? 'Clear All' : 'Select All',
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColor.primaryBlue,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Divider(color: borderColor, height: 1),
                  Expanded(
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: AppColor.primaryBlue,
                            ),
                          )
                        : _errorMessage != null && _visiblePeers.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Unable to load peers list.',
                                        style: TextStyle(
                                          color: textPrimary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      OutlinedButton.icon(
                                        onPressed: () {
                                          setState(() => _isLoading = true);
                                          _loadInitialPeers();
                                        },
                                        icon: const Icon(
                                          Icons.refresh_rounded,
                                          size: 18,
                                        ),
                                        label: const Text('Retry Loading Peers'),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : _visiblePeers.isEmpty
                                ? Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: Text(
                                        'No eligible peers found.',
                                        style: TextStyle(
                                          color: textSecondary,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                    ),
                                    itemCount: _visiblePeers.length,
                                    separatorBuilder: (_, _) => Divider(
                                      color: borderColor.withValues(alpha: 0.6),
                                      height: 1,
                                    ),
                                    itemBuilder: (context, index) {
                                      final peer = _visiblePeers[index];
                                      final isChecked =
                                          _selectedIds.contains(peer.id);
                                      final roleLine = [
                                        if (peer.designation?.isNotEmpty ==
                                            true)
                                          peer.designation!,
                                        if (peer.companyName?.isNotEmpty ==
                                            true)
                                          peer.companyName!,
                                      ].join(' • ');

                                      return InkWell(
                                        onTap: () => _togglePeer(peer.id),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 10,
                                          ),
                                          child: Row(
                                            children: [
                                              Checkbox(
                                                value: isChecked,
                                                activeColor: AppColor.error,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                                onChanged: (_) =>
                                                    _togglePeer(peer.id),
                                              ),
                                              AppAvatar(
                                                imageUrl:
                                                    peer.profilePhotoUrl ?? '',
                                                name: peer.displayName,
                                                size: 42,
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      peer.displayName,
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: textPrimary,
                                                      ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                    if (roleLine.isNotEmpty) ...[
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        roleLine,
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          color: textSecondary,
                                                        ),
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ],
                                                    if (peer.city?.isNotEmpty ==
                                                        true) ...[
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        peer.city!,
                                                        style: TextStyle(
                                                          fontSize: 11.5,
                                                          color: textSecondary,
                                                        ),
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    decoration: BoxDecoration(
                      color: surface,
                      border: Border(top: BorderSide(color: borderColor)),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: _selectedIds.isEmpty
                            ? null
                            : _confirmBlockSelected,
                        icon: const Icon(Icons.block_outlined, size: 18),
                        label: Text(
                          _selectedIds.isEmpty
                              ? 'Select Peers to Block'
                              : 'Block Selected Peers (${_selectedIds.length})',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.error,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: subtle,
                          disabledForegroundColor: textSecondary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
