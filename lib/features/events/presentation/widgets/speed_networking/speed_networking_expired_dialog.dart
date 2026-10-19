import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../peers/data/datasources/peers_remote_datasource.dart';
import '../../../../peers/data/repositories_impl/peers_repository_impl.dart';
import '../../../../peers/domain/usecases/send_connection_request_usecase.dart';
import '../../../domain/entities/speed_networking_match_entity.dart';

class SpeedNetworkingExpiredDialog {
  const SpeedNetworkingExpiredDialog._();

  static Future<void> show({
    required BuildContext context,
    SpeedNetworkingPeerEntity? peer,
    required VoidCallback onExit,
    required VoidCallback onNextPeer,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _SpeedNetworkingExpiredDialogView(
        peer: peer,
        onExit: onExit,
        onNextPeer: onNextPeer,
      ),
    );
  }
}

class _SpeedNetworkingExpiredDialogView extends StatefulWidget {
  final SpeedNetworkingPeerEntity? peer;
  final VoidCallback onExit;
  final VoidCallback onNextPeer;

  const _SpeedNetworkingExpiredDialogView({
    required this.peer,
    required this.onExit,
    required this.onNextPeer,
  });

  @override
  State<_SpeedNetworkingExpiredDialogView> createState() =>
      _SpeedNetworkingExpiredDialogViewState();
}

class _SpeedNetworkingExpiredDialogViewState
    extends State<_SpeedNetworkingExpiredDialogView> {
  bool _isConnecting = false;
  bool _isConnectedOrSent = false;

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

  Future<void> _sendConnectionRequest() async {
    if (widget.peer == null || _isConnecting || _isConnectedOrSent) return;
    setState(() => _isConnecting = true);
    try {
      final useCase = _getSendConnectionUseCase();
      await useCase(widget.peer!.id);
      if (mounted) {
        setState(() {
          _isConnecting = false;
          _isConnectedOrSent = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isConnecting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF131B2E) : AppColor.lightSurface;
    final textPrimary = isDark ? Colors.white : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? Colors.white.withValues(alpha: 0.7) : AppColor.lightTextSecondary;

    final peer = widget.peer;
    final subtitle = [peer?.designation, peer?.company]
        .whereType<String>()
        .where((s) => s.trim().isNotEmpty)
        .join(' • ');

    return AlertDialog(
      backgroundColor: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
      ),
      contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColor.primaryPink.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.timer_off_outlined, size: 14, color: AppColor.primaryPink),
                SizedBox(width: 5),
                Text(
                  'ROUND COMPLETED',
                  style: TextStyle(
                    color: AppColor.primaryPink,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Time\'s up for this round!',
            style: TextStyle(
              color: textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            peer != null
                ? 'Did you enjoy connecting with ${peer.name}? Send a request so you stay in touch.'
                : 'Your networking round has finished. Proceed to your next peer match?',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textSecondary,
              fontSize: 12.5,
              fontWeight: FontWeight.w400,
              height: 1.4,
            ),
          ),
          if (peer != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 42,
                      height: 42,
                      color: Colors.white.withValues(alpha: 0.1),
                      child: (peer.avatarUrl != null && peer.avatarUrl!.isNotEmpty)
                          ? CachedNetworkImage(
                              imageUrl: peer.avatarUrl!,
                              fit: BoxFit.cover,
                              errorWidget: (context, url, error) => const Icon(
                                Icons.person_rounded,
                                color: Colors.white70,
                                size: 24,
                              ),
                            )
                          : const Icon(
                              Icons.person_rounded,
                              color: Colors.white70,
                              size: 24,
                            ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          peer.name,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitle.isNotEmpty)
                          Text(
                            subtitle,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              color: textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: _isConnectedOrSent || _isConnecting
                        ? null
                        : _sendConnectionRequest,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _isConnectedOrSent
                            ? const Color(0xFF10B981).withValues(alpha: 0.2)
                            : AppColor.primaryPink,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_isConnecting)
                            const SizedBox(
                              width: 12,
                              height: 12,
                              child: CircularProgressIndicator(
                                strokeWidth: 1.5,
                                color: Colors.white,
                              ),
                            )
                          else
                            Icon(
                              _isConnectedOrSent
                                  ? Icons.check_rounded
                                  : Icons.person_add_alt_1_rounded,
                              size: 13,
                              color: _isConnectedOrSent
                                  ? const Color(0xFF10B981)
                                  : Colors.white,
                            ),
                          const SizedBox(width: 4),
                          Text(
                            _isConnectedOrSent ? 'Sent' : 'Connect',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _isConnectedOrSent
                                  ? const Color(0xFF10B981)
                                  : Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  widget.onExit();
                },
                child: Text(
                  'Exit Session',
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                height: 42,
                decoration: BoxDecoration(
                  gradient: AppColor.brandGradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColor.primaryPink.withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    widget.onNextPeer();
                  },
                  child: const Text(
                    'Next Peer',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
