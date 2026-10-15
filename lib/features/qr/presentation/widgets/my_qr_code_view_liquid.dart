import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:unity_app/core/theme/app_color.dart';
import '../../../../core/constants/app_environment.dart';
import '../../../../core/utils/invite_share_helper.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile_state.dart';
import '../../../profile/domain/entities/profile_entity.dart';
import 'liquid_glass_card.dart';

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
        image = await boundary.toImage(pixelRatio: 3.0);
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
        final authUser = context.watch<AuthBloc>().state.user;
        final isDev = AppEnvironment.isDevAccount(
          email: profile?.email ?? authUser?.email,
          phone: profile?.phone ?? profile?.secondaryMobile ?? authUser?.phone,
        );
        final code = _resolveReferralCode(profile);
        final shareUrl = _resolveShareUrl(profile, code);

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            children: [
              RepaintBoundary(
                key: _cardKey,
                child: isDev
                    ? _buildExactLiquidCard(profile, code, shareUrl)
                    : _buildStandardCard(profile, code, shareUrl),
              ),
              const SizedBox(height: 14),
              isDev
                  ? _buildActions(profile, code, shareUrl)
                  : _buildStandardActions(profile, code, shareUrl),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStandardCard(
    ProfileEntity? profile,
    String code,
    String shareUrl,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final secondaryTextColor =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF2563EB);
    final tertiaryTextColor =
        isDark ? Colors.white70 : const Color(0xFF64748B);
    final categoryColor =
        isDark ? const Color(0xFFFDA4AF) : const Color(0xFFE11D48);

    final rawName = profile?.displayName;
    final name = (rawName != null && rawName.trim().isNotEmpty)
        ? rawName.trim()
        : 'CHIRAG MALI';
    final company = profile?.companyName?.trim() ?? 'Taskmate AI';
    final designation = profile?.designation?.trim() ?? 'Devops Engineer';
    final workText = [
      if (designation.isNotEmpty) designation,
      if (company.isNotEmpty) company,
    ].join(' • ');

    final cityName =
        profile?.city?.name ??
        profile?.city?.formattedLocation ??
        profile?.businessCity ??
        'Ahmedabad';
    final stateName = profile?.state ?? 'Gujarat';
    final locationText = [
      if (cityName.isNotEmpty) cityName,
      if (stateName.isNotEmpty) stateName,
    ].join(', ');
    final category = _effectiveCategory(profile) ?? 'Mobile App Development (iOS)';

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // User Profile Section
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 54,
                height: 54,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColor.primaryBlue,
                    width: 2.0,
                  ),
                ),
                child: AppAvatar(
                  imageUrl: profile?.profilePhotoUrl,
                  name: name,
                  size: 48,
                  isPro: profile?.isPro ?? false,
                  showOnlineBadge: false,
                ),
              ),
              const SizedBox(width: 12),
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
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: primaryTextColor,
                              letterSpacing: 0.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Icon(
                          Icons.verified_rounded,
                          size: 16,
                          color: Color(0xFF2563EB),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      workText,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: secondaryTextColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.sell_outlined,
                          size: 12,
                          color: categoryColor,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            category,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: categoryColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 12,
                          color: tertiaryTextColor,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            locationText,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: tertiaryTextColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
            height: 1,
          ),
          const SizedBox(height: 14),

          // Standard QR Container
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.all(12),
            child: _buildGradientQrCode(shareUrl),
          ),

          const SizedBox(height: 12),
          Text(
            AppEnvironment.appName.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: primaryTextColor,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Scan with any camera or Peers app to connect',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: tertiaryTextColor,
            ),
            textAlign: TextAlign.center,
          ),
          if (code.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                  width: 1.0,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.qr_code_scanner_rounded,
                    size: 15,
                    color: Color(0xFF2563EB),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'INVITE CODE: $code',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: primaryTextColor,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStandardActions(
    ProfileEntity? profile,
    String code,
    String shareUrl,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        // 1. Share Card Button
        Expanded(
          flex: 13,
          child: SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 2,
              ),
              onPressed: _isSharing
                  ? null
                  : () {
                      HapticFeedback.lightImpact();
                      _shareCard(profile, code, shareUrl);
                    },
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
              label: Text(
                _isSharing ? 'Preparing...' : 'Share Card',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),

        // 2. Link Button
        Expanded(
          flex: 10,
          child: SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                backgroundColor:
                    isDark ? const Color(0xFF1E293B) : Colors.white,
                foregroundColor:
                    isDark ? Colors.white : const Color(0xFF0F172A),
                side: BorderSide(
                  color: isDark
                      ? const Color(0xFF334155)
                      : const Color(0xFFCBD5E1),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () {
                HapticFeedback.lightImpact();
                _copyLink(shareUrl);
              },
              icon: const Icon(
                Icons.link_rounded,
                size: 18,
                color: Color(0xFF2563EB),
              ),
              label: const Text(
                'Link',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
          ),
        ),

        // 3. Code Button
        if (code.isNotEmpty) ...[
          const SizedBox(width: 8),
          Expanded(
            flex: 10,
            child: SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  backgroundColor:
                      isDark ? const Color(0xFF1E293B) : Colors.white,
                  foregroundColor:
                      isDark ? Colors.white : const Color(0xFF0F172A),
                  side: BorderSide(
                    color: isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFCBD5E1),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  _copyCode(code);
                },
                icon: const Icon(
                  Icons.copy_rounded,
                  size: 17,
                  color: Color(0xFF2563EB),
                ),
                label: const Text(
                  'Code',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildExactLiquidCard(
    ProfileEntity? profile,
    String code,
    String shareUrl,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final secondaryTextColor =
        isDark ? const Color(0xFFBFDBFE) : const Color(0xFF1E40AF);
    final tertiaryTextColor =
        isDark ? Colors.white70 : const Color(0xFF64748B);
    final categoryColor =
        isDark ? const Color(0xFFFECDD3) : const Color(0xFFBE123C);

    final rawName = profile?.displayName;
    final name = (rawName != null && rawName.trim().isNotEmpty)
        ? rawName.trim()
        : 'CHIRAG MALI';
    final company = profile?.companyName?.trim() ?? 'Taskmate AI';
    final designation = profile?.designation?.trim() ?? 'Devops Engineer';
    final workText = [
      if (designation.isNotEmpty) designation,
      if (company.isNotEmpty) company,
    ].join(' • ');

    final cityName =
        profile?.city?.name ??
        profile?.city?.formattedLocation ??
        profile?.businessCity ??
        'Ahmedabad';
    final stateName = profile?.state ?? 'Gujarat';
    final locationText = [
      if (cityName.isNotEmpty) cityName,
      if (stateName.isNotEmpty) stateName,
    ].join(', ');
    final category = _effectiveCategory(profile) ?? 'Mobile App Development (iOS)';

    return LiquidGlassCard(
      isDark: isDark,
      borderRadius: 34,
      padding: const EdgeInsets.all(18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // User Profile Section
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.8)
                        : const Color(0xFF2563EB).withValues(alpha: 0.3),
                    width: 2.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2563EB).withValues(alpha: 0.14),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: AppAvatar(
                  imageUrl: profile?.profilePhotoUrl,
                  name: name,
                  size: 50,
                  isPro: profile?.isPro ?? false,
                  showOnlineBadge: false,
                ),
              ),
              const SizedBox(width: 12),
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
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: primaryTextColor,
                              letterSpacing: 0.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Icon(
                          Icons.verified_rounded,
                          size: 16,
                          color: isDark
                              ? const Color(0xFF93C5FD)
                              : const Color(0xFF2563EB),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      workText,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: secondaryTextColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.sell_outlined,
                          size: 12,
                          color: categoryColor,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            category,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: categoryColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 12,
                          color: tertiaryTextColor,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            locationText,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: tertiaryTextColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 1,
            color: isDark
                ? Colors.white.withValues(alpha: 0.20)
                : const Color(0x18000000),
          ),
          const SizedBox(height: 14),

          // Glossy White Liquid Squircle QR Container
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: 0.98),
                  Colors.white.withValues(alpha: 0.90),
                ],
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: Colors.white,
                width: 1.6,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(14),
            child: _buildGradientQrCode(shareUrl),
          ),

          const SizedBox(height: 12),
          Text(
            AppEnvironment.appName.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: primaryTextColor,
              letterSpacing: 1.6,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Scan with any camera or Peers app to connect',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: tertiaryTextColor,
            ),
            textAlign: TextAlign.center,
          ),
          if (code.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0x28000000)
                    : Colors.white.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.35)
                      : Colors.white,
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: isDark ? 0.10 : 0.04,
                    ),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.qr_code_scanner_rounded,
                    size: 15,
                    color: isDark
                        ? Colors.white
                        : const Color(0xFF2563EB),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'INVITE CODE: $code',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? Colors.white
                          : const Color(0xFF0F172A),
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGradientQrCode(String shareUrl) {
    const qrGradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [
        Color(0xFF1E40AF),
        Color(0xFF2563EB),
        Color(0xFF7C3AED),
        Color(0xFFD946EF),
        Color(0xFFE11D48),
      ],
      stops: [0.0, 0.25, 0.55, 0.80, 1.0],
    );

    return Stack(
      alignment: Alignment.center,
      children: [
        ShaderMask(
          shaderCallback: (bounds) => qrGradient.createShader(bounds),
          blendMode: BlendMode.srcIn,
          child: QrImageView(
            data: shareUrl,
            version: QrVersions.auto,
            errorCorrectionLevel: QrErrorCorrectLevel.H,
            size: 200.0,
            padding: const EdgeInsets.all(4),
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
          width: 44,
          height: 44,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: Image.asset(
              'assets/images/icon-bg.png',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Image.asset(
                'assets/images/icon.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActions(ProfileEntity? profile, String code, String shareUrl) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        // 1. Share Card Button (Primary Hero Liquid Glass Action)
        Expanded(
          flex: 13,
          child: GlassButton.custom(
            height: 48,
            useOwnLayer: true,
            shape: const LiquidRoundedSuperellipse(borderRadius: 22),
            settings: LiquidGlassSettings(
              thickness: 20,
              blur: 4,
              refractiveIndex: 1.33,
              bodyMode: GlassBodyMode.clear,
              fresnelStrength: 0.70,
              ambientStrength: 0.30,
              specularSharpness: GlassSpecularSharpness.sharp,
              glassColor: isDark
                  ? const Color(0x352563EB)
                  : const Color(0x152563EB),
            ),
            onTap: _isSharing
                ? () {}
                : () {
                    HapticFeedback.lightImpact();
                    _shareCard(profile, code, shareUrl);
                  },
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF2563EB),
                    Color(0xFF4F46E5),
                    Color(0xFF7C3AED),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2563EB).withValues(alpha: 0.30),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              child: _isSharing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.share_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Share Card',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: Colors.white,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
        const SizedBox(width: 8),

        // 2. Link Button (Authentic Frosted Liquid Glass Pill)
        Expanded(
          flex: 10,
          child: GlassButton.custom(
            height: 48,
            useOwnLayer: true,
            shape: const LiquidRoundedSuperellipse(borderRadius: 22),
            settings: LiquidGlassSettings(
              thickness: 20,
              blur: 6,
              refractiveIndex: 1.33,
              bodyMode: GlassBodyMode.clear,
              fresnelStrength: 0.65,
              ambientStrength: 0.25,
              specularSharpness: GlassSpecularSharpness.sharp,
              glassColor: isDark
                  ? const Color(0x20FFFFFF)
                  : const Color(0x60FFFFFF),
            ),
            onTap: () {
              HapticFeedback.lightImpact();
              _copyLink(shareUrl);
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.18)
                      : Colors.white,
                  width: 1.2,
                ),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.link_rounded,
                    size: 18,
                    color: isDark
                        ? Colors.white
                        : const Color(0xFF2563EB),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Link',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: isDark
                          ? Colors.white
                          : const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // 3. Code Button (Authentic Frosted Liquid Glass Pill)
        if (code.isNotEmpty) ...[
          const SizedBox(width: 8),
          Expanded(
            flex: 10,
            child: GlassButton.custom(
              height: 48,
              useOwnLayer: true,
              shape: const LiquidRoundedSuperellipse(borderRadius: 22),
              settings: LiquidGlassSettings(
                thickness: 20,
                blur: 6,
                refractiveIndex: 1.33,
                bodyMode: GlassBodyMode.clear,
                fresnelStrength: 0.65,
                ambientStrength: 0.25,
                specularSharpness: GlassSpecularSharpness.sharp,
                glassColor: isDark
                    ? const Color(0x20FFFFFF)
                    : const Color(0x60FFFFFF),
              ),
              onTap: () {
                HapticFeedback.lightImpact();
                _copyCode(code);
              },
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.18)
                        : Colors.white,
                    width: 1.2,
                  ),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.copy_rounded,
                      size: 17,
                      color: isDark
                          ? Colors.white
                          : const Color(0xFF2563EB),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Code',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: isDark
                            ? Colors.white
                            : const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}



