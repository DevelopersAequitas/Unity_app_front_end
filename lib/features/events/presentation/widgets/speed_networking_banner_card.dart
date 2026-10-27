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
    try {
      final event =
          await AppDependencies.instance.getActiveSpeedNetworkingEventUseCase();
      if (!mounted) return;
      if (event == null) {
        setState(() {
          _activeEvent = null;
          _hasChecked = true;
        });
        return;
      }

      final status = event.status.toLowerCase().trim();
      final isEnded = status == 'completed' ||
          status == 'ended' ||
          status == 'closed' ||
          status == 'cancelled';
      final isClosedAction =
          event.actionButtonType?.toUpperCase() == 'EVENT_CLOSED';

      if (isEnded || isClosedAction) {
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
    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    final statusLower = event.status.toLowerCase().trim();
    final isLive = statusLower == 'live' ||
        statusLower == 'in_progress' ||
        statusLower == 'active' ||
        statusLower.isEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            await Navigator.pushNamed(
              context,
              AppRoutes.speedNetworkingLobby,
            );
            if (mounted) {
              checkActiveEvent();
            }
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border, width: 1),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  surface,
                  AppColor.primaryBlue.withValues(alpha: isDark ? 0.12 : 0.06),
                ],
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppColor.primaryBlue.withValues(alpha: 0.15),
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    color: AppColor.primaryBlue,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              event.title.isNotEmpty
                                  ? event.title
                                  : 'Speed Networking',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: textPrimary,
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
                              color: isLive
                                  ? AppColor.error.withValues(alpha: 0.15)
                                  : AppColor.primaryBlue.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              isLive ? 'LIVE' : event.status.toUpperCase(),
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w500,
                                color: isLive ? AppColor.error : AppColor.primaryBlue,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        event.description.isNotEmpty
                            ? event.description
                            : '1-on-1 instant video matches with founders & peers',
                        style: TextStyle(
                          fontSize: 11.5,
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
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColor.primaryBlue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        event.actionButtonLabel != null &&
                                event.actionButtonLabel!.isNotEmpty &&
                                event.actionButtonLabel!.length <= 8
                            ? event.actionButtonLabel!
                            : 'Join',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColor.white,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: AppColor.white,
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
