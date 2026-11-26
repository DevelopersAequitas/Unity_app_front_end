import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../domain/entities/ask_flow_entity.dart';
import '../bloc/ask_flows_bloc.dart';
import '../bloc/ask_flows_event.dart';
import '../bloc/ask_flows_state.dart';

class AskFlowSelectionOverlay extends StatefulWidget {
  static bool hasShownInSession = false;

  const AskFlowSelectionOverlay({super.key});

  static Future<void> show(BuildContext context) {
    return Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const AskFlowSelectionOverlay(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 1.0);
          const end = Offset.zero;
          const curve = Curves.easeOutCubic;
          final tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
      ),
    );
  }

  @override
  State<AskFlowSelectionOverlay> createState() =>
      _AskFlowSelectionOverlayState();
}

class _AskFlowSelectionOverlayState extends State<AskFlowSelectionOverlay> {
  @override
  void initState() {
    super.initState();
    final bloc = context.read<AskFlowsBloc>();
    if (bloc.state.status == AskFlowsStatus.initial ||
        bloc.state.flows.isEmpty) {
      bloc.add(const AskFlowsFetchRequested());
    }
  }

  static const List<Map<String, dynamic>> _defaultFlows = [
    {
      'code': 'collaboration',
      'name': 'Find a Collaborator',
      'desc':
          'Find co-founders, business partners, joint venture partners, or distributors.',
      'icon': Icons.hub_rounded,
      'imageAsset': 'assets/icons-svg/collaboration_2d.svg',
      'badge': 'CO-FOUNDERS & PARTNERS',
      'bgGradient': [
        Color(0xFF1D4ED8),
        Color(0xFFE11D48),
      ], // App Brand Gradient
    },
    {
      'code': 'referral',
      'name': 'Ask for a Referral',
      'desc': 'Ask peers for a relevant introduction.',
      'icon': Icons.person_pin_circle_rounded,
      'imageAsset': 'assets/icons-svg/referral_2d.svg',
      'badge': 'WARM INTRODUCTIONS',
      'bgGradient': [Color(0xFF1D4ED8), Color(0xFF2563EB)], // Vibrant Blue
    },
    {
      'code': 'help',
      'name': 'Get Help',
      'desc':
          'Ask peers for advice, mentorship, tasks, introductions and support.',
      'icon': Icons.help_outline_rounded,
      'imageAsset': 'assets/icons-svg/get_help_2d.svg',
      'badge': 'ADVICE & MENTORSHIP',
      'bgGradient': [
        Color(0xFFE11D48),
        Color(0xFFBE123C),
      ], // Lives Impacted Red
    },
  ];

  List<Color> _resolveGradient(int index, String code) {
    final clean = code.toLowerCase().trim();
    if (index == 0 || clean.contains('collab') || clean.contains('partner')) {
      // 1st: App's signature brand gradient (Blue to Red)
      return const [Color(0xFF1D4ED8), Color(0xFFE11D48)];
    } else if (index == 1 || clean.contains('refer')) {
      // 2nd: Vibrant Blue gradient
      return const [Color(0xFF1D4ED8), Color(0xFF2563EB)];
    } else {
      // 3rd / last: Lives Impacted red section gradient
      return const [Color(0xFFE11D48), Color(0xFFBE123C)];
    }
  }

  String _resolveAssetImage(String code) {
    final clean = code.toLowerCase().trim();
    if (clean.contains('collab') || clean.contains('partner')) {
      return 'assets/icons-svg/collaboration_2d.svg';
    } else if (clean.contains('refer')) {
      return 'assets/icons-svg/referral_2d.svg';
    } else if (clean.contains('help') ||
        clean.contains('support') ||
        clean.contains('guid')) {
      return 'assets/icons-svg/get_help_2d.svg';
    }
    return 'assets/icons-svg/collaboration_2d.svg';
  }

  String _resolveBadgeText(String code) {
    final clean = code.toLowerCase().trim();
    if (clean.contains('collab') || clean.contains('partner')) {
      return 'CO-FOUNDERS & PARTNERS';
    } else if (clean.contains('refer')) {
      return 'WARM INTRODUCTIONS';
    } else if (clean.contains('help') ||
        clean.contains('support') ||
        clean.contains('guid')) {
      return 'ADVICE & MENTORSHIP';
    }
    return 'PEER CONNECT';
  }

  void _onSelect(AskFlowEntity flow) {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed(AppRoutes.askTypes, arguments: flow);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final subtitleColor = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    return Scaffold(
      backgroundColor: isDark
          ? AppColor.darkBackground
          : AppColor.lightScaffoldBg,
      body: AppGradientBackground(
        child: SafeArea(
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Top Sheet Drag Handle Indicator ──
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 10, bottom: 4),
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.22)
                          : Colors.black.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                // ── Top Header Bar with Close Button ──
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColor.darkSurfaceSubtle
                              : AppColor.badgeBlueBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isDark
                                ? AppColor.darkBorder
                                : AppColor.primaryBlue.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.handshake_rounded,
                              size: 14,
                              color: isDark
                                  ? AppColor.warning
                                  : AppColor.primaryBlue,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Peer Support Hub',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppColor.darkTextPrimary
                                    : AppColor.primaryBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColor.darkSurfaceSubtle
                                : AppColor.lightSurfaceSubtle,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isDark
                                  ? AppColor.darkBorder
                                  : AppColor.lightBorder,
                            ),
                          ),
                          child: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: isDark
                                ? AppColor.darkTextPrimary
                                : AppColor.lightTextPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Heading & Prompt ──
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 6,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How can your Peers support you today?',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Choose an option below to connect with and be supported by peers across the community.',
                        style: TextStyle(
                          fontSize: 13,
                          color: subtitleColor,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // ── 3 Flow Cards ──
                Expanded(
                  child: BlocBuilder<AskFlowsBloc, AskFlowsState>(
                    builder: (context, state) {
                      if (state.status == AskFlowsStatus.loading &&
                          state.flows.isEmpty) {
                        return const Center(
                          child: CircularProgressIndicator.adaptive(),
                        );
                      }

                      if (state.status == AskFlowsStatus.error &&
                          state.flows.isEmpty) {
                        return AppErrorView(
                          title: 'Unable to Load Options',
                          message:
                              state.errorMessage ??
                              'Please check your connection and try again.',
                          onRetry: () => context.read<AskFlowsBloc>().add(
                            const AskFlowsFetchRequested(),
                          ),
                        );
                      }

                      final activeFlows = state.flows
                          .where((f) => f.isActive)
                          .toList();

                      return ListView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 4,
                        ),
                        children: [
                          if (activeFlows.isNotEmpty)
                            ...activeFlows.asMap().entries.map((entry) {
                              final index = entry.key;
                              final flow = entry.value;
                              final meta = _defaultFlows.firstWhere(
                                (m) =>
                                    m['code'] == flow.code.toLowerCase().trim(),
                                orElse: () =>
                                    _defaultFlows[index % _defaultFlows.length],
                              );
                              final image = _resolveAssetImage(flow.code);
                              final badge = _resolveBadgeText(flow.code);
                              final gradient = _resolveGradient(
                                index,
                                flow.code,
                              );
                              return _buildFlowCard(
                                flow: flow,
                                title: flow.name,
                                desc: flow.description.isNotEmpty
                                    ? flow.description
                                    : (meta['desc'] as String),
                                icon: meta['icon'] as IconData,
                                imageAsset: image,
                                badgeText: badge,
                                bgGradient: gradient,
                              );
                            })
                          else
                            ..._defaultFlows.asMap().entries.map((entry) {
                              final index = entry.key;
                              final meta = entry.value;
                              final flow = AskFlowEntity(
                                id: meta['code'] as String,
                                code: meta['code'] as String,
                                name: meta['name'] as String,
                                description: meta['desc'] as String,
                                isActive: true,
                                sortOrder: 0,
                              );
                              final gradient = _resolveGradient(
                                index,
                                meta['code'] as String,
                              );
                              return _buildFlowCard(
                                flow: flow,
                                title: meta['name'] as String,
                                desc: meta['desc'] as String,
                                icon: meta['icon'] as IconData,
                                imageAsset: meta['imageAsset'] as String,
                                badgeText: meta['badge'] as String,
                                bgGradient: gradient,
                              );
                            }),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFlowCard({
    required AskFlowEntity flow,
    required String title,
    required String desc,
    required IconData icon,
    required String imageAsset,
    required String badgeText,
    required List<Color> bgGradient,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: bgGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.24),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: bgGradient.first.withValues(alpha: 0.32),
            blurRadius: 18,
            offset: const Offset(0, 7),
            spreadRadius: -1,
          ),
          BoxShadow(
            color: bgGradient.last.withValues(alpha: 0.22),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          splashColor: Colors.white.withValues(alpha: 0.15),
          highlightColor: Colors.white.withValues(alpha: 0.08),
          onTap: () => _onSelect(flow),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                // Decorative ambient smooth glass glow in top-right corner
                Positioned(
                  top: -24,
                  right: -24,
                  child: Container(
                    width: 104,
                    height: 104,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -35,
                  left: 48,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.04),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(17),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // ── 3D Image Tile with Glass Container ──
                      Container(
                        width: 66,
                        height: 66,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.26),
                              Colors.white.withValues(alpha: 0.12),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.40),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.16),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(7),
                        child: imageAsset.toLowerCase().endsWith('.svg')
                            ? SvgPicture.asset(imageAsset, fit: BoxFit.contain)
                            : Image.asset(
                                imageAsset,
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.medium,
                                errorBuilder: (_, _, _) =>
                                    Icon(icon, color: Colors.white, size: 28),
                              ),
                      ),
                      const SizedBox(width: 15),

                      // ── Content Column ──
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Badge Pill
                            // Container(
                            //   padding: const EdgeInsets.symmetric(
                            //     horizontal: 9,
                            //     vertical: 3,
                            //   ),
                            //   decoration: BoxDecoration(
                            //     color: Colors.white.withValues(alpha: 0.22),
                            //     borderRadius: BorderRadius.circular(12),
                            //     border: Border.all(
                            //       color: Colors.white.withValues(alpha: 0.32),
                            //       width: 0.8,
                            //     ),
                            //   ),
                            //   child: Text(
                            //     badgeText,
                            //     style: const TextStyle(
                            //       fontSize: 9.5,
                            //       fontWeight: FontWeight.w700,
                            //       letterSpacing: 0.5,
                            //       color: Colors.white,
                            //     ),
                            //   ),
                            // ),
                            // const SizedBox(height: 6),
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              desc,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Colors.white.withValues(alpha: 0.92),
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),

                      // ── Chevron Button ──
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.28),
                              Colors.white.withValues(alpha: 0.14),
                            ],
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.38),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.10),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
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
