import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/events/peers_event_bus.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../speed_networking/domain/entities/speed_networking_event_entity.dart';

class SpeedNetworkingBannerCard extends StatefulWidget {
  final String sectionTitle;
  final bool alwaysVisible;
  final Future<SpeedNetworkingEventEntity?> Function()? fetchActiveEventOverride;
  final Future<void> Function(BuildContext context, SpeedNetworkingEventEntity event)?
      onJoinTapOverride;

  const SpeedNetworkingBannerCard({
    super.key,
    this.sectionTitle = '',
    this.alwaysVisible = false,
    this.fetchActiveEventOverride,
    this.onJoinTapOverride,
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
      final event = widget.fetchActiveEventOverride != null
          ? await widget.fetchActiveEventOverride!()
          : await AppDependencies.instance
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

  Future<void> _openEventDetails(
    BuildContext context,
    SpeedNetworkingEventEntity event,
  ) async {
    if (widget.onJoinTapOverride != null) {
      await widget.onJoinTapOverride!(context, event);
    } else {
      await AppRouter.toSpeedNetworkingEventDetails(
        context,
        eventId: event.id,
        initialEvent: event,
      );
    }
    if (mounted) {
      checkActiveEvent();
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

  Widget _buildBannerImage({double width = 48, double height = 48}) {
    return SvgPicture.asset(
      'assets/icons-svg/speed_networking_2d.svg',
      width: width,
      height: height,
      fit: BoxFit.contain,
      placeholderBuilder: (_) => Icon(
        Icons.bolt_rounded,
        color: const Color(0xFF6366F1),
        size: height * 0.6,
      ),
    );
  }

  Widget _buildStatusPill({
    required bool isDark,
    required Color accent,
    required String label,
    Widget? leading,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.2 : 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: accent.withValues(alpha: 0.35),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            leading,
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              color: accent,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerCardShell({
    required bool isDark,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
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
            child: child,
          ),
        ),
      ),
    );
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
    final isEventRegistered = event.isPaidEvent
        ? (event.isRegistered && event.userHasPaid)
        : event.isRegistered;

    return _buildBannerCardShell(
      isDark: isDark,
      onTap: () => _openEventDetails(context, event),
      child: Row(
        children: [
          _buildBannerImage(),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildStatusPill(
                  isDark: isDark,
                  accent: const Color(0xFF10B981),
                  label: 'LIVE NOW',
                  leading: Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: Color(0xFF10B981),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  event.title.isNotEmpty
                      ? event.title.replaceAll(
                          RegExp(r'speed[_\s-]*networking', caseSensitive: false),
                          'Speed Collaboration',
                        )
                      : 'Speed Collaboration',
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
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, _) {
              final v = _pulseController.value;
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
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
                      isEventRegistered ? 'Join' : 'Register',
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
    );
  }

  Widget _buildAlwaysVisibleCard(
    BuildContext context,
    bool isDark,
    Color textPrimary,
  ) {
    final event = _fetchedEvent;
    final isEventRegistered =
        event != null &&
        (event.isPaidEvent
            ? (event.isRegistered && event.userHasPaid)
            : event.isRegistered);
    return _buildBannerCardShell(
      isDark: isDark,
      onTap: () async {
        if (event != null) {
          await _openEventDetails(context, event);
          return;
        }
        await Navigator.pushNamed(context, AppRoutes.speedNetworkingLobby);
        if (mounted) {
          checkActiveEvent();
        }
      },
      child: Row(
        children: [
          _buildBannerImage(width: 46, height: 46),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildStatusPill(
                  isDark: isDark,
                  accent: const Color(0xFF6366F1),
                  label: 'SPEED COLLABORATION',
                  leading: const Icon(
                    Icons.bolt_rounded,
                    size: 9.5,
                    color: Color(0xFF6366F1),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  event?.title.isNotEmpty == true
                      ? event!.title.replaceAll(
                          RegExp(r'speed[_\s-]*networking', caseSensitive: false),
                          'Speed Collaboration',
                        )
                      : 'Speed Collaboration',
                  style: TextStyle(
                    fontSize: 13.5,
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
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isEventRegistered ? 'Join' : 'Register',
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
          ),
        ],
      ),
    );
  }
}
