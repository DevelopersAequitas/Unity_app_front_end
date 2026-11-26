import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/offline_prompt_dialog.dart';
import '../../../asks/domain/entities/ask_flow_entity.dart';
import '../../../asks/presentation/bloc/ask_flows_bloc.dart';

typedef SpeedDialAction = void Function(BuildContext context);

/// Item configuration for the Home Screen Create Speed Dial
class _SpeedDialOption {
  final String title;
  final String imageAsset;
  final IconData fallbackIcon;
  final Color? badgeColor;
  final SpeedDialAction onExecute;

  const _SpeedDialOption({
    required this.title,
    required this.imageAsset,
    required this.fallbackIcon,
    this.badgeColor,
    required this.onExecute,
  });
}

/// The M3-styled Squircle Extended Floating Action Button for Home Tab.
///
/// Implements the Google Drive speed dial pattern inline:
/// - Initially displays a prominent, big extended pill button ("Create Post").
/// - On tap, the button in-place smoothly compresses from the left into a 54px squircle
///   while rotating '+' 45° to 'X'.
/// - Options rise up from the FAB location with staggered Google Drive scale + slide pop animations.
/// - Full-screen scrim dismisses on tap, and hardware back button collapses the speed dial cleanly.
class HomeCreateSpeedDialButton extends StatefulWidget {
  const HomeCreateSpeedDialButton({super.key});

  @override
  State<HomeCreateSpeedDialButton> createState() =>
      _HomeCreateSpeedDialButtonState();
}

class _HomeCreateSpeedDialButtonState extends State<HomeCreateSpeedDialButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final List<_SpeedDialOption> _options;
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;
  bool _isClosing = false;
  bool _canDismiss = false;

  @override
  void initState() {
    super.initState();
    _options = _buildOptions();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      reverseDuration: const Duration(milliseconds: 230),
    );
  }

  @override
  void dispose() {
    _removeOverlay();
    _animController.dispose();
    super.dispose();
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  List<_SpeedDialOption> _buildOptions() {
    return [
      _SpeedDialOption(
        title: 'Create a Post',
        imageAsset: 'assets/icons-svg/create_post_2d.svg',
        fallbackIcon: Icons.post_add_rounded,
        badgeColor: AppColor.primaryBlue,
        onExecute: (ctx) {
          if (!OfflineGuard.check(ctx, actionName: 'create posts')) return;
          Navigator.of(ctx).pushNamed(AppRoutes.createPost);
        },
      ),
      _SpeedDialOption(
        title: 'Get Help Ask',
        imageAsset: 'assets/icons-svg/get_help_2d.svg',
        fallbackIcon: Icons.support_agent_rounded,
        badgeColor: AppColor.secondaryBlue,
        onExecute: (ctx) {
          final flows = ctx.read<AskFlowsBloc>().state.flows;
          final flow =
              flows.where((f) => f.code.toLowerCase() == 'help').firstOrNull ??
              const AskFlowEntity(
                id: 'help',
                code: 'help',
                name: 'Seek Guidance & Support',
                description:
                    'Gain mentorship, advisory support, or peer insights on your journey',
              );
          Navigator.of(ctx).pushNamed(AppRoutes.askTypes, arguments: flow);
        },
      ),
      _SpeedDialOption(
        title: 'Referral Ask',
        imageAsset: 'assets/icons-svg/referral_2d.svg',
        fallbackIcon: Icons.share_location_rounded,
        badgeColor: AppColor.primaryBlue,
        onExecute: (ctx) {
          final flows = ctx.read<AskFlowsBloc>().state.flows;
          final flow =
              flows
                  .where((f) => f.code.toLowerCase() == 'referral')
                  .firstOrNull ??
              const AskFlowEntity(
                id: 'referral',
                code: 'referral',
                name: 'Help Me Connect',
                description:
                    'Facilitate a meaningful introduction with the right person or organization',
              );
          Navigator.of(ctx).pushNamed(AppRoutes.askTypes, arguments: flow);
        },
      ),
      _SpeedDialOption(
        title: 'Collaboration Ask',
        imageAsset: 'assets/icons-svg/partner_with_us_2d.svg',
        fallbackIcon: Icons.handshake_rounded,
        badgeColor: AppColor.primaryPink,
        onExecute: (ctx) {
          final flows = ctx.read<AskFlowsBloc>().state.flows;
          final flow =
              flows
                  .where((f) => f.code.toLowerCase() == 'collaboration')
                  .firstOrNull ??
              const AskFlowEntity(
                id: 'collaboration',
                code: 'collaboration',
                name: 'Connect to Collaborate',
                description:
                    'Find a partner, co-founder, or peer to create and build together',
              );
          Navigator.of(ctx).pushNamed(AppRoutes.askTypes, arguments: flow);
        },
      ),
      _SpeedDialOption(
        title: 'Add Business Deal',
        imageAsset: 'assets/icons-svg/business_deal_2d.svg',
        fallbackIcon: Icons.business_center_rounded,
        badgeColor: AppColor.success,
        onExecute: (ctx) {
          Navigator.of(ctx).pushNamed(AppRoutes.addBusinessDeal);
        },
      ),
      _SpeedDialOption(
        title: 'Log P2P Meeting',
        imageAsset: 'assets/icons-svg/p2p_meeting_2d.svg',
        fallbackIcon: Icons.groups_rounded,
        badgeColor: AppColor.warning,
        onExecute: (ctx) {
          Navigator.of(ctx).pushNamed(AppRoutes.addP2pMeeting);
        },
      ),
      _SpeedDialOption(
        title: 'Add Testimonial',
        imageAsset: 'assets/icons-svg/testimonial_2d.svg',
        fallbackIcon: Icons.thumb_up_rounded,
        badgeColor: AppColor.primaryPink,
        onExecute: (ctx) {
          Navigator.of(ctx).pushNamed(AppRoutes.addTestimonial);
        },
      ),
    ];
  }

  void _open() {
    if (_isOpen || _isClosing) return;

    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final fabOffset = renderBox.localToGlobal(Offset.zero);
    final fabSize = renderBox.size;
    final overlayState = Overlay.of(context, rootOverlay: true);

    setState(() {
      _isOpen = true;
      _canDismiss = false;
    });

    _overlayEntry = OverlayEntry(
      builder: (overlayContext) => _buildOverlayContent(
        overlayContext,
        fabOffset: fabOffset,
        fabSize: fabSize,
      ),
    );

    overlayState.insert(_overlayEntry!);
    _animController.forward(from: 0.0).then((_) {
      if (mounted) {
        _canDismiss = true;
      }
    });
  }

  void _collapse([SpeedDialAction? action]) {
    if (!_isOpen || _isClosing) return;

    // Prevent spurious clicks while expanding from immediately closing
    if (action == null && !_canDismiss) return;

    _isClosing = true;
    _animController.reverse().then((_) {
      _removeOverlay();
      if (mounted) {
        setState(() {
          _isOpen = false;
          _isClosing = false;
          _canDismiss = false;
        });
        if (action != null) {
          action(context);
        }
      }
    });
  }

  Widget _buildOverlayContent(
    BuildContext context, {
    required Offset fabOffset,
    required Size fabSize,
  }) {
    final screenSize = MediaQuery.of(context).size;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final initialWidth = fabSize.width > 54.0 ? fabSize.width : 156.0;
    const initialHeight = 54.0;

    final rightPadding = screenSize.width - fabOffset.dx - initialWidth;
    final bottomPadding = screenSize.height - fabOffset.dy - initialHeight;

    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // ── Full-screen Animated Scrim ──────────────────────────────
          Positioned.fill(
            child: FadeTransition(
              opacity: _animController,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _collapse(),
                child: Container(
                  color: Colors.black.withValues(alpha: isDark ? 0.72 : 0.58),
                ),
              ),
            ),
          ),

          // ── Google Drive Staggered Rising Options List ───────────────
          Positioned(
            right: rightPadding,
            bottom: bottomPadding + 66.0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(_options.length, (index) {
                final option = _options[index];
                final itemCount = _options.length;

                // Items closer to the FAB animate earlier:
                // index 6 (bottom) starts first at t=0.0; index 0 (top) starts at t=0.32
                final int reverseIndex = itemCount - 1 - index;
                final double start = (reverseIndex / itemCount) * 0.32;
                final double end = (start + 0.64).clamp(0.0, 1.0);

                // Google Drive style: easeOutBack pop for upward expansion, easeIn for drop
                final itemAnim = CurvedAnimation(
                  parent: _animController,
                  curve: Interval(start, end, curve: Curves.easeOutBack),
                  reverseCurve: Interval(
                    (1.0 - end).clamp(0.0, 1.0),
                    (1.0 - start).clamp(0.0, 1.0),
                    curve: Curves.easeInQuad,
                  ),
                );

                // Fade completes in the first 45% of each item's window
                final fadeAnim = CurvedAnimation(
                  parent: _animController,
                  curve: Interval(
                    start,
                    (start + 0.35).clamp(0.0, 1.0),
                    curve: Curves.easeOut,
                  ),
                  reverseCurve: Interval(
                    (1.0 - end).clamp(0.0, 1.0),
                    1.0,
                    curve: Curves.easeIn,
                  ),
                );

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FadeTransition(
                    opacity: fadeAnim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        // Emerging from below the target towards the FAB
                        begin: const Offset(0.0, 0.60),
                        end: Offset.zero,
                      ).animate(itemAnim),
                      child: ScaleTransition(
                        // Scales out originating from the bottom-right FAB direction
                        alignment: Alignment.bottomRight,
                        scale: Tween<double>(
                          begin: 0.35,
                          end: 1.0,
                        ).animate(itemAnim),
                        child: _buildSpeedDialPill(option, isDark),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          // ── The Morphed FAB at Exact Screen Coordinates ──────────────
          // Compresses smoothly from the left into a 54px squircle and rotates '+' to 'X'
          Positioned(
            right: rightPadding,
            bottom: bottomPadding,
            child: AnimatedBuilder(
              animation: _animController,
              builder: (context, child) {
                final t = _animController.value;
                final curvedT = Curves.easeOutCubic.transform(t);
                final currentWidth = ui.lerpDouble(
                  initialWidth,
                  54.0,
                  curvedT,
                )!;

                // Text fades out cleanly in the first 35% of compression
                final textOpacity = (1.0 - (t / 0.35)).clamp(0.0, 1.0);

                // Icon centers inside the 54px squircle as width compresses
                final iconLeft = ui.lerpDouble(14.0, 13.0, curvedT)!;

                // 45 degrees rotation morphs '+' into a rounded 'X' cross
                final rotationAngle = curvedT * (math.pi / 4);

                return Container(
                  width: currentWidth,
                  height: initialHeight,
                  decoration: BoxDecoration(
                    gradient: AppColor.brandGradient,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: AppColor.primaryBlue.withValues(alpha: 0.40),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                      BoxShadow(
                        color: AppColor.primaryPink.withValues(alpha: 0.22),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      onTap: () => _collapse(),
                      borderRadius: BorderRadius.circular(18),
                      splashColor: Colors.white24,
                      highlightColor: Colors.white10,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Stack(
                          alignment: Alignment.centerLeft,
                          children: [
                            Positioned(
                              left: iconLeft,
                              child: Transform.rotate(
                                angle: rotationAngle,
                                child: const Icon(
                                  Icons.add_rounded,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                            ),
                            Positioned(
                              left: 50,
                              child: Opacity(
                                opacity: textOpacity,
                                child: const Text(
                                  'Create a Post',
                                  maxLines: 1,
                                  softWrap: false,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: -0.1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpeedDialPill(_SpeedDialOption option, bool isDark) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _collapse(option.onExecute),
        borderRadius: BorderRadius.circular(24),
        splashColor: AppColor.primaryBlue.withValues(alpha: 0.16),
        highlightColor: AppColor.primaryBlue.withValues(alpha: 0.08),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isDark
                  ? AppColor.primaryBlue.withValues(alpha: 0.35)
                  : AppColor.primaryBlue.withValues(alpha: 0.22),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColor.primaryBlue.withValues(
                  alpha: isDark ? 0.25 : 0.12,
                ),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 36,
                height: 36,
                child: Center(
                  child: option.imageAsset.toLowerCase().endsWith('.svg')
                      ? SvgPicture.asset(
                          option.imageAsset,
                          width: 32,
                          height: 32,
                          fit: BoxFit.contain,
                        )
                      : Image.asset(
                          option.imageAsset,
                          width: 32,
                          height: 32,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => Icon(
                            option.fallbackIcon,
                            size: 22,
                            color: option.badgeColor ?? AppColor.primaryBlue,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                option.title,
                style: TextStyle(
                  color: isDark
                      ? AppColor.darkTextPrimary
                      : AppColor.lightTextPrimary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.1,
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _isOpen) {
          _collapse();
        }
      },
      child: Opacity(
        opacity: _isOpen ? 0.0 : 1.0,
        child: Container(
          width: 156,
          height: 54,
          decoration: BoxDecoration(
            gradient: AppColor.brandGradient,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColor.primaryBlue.withValues(alpha: 0.40),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: AppColor.primaryPink.withValues(alpha: 0.22),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              onTap: _isOpen ? null : _open,
              borderRadius: BorderRadius.circular(18),
              splashColor: Colors.white24,
              highlightColor: Colors.white10,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_rounded, color: Colors.white, size: 26),
                  SizedBox(width: 6),
                  Text(
                    'Create a Post',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
