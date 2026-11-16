import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/events/peers_event_bus.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../speed_networking/domain/entities/speed_networking_event_entity.dart';

class SpeedNetworkingBannerCard extends StatefulWidget {
  final String sectionTitle;
  final bool alwaysVisible;

  const SpeedNetworkingBannerCard({
    super.key,
    this.sectionTitle = '',
    this.alwaysVisible = false,
  });

  @override
  State<SpeedNetworkingBannerCard> createState() =>
      SpeedNetworkingBannerCardState();
}

class SpeedNetworkingBannerCardState extends State<SpeedNetworkingBannerCard>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _pulseController;
  SpeedNetworkingEventEntity? _fetchedEvent;
  bool _hasChecked = false;
  bool _isChecking = false;
  bool _lastIsLive = false;
  Timer? _clockTickTimer;
  StreamSubscription<PeerBusEvent>? _busSubscription;

  bool get _isLive {
    final e = _fetchedEvent;
    if (e == null) return false;
    return e.isStartedByTime && !e.isEndedByTimeOrStatus;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    checkActiveEvent();

    // Refresh when a Speed Networking registration, payment, join, or leave change occurs.
    _busSubscription = PeersEventBus.instance.stream.listen((event) {
      if (event is SpeedNetworkingEventChangedBusEvent && mounted) {
        checkActiveEvent();
      }
    });

    // Local 1-second clock evaluator: rebuilds only when start_time or end_time crosses a live boundary.
    _clockTickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _fetchedEvent == null) return;
      final liveNow = _isLive;
      if (liveNow != _lastIsLive) {
        _lastIsLive = liveNow;
        setState(() {});
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      checkActiveEvent();
    }
  }

  Future<void> checkActiveEvent() async {
    if (_isChecking || !mounted) return;
    _isChecking = true;
    try {
      final event = await AppDependencies.instance
          .getActiveSpeedNetworkingEventUseCase()
          .timeout(const Duration(seconds: 4));
      if (!mounted) return;
      setState(() {
        _fetchedEvent = event;
        _hasChecked = true;
        _lastIsLive = _isLive;
      });
    } catch (_) {
      if (!mounted) return;
      if (!_hasChecked) {
        setState(() {
          _hasChecked = true;
        });
      }
    } finally {
      _isChecking = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clockTickTimer?.cancel();
    _busSubscription?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;

    if (!_hasChecked || !_isLive) {
      if (!widget.alwaysVisible) {
        return const SizedBox.shrink();
      }
      return _buildAlwaysVisibleCard(context, isDark, textPrimary);
    }

    final event = _fetchedEvent!;

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            await Navigator.pushNamed(context, AppRoutes.speedNetworkingLobby);
            if (mounted) {
              checkActiveEvent();
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF161924) : AppColor.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF6366F1).withValues(alpha: 0.35)
                    : const Color(0xFF6366F1).withValues(alpha: 0.22),
                width: 1.2,
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  isDark ? const Color(0xFF161924) : AppColor.white,
                  isDark ? const Color(0xFF201D33) : const Color(0xFFF5F3FF),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(
                    0xFF6366F1,
                  ).withValues(alpha: isDark ? 0.16 : 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                // Compact 3D Illustration / Badge
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            isDark
                                ? const Color(0xFF26233E)
                                : const Color(0xFFEEF2FF),
                            isDark
                                ? const Color(0xFF1E2133)
                                : const Color(0xFFE0E7FF),
                          ],
                        ),
                        border: Border.all(
                          color: const Color(
                            0xFF6366F1,
                          ).withValues(alpha: isDark ? 0.30 : 0.18),
                          width: 0.8,
                        ),
                      ),
                      child: Center(
                        child: Image.asset(
                          'assets/images/speed_networking_3d.png',
                          width: 40,
                          height: 40,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.bolt_rounded,
                            color: Color(0xFF6366F1),
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                    // Pulsing Live Indicator Dot
                    Positioned(
                      top: -2,
                      right: -2,
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, _) {
                          final v = _pulseController.value;
                          return Container(
                            width: 11,
                            height: 11,
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFF161924)
                                    : Colors.white,
                                width: 1.8,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF10B981,
                                  ).withValues(alpha: 0.4 + (0.4 * v)),
                                  blurRadius: 4 + (3 * v),
                                  spreadRadius: 0.5 * v,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 11),

                // Middle Text Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF10B981,
                              ).withValues(alpha: isDark ? 0.2 : 0.12),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(
                                  0xFF10B981,
                                ).withValues(alpha: 0.35),
                                width: 0.8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 5,
                                  height: 5,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF10B981),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Text(
                                  'LIVE NOW',
                                  style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF10B981),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          if (event.totalRounds > 0)
                            Text(
                              '${event.totalRounds} Rounds • ${(event.roundDurationSeconds / 60).ceil()}m each',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? const Color(0xFFA5B4FC)
                                    : const Color(0xFF64748B),
                              ),
                            )
                          else
                            Text(
                              '1-on-1 Video Match',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? const Color(0xFFA5B4FC)
                                    : const Color(0xFF64748B),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        event.title.isNotEmpty
                            ? event.title
                            : 'Speed Collaboration ⚡',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Right Join Action Pill
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, _) {
                    final v = _pulseController.value;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF6366F1,
                            ).withValues(alpha: 0.25 + (0.2 * v)),
                            blurRadius: 6 + (4 * v),
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            event.isRegistered ? 'Join' : 'Join',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 13,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAlwaysVisibleCard(
    BuildContext context,
    bool isDark,
    Color textPrimary,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            await Navigator.pushNamed(context, AppRoutes.speedNetworkingLobby);
            if (mounted) {
              checkActiveEvent();
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF161924) : AppColor.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF6366F1).withValues(alpha: 0.35)
                    : const Color(0xFF6366F1).withValues(alpha: 0.22),
                width: 1.2,
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  isDark ? const Color(0xFF161924) : AppColor.white,
                  isDark ? const Color(0xFF201D33) : const Color(0xFFF5F3FF),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(
                    0xFF6366F1,
                  ).withValues(alpha: isDark ? 0.16 : 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        isDark
                            ? const Color(0xFF26233E)
                            : const Color(0xFFEEF2FF),
                        isDark
                            ? const Color(0xFF1E2133)
                            : const Color(0xFFE0E7FF),
                      ],
                    ),
                    border: Border.all(
                      color: const Color(
                        0xFF6366F1,
                      ).withValues(alpha: isDark ? 0.30 : 0.18),
                      width: 0.8,
                    ),
                  ),
                  child: Center(
                    child: Image.asset(
                      'assets/images/speed_networking_3d.png',
                      width: 30,
                      height: 30,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.bolt_rounded,
                        color: Color(0xFF6366F1),
                        size: 22,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF6366F1,
                              ).withValues(alpha: isDark ? 0.2 : 0.12),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(
                                  0xFF6366F1,
                                ).withValues(alpha: 0.35),
                                width: 0.8,
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.bolt_rounded,
                                  size: 9.5,
                                  color: Color(0xFF6366F1),
                                ),
                                SizedBox(width: 2.5),
                                Text(
                                  'SPEED COLLABORATION',
                                  style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF6366F1),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '1-on-1 Fast-Track',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? const Color(0xFFA5B4FC)
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Meet Verified Peers in 3-Min Rounds ⚡',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Connect, pitch, and exchange business contacts live',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? Colors.white60
                              : const Color(0xFF64748B),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6.5,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6366F1).withValues(alpha: 0.35),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Join Lobby',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                      SizedBox(width: 3),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 12,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
