import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../peers/data/datasources/peers_remote_datasource.dart';
import '../../../../peers/data/repositories_impl/peers_repository_impl.dart';
import '../../../../peers/domain/usecases/send_connection_request_usecase.dart';
import '../../../domain/entities/speed_networking_match_entity.dart';

class SpeedNetworkingBreakView extends StatefulWidget {
  final SpeedNetworkingMatchEntity match;
  final SpeedNetworkingPeerEntity? lastPeer;
  final VoidCallback onExit;
  final VoidCallback? onBreakFinished;

  const SpeedNetworkingBreakView({
    super.key,
    required this.match,
    this.lastPeer,
    required this.onExit,
    this.onBreakFinished,
  });

  @override
  State<SpeedNetworkingBreakView> createState() => _SpeedNetworkingBreakViewState();
}

class _SpeedNetworkingBreakViewState extends State<SpeedNetworkingBreakView> {
  late int _secondsLeft;
  Timer? _breakTimer;
  bool _isConnecting = false;
  bool _isConnectedOrSent = false;

  @override
  void initState() {
    super.initState();
    _secondsLeft = (widget.match.remainingSeconds != null && widget.match.remainingSeconds! > 0)
        ? widget.match.remainingSeconds!
        : widget.match.breakDurationSeconds;

    _breakTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      } else {
        timer.cancel();
        widget.onBreakFinished?.call();
      }
    });
  }

  @override
  void dispose() {
    _breakTimer?.cancel();
    super.dispose();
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

  Future<void> _sendConnectionRequest() async {
    final peer = widget.lastPeer;
    if (peer == null || _isConnecting || _isConnectedOrSent) return;
    setState(() => _isConnecting = true);
    try {
      final useCase = _getSendConnectionUseCase();
      await useCase(peer.id);
      if (mounted) {
        setState(() {
          _isConnecting = false;
          _isConnectedOrSent = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isConnecting = false);
    }
  }

  String _formatTimer(int totalSecs) {
    final m = totalSecs ~/ 60;
    final s = totalSecs % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final nextRound = widget.match.currentRound + 1;
    final peer = widget.lastPeer;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColor.primaryPink.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColor.primaryPink.withValues(alpha: 0.4)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.hourglass_top_rounded, size: 16, color: AppColor.primaryPink),
                  SizedBox(width: 6),
                  Text(
                    'ROUND BREAK (TRANSITION)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColor.primaryPink,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColor.brandGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppColor.primaryPink.withValues(alpha: 0.35),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  _formatTimer(_secondsLeft),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Round ${widget.match.currentRound} Complete!',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Round $nextRound starts in ${_formatTimer(_secondsLeft)}. Take a sip of water, review your notes, and get ready for your next peer!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Colors.white.withValues(alpha: 0.7),
                height: 1.45,
              ),
            ),
            if (peer != null) ...[
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Just Met',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white54,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Container(
                            width: 44,
                            height: 44,
                            color: Colors.white.withValues(alpha: 0.1),
                            child: (peer.avatarUrl != null && peer.avatarUrl!.isNotEmpty)
                                ? CachedNetworkImage(
                                    imageUrl: peer.avatarUrl!,
                                    fit: BoxFit.cover,
                                    errorWidget: (_, _, _) => const Icon(
                                      Icons.person,
                                      color: Colors.white70,
                                    ),
                                  )
                                : const Icon(Icons.person, color: Colors.white70),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                peer.name,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (peer.designation != null || peer.company != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  [peer.designation, peer.company]
                                      .whereType<String>()
                                      .where((s) => s.trim().isNotEmpty)
                                      .join(' • '),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white.withValues(alpha: 0.7),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 36,
                          child: ElevatedButton.icon(
                            onPressed: _isConnectedOrSent || _isConnecting
                                ? null
                                : _sendConnectionRequest,
                            icon: _isConnecting
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Icon(
                                    _isConnectedOrSent
                                        ? Icons.check
                                        : Icons.person_add_alt_1_rounded,
                                    size: 15,
                                  ),
                            label: Text(
                              _isConnectedOrSent
                                  ? 'Sent'
                                  : (_isConnecting ? '...' : 'Connect'),
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _isConnectedOrSent
                                  ? const Color(0xFF10B981)
                                  : AppColor.primaryPink,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: _isConnectedOrSent
                                  ? const Color(0xFF10B981)
                                  : Colors.white12,
                              disabledForegroundColor: Colors.white70,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColor.primaryPink,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Next round will start automatically...',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: widget.onExit,
              child: Text(
                'Leave Session',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
