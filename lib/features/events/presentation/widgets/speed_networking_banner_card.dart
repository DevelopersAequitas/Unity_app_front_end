import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../speed_networking/domain/entities/speed_networking_event_entity.dart';

class SpeedNetworkingBannerCard extends StatefulWidget {
  const SpeedNetworkingBannerCard({super.key, required String sectionTitle});

  @override
  State<SpeedNetworkingBannerCard> createState() =>
      SpeedNetworkingBannerCardState();
}

class SpeedNetworkingBannerCardState extends State<SpeedNetworkingBannerCard>
    with WidgetsBindingObserver {
  /// Raw event returned by backend (kept even prior to start time so local 1s clock flips instantly)
  SpeedNetworkingEventEntity? _fetchedEvent;
  bool _hasChecked = false;
  bool _isChecking = false;
  bool _lastVisible = false;
  Timer? _statusPollTimer;
  Timer? _clockTickTimer;

  bool get _shouldShow {
    final e = _fetchedEvent;
    if (e == null) return false;
    return e.isStartedByTime && !e.isEndedByTimeOrStatus;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    checkActiveEvent();
    // Poll backend every 3 seconds so newly created or manually ended events appear/disappear immediately
    _statusPollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      checkActiveEvent();
    });
    // Tick local clock every 1 second so the banner appears at the exact start second and disappears at the exact end second without reload
    _clockTickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final nowVisible = _shouldShow;
      if (nowVisible != _lastVisible) {
        setState(() {
          _lastVisible = nowVisible;
        });
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      checkActiveEvent();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _statusPollTimer?.cancel();
    _clockTickTimer?.cancel();
    super.dispose();
  }

  Future<void> checkActiveEvent() async {
    if (!mounted || _isChecking) return;
    _isChecking = true;
    try {
      final event = await AppDependencies.instance
          .getActiveSpeedNetworkingEventUseCase()
          .timeout(const Duration(seconds: 4));
      if (!mounted) return;

      final nextVisible =
          event != null && event.isStartedByTime && !event.isEndedByTimeOrStatus;

      if (_fetchedEvent != event || !_hasChecked || _lastVisible != nextVisible) {
        setState(() {
          _fetchedEvent = event;
          _hasChecked = true;
          _lastVisible = nextVisible;
        });
      }
    } catch (_) {
      if (mounted && !_hasChecked) {
        setState(() {
          _hasChecked = true;
        });
      }
    } finally {
      _isChecking = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasChecked || !_shouldShow) {
      return const SizedBox.shrink();
    }

    final event = _fetchedEvent!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;

    if (!_hasChecked || _activeEvent == null) {
      if (!widget.alwaysVisible) {
        return const SizedBox.shrink();
      }
      return _buildAlwaysVisibleCard(context, isDark, textPrimary);
    }

    final event = _activeEvent!;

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
                // 3D Speed Networking Badge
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
                // Title and LIVE tag
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Builder(
                        builder: (context) {
                          final isLiveEvent = event.status.toLowerCase() == 'live' ||
                              event.status.toLowerCase() == 'in_progress' ||
                              event.status.toLowerCase() == 'active' ||
                              event.status.toLowerCase() == 'started';

                          final subtitle = isLiveEvent
                              ? '1-on-1 Meet'
                              : (event.participantsCount > 0
                                  ? '${event.participantsCount} Registered'
                                  : 'Starts Soon');

                          return Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isLiveEvent
                                      ? const Color(0xFFEF4444).withValues(alpha: isDark ? 0.2 : 0.12)
                                      : const Color(0xFF6366F1).withValues(alpha: isDark ? 0.2 : 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: isLiveEvent
                                        ? const Color(0xFFEF4444).withValues(alpha: 0.35)
                                        : const Color(0xFF6366F1).withValues(alpha: 0.35),
                                    width: 0.8,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 5,
                                      height: 5,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isLiveEvent
                                            ? const Color(0xFFEF4444)
                                            : const Color(0xFF6366F1),
                                      ),
                                    ),
                                    const SizedBox(width: 3.5),
                                    Text(
                                      isLiveEvent ? 'LIVE NOW' : 'SCHEDULED',
                                      style: TextStyle(
                                        fontSize: 8.5,
                                        fontWeight: FontWeight.w800,
                                        color: isLiveEvent
                                            ? const Color(0xFFEF4444)
                                            : const Color(0xFF6366F1),
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                subtitle,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? const Color(0xFFA5B4FC)
                                      : const Color.fromARGB(255, 0, 0, 0),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 3),
                      Text(
                        event.title.isNotEmpty
                            ? event.title
                            : 'Join Speed Networking ⚡',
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
                // High-End Join Button
                Builder(
                  builder: (context) {
                    final isLiveEvent = event.status.toLowerCase() == 'live' ||
                        event.status.toLowerCase() == 'in_progress' ||
                        event.status.toLowerCase() == 'active' ||
                        event.status.toLowerCase() == 'started';
                    final String actionText;
                    if (isLiveEvent) {
                      actionText = 'Join Now';
                    } else if (event.isRegistered) {
                      actionText = 'Registered';
                    } else {
                      actionText = 'Register';
                    }

                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColor.brandGradient,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.primaryPink.withValues(
                              alpha: isDark ? 0.45 : 0.3,
                            ),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            actionText,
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
                                  'SPEED NETWORKING',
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
                          color:
                              isDark ? Colors.white60 : const Color(0xFF64748B),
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
                        color: const Color(
                          0xFF6366F1,
                        ).withValues(alpha: 0.35),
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
