import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../speed_networking/domain/entities/speed_networking_event_entity.dart';

class SpeedNetworkingBannerCard extends StatefulWidget {
  const SpeedNetworkingBannerCard({super.key});

  @override
  State<SpeedNetworkingBannerCard> createState() =>
      SpeedNetworkingBannerCardState();
}

class SpeedNetworkingBannerCardState extends State<SpeedNetworkingBannerCard> {
  SpeedNetworkingEventEntity? _activeEvent;
  bool _hasChecked = false;

  @override
  void initState() {
    super.initState();
    checkActiveEvent();
  }

  Future<void> checkActiveEvent() async {
    if (!mounted) return;
    try {
      final event = await AppDependencies.instance
          .getActiveSpeedNetworkingEventUseCase()
          .timeout(const Duration(seconds: 4));
      if (!mounted) return;
      if (event == null) {
        setState(() {
          _activeEvent = null;
          _hasChecked = true;
        });
        return;
      }

      final status = event.status.toLowerCase().trim();
      final isEnded =
          status == 'completed' ||
          status == 'ended' ||
          status == 'closed' ||
          status == 'cancelled';
      final isClosedAction =
          event.actionButtonType?.toUpperCase() == 'EVENT_CLOSED';
      final isLive =
          status == 'live' ||
          status == 'in_progress' ||
          status == 'active' ||
          status == 'started' ||
          status.isEmpty;

      if (isEnded || isClosedAction || !isLive) {
        setState(() {
          _activeEvent = null;
          _hasChecked = true;
        });
      } else {
        setState(() {
          _activeEvent = event;
          _hasChecked = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _activeEvent = null;
          _hasChecked = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasChecked || _activeEvent == null) {
      return const SizedBox.shrink();
    }

    final event = _activeEvent!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;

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
                      errorBuilder: (_, __, ___) => const Icon(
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
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFFEF4444,
                              ).withValues(alpha: isDark ? 0.2 : 0.12),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(
                                  0xFFEF4444,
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
                                    shape: BoxShape.circle,
                                    color: Color(0xFFEF4444),
                                  ),
                                ),
                                const SizedBox(width: 3.5),
                                const Text(
                                  'LIVE NOW',
                                  style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFFEF4444),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '1-on-1 Meet',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? const Color(0xFFA5B4FC)
                                  : const Color.fromARGB(255, 0, 0, 0),
                            ),
                          ),
                        ],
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
                Container(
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
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Join Now',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 13,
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
