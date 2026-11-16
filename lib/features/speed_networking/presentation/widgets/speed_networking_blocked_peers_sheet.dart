import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/cache/app_cache_keys.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_snack_bar.dart';

class SpeedNetworkingBlockedPeersSheet extends StatefulWidget {
  const SpeedNetworkingBlockedPeersSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const SpeedNetworkingBlockedPeersSheet(),
    );
  }

  @override
  State<SpeedNetworkingBlockedPeersSheet> createState() =>
      _SpeedNetworkingBlockedPeersSheetState();
}

class _SpeedNetworkingBlockedPeersSheetState
    extends State<SpeedNetworkingBlockedPeersSheet> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _blockedPeers = [];

  @override
  void initState() {
    super.initState();
    _loadBlockedPeers();
  }

  Future<void> _loadBlockedPeers() async {
    setState(() => _isLoading = true);
    try {
      final rawIds = await HiveCacheStore().get<dynamic>(
        AppCacheBoxes.appCacheBox,
        'speed_networking_blocked_peer_ids_v1',
      );
      final rawMeta = await HiveCacheStore().get<dynamic>(
        AppCacheBoxes.appCacheBox,
        'speed_networking_blocked_peers_meta_v1',
      );

      final List<String> ids = [];
      if (rawIds is List) {
        for (final item in rawIds) {
          if (item != null && item.toString().isNotEmpty) {
            ids.add(item.toString());
          }
        }
      }

      final Map<String, dynamic> metaMap =
          rawMeta is Map ? Map<String, dynamic>.from(rawMeta) : {};

      final List<Map<String, dynamic>> list = [];
      for (final id in ids) {
        if (metaMap.containsKey(id) && metaMap[id] is Map) {
          list.add(Map<String, dynamic>.from(metaMap[id] as Map));
        } else {
          list.add({
            'id': id,
            'name': 'Peer',
            'avatar_url': null,
          });
        }
      }

      if (mounted) {
        setState(() {
          _blockedPeers = list;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _unblockPeer(String peerId, String peerName) async {
    HapticFeedback.lightImpact();
    try {
      final rawIds = await HiveCacheStore().get<dynamic>(
        AppCacheBoxes.appCacheBox,
        'speed_networking_blocked_peer_ids_v1',
      );
      final rawMeta = await HiveCacheStore().get<dynamic>(
        AppCacheBoxes.appCacheBox,
        'speed_networking_blocked_peers_meta_v1',
      );

      final List<String> ids = [];
      if (rawIds is List) {
        for (final item in rawIds) {
          final s = item?.toString() ?? '';
          if (s.isNotEmpty && s != peerId) {
            ids.add(s);
          }
        }
      }

      await HiveCacheStore().set(
        AppCacheBoxes.appCacheBox,
        'speed_networking_blocked_peer_ids_v1',
        ids,
      );

      if (rawMeta is Map) {
        final metaMap = Map<String, dynamic>.from(rawMeta);
        metaMap.remove(peerId);
        await HiveCacheStore().set(
          AppCacheBoxes.appCacheBox,
          'speed_networking_blocked_peers_meta_v1',
          metaMap,
        );
      }

      if (mounted) {
        setState(() {
          _blockedPeers.removeWhere((p) => p['id']?.toString() == peerId);
        });
        AppSnackBar.showSuccess(
          context,
          '$peerName unblocked from Speed Collaboration matching.',
        );
      }
    } catch (_) {}
  }

  Future<void> _unblockAll() async {
    HapticFeedback.mediumImpact();
    try {
      await HiveCacheStore().set(
        AppCacheBoxes.appCacheBox,
        'speed_networking_blocked_peer_ids_v1',
        <String>[],
      );
      await HiveCacheStore().set(
        AppCacheBoxes.appCacheBox,
        'speed_networking_blocked_peers_meta_v1',
        <String, dynamic>{},
      );
      if (mounted) {
        setState(() {
          _blockedPeers.clear();
        });
        AppSnackBar.showSuccess(
          context,
          'All peers unblocked from Speed Collaboration matching.',
        );
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Center(
      heightFactor: 1.0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Material(
          color: isDark ? AppColor.darkSurface : AppColor.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                20 + MediaQuery.of(context).padding.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Drag Handle
                  Container(
                    width: 38,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF3B4354)
                          : const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header Row with Title & Unblock All Action
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColor.error.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.block_rounded,
                              size: 18,
                              color: AppColor.error,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Blocked from Matching',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                              Text(
                                'Speed Collaboration Only',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (_blockedPeers.isNotEmpty)
                        TextButton(
                          onPressed: _unblockAll,
                          child: const Text(
                            'Unblock All',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColor.primaryBlue,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 36),
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  else if (_blockedPeers.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF1E2333)
                                  : const Color(0xFFF1F5F9),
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
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'You have not blocked anyone from matching.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.45,
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _blockedPeers.length,
                        separatorBuilder: (_, __) => Divider(
                          color: isDark
                              ? const Color(0xFF262D3D)
                              : const Color(0xFFE2E8F0),
                          height: 1,
                        ),
                        itemBuilder: (context, index) {
                          final peer = _blockedPeers[index];
                          final id = peer['id']?.toString() ?? '';
                          final name = peer['name']?.toString() ?? 'Peer';
                          final avatarUrl = peer['avatar_url']?.toString();

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: isDark
                                      ? const Color(0xFF262D3D)
                                      : const Color(0xFFE2E8F0),
                                  backgroundImage: (avatarUrl != null &&
                                          avatarUrl.isNotEmpty)
                                      ? NetworkImage(avatarUrl)
                                      : null,
                                  child: (avatarUrl == null ||
                                          avatarUrl.isEmpty)
                                      ? Text(
                                          name.isNotEmpty
                                              ? name[0].toUpperCase()
                                              : 'P',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: textPrimary,
                                          ),
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: textPrimary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Never match in Speed Collaboration',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton(
                                  onPressed: () => _unblockPeer(id, name),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 6,
                                    ),
                                    side: BorderSide(
                                      color: isDark
                                          ? const Color(0xFF3B4354)
                                          : const Color(0xFFCBD5E1),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  child: const Text(
                                    'Unblock',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColor.primaryBlue,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        backgroundColor: isDark
                            ? const Color(0xFF1E2333)
                            : const Color(0xFFF1F5F9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(23),
                        ),
                      ),
                      child: Text(
                        'Close',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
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
