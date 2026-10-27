import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/invite_share_helper.dart';
import '../../../../core/utils/media_url_utils.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../screens/polaroid_refer_and_earn_screen.dart';

/// An executive, professional promotional feed card showcasing the
/// "Refer 10 Friends & Win The Leadership Book" campaign in the Home Feed.
/// Designed to blend natively with Peers Global Unity's LSR fundamentals and card hierarchy.
class ReferralPromotionalFeedCard extends StatefulWidget {
  final VoidCallback? onDismiss;
  final String? genieProfileImageUrl;

  const ReferralPromotionalFeedCard({
    super.key,
    this.onDismiss,
    this.genieProfileImageUrl,
  });

  @override
  State<ReferralPromotionalFeedCard> createState() =>
      _ReferralPromotionalFeedCardState();
}

class _ReferralPromotionalFeedCardState
    extends State<ReferralPromotionalFeedCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _pulseScale = Tween<double>(begin: 0.985, end: 1.015).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  String _getReferralCode(BuildContext context) {
    final profile = context.read<ProfileBloc>().state.profile;
    return InviteShareHelper.resolveReferralCode(
      referralCode: profile?.referralCode,
      profile: profile,
    );
  }

  void _copyReferralCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    HapticFeedback.lightImpact();
    AppSnackBar.showSuccess(context, 'Invite code $code copied to clipboard!');
  }

  void _openPolaroidScreen(String code) {
    final profile = context.read<ProfileBloc>().state.profile;
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            PolaroidReferAndEarnScreen(
              referralCode: code,
              userName: profile?.displayName ?? profile?.firstName,
              userImageUrl: profile?.profilePhotoUrl,
              rewardTitle: "Refer 10 Friends & Win The Book",
              rewardSubtitle:
                  "Get 'The 5 Levels of Leadership' physical book for your next level of leadership!",
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.92, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  Future<void> _shareOnWhatsApp(String code) async {
    final profile = context.read<ProfileBloc>().state.profile;
    final displayName = profile?.displayName ?? profile?.firstName;
    final text = InviteShareHelper.getShareMessage(
      code: code,
      displayName: displayName,
    );

    final whatsappUri = Uri.parse(
      "whatsapp://send?text=${Uri.encodeComponent(text)}",
    );

    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
        return;
      }
    } catch (_) {}

    // Fallback to centralized share invite
    await InviteShareHelper.shareInvite(code: code, displayName: displayName);
  }

  void _shareStandard(String code) {
    final profile = context.read<ProfileBloc>().state.profile;
    final displayName = profile?.displayName ?? profile?.firstName;
    InviteShareHelper.shareInvite(code: code, displayName: displayName);
  }

  String? _resolveGeniePhotoUrl(BuildContext context) {
    if (widget.genieProfileImageUrl != null &&
        widget.genieProfileImageUrl!.trim().isNotEmpty) {
      return MediaUrlUtils.resolve(widget.genieProfileImageUrl!.trim());
    }

    try {
      final homeState = context.watch<HomeBloc>().state;
      for (final item in homeState.allItems) {
        final author = item.author;
        if (author == null) continue;
        final photo = author.profilePhotoUrl?.trim();
        if (photo == null || photo.isEmpty) continue;

        final isGenie = author.isGenie ||
            author.displayName.toLowerCase().contains('genie') ||
            author.displayName.toLowerCase().contains('peers global');

        if (isGenie) {
          return MediaUrlUtils.resolve(photo);
        }
      }
    } catch (_) {
      // HomeBloc not present in context or listen error
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final referralCode = _getReferralCode(context);
    final effectiveCode = referralCode.isNotEmpty ? referralCode : 'PEERS';
    final geniePhotoUrl = _resolveGeniePhotoUrl(context);
    final hasNetworkPhoto = geniePhotoUrl != null &&
        geniePhotoUrl.isNotEmpty &&
        geniePhotoUrl.startsWith('http');

    final primaryTextColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final secondaryTextColor = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurface : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
            width: 0.8,
          ),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header Row: Author Info & Tag ──
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Author Avatar
              SizedBox(
                width: 38,
                height: 38,
                child: ClipOval(
                  child: hasNetworkPhoto
                      ? CachedNetworkImage(
                          imageUrl: geniePhotoUrl,
                          fit: BoxFit.cover,
                          httpHeaders: MediaUrlUtils.authHeaders,
                          placeholder: (_, _) => Image.asset(
                            'assets/images/icon.png',
                            fit: BoxFit.cover,
                          ),
                          errorWidget: (_, _, _) => Image.asset(
                            'assets/images/icon.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.hub_rounded,
                              color: AppColor.primaryBlue,
                              size: 20,
                            ),
                          ),
                        )
                      : Image.asset(
                          (geniePhotoUrl != null && geniePhotoUrl.isNotEmpty)
                              ? geniePhotoUrl
                              : 'assets/images/icon.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.hub_rounded,
                            color: AppColor.primaryBlue,
                            size: 20,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 10),

              // Author Details & Tagline
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            "Peers Global Genie",
                            style: AppTypography.titleSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: primaryTextColor,
                              fontSize: 13.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.verified_rounded,
                          size: 15,
                          color: AppColor.primaryBlue,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "World's First Community of Collaboration",
                      style: TextStyle(
                        fontSize: 10.5,
                        color: secondaryTextColor,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ── Headline & Narrative Copy ──
          Text(
            "Empower Your Leadership Journey: Refer 10 Peers & Receive The Leadership Book",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              height: 1.35,
              color: primaryTextColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "As part of the Peers Global LSR (Learning, Sales, Resources) initiative, grow our trusted network by inviting 10 fellow business owners. Reach this milestone and receive John C. Maxwell's bestselling hardcover book delivered to your doorstep.",
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w400,
              height: 1.5,
              color: secondaryTextColor,
            ),
          ),

          const SizedBox(height: 10),

          // ── Professional Meta Badges ──
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _buildMetaTag(
                icon: Icons.auto_stories_rounded,
                label: "Learning Pillar",
                isDark: isDark,
                color: const Color(0xFF2563EB),
              ),
              _buildMetaTag(
                imageAsset: 'assets/images/coin.png',
                icon: Icons.monetization_on_rounded,
                label: "+1,000 Coins / Referral",
                isDark: isDark,
                color: const Color(0xFFD97706),
              ),
              _buildMetaTag(
                icon: Icons.local_shipping_rounded,
                label: "Complimentary Delivery",
                isDark: isDark,
                color: const Color(0xFF059669),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ── Executive Hero Card: Book Showcase ──
          GestureDetector(
            onTap: () => _openPolaroidScreen(effectiveCode),
            child: Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [const Color(0xFF1E2433), const Color(0xFF151922)]
                      : [const Color(0xFFF8FAFC), const Color(0xFFF1F5F9)],
                ),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF2A3447)
                      : const Color(0xFFE2E8F0),
                  width: 1,
                ),
              ),
              child: Stack(
                children: [
                  // Subtle watermark icon background
                  Positioned(
                    right: -15,
                    bottom: -20,
                    child: Opacity(
                      opacity: isDark ? 0.05 : 0.04,
                      child: Icon(
                        Icons.menu_book_rounded,
                        size: 160,
                        color: primaryTextColor,
                      ),
                    ),
                  ),

                  // Showcase content
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Left: 3D Book Cover Image with realistic elevation shadow
                        AnimatedBuilder(
                          animation: _pulseScale,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: _pulseScale.value,
                              child: child,
                            );
                          },
                          child: Container(
                            height: 160,
                            width: 110,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  blurRadius: 14,
                                  spreadRadius: 1,
                                  offset: const Offset(3, 6),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset(
                                'assets/images/book-image.jpg',
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  color: const Color(0xFF1E293B),
                                  child: const Center(
                                    child: Icon(
                                      Icons.menu_book_rounded,
                                      size: 44,
                                      color: Color(0xFFFF9900),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Right: Book Information & Value Proposition
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E3A8A),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  "HARDCOVER EDITION",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "The 5 Levels of Leadership",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: primaryTextColor,
                                  height: 1.25,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                "By John C. Maxwell",
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: secondaryTextColor,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF0F172A)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: isDark
                                        ? const Color(0xFF334155)
                                        : const Color(0xFFE2E8F0),
                                    width: 0.8,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Image.asset(
                                      'assets/images/coin.png',
                                      width: 15,
                                      height: 15,
                                      errorBuilder: (_, _, _) =>
                                          const Text("🪙"),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      "Milestone: 10 Referrals",
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: isDark
                                            ? const Color(0xFFFBBF24)
                                            : const Color(0xFFB45309),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // ── Referral Code Card with 1-Tap Copy ──
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF181C26) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF2E384D)
                    : const Color(0xFFE2E8F0),
                width: 0.9,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.vpn_key_outlined,
                  size: 16,
                  color: secondaryTextColor,
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "YOUR INVITE CODE",
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
                        color: secondaryTextColor,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      effectiveCode,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColor.primaryBlue,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                OutlinedButton.icon(
                  onPressed: () => _copyReferralCode(effectiveCode),
                  icon: const Icon(Icons.copy_rounded, size: 13),
                  label: const Text(
                    "Copy Code",
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColor.primaryBlue,
                    side: const BorderSide(
                      color: AppColor.primaryBlue,
                      width: 1,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // ── Action Buttons: WhatsApp + Share + Primary CTA ──
          Row(
            children: [
              // WhatsApp Share
              Material(
                color: isDark
                    ? const Color(0xFF1E2433)
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => _shareOnWhatsApp(effectiveCode),
                  child: Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFF25D366).withValues(alpha: 0.4),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/images/whatsapp.png',
                        width: 22,
                        height: 22,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.chat_bubble_outline_rounded,
                          color: Color(0xFF25D366),
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Standard Share Sheet
              Material(
                color: isDark
                    ? const Color(0xFF1E2433)
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => _shareStandard(effectiveCode),
                  child: Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF334155)
                            : const Color(0xFFCBD5E1),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.share_outlined,
                        size: 18,
                        color: secondaryTextColor,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Primary CTA: Invite Peers & Win Book
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton(
                    onPressed: () => _openPolaroidScreen(effectiveCode),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      backgroundColor: AppColor.primaryBlue,
                      foregroundColor: Colors.white,
                      elevation: 1.5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Invite Friends",
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(Icons.arrow_forward_rounded, size: 15),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetaTag({
    IconData? icon,
    String? imageAsset,
    required String label,
    required bool isDark,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.12 : 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: color.withValues(alpha: isDark ? 0.3 : 0.2),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (imageAsset != null) ...[
            Image.asset(
              imageAsset,
              width: 14,
              height: 14,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Icon(
                icon ?? Icons.monetization_on_rounded,
                size: 12,
                color: color,
              ),
            ),
            const SizedBox(width: 4),
          ] else if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }
}
