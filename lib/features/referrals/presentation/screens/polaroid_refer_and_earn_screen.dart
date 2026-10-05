import 'dart:io';
import 'dart:ui' as ui;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_environment.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/utils/invite_share_helper.dart';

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
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  // Staged Animation Phases
  late final Animation<double> _flashAnimation;
  late final Animation<double> _shutterOpacity;
  late final Animation<double> _shutterScale;
  late final Animation<double> _dispenseProgress;
  late final Animation<double> _centerPhaseProgress;
  late final Animation<double> _shareBtnOpacity;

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

    // Slower, graceful, and cinematic animation duration
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    );

    // 1. Shutter Flash (0.00 - 0.08)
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

    // 2. Shutter Button Disappears (0.00 - 0.06)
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

    // 3. Card emerges downwards out of camera slot slowly and smoothly (0.06 - 0.65)
    _dispenseProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.06, 0.65, curve: Curves.easeInOutCubic),
      ),
    );

    // 4. Camera floats up & fades while card glides to center & scales up (0.65 - 0.90)
    _centerPhaseProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.65, 0.90, curve: Curves.easeInOutCubic),
      ),
    );

    // 5. Share button fades in at bottom (0.80 - 1.00)
    _shareBtnOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.80, 1.0, curve: Curves.easeOutCubic),
      ),
    );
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
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Referral code '$_effectiveCode' copied!"),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColor.primaryBlue,
        duration: const Duration(seconds: 2),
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

          final shareText =
              "Hey! Join me on $_effectiveAppName! Use my invite code: $_effectiveCode\n$_effectiveShareUrl";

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
              subject: "Join me on $_effectiveAppName",
            ),
          );
          return;
        }
      }

      // Fallback text share
      await InviteShareHelper.shareInvite(
        code: _effectiveCode,
        referralUrl: _effectiveShareUrl,
        displayName: widget.userName,
      );
    } catch (e) {
      debugPrint("[PolaroidReferAndEarn] Share error: $e");
      await InviteShareHelper.shareInvite(
        code: _effectiveCode,
        referralUrl: _effectiveShareUrl,
        displayName: widget.userName,
      );
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  void dispose() {
    _shutterAudioPlayer.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.darkBackground,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: AppColor.darkBackground,
          gradient: RadialGradient(
            center: const Alignment(0.0, -0.2),
            radius: 1.25,
            colors: [
              const Color(0xFF1D4ED8).withValues(alpha: 0.20),
              const Color(0xFF161A26),
              AppColor.darkBackground,
            ],
            stops: const [0.0, 0.60, 1.0],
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

                  const SizedBox(height: 8),

                  // 3. Main Center Stage: 3D Camera & Polaroid Card
                  Expanded(child: Center(child: _buildInteractiveStage())),

                  // 4. Bottom Action Area (Shutter Button vs Share Invite)
                  _buildBottomActionSection(),

                  const SizedBox(height: 16),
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

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back button
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),

          // Title
          const Text(
            "Refer & Earn",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),

          // Help / Info button
          GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    "Invite your friends and earn instant rewards for every referral!",
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.help_outline_rounded,
                color: Colors.white70,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.rewardTitle ?? "Refer 10 Friends & Win The Book",
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 68,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child:
                  widget.rewardImageUrl != null &&
                      widget.rewardImageUrl!.isNotEmpty
                  ? Image.network(
                      widget.rewardImageUrl!,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Image.asset(
                        'assets/images/book-image.jpg',
                        fit: BoxFit.contain,
                      ),
                    )
                  : Image.asset(
                      'assets/images/book-image.jpg',
                      fit: BoxFit.contain,
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.rewardSubtitle ??
                "Get 'The 5 Levels of Leadership' physical book for your next level of leadership!",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.70),
              fontSize: 12.5,
              fontWeight: FontWeight.w400,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  /// Interactive Stage with Camera and Card Dispense Animation
  Widget _buildInteractiveStage() {
    return SizedBox(
      width: 340,
      height: 450,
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

  /// The Polaroid Printout Card matching the video screenshot
  Widget _buildPolaroidCard() {
    return Container(
      width: _cardWidth,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: BoxDecoration(
        color: const Color(0xFFEBE6DC), // Authentic warm polaroid card stock
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 22,
            offset: const Offset(0, 10),
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Photo Area with Profile image
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  height: 180,
                  width: double.infinity,
                  color: const Color(0xFFD4CEC3),
                  child:
                      widget.userImageUrl != null &&
                          widget.userImageUrl!.isNotEmpty
                      ? Image.network(
                          widget.userImageUrl!,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          errorBuilder: (_, _, _) => _buildPlaceholderPhoto(),
                        )
                      : _buildPlaceholderPhoto(),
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

          // Referral Code Pill (Tap to copy)
          GestureDetector(
            onTap: _copyReferralCode,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _effectiveCode,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Icon(
                    Icons.copy_rounded,
                    size: 12,
                    color: Colors.white70,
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
              color: Color(0xFF4A4A4A),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _effectiveAppName,
            style: const TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w900,
              color: Colors.black,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 2),
        ],
      ),
    );
  }

  Widget _buildPlaceholderPhoto() {
    return Image.network(
      'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=500&auto=format&fit=crop&q=80',
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      errorBuilder: (_, _, _) => Container(
        color: const Color(0xFF2E3D23),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.person, size: 36, color: Colors.white70),
              const SizedBox(height: 4),
              Text(
                widget.userName ?? "Peer Member",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActionSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        height: 88,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // State 1: Glossy 3D Circular Shutter Button ("TAP TO INVITE") with Brand Gradient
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
              child: GestureDetector(
                onTap: _triggerPrint,
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 3D Circular Shutter Button matching app brand
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const RadialGradient(
                          center: Alignment(0.0, -0.3),
                          radius: 0.9,
                          colors: [
                            Color(0xFF60A5FA),
                            AppColor.primaryBlue,
                            AppColor.primaryPink,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.primaryBlue.withValues(alpha: 0.55),
                            blurRadius: 16,
                            spreadRadius: 2,
                            offset: const Offset(0, 4),
                          ),
                          BoxShadow(
                            color: AppColor.primaryPink.withValues(alpha: 0.35),
                            blurRadius: 12,
                            offset: const Offset(0, 2),
                          ),
                        ],
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.40),
                          width: 2.0,
                        ),
                      ),
                      child: Center(
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.40),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      "TAP TO INVITE",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // State 2: Full-width vibrant "Share Invite" Button with App Brand Gradient
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                if (_shareBtnOpacity.value <= 0.01) {
                  return const SizedBox.shrink();
                }
                return Opacity(opacity: _shareBtnOpacity.value, child: child);
              },
              child: Container(
                width: double.infinity,
                height: 54,
                decoration: BoxDecoration(
                  gradient: AppColor.brandGradient,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: AppColor.primaryBlue.withValues(alpha: 0.45),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                    BoxShadow(
                      color: AppColor.primaryPink.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(28),
                    onTap: _isSharing ? null : _shareCardImage,
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_isSharing)
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          else
                            const Icon(
                              Icons.ios_share_rounded,
                              size: 21,
                              color: Colors.white,
                            ),
                          const SizedBox(width: 10),
                          Text(
                            _isSharing ? "Preparing..." : "Share Invite",
                            style: const TextStyle(
                              fontSize: 16,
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}
