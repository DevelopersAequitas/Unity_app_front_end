import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/router/app_router.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../peers/data/datasources/peers_remote_datasource.dart';
import '../../../../peers/data/repositories_impl/peers_repository_impl.dart';
import '../../../../peers/domain/usecases/get_member_profile_usecase.dart';
import '../../../../peers/domain/usecases/send_connection_request_usecase.dart';
import '../../../../profile/domain/entities/profile_entity.dart';
import '../../../domain/entities/speed_networking_match_entity.dart';

class SpeedNetworkingPeerQuickSheet extends StatefulWidget {
  final SpeedNetworkingPeerEntity peer;

  const SpeedNetworkingPeerQuickSheet({
    super.key,
    required this.peer,
  });

  static Future<void> show({
    required BuildContext context,
    required SpeedNetworkingPeerEntity peer,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => SpeedNetworkingPeerQuickSheet(peer: peer),
    );
  }

  @override
  State<SpeedNetworkingPeerQuickSheet> createState() =>
      _SpeedNetworkingPeerQuickSheetState();
}

class _SpeedNetworkingPeerQuickSheetState
    extends State<SpeedNetworkingPeerQuickSheet> {
  bool _isConnecting = false;
  bool _isConnectedOrSent = false;
  String? _connectError;
  ProfileEntity? _fullProfile;
  bool _isLoadingProfile = true;

  @override
  void initState() {
    super.initState();
    _fetchProfileDetails();
  }

  SendConnectionRequestUseCase _getSendConnectionUseCase() {
    try {
      return context.read<SendConnectionRequestUseCase>();
    } catch (_) {
      final dio = DioClient();
      final remote = PeersRemoteDataSourceImpl(dioClient: dio);
      final repo = PeersRepositoryImpl(remoteDataSource: remote);
      return SendConnectionRequestUseCase(repo);
    }
  }

  GetMemberProfileUseCase _getProfileUseCase() {
    try {
      return context.read<GetMemberProfileUseCase>();
    } catch (_) {
      final dio = DioClient();
      final remote = PeersRemoteDataSourceImpl(dioClient: dio);
      final repo = PeersRepositoryImpl(remoteDataSource: remote);
      return GetMemberProfileUseCase(repo);
    }
  }

  Future<void> _fetchProfileDetails() async {
    try {
      final useCase = _getProfileUseCase();
      final profile = await useCase(widget.peer.id);
      if (mounted) {
        setState(() {
          _fullProfile = profile;
          _isLoadingProfile = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingProfile = false);
      }
    }
  }

  Future<void> _sendConnectionRequest() async {
    if (_isConnecting || _isConnectedOrSent) return;
    setState(() {
      _isConnecting = true;
      _connectError = null;
    });

    try {
      final useCase = _getSendConnectionUseCase();
      await useCase(widget.peer.id);
      if (mounted) {
        setState(() {
          _isConnecting = false;
          _isConnectedOrSent = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isConnecting = false;
          _connectError = 'Could not send request. Please try again.';
        });
      }
    }
  }

  void _openFullProfile() {
    Navigator.pop(context);
    Navigator.pushNamed(
      context,
      AppRoutes.peerProfile,
      arguments: {'peerId': widget.peer.id},
    );
  }

  @override
  Widget build(BuildContext context) {
    final subtitleParts = [
      widget.peer.designation,
      widget.peer.company,
    ].whereType<String>().where((s) => s.trim().isNotEmpty).toList();
    final subtitle = subtitleParts.join(' • ');

    final bio = (widget.peer.bio != null && widget.peer.bio!.trim().isNotEmpty)
        ? widget.peer.bio
        : (_fullProfile?.bio ?? _fullProfile?.experienceSummary);
    final industry = (widget.peer.industry != null && widget.peer.industry!.trim().isNotEmpty)
        ? widget.peer.industry
        : (_fullProfile?.businessCategory ??
            (_fullProfile?.industryTags.isNotEmpty == true
                ? _fullProfile!.industryTags.first
                : null));
    final String? city = (widget.peer.city != null && widget.peer.city!.trim().isNotEmpty)
        ? widget.peer.city
        : (_fullProfile?.city?.name ?? _fullProfile?.businessCity);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF131B2E),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.7),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(32),
                  child: Container(
                    width: 64,
                    height: 64,
                    color: Colors.white.withValues(alpha: 0.08),
                    child: (widget.peer.avatarUrl != null &&
                            widget.peer.avatarUrl!.isNotEmpty)
                        ? CachedNetworkImage(
                            imageUrl: widget.peer.avatarUrl!,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColor.primaryPink,
                              ),
                            ),
                            errorWidget: (context, url, error) => const Icon(
                              Icons.person_rounded,
                              size: 36,
                              color: Colors.white70,
                            ),
                          )
                        : const Icon(
                            Icons.person_rounded,
                            size: 36,
                            color: Colors.white70,
                          ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              widget.peer.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColor.primaryPink.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Live Peer',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: AppColor.primaryPink,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (city != null && city.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 13,
                              color: Colors.white.withValues(alpha: 0.5),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              city,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                                color: Colors.white.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: Colors.white70),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton.icon(
                      onPressed: _isConnectedOrSent || _isConnecting
                          ? null
                          : _sendConnectionRequest,
                      icon: _isConnecting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              _isConnectedOrSent
                                  ? Icons.check_circle_rounded
                                  : Icons.person_add_alt_1_rounded,
                              size: 18,
                            ),
                      label: Text(
                        _isConnectedOrSent
                          ? 'Request Sent'
                          : (_isConnecting ? 'Connecting...' : 'Connect'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isConnectedOrSent
                            ? const Color(0xFF10B981)
                            : AppColor.primaryPink,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: _isConnectedOrSent
                            ? const Color(0xFF10B981)
                            : Colors.white.withValues(alpha: 0.15),
                        disabledForegroundColor: Colors.white70,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    onPressed: _openFullProfile,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Full Profile',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_forward_rounded, size: 15),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (_connectError != null) ...[
              const SizedBox(height: 8),
              Text(
                _connectError!,
                style: const TextStyle(color: AppColor.error, fontSize: 11),
              ),
            ],
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'About & Focus',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (_isLoadingProfile && bio == null && industry == null)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Center(
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColor.primaryPink,
                          ),
                        ),
                      ),
                    )
                  else if (bio != null && bio.trim().isNotEmpty)
                    Text(
                      bio.trim(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withValues(alpha: 0.8),
                        height: 1.4,
                      ),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    )
                  else
                    Text(
                      'No bio provided yet. Exchange insights and make a connection in this round!',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withValues(alpha: 0.5),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  if (industry != null && industry.trim().isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Industry: $industry',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
