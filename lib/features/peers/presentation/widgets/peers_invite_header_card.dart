import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_environment.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile_state.dart';
import '../../../qr/presentation/screens/peers_qr_screen.dart';
import '../../../referrals/presentation/screens/invite_contacts_screen.dart';

class PeersInviteHeaderCard extends StatelessWidget {
  const PeersInviteHeaderCard({super.key});

  String _resolveReferralCode(BuildContext context, ProfileState profileState) {
    final profile = profileState.profile;
    if (profile?.referralCode != null &&
        profile!.referralCode!.trim().isNotEmpty) {
      return profile.referralCode!.trim();
    }
    return '';
  }

  String _getShareMessage({
    required String code,
    required String link,
    required String displayName,
  }) {
    final nameStr = displayName.isNotEmpty ? displayName : 'me';
    return 'Join $nameStr on Peers Global - World\'s first community of collaborations! 🚀\n\n'
        'Invite & Earn 1,000 Coins:\n'
        'Use Invite Code: $code\n\n'
        'Register directly with my invite link:\n'
        '🔗 $link';
  }

  void _copyCode(BuildContext context, String code) {
    if (code.isEmpty) return;
    Clipboard.setData(ClipboardData(text: code));
    HapticFeedback.lightImpact();
    AppSnackBar.showSuccess(context, 'Invite code copied: $code');
  }

  void _copyLink(BuildContext context, String link) {
    Clipboard.setData(ClipboardData(text: link));
    HapticFeedback.lightImpact();
    AppSnackBar.showSuccess(context, 'Invite link copied to clipboard!');
  }

  Future<void> _shareOnWhatsApp(
    BuildContext context,
    String message,
  ) async {
    final encoded = Uri.encodeComponent(message);
    final uris = [
      Uri.parse('whatsapp://send?text=$encoded'),
      Uri.parse('https://api.whatsapp.com/send?text=$encoded'),
      Uri.parse('https://wa.me/?text=$encoded'),
    ];

    bool launched = false;
    for (final uri in uris) {
      try {
        final canLaunch = await canLaunchUrl(uri);
        if (canLaunch) {
          final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
          if (ok) {
            launched = true;
            break;
          }
        }
      } catch (_) {}
    }

    if (!launched) {
      try {
        final ok = await launchUrl(
          Uri.parse('whatsapp://send?text=$encoded'),
          mode: LaunchMode.externalNonBrowserApplication,
        );
        if (ok) launched = true;
      } catch (_) {}
    }

    if (!launched) {
      await SharePlus.instance.share(
        ShareParams(
          text: message,
          subject: 'Join me on Peers Global - Invite & Earn 1000 Coins',
        ),
      );
    }
  }

  Future<void> _shareGeneral(String message, String name) async {
    await SharePlus.instance.share(
      ShareParams(
        text: message,
        subject: 'Join $name on Peers Global - 1,000 Coins Bonus',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;

    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, profileState) {
        final profile = profileState.profile;
        final code = _resolveReferralCode(context, profileState);
        final displayName = profile?.displayName ?? '';
        final link = AppEnvironment.getRegisterDeepLink(
          code,
          peerId: profile?.id,
        );
        final shareMessage = _getShareMessage(
          code: code.isNotEmpty ? code : 'PEERS',
          link: link,
          displayName: displayName,
        );

        final cardBg = isDark ? const Color(0xFF141417) : Colors.white;
        final borderColor = isDark
            ? const Color(0xFF26262B)
            : const Color(0xFFE5E7EB);
        final pillBg = isDark
            ? const Color(0xFF1E1E23)
            : const Color(0xFFF3F4F6);

        return Container(
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 6),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor, width: 0.8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Row 1: Coin Icon + Incentive Text + Send Invite Chip
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFB800).withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/images/coin.png',
                        width: 14,
                        height: 14,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.monetization_on_rounded,
                          color: Color(0xFFFFB800),
                          size: 13,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Invite & earn 1,000 coins',
                      style: AppTypography.titleSmall.copyWith(
                        color: primaryText,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.1,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const InviteContactsScreen(),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.primary,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.primary.withValues(alpha: 0.25),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.send_rounded,
                            size: 10,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 3.5),
                          Text(
                            'Send Invite',
                            style: AppTypography.labelSmall.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Row 2: Compact Code Capsule + Action Buttons
              Row(
                children: [
                  // Compact Code Pill
                  Expanded(
                    child: Container(
                      height: 34,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: pillBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF2C2C33)
                              : const Color(0xFFE2E8F0),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              code.isNotEmpty ? code : '------',
                              style: AppTypography.titleSmall.copyWith(
                                color: primaryText,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          InkWell(
                            onTap: () => _copyCode(context, code),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF2C2C33)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 2,
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.copy_rounded,
                                    size: 11.5,
                                    color: isDark
                                        ? Colors.white70
                                        : Colors.black87,
                                  ),
                                  const SizedBox(width: 2.5),
                                  Text(
                                    'Copy',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? Colors.white70
                                          : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // 1. WhatsApp Button
                  _buildCircleButton(
                    context: context,
                    isDark: isDark,
                    backgroundColor: const Color(0xFF25D366),
                    customIcon: Image.asset(
                      'assets/images/whatsapp.png',
                      width: 17,
                      height: 17,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.chat_bubble_outline_rounded,
                        color: Colors.white,
                        size: 15,
                      ),
                    ),
                    tooltip: 'Direct Share on WhatsApp',
                    onTap: () => _shareOnWhatsApp(context, shareMessage),
                  ),
                  const SizedBox(width: 5),

                  // 2. Share Button
                  _buildCircleButton(
                    context: context,
                    isDark: isDark,
                    backgroundColor: isDark
                        ? const Color(0xFF24242A)
                        : const Color(0xFFF1F3F5),
                    icon: Icons.share_outlined,
                    iconSize: 15,
                    iconColor: isDark ? Colors.white : Colors.black87,
                    tooltip: 'Share Invite',
                    onTap: () => _shareGeneral(shareMessage, displayName),
                  ),
                  const SizedBox(width: 5),

                  // 3. Link Button
                  _buildCircleButton(
                    context: context,
                    isDark: isDark,
                    backgroundColor: isDark
                        ? const Color(0xFF24242A)
                        : const Color(0xFFF1F3F5),
                    icon: Icons.link_rounded,
                    iconSize: 16,
                    iconColor: isDark ? Colors.white : Colors.black87,
                    tooltip: 'Copy Invite Link',
                    onTap: () => _copyLink(context, link),
                  ),
                  const SizedBox(width: 5),

                  // 4. QR Code Button
                  _buildCircleButton(
                    context: context,
                    isDark: isDark,
                    backgroundColor: isDark
                        ? const Color(0xFF24242A)
                        : const Color(0xFFF1F3F5),
                    icon: Icons.qr_code_2_rounded,
                    iconSize: 16,
                    iconColor: isDark ? Colors.white : Colors.black87,
                    tooltip: 'Open QR Screen',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              const PeersQrScreen(initialTabIndex: 1),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCircleButton({
    required BuildContext context,
    required bool isDark,
    Color? backgroundColor,
    IconData? icon,
    double iconSize = 16,
    Widget? customIcon,
    Color? iconColor,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    final borderColor = isDark
        ? const Color(0xFF33333C)
        : const Color(0xFFE2E8F0);

    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(17),
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: backgroundColor,
              shape: BoxShape.circle,
              border: backgroundColor != const Color(0xFF25D366)
                  ? Border.all(color: borderColor, width: 0.8)
                  : null,
            ),
            child: Center(
              child:
                  customIcon ??
                  (icon != null
                      ? Icon(
                          icon,
                          size: iconSize,
                          color:
                              iconColor ??
                              (isDark ? Colors.white : Colors.black87),
                        )
                      : const SizedBox.shrink()),
            ),
          ),
        ),
      ),
    );
  }
}
