import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../screens/peers_asks_hub_screen.dart';

class HomeAskFlowsSection extends StatelessWidget {
  const HomeAskFlowsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final titleColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final subtitleColor = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 0.9),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Top Header Bar ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'What do you need right now?',
                          style: AppTypography.titleMedium.copyWith(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Collaborations · Referrals · Get Help',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 11.5,
                            color: subtitleColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── 3 Side-by-Side Flow Tiles ──────────────────────────────────
            Row(
              children: [
                // 1. Collaborations
                Expanded(
                  child: _CompactFlowTile(
                    title: 'Collaborations',
                    subtitle: 'Partners & JV',
                    imageAsset: 'assets/images/collaboration_3d.png',
                    icon: Icons.handshake_rounded,
                    accentColor: const Color.fromARGB(255, 14, 122, 104),
                    bgGradient: const [Color(0xFF0E7A68), Color(0xFF065F46)],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PeersAsksHubScreen(
                          flowCode: 'collaboration',
                          flowTitle: 'Collaboration Asks',
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // 2. Referrals
                Expanded(
                  child: _CompactFlowTile(
                    title: 'Referrals',
                    subtitle: 'Introductions',
                    imageAsset: 'assets/images/referral_3d.png',
                    icon: Icons.share_location_rounded,
                    accentColor: const Color(0xFF1E3A8A),
                    bgGradient: const [Color(0xFF1E3A8A), Color(0xFF172554)],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PeersAsksHubScreen(
                          flowCode: 'referral',
                          flowTitle: 'Referral Asks',
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // 3. Get Help
                Expanded(
                  child: _CompactFlowTile(
                    title: 'Get Help',
                    subtitle: 'Advice & Tasks',
                    imageAsset: 'assets/images/get_help_3d.png',
                    icon: Icons.support_agent_rounded,
                    accentColor: const Color(0xFF6B21A8),
                    bgGradient: const [Color(0xFF6B21A8), Color(0xFF4C1D95)],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PeersAsksHubScreen(
                          flowCode: 'help',
                          flowTitle: 'Get Help Asks',
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

           
          ],
        ),
      ),
    );
  }
}

class _CompactFlowTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? imageAsset;
  final IconData icon;
  final Color accentColor;
  final List<Color> bgGradient;
  final VoidCallback onTap;

  const _CompactFlowTile({
    required this.title,
    required this.subtitle,
    this.imageAsset,
    required this.icon,
    required this.accentColor,
    required this.bgGradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: bgGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: bgGradient.first.withValues(alpha: 0.25),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: Colors.white.withValues(alpha: 0.2),
          highlightColor: Colors.white.withValues(alpha: 0.1),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (imageAsset != null)
                  Image.asset(
                    imageAsset!,
                    width: 36,
                    height: 36,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(icon, size: 17, color: Colors.white),
                      ),
                    ),
                  )
                else
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(icon, size: 17, color: Colors.white),
                    ),
                  ),
                const SizedBox(height: 5),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w400,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
