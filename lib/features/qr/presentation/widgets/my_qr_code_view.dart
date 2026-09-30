import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/invite_share_helper.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_gradient_text.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile_state.dart';
import '../../../profile/domain/entities/profile_entity.dart';

class MyQrCodeView extends StatefulWidget {
  const MyQrCodeView({super.key});

  @override
  State<MyQrCodeView> createState() => _MyQrCodeViewState();
}

class _MyQrCodeViewState extends State<MyQrCodeView> {
  final GlobalKey _cardKey = GlobalKey();
  bool _isSharing = false;

  String _resolveReferralCode(ProfileEntity? profile) {
    return InviteShareHelper.resolveReferralCode(profile: profile);
  }

  String _resolveShareUrl(ProfileEntity? profile, String code) {
    return InviteShareHelper.getReferralUrl(code, fallbackId: profile?.id);
  }

  String? _effectiveCategory(ProfileEntity? p) {
    if (p == null) return null;
    final ownCat =
        (p.isOtherCategory ? p.otherCategoryName : null) ??
        p.businessSubCategory ??
        p.otherCategoryName ??
        (p.categories.isNotEmpty
            ? (p.categories.first.level4 ?? p.categories.first.circleName)
            : null) ??
        p.businessCategory ??
        p.mainBusinessCategory ??
        p.businessType;
    if (ownCat != null && ownCat.trim().isNotEmpty) {
      return ownCat.trim();
    }
    return null;
  }

  void _copyCode(String code) {
    if (code.isEmpty) return;
    Clipboard.setData(ClipboardData(text: code));
    AppSnackBar.showSuccess(context, 'Invite code copied: $code');
  }

  void _copyLink(String link) {
    Clipboard.setData(ClipboardData(text: link));
    AppSnackBar.showSuccess(context, 'Invite link copied to clipboard!');
  }

  Future<Uint8List?> _captureCardPngBytes() async {
    try {
      final boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;

      if (boundary.debugNeedsPaint) {
        await WidgetsBinding.instance.endOfFrame;
      }

      ui.Image image;
      try {
        image = await boundary.toImage(pixelRatio: 2.5);
      } catch (e) {
        image = await boundary.toImage(pixelRatio: 2.0);
      }

      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint('[MyQrCodeView] Error capturing QR card image: $e');
      return null;
    }
  }

  Future<void> _shareCard(
    ProfileEntity? profile,
    String code,
    String shareUrl,
  ) async {
    if (_isSharing) return;
    setState(() => _isSharing = true);

    try {
      File? shareFile;

      // 1. Try capturing on-screen rendered card
      final pngBytes = await _captureCardPngBytes();
      if (pngBytes != null && pngBytes.isNotEmpty) {
        final tempDir = await getTemporaryDirectory();
        final cleanId = (profile?.id ?? 'me').replaceAll(
          RegExp(r'[^a-zA-Z0-9]'),
          '_',
        );
        final fileName =
            'peers_qr_${cleanId.isNotEmpty ? cleanId : 'me'}_${DateTime.now().millisecondsSinceEpoch}.png';
        final filePath = '${tempDir.path}/$fileName';
        final file = File(filePath);
        await file.writeAsBytes(pngBytes, flush: true);
        if (await file.exists() && await file.length() > 0) {
          shareFile = file;
        }
      }

      // 2. Guaranteed fallback: Generate crisp QR card file directly
      shareFile ??= await InviteShareHelper.generateQrCardFile(
        code: code,
        referralUrl: shareUrl,
        displayName: profile?.displayName,
      );

      final files = (shareFile != null && await shareFile.exists())
          ? [
              XFile(
                shareFile.path,
                mimeType: 'image/png',
                name: 'peers_qr_card.png',
              ),
            ]
          : null;

      if (mounted) {
        setState(() => _isSharing = false);
      }

      await InviteShareHelper.shareInvite(
        code: code,
        referralUrl: shareUrl,
        displayName: profile?.displayName,
        isOwn: true,
        files: files,
      );
    } catch (e) {
      debugPrint('[MyQrCodeView] Error sharing QR card: $e');
      if (mounted) {
        AppSnackBar.showError(context, 'Unable to share QR card: $e');
      }
    } finally {
      if (mounted && _isSharing) {
        setState(() => _isSharing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        final profile = state.profile;
        final code = _resolveReferralCode(profile);
        final shareUrl = _resolveShareUrl(profile, code);

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            children: [
              RepaintBoundary(
                key: _cardKey,
                child: _buildCard(profile, code, shareUrl),
              ),
              const SizedBox(height: 16),
              _buildActions(profile, code, shareUrl),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCard(ProfileEntity? profile, String code, String shareUrl) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final name = profile?.displayName ?? 'Peers Global Member';
    final company = profile?.companyName ?? '';
    final designation = profile?.designation ?? '';
    final workText = [
      if (designation.isNotEmpty) designation,
      if (company.isNotEmpty) company,
    ].join(' • ');
    final cityName =
        profile?.city?.name ??
        profile?.city?.formattedLocation ??
        profile?.businessCity ??
        '';
    final stateName = profile?.state ?? '';
    final locationText = [
      if (cityName.isNotEmpty) cityName,
      if (stateName.isNotEmpty) stateName,
    ].join(', ');
    final category = _effectiveCategory(profile);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColor.primaryBlue.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                child: AppAvatar(
                  imageUrl: profile?.profilePhotoUrl,
                  name: name,
                  size: 50,
                  isPro: profile?.isPro ?? false,
                  showOnlineBadge: false,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            name.toUpperCase(),
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? Colors.white
                                  : AppColor.lightTextPrimary,
                              letterSpacing: 0.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (profile?.isVerified == true) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified_rounded,
                            size: 14,
                            color: AppColor.primaryBlue,
                          ),
                        ],
                      ],
                    ),
                    if (workText.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        workText,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColor.primaryBlue,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (category != null && category.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ShaderMask(
                            blendMode: BlendMode.srcIn,
                            shaderCallback: (bounds) =>
                                AppColor.brandGradient.createShader(bounds),
                            child: const Icon(
                              Icons.sell_outlined,
                              size: 10,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 3.5),
                          Flexible(
                            child: AppGradientText(
                              category,
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (locationText.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 11,
                            color: AppColor.lightTextTertiary,
                          ),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              locationText,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? AppColor.darkTextSecondary
                                    : AppColor.lightTextSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (profile != null) ...[
            const SizedBox(height: 10),
            const Divider(
              height: 1,
              thickness: 0.7,
              color: AppColor.lightBorder,
            ),
            const SizedBox(height: 8),
            _buildMetrics(profile),
          ],
          const SizedBox(height: 8),
          const Divider(height: 1, thickness: 0.7, color: AppColor.lightBorder),
          const SizedBox(height: 10),
          _buildQrCode(shareUrl),
          const SizedBox(height: 8),
          Text(
            'SCAN TO CONNECT & VIEW PROFILE',
            style: AppTypography.labelSmall.copyWith(
              color: AppColor.primaryBlue,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Scan with Peers QR in-app to view profile, or join using invite code',
            style: AppTypography.bodySmall.copyWith(
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              color: isDark
                  ? AppColor.darkTextSecondary
                  : AppColor.lightTextSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          if (code.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: AppColor.primaryBlue.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColor.primaryBlue.withValues(alpha: 0.25),
                  width: 0.8,
                ),
              ),
              child: Text(
                'INVITE CODE: $code',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: AppColor.primaryBlue,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetrics(ProfileEntity p) {
    return Row(
      children: [
        Expanded(
          child: _metricItem(
            'Impact',
            p.lifeImpactedCount.toString(),
            const Color(0xFF10B981),
          ),
        ),
        _metricDivider(),
        Expanded(
          child: _metricItem(
            'Meetings',
            p.p2pMeetingsCount.toString(),
            const Color(0xFF3B82F6),
          ),
        ),
        _metricDivider(),
        Expanded(
          child: _metricItem(
            'Referrals',
            p.referralsCount.toString(),
            const Color(0xFFF59E0B),
          ),
        ),
        _metricDivider(),
        Expanded(
          child: _metricItem(
            'Deals',
            p.businessDealsCount.toString(),
            const Color(0xFF8B5CF6),
          ),
        ),
        if (p.badgesCount > 0) ...[
          _metricDivider(),
          Expanded(
            child: _metricItem(
              'Badges',
              p.badgesCount.toString(),
              const Color(0xFFEC4899),
            ),
          ),
        ],
      ],
    );
  }

  Widget _metricItem(String label, String value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
        const SizedBox(height: 1.5),
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 8,
            fontWeight: FontWeight.w500,
            color: AppColor.lightTextSecondary,
            letterSpacing: 0.2,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _metricDivider() {
    return Container(
      width: 1,
      height: 20,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      color: AppColor.lightBorder,
    );
  }

  Widget _buildQrCode(String shareUrl) {
    return Stack(
      alignment: Alignment.center,
      children: [
        ShaderMask(
          shaderCallback: (bounds) =>
              AppColor.brandGradient.createShader(bounds),
          blendMode: BlendMode.srcIn,
          child: QrImageView(
            data: shareUrl,
            version: QrVersions.auto,
            errorCorrectionLevel: QrErrorCorrectLevel.H,
            size: 240.0,
            padding: const EdgeInsets.all(6),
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
        Container(
          width: 52,
          height: 52,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColor.primaryBlue.withValues(alpha: 0.25),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: ShaderMask(
              shaderCallback: (bounds) =>
                  AppColor.brandGradient.createShader(bounds),
              blendMode: BlendMode.srcIn,
              child: Image.asset(
                'assets/images/icon-bg.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActions(ProfileEntity? profile, String code, String shareUrl) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: _isSharing
                ? null
                : () => _shareCard(profile, code, shareUrl),
            icon: _isSharing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.share_rounded, size: 18),
            label: const Text(
              'Share Card',
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _copyLink(shareUrl),
            icon: const Icon(Icons.link_rounded, size: 16),
            label: const Text(
              'Link',
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColor.primaryBlue,
              side: const BorderSide(color: AppColor.primaryBlue, width: 0.8),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
        if (code.isNotEmpty) ...[
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _copyCode(code),
              icon: const Icon(Icons.copy_rounded, size: 16),
              label: const Text(
                'Code',
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColor.primaryBlue,
                side: const BorderSide(color: AppColor.primaryBlue, width: 0.8),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
