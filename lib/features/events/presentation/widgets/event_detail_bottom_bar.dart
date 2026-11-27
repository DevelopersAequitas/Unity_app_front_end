import 'package:flutter/material.dart';
import 'package:unity_app/features/events/domain/entities/user_registration_info.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/primary_pill_button.dart';
import '../../domain/entities/event_entity.dart';
import '../../domain/entities/event_registration_entity.dart';

class EventDetailBottomBar extends StatelessWidget {
  final EventEntity event;
  final EventRegistrationEntity? registration;
  final bool isPro;
  final bool isInEventCircle;
  final bool hasAnyJoinedCircle;
  final bool isRegistering;
  final VoidCallback onAttend;
  final VoidCallback onRequestToAttend;
  final VoidCallback onUpgradeToPro;
  final VoidCallback onProceedToPay;
  final VoidCallback onViewQr;
  final VoidCallback? onGiveFeedback;
  final VoidCallback? onJoinSpeedNetworking;

  const EventDetailBottomBar({
    super.key,
    required this.event,
    this.registration,
    required this.isPro,
    required this.isInEventCircle,
    this.hasAnyJoinedCircle = true,
    this.isRegistering = false,
    required this.onAttend,
    required this.onRequestToAttend,
    required this.onUpgradeToPro,
    required this.onProceedToPay,
    required this.onViewQr,
    this.onGiveFeedback,
    this.onJoinSpeedNetworking,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final ticketPriceClean =
        event.ticketPrice?.replaceAll(RegExp(r'[^0-9.]'), '') ?? '';
    final parsedPrice = double.tryParse(ticketPriceClean) ?? 0;
    final isPaidEvent = event.isPaid || parsedPrice > 0 || event.isPaidEvent;

    // Prioritize active registration state from Bloc over initial event model registration
    final reg = registration != null
        ? UserRegistrationInfo(
            isRegistered: registration!.isConfirmed,
            registrationId: registration!.registrationId,
            status: registration!.status,
            paymentStatus: registration!.paymentStatus,
            checkoutUrl: registration!.paymentUrl ?? registration!.checkoutUrl,
            qrToken: registration!.qrToken,
            qrCodeUrl: registration!.qrCodeUrl,
          )
        : event.userRegistration;

    final hasActiveReg =
        (registration != null) ||
        (reg != null &&
            reg.registrationId != null &&
            reg.registrationId!.trim().isNotEmpty);

    final status = registration != null
        ? registration!.status.toLowerCase().trim()
        : (hasActiveReg ? (reg?.status?.toLowerCase().trim() ?? '') : '');

    final paymentStatus = registration != null
        ? (registration!.paymentStatus?.toLowerCase().trim() ?? '')
        : (hasActiveReg
              ? (reg?.paymentStatus?.toLowerCase().trim() ?? '')
              : '');

    final isPaidPaymentStatus =
        paymentStatus == 'paid' || paymentStatus == 'success';

    final isApproved = status == 'approved' || status == 'accepted';

    final isPendingApproval =
        !isApproved &&
        ((registration != null &&
                (registration!.isPendingApproval ||
                    status == 'requested' ||
                    status == 'pending' ||
                    status == 'pending_approval' ||
                    status == 'pending_request')) ||
            (hasActiveReg &&
                (status == 'requested' ||
                    status == 'pending' ||
                    status == 'pending_approval' ||
                    status == 'pending_admin_approval' ||
                    status == 'pending_request')));

    final hasCheckoutUrl =
        (reg?.checkoutUrl != null && reg!.checkoutUrl!.isNotEmpty) ||
        (registration?.checkoutUrl != null &&
            registration!.checkoutUrl!.isNotEmpty) ||
        (registration?.paymentUrl != null &&
            registration!.paymentUrl!.isNotEmpty);

    final hasRazorpay =
        (registration?.razorpayPayload != null &&
            registration!.razorpayPayload!.isNotEmpty) ||
        (registration?.razorpayOrderId != null &&
            registration!.razorpayOrderId!.isNotEmpty);

    final isPendingPayment =
        hasActiveReg &&
        !isPendingApproval &&
        status != 'rejected' &&
        !isPaidPaymentStatus &&
        (isApproved ||
            status == 'pending_payment' ||
            status == 'payment_pending' ||
            paymentStatus == 'pending' ||
            registration?.paymentRequired == true ||
            hasCheckoutUrl ||
            hasRazorpay ||
            (isPaidEvent &&
                (isApproved ||
                    status == 'confirmed' ||
                    status == 'registered')));

    String btnText;
    VoidCallback? onTap;
    Gradient gradient = AppColor.brandGradient;
    IconData? icon;

    final action = event.actionButton;
    final isVisitorWithoutCircle =
        (!isInEventCircle && !hasAnyJoinedCircle) ||
        (event.userContext?.isGuest == true && !isInEventCircle);

    // =========================================================================
    // TOP PRIORITY: IF EVENT HAS ENDED BY TIME OR STATUS, BLOCK JOINING/ACCESS
    // =========================================================================
    if (event.isEnded) {
      if (onGiveFeedback != null && hasActiveReg && !event.isSpeedNetworking) {
        btnText = 'Share Feedback';
        onTap = onGiveFeedback;
        icon = Icons.rate_review_rounded;
        gradient = const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF3B82F6)],
        );
      } else {
        btnText = 'Event Ended';
        onTap = null;
        icon = Icons.event_busy_rounded;
      }
    } else if (action != null) {
      btnText = action.label;
      if (!action.isEnabled) {
        onTap = null;
        if (action.isRequestPending) {
          icon = Icons.hourglass_top_rounded;
        } else if (action.isClosed) {
          icon = Icons.event_busy_rounded;
        } else {
          icon = Icons.info_outline_rounded;
        }
      } else if (action.isSpeedNetworking ||
          action.label.toLowerCase().contains('speed networking') ||
          action.label.toLowerCase().contains('speed collaboration') ||
          action.actionType.toUpperCase().contains('SPEED_NETWORKING') ||
          (event.isSpeedNetworking &&
              (action.actionType.toUpperCase().contains('JOIN') ||
                  action.label.toLowerCase().contains('join')))) {
        final isReadyToJoinSn =
            hasActiveReg && (!isPaidEvent || isPaidPaymentStatus);
        if (!isReadyToJoinSn) {
          btnText = 'Register Now';
          icon = Icons.how_to_reg_rounded;
        } else {
          btnText = action.label.isNotEmpty
              ? action.label
              : 'Join Speed Collaboration';
          icon = Icons.bolt_rounded;
        }
        onTap =
            onJoinSpeedNetworking ??
            () => AppRouter.toSpeedNetworkingEventDetails(
              context,
              eventId: event.eventId,
            );
        gradient = const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
        );
      } else if (action.isViewQr) {
        onTap = onViewQr;
        icon = Icons.qr_code_rounded;
        gradient = const LinearGradient(
          colors: [Color(0xFF059669), Color(0xFF10B981)],
        );
      } else if (action.isPayNow || action.isRegisterAndPay) {
        if (isVisitorWithoutCircle && !hasActiveReg) {
          onTap = onRequestToAttend;
        } else {
          onTap = onProceedToPay;
        }
        icon = Icons.payment_rounded;
        gradient = const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
        );
      } else if (action.isAttending) {
        btnText = action.label.isNotEmpty ? action.label : "I'm Attending";
        onTap = onAttend;
        icon = Icons.check_circle_outline_rounded;
      } else if (action.isSendRequest) {
        if (isVisitorWithoutCircle && isPaidEvent) {
          btnText = 'Pay Now';
          onTap = onRequestToAttend;
          icon = Icons.payment_rounded;
          gradient = const LinearGradient(
            colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
          );
        } else {
          btnText = action.label.isNotEmpty ? action.label : 'Send Request';
          onTap = onRequestToAttend;
          icon = Icons.send_rounded;
        }
      } else if (action.isRegisterToAttend) {
        btnText = action.label.isNotEmpty ? action.label : 'Register to Attend';
        onTap = onRequestToAttend;
        icon = Icons.check_circle_outline_rounded;
      } else {
        onTap = onAttend;
      }
    }
    // =========================================================================
    // SCENARIO 2: SAME CIRCLE MEMBER / GLOBAL EVENT (Legacy fallback)
    // =========================================================================
    else if (isInEventCircle) {
      final isAttendingOrConfirmed =
          hasActiveReg &&
          (status == 'registered' ||
              status == 'confirmed' ||
              status == 'attended' ||
              status == 'checked_in' ||
              reg?.isRegistered == true ||
              registration?.isConfirmed == true);

      if (isAttendingOrConfirmed) {
        if (event.isSpeedNetworking) {
          btnText = '⚡ Join Speed Collaboration';
          onTap =
              onJoinSpeedNetworking ??
              () => AppRouter.toSpeedNetworkingCall(
                context,
                eventId: event.eventId,
                eventTitle: event.title,
              );
          icon = Icons.bolt_rounded;
          gradient = const LinearGradient(
            colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
          );
        } else {
          btnText = 'View QR Code';
          onTap = onViewQr;
          icon = Icons.qr_code_rounded;
          gradient = const LinearGradient(
            colors: [Color(0xFF059669), Color(0xFF10B981)],
          );
        }
      } else {
        btnText = "I'm Attending";
        onTap = onAttend;
        icon = Icons.check_circle_outline_rounded;
      }
    }
    // =========================================================================
    // SCENARIO 1: VISITOR / NO CIRCLE JOINED (Direct Pay / Register)
    // =========================================================================
    else if (isVisitorWithoutCircle) {
      if (hasActiveReg && isPaidPaymentStatus) {
        if (event.isSpeedNetworking) {
          btnText = '⚡ Join Speed Collaboration';
          onTap =
              onJoinSpeedNetworking ??
              () => AppRouter.toSpeedNetworkingCall(
                context,
                eventId: event.eventId,
                eventTitle: event.title,
              );
          icon = Icons.bolt_rounded;
          gradient = const LinearGradient(
            colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
          );
        } else {
          btnText = 'View QR Code';
          onTap = onViewQr;
          icon = Icons.qr_code_rounded;
          gradient = const LinearGradient(
            colors: [Color(0xFF059669), Color(0xFF10B981)],
          );
        }
      } else if (isPaidEvent) {
        btnText = 'Pay Now';
        onTap = onRequestToAttend;
        icon = Icons.payment_rounded;
        gradient = const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
        );
      } else {
        btnText = 'Register to Attend';
        onTap = onRequestToAttend;
        icon = Icons.check_circle_outline_rounded;
      }
    }
    // =========================================================================
    // SCENARIO 3: CROSS-CIRCLE MEMBER (Approval Required)
    // =========================================================================
    else {
      if (status == 'rejected') {
        btnText = 'Request Rejected';
        onTap = null;
        icon = Icons.cancel_outlined;
      } else if (hasActiveReg && isPaidPaymentStatus) {
        if (event.isSpeedNetworking) {
          btnText = '⚡ Join Speed Collaboration';
          onTap =
              onJoinSpeedNetworking ??
              () => AppRouter.toSpeedNetworkingCall(
                context,
                eventId: event.eventId,
                eventTitle: event.title,
              );
          icon = Icons.bolt_rounded;
          gradient = const LinearGradient(
            colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
          );
        } else {
          btnText = 'View QR Code';
          onTap = onViewQr;
          icon = Icons.qr_code_rounded;
          gradient = const LinearGradient(
            colors: [Color(0xFF059669), Color(0xFF10B981)],
          );
        }
      } else if (isApproved || isPendingPayment) {
        btnText = 'Pay Now';
        onTap = onProceedToPay;
        icon = Icons.payment_rounded;
        gradient = const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
        );
      } else if (isPendingApproval) {
        btnText = 'Pending Approval';
        onTap = null;
        icon = Icons.hourglass_top_rounded;
      } else if (!isPro && !event.allowFreePeers) {
        btnText = 'Upgrade to Pro to Attend';
        onTap = onUpgradeToPro;
        icon = Icons.workspace_premium_rounded;
      } else {
        btnText = 'Request to Attend';
        onTap = onRequestToAttend;
        icon = Icons.send_rounded;
      }
    }

    final isPaidOrConfirmed = btnText == 'View QR Code' && !event.isEnded;

    if (isPaidOrConfirmed) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFF10B981).withValues(alpha: 0.3),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: Color(0xFF10B981),
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Registered',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: ElevatedButton.icon(
                    onPressed: onViewQr,
                    icon: const Icon(
                      Icons.qr_code_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'View QR Pass',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF059669),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(21),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!event.isEnded &&
                action?.helperText != null &&
                action!.helperText!.trim().isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  action.helperText!.trim(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark
                        ? AppColor.darkTextSecondary
                        : AppColor.lightTextSecondary,
                  ),
                ),
              ),
            ],
            PrimaryPillButton(
              label: btnText,
              onPressed: onTap,
              isLoading: isRegistering,
              gradient: gradient,
              iconData: icon,
              showArrow: false,
              height: 44,
            ),
          ],
        ),
      ),
    );
  }
}
