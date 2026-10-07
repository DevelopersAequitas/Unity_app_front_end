import 'dart:io';
import 'dart:ui' as ui;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/constants/app_environment.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/utils/invite_share_helper.dart';
import '../../domain/entities/referral_campaign_config.dart';
import '../../../../features/profile/presentation/bloc/profile_bloc.dart';

/// Production-ready 3D Polaroid Refer & Earn Screen matching the reference video frame-by-frame.
class PolaroidReferAndEarnScreen extends StatefulWidget {
  final String? referralCode;
  final String? shareUrl;
  final String? userImageUrl;
  final String? userName;
  final String? appName;
  final int rewardCoins;
  final String? rewardTitle;
  final String? rewardSubtitle;
  final String? rewardImageUrl;

  const PolaroidReferAndEarnScreen({
    super.key,
    this.referralCode,
    this.shareUrl,
    this.userImageUrl,
    this.userName,
    this.appName,
    this.rewardCoins = 1000,
    this.rewardTitle,
    this.rewardSubtitle,
    this.rewardImageUrl,
  });

  @override
  State<PolaroidReferAndEarnScreen> createState() =>
      _PolaroidReferAndEarnScreenState();
}

class _PolaroidReferAndEarnScreenState extends State<PolaroidReferAndEarnScreen>
    with TickerProviderStateMixin {
  late final AnimationController _controller;

  // Staged Animation Phases
  late final Animation<double> _flashAnimation;
  late final Animation<double> _shutterOpacity;
  late final Animation<double> _shutterScale;
  late final Animation<double> _dispenseProgress;
  late final Animation<double> _centerPhaseProgress;
  late final Animation<double> _shareBtnOpacity;

  // Tactile Shutter Button Physical Press & Ambient Glow Controllers
  late final AnimationController _pressController;
  late final Animation<double> _pressScale;
  late final Animation<double> _pressTranslationY;
  late final AnimationController _ambientPulseController;
  late final Animation<double> _ambientPulseScale;
  late final Animation<double> _ambientPulseGlow;

  // Dynamic Campaign Config from API
  ReferralCampaignConfig? _campaignConfig;

  // Single dedicated audio player for the camera shutter
  late final AudioPlayer _shutterAudioPlayer;

  final GlobalKey _cardBoundaryKey = GlobalKey();
  bool _isPrinted = false;
  bool _isSharing = false;

  late final String _effectiveCode;
  late final String _effectiveShareUrl;
  late final String _effectiveAppName;

  // Visual layout constants (scaled up card & camera)
  static const double _cardWidth = 236.0;
  static const double _cardHeight = 365.0;
  static const double _cardOffsetX = 1.5;
  static const double _cameraWidth = 310.0;
  static const double _cameraHeight = 280.0;
  static const double _cameraTop = 20.0;
  // Slot Y is at ~81% down from the top of the camera
  static const double _slotY = _cameraTop + (_cameraHeight * 0.81);

  @override
  void initState() {
    super.initState();

    _effectiveCode =
        (widget.referralCode != null && widget.referralCode!.isNotEmpty)
        ? widget.referralCode!
        : (InviteShareHelper.getCurrentReferralCode().isNotEmpty
              ? InviteShareHelper.getCurrentReferralCode()
              : '86FZA7WB');

    _effectiveShareUrl =
        widget.shareUrl ?? InviteShareHelper.getReferralUrl(_effectiveCode);

    _effectiveAppName = widget.appName ?? AppEnvironment.appName;

    _shutterAudioPlayer = AudioPlayer();

    // 1. Shutter button physical press animation
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      reverseDuration: const Duration(milliseconds: 180),
    );
    _pressScale = Tween<double>(begin: 1.0, end: 0.88).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOutCubic),
    );
    _pressTranslationY = Tween<double>(begin: 0.0, end: 5.0).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOutCubic),
    );

    // 2. Shutter button idle ambient breathing pulse & glow
    _ambientPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _ambientPulseScale = Tween<double>(begin: 0.98, end: 1.04).animate(
      CurvedAnimation(
        parent: _ambientPulseController,
        curve: Curves.easeInOutSine,
      ),
    );
    _ambientPulseGlow = Tween<double>(begin: 0.35, end: 0.70).animate(
      CurvedAnimation(
        parent: _ambientPulseController,
        curve: Curves.easeInOutSine,
      ),
    );

    // 3. Cinematic Film Dispense Animation
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    );

    // Shutter Flash (0.00 - 0.08)
    _flashAnimation =
        TweenSequence<double>([
          TweenSequenceItem(
            tween: Tween<double>(
              begin: 0.0,
              end: 0.95,
            ).chain(CurveTween(curve: Curves.easeIn)),
            weight: 35,
          ),
          TweenSequenceItem(
            tween: Tween<double>(
              begin: 0.95,
              end: 0.0,
            ).chain(CurveTween(curve: Curves.easeOut)),
            weight: 65,
          ),
        ]).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.0, 0.08),
          ),
        );

    // Shutter Button Disappears (0.00 - 0.06)
    _shutterOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.06, curve: Curves.easeOut),
      ),
    );
    _shutterScale = Tween<double>(begin: 1.0, end: 0.75).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.06, curve: Curves.easeIn),
      ),
    );

    // Card emerges downwards out of camera slot slowly and smoothly (0.06 - 0.65)
    _dispenseProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.06, 0.65, curve: Curves.easeInOutCubic),
      ),
    );

    // Camera floats up & fades while card glides to center & scales up (0.65 - 0.90)
    _centerPhaseProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.65, 0.90, curve: Curves.easeInOutCubic),
      ),
    );

    // Share button fades in at bottom (0.80 - 1.00)
    _shareBtnOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.80, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    // Fetch dynamic campaign config from backend
    _fetchCampaignConfig();
  }

  Future<void> _fetchCampaignConfig() async {
    try {
      DioClient client;
      try {
        client = context.read<DioClient>();
      } catch (_) {
        client = DioClient();
      }
      final response = await client.dio.get(
        ApiEndpoints.referralCampaignConfig,
      );
      if (response.data is Map<String, dynamic> && mounted) {
        setState(() {
          _campaignConfig = ReferralCampaignConfig.fromJson(
            response.data as Map<String, dynamic>,
          );
        });
      }
    } catch (e) {
      debugPrint("[PolaroidReferAndEarn] Could not load campaign config: $e");
    }
  }

  void _triggerPrint() {
    if (_controller.isAnimating || _isPrinted) return;
    HapticFeedback.heavyImpact();
    setState(() => _isPrinted = true);

    // Play camera shutter sound at tap time
    try {
      _shutterAudioPlayer.play(AssetSource('sounds/camera_film_dispense.mp3'));
    } catch (e) {
      debugPrint("[PolaroidReferAndEarn] Shutter audio error: $e");
    }

    // Gentle tactile haptic pulse when card smoothly locks into center focus
    Future.delayed(const Duration(milliseconds: 2350), () {
      if (mounted) {
        HapticFeedback.mediumImpact();
      }
    });

    _controller.forward();
  }

  void _copyReferralCode() {
    Clipboard.setData(ClipboardData(text: _effectiveCode));
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Referral code '$_effectiveCode' copied!"),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColor.primaryBlue,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _copyReferralLink() {
    Clipboard.setData(ClipboardData(text: _effectiveShareUrl));
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Referral link copied to clipboard!"),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColor.primaryBlue,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _shareCardImage() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);
    HapticFeedback.mediumImpact();

    try {
      final boundary =
          _cardBoundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;

      if (boundary != null) {
        final ui.Image image = await boundary.toImage(pixelRatio: 3.5);
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        final pngBytes = byteData?.buffer.asUint8List();

        if (pngBytes != null) {
          final tempDir = await getTemporaryDirectory();
          final filePath =
              '${tempDir.path}/polaroid_invite_${DateTime.now().millisecondsSinceEpoch}.png';
          final file = await File(filePath).create();
          await file.writeAsBytes(pngBytes, flush: true);

          final effectiveName = _effectiveUserName.isNotEmpty
              ? _effectiveUserName
              : widget.userName;

          final shareText = InviteShareHelper.getShareMessage(
            code: _effectiveCode,
            referralUrl: _effectiveShareUrl,
            displayName: effectiveName,
          );

          await SharePlus.instance.share(
            ShareParams(
              files: [
                XFile(
                  file.path,
                  mimeType: 'image/png',
                  name: 'referral_card.png',
                ),
              ],
              text: shareText,
              subject: InviteShareHelper.getShareSubject(),
            ),
          );
          return;
        }
      }

      final effectiveName = _effectiveUserName.isNotEmpty
          ? _effectiveUserName
          : widget.userName;

      // Fallback text share
      await InviteShareHelper.shareInvite(
        code: _effectiveCode,
        referralUrl: _effectiveShareUrl,
        displayName: effectiveName,
      );
    } catch (e) {
      debugPrint("[PolaroidReferAndEarn] Share error: $e");
      final effectiveName = _effectiveUserName.isNotEmpty
          ? _effectiveUserName
          : widget.userName;
      await InviteShareHelper.shareInvite(
        code: _effectiveCode,
        referralUrl: _effectiveShareUrl,
        displayName: effectiveName,
      );
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  void dispose() {
    _pressController.dispose();
    _ambientPulseController.dispose();
    _shutterAudioPlayer.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFF7F9FF)],
          ),
        ),
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  // 1. Top App Bar
                  _buildAppBar(context),

                  const SizedBox(height: 4),

                  // 2. Reward Info Header
                  _buildRewardHeader(),

                  const SizedBox(height: 4),

                  // 3. Main Center Stage: 3D Camera & Polaroid Card
                  // FittedBox keeps everything visible on shorter screens.
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _buildInteractiveStage(),
                    ),
                  ),

                  // 4. Bottom Action Area (Shutter Button vs Share Invite)
                  _buildBottomActionSection(),

                  const SizedBox(height: 26),
                ],
              ),
            ),

            // Camera Flash Effect overlay
            AnimatedBuilder(
              animation: _flashAnimation,
              builder: (context, _) {
                if (_flashAnimation.value <= 0.01) {
                  return const SizedBox.shrink();
                }
                return Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      color: Colors.white.withValues(
                        alpha: _flashAnimation.value,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showTermsSheet(BuildContext context) {
    const terms = [
      'Only sending an invite does not count as a referral.',
      'A referral is valid only after the invited person joins.',
      'You must complete 10 valid referrals to win the free book.',
      'The company reserves the right to verify referrals and modify or cancel the offer.',
    ];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Terms & Conditions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E1B4B),
                ),
              ),
              const SizedBox(height: 14),
              for (final t in terms)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: Color(0xFF1D4ED8),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          t,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.4,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back button
          _BouncyScaleButton(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Color(0xFF1E1B4B),
                size: 18,
              ),
            ),
          ),

          // Title
          const Text(
            "Refer & Earn",
            style: TextStyle(
              color: Color(0xFF1E1B4B),
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),

          // Help / Info button
          _BouncyScaleButton(
            onTap: () => _showTermsSheet(context),
            child: Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.help_outline_rounded,
                color: Color(0xFF64748B),
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardHeader() {
    final title =
        _campaignConfig?.rewardTitle ??
        widget.rewardTitle ??
        "Refer 10 Friends & Win The Book";
    final subtitle =
        _campaignConfig?.rewardSubtitle ??
        widget.rewardSubtitle ??
        "Get 'The 5 Levels of Leadership' physical book for your next level of leadership!";
    final imageUrl = _campaignConfig?.rewardImageUrl ?? widget.rewardImageUrl;

    final bookImage = imageUrl != null && imageUrl.isNotEmpty
        ? Image.network(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                Image.asset('assets/images/book-image.jpg', fit: BoxFit.cover),
          )
        : Image.asset('assets/images/book-image.jpg', fit: BoxFit.cover);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Container(
        // Gradient border (blue -> pink)
        padding: const EdgeInsets.all(1.6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFBFD4FF), Color(0xFFFBCFE8)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6366F1).withValues(alpha: 0.12),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22.5),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF6F9FF), Color(0xFFFFF6FB)],
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Book cover with pink "FREE BOOK" badge
              SizedBox(
                width: 104,
                height: 140,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 94,
                      height: 134,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.30),
                            blurRadius: 14,
                            offset: const Offset(3, 7),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: bookImage,
                      ),
                    ),
                    Positioned(
                      top: -10,
                      left: -8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
                          ),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFF1D4ED8,
                              ).withValues(alpha: 0.35),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Text(
                          "FREE BOOK",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),

              // Copy
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF1E1B4B),
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF8B8FB8),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Interactive Stage with Camera and Card Dispense Animation
  Widget _buildInteractiveStage() {
    return SizedBox(
      width: 340,
      height: 410,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final double dispense = _dispenseProgress.value;
          final double centerPhase = _centerPhaseProgress.value;

          // Camera animation states
          final double cameraOpacity = (1.0 - centerPhase).clamp(0.0, 1.0);
          final double cameraOffsetY = -70.0 * centerPhase;

          // Card animation states (emerges compact at 0.72, expands to 1.0 hero focus)
          final double cardScale = ui.lerpDouble(0.72, 1.0, centerPhase)!;
          // Card destination in screen center is Y: 18.0
          final double cardCenterTop = ui.lerpDouble(
            _slotY,
            18.0,
            centerPhase,
          )!;

          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // 1. 3D Polaroid Camera Housing (Sits behind the emerging card)
              if (cameraOpacity > 0.01)
                Positioned(
                  top: _cameraTop + cameraOffsetY,
                  child: Opacity(
                    opacity: cameraOpacity,
                    child: Image.asset(
                      'assets/images/polaroid_camera.png',
                      width: _cameraWidth,
                      height: _cameraHeight,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

              // 2. Emerging Polaroid Card (Emerges directly out from the camera slot slit)
              if (dispense > 0.001)
                Positioned(
                  top: cardCenterTop,
                  left: ((340.0 - _cardWidth) / 2) + _cardOffsetX,
                  width: _cardWidth,
                  height: centerPhase > 0.01
                      ? _cardHeight
                      : (_cardHeight * dispense).clamp(1.0, _cardHeight),
                  child: Transform.scale(
                    scale: cardScale,
                    alignment: Alignment.topCenter,
                    child: ClipRect(
                      child: OverflowBox(
                        alignment: Alignment.topCenter,
                        minHeight: _cardHeight,
                        maxHeight: _cardHeight,
                        minWidth: _cardWidth,
                        maxWidth: _cardWidth,
                        child: Transform.translate(
                          offset: Offset(
                            0,
                            centerPhase > 0.01
                                ? 0
                                : -_cardHeight * (1.0 - dispense),
                          ),
                          child: RepaintBoundary(
                            key: _cardBoundaryKey,
                            child: _buildPolaroidCard(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  String get _effectiveUserName {
    if (widget.userName != null && widget.userName!.trim().isNotEmpty) {
      return widget.userName!.trim();
    }
    try {
      final profile = context.read<ProfileBloc>().state.profile;
      if (profile != null) {
        if (profile.displayName.trim().isNotEmpty) {
          return profile.displayName.trim();
        }
        final fn = profile.firstName?.trim() ?? '';
        final ln = profile.lastName?.trim() ?? '';
        final full = '$fn $ln'.trim();
        if (full.isNotEmpty) return full;
      }
    } catch (_) {}
    return '';
  }

  String? get _effectiveUserImageUrl {
    final rawUrl = widget.userImageUrl?.trim();
    if (rawUrl != null &&
        rawUrl.isNotEmpty &&
        rawUrl != 'null' &&
        !rawUrl.contains('peersuser.png')) {
      return rawUrl;
    }
    try {
      final profile = context.read<ProfileBloc>().state.profile;
      final pUrl = profile?.profilePhotoUrl?.trim();
      if (pUrl != null &&
          pUrl.isNotEmpty &&
          pUrl != 'null' &&
          !pUrl.contains('peersuser.png')) {
        return pUrl;
      }
    } catch (_) {}
    return null;
  }

  String _getInitials(String name) {
    final clean = name.trim();
    if (clean.isEmpty) {
      try {
        final profile = context.read<ProfileBloc>().state.profile;
        final first = (profile?.firstName?.trim().isNotEmpty == true)
            ? profile!.firstName!.trim()[0].toUpperCase()
            : null;
        final last = (profile?.lastName?.trim().isNotEmpty == true)
            ? profile!.lastName!.trim()[0].toUpperCase()
            : null;
        if (first != null && last != null) return '$first$last';
        if (first != null) return first;
      } catch (_) {}
      return 'P';
    }

    final parts = clean
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'P';
    if (parts.length == 1) {
      final word = parts[0];
      return word.length >= 2
          ? word.substring(0, 2).toUpperCase()
          : word[0].toUpperCase();
    }
    // 1st and last name's initial letters (e.g. "Chirag Mali" -> "CM", "Chirag Kumar Mali" -> "CM")
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// The Polaroid Printout Card matching the video screenshot
  Widget _buildPolaroidCard() {
    final effectiveImageUrl = _effectiveUserImageUrl;
    final effectiveName = _effectiveUserName;

    return Container(
      width: _cardWidth,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFC7D2FE), width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Photo Area with Profile image or Initials Placeholder
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  height: 180,
                  width: double.infinity,
                  color: const Color(0xFF1E1B4B),
                  child: effectiveImageUrl != null
                      ? Image.network(
                          effectiveImageUrl,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          errorBuilder: (_, _, _) =>
                              _buildInitialsPlaceholder(effectiveName),
                        )
                      : _buildInitialsPlaceholder(effectiveName),
                ),
              ),

              // Overlapping QR Code box centered on bottom edge of photo
              Positioned(
                bottom: -32,
                child: Container(
                  padding: const EdgeInsets.all(5.5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(9),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: QrImageView(
                    data: _effectiveShareUrl,
                    version: QrVersions.auto,
                    size: 72,
                    padding: EdgeInsets.zero,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: Colors.black,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.circle,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 36),

          // Referral Code Pill (Bouncy interactive tap to copy)
          _BouncyScaleButton(
            onTap: _copyReferralCode,
            scaleFactor: 0.90,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
              decoration: BoxDecoration(
                gradient: AppColor.brandGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2563EB).withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _effectiveCode,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.copy_rounded,
                    size: 13,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 9),

          // Branding & Invitation footer
          const Text(
            "Hey There! Join me on",
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _effectiveAppName,
            style: const TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1E1B4B),
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 2),
        ],
      ),
    );
  }

  Widget _buildInitialsPlaceholder(String name) {
    final cleanName = name.trim();
    final hasName = cleanName.isNotEmpty;
    final initials = _getInitials(cleanName);

    return Container(
      width: double.infinity,
      height: 180,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1E1B4B), // Deep Indigo
            Color(0xFF2E1065), // Deep Purple
            Color(0xFF1D4ED8), // Royal Blue
          ],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background soft ambient glow rings
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            left: -30,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF6366F1).withValues(alpha: 0.15),
              ),
            ),
          ),

          // Content shifted slightly upwards to leave space for overlapping QR code
          Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Initials Circle or App Icon
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColor.brandGradient,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.85),
                      width: 2.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: hasName
                      ? Center(
                          child: Text(
                            initials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                            ),
                          ),
                        )
                      : Container(
                          margin: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          padding: const EdgeInsets.all(6),
                          child: Image.asset(
                            'assets/images/icon.png',
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.hub_rounded,
                              color: AppColor.primaryBlue,
                              size: 24,
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 8),
                // Display Name or App Icon Branding
                if (hasName)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      cleanName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                        shadows: [
                          Shadow(
                            color: Colors.black45,
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.asset(
                          'assets/images/icon.png',
                          width: 14,
                          height: 14,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _effectiveAppName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                          shadows: [
                            Shadow(
                              color: Colors.black45,
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Big pastel 3D push-button (pistachio / mint) with a gentle pitch angle.
  Widget _buildShutterButton() {
    const double size = 112;

    return GestureDetector(
      onTapDown: (_) {
        _pressController.forward();
        HapticFeedback.heavyImpact();
      },
      onTapUp: (_) {
        _pressController.reverse();
        _triggerPrint();
      },
      onTapCancel: () {
        _pressController.reverse();
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _pressController,
          _ambientPulseController,
        ]),
        builder: (context, _) {
          final pressScaleVal = _pressScale.value;
          final pressYVal = _pressTranslationY.value * 1.6;
          final pulseScaleVal = _ambientPulseScale.value;
          final glowVal = _ambientPulseGlow.value;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0018)
                  ..rotateX(0.30),
                child: Transform.scale(
                  scale: pulseScaleVal,
                  child: SizedBox(
                    width: size,
                    height: size,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Soft pastel glow
                        Container(
                          width: size - 6,
                          height: size - 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFF6D4AE8,
                                ).withValues(alpha: glowVal * 0.45),
                                blurRadius: 28,
                                spreadRadius: 3,
                              ),
                            ],
                          ),
                        ),

                        // 1. Outer bezel
                        Container(
                          width: size - 4,
                          height: size - 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF1D4ED8),
                                Color(0xFF7C3AED),
                                Color(0xFFE11D48),
                              ],
                              stops: [0.0, 0.5, 1.0],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFF4C1D95,
                                ).withValues(alpha: 0.40),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ],
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.85),
                              width: 2,
                            ),
                          ),
                        ),

                        // 2. Soft recessed socket
                        Container(
                          width: size - 22,
                          height: size - 22,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFF1E1B4B), Color(0xFF3B1F7A)],
                            ),
                          ),
                        ),

                        // 3. Pastel plunger dome (sinks on press)
                        Transform.translate(
                          offset: Offset(0, pressYVal),
                          child: Transform.scale(
                            scale: pressScaleVal,
                            child: Container(
                              width: size - 36,
                              height: size - 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFF2F6BFF),
                                    Color(0xFF1D4ED8),
                                    Color(0xFFE11D48),
                                  ],
                                  stops: [0.0, 0.45, 1.0],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF1E1B4B,
                                    ).withValues(alpha: 0.80),
                                    blurRadius:
                                        6 - (pressYVal * 0.5).clamp(0.0, 3.0),
                                    offset: Offset(
                                      0,
                                      5 - (pressYVal * 0.6).clamp(0.0, 4.0),
                                    ),
                                  ),
                                  BoxShadow(
                                    color: Colors.white.withValues(alpha: 0.55),
                                    blurRadius: 2,
                                    offset: const Offset(0, -1.5),
                                  ),
                                ],
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.45),
                                  width: 1,
                                ),
                              ),
                              child: Center(
                                child: Container(
                                  width: size - 56,
                                  height: size - 56,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(
                                      center: const Alignment(0.0, -0.55),
                                      radius: 0.65,
                                      colors: [
                                        Colors.white.withValues(alpha: 0.30),
                                        Colors.white.withValues(alpha: 0.0),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 150),
                opacity: _pressController.isAnimating ? 0.75 : 1.0,
                child: const Text(
                  "TAP TO INVITE",
                  style: TextStyle(
                    color: Color(0xFF1E1B4B),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.8,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBottomActionSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        height: 150,
        child: Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            // State 1: big pastel shutter button at the bottom
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                if (_shutterOpacity.value <= 0.01) {
                  return const SizedBox.shrink();
                }
                return Opacity(
                  opacity: _shutterOpacity.value,
                  child: Transform.scale(
                    scale: _shutterScale.value,
                    child: child,
                  ),
                );
              },
              child: _buildShutterButton(),
            ),

            // State 2: Tactile Multi-Action Button Row (Share Invite + Link + Code)
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                if (_shareBtnOpacity.value <= 0.01) {
                  return const SizedBox.shrink();
                }
                return Opacity(opacity: _shareBtnOpacity.value, child: child);
              },
              child: Row(
                children: [
                  // 1. Share Invite Hero Button
                  Expanded(
                    flex: 12,
                    child: _BouncyScaleButton(
                      onTap: _isSharing ? null : _shareCardImage,
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: AppColor.brandGradient,
                          borderRadius: BorderRadius.circular(26),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF2563EB).withValues(alpha: 0.35),
                              blurRadius: 16,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_isSharing)
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            else
                              const Icon(
                                Icons.ios_share_rounded,
                                size: 20,
                                color: Colors.white,
                              ),
                            const SizedBox(width: 8),
                            Text(
                              _isSharing ? "Preparing..." : "Share Invite",
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.3,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // 2. Quick Copy Link Pill
                  _BouncyScaleButton(
                    onTap: _copyReferralLink,
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: const Color(0xFFE2E8F0),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.link_rounded,
                        color: Color(0xFF1D4ED8),
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // 3. Quick Copy Code Pill
                  _BouncyScaleButton(
                    onTap: _copyReferralCode,
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: const Color(0xFFE2E8F0),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.copy_rounded,
                        color: Color(0xFF1D4ED8),
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tactile spring-scale button that provides instant bouncy feedback and haptics on press
class _BouncyScaleButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scaleFactor;

  const _BouncyScaleButton({
    required this.child,
    this.onTap,
    this.scaleFactor = 0.94,
  });

  @override
  State<_BouncyScaleButton> createState() => _BouncyScaleButtonState();
}

class _BouncyScaleButtonState extends State<_BouncyScaleButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 90),
      reverseDuration: const Duration(milliseconds: 160),
    );
    _scale = Tween<double>(
      begin: 1.0,
      end: widget.scaleFactor,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (widget.onTap != null) {
      _controller.forward();
      HapticFeedback.lightImpact();
    }
  }

  void _onTapUp(TapUpDetails details) {
    if (widget.onTap != null) {
      _controller.reverse();
      widget.onTap?.call();
    }
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) => Transform.scale(
          scale: _scale.value,
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}
