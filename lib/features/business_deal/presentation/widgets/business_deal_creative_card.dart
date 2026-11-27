import 'dart:io';
import 'package:flutter/material.dart';

class BusinessDealCreativeCard extends StatelessWidget {
  // Deal Value
  final String? dealValue;

  // Current User (Left)
  final String myName;
  final String? myCity;
  final String? myCompanyName;
  final String? myCategory;
  final String? myAvatarUrl;

  // Peer User (Right)
  final String peerName;
  final String? peerCity;
  final String? peerCompanyName;
  final String? peerCategory;
  final String? peerAvatarUrl;

  // Template & Branding
  final String? templateBackgroundUrl;
  final bool showLogo;

  const BusinessDealCreativeCard({
    super.key,
    this.dealValue,
    required this.myName,
    this.myCity,
    this.myCompanyName,
    this.myCategory,
    this.myAvatarUrl,
    required this.peerName,
    this.peerCity,
    this.peerCompanyName,
    this.peerCategory,
    this.peerAvatarUrl,
    this.templateBackgroundUrl,
    this.showLogo = true,
  });

  // Default Business Deal template fallback
  static const String defaultTemplateUrl =
      'https://unity.peersglobal.com/storage/uploads/2026/05/28/85310b33-7a02-489f-8caa-f53dec2cf97d.webp';

  String get _formattedDealValue {
    if (dealValue == null || dealValue!.trim().isEmpty) return '';
    final clean = dealValue!.replaceAll(',', '').replaceAll('₹', '').trim();
    final parsed = double.tryParse(clean);
    if (parsed == null) {
      return dealValue!.startsWith('₹') ? dealValue! : '₹$dealValue';
    }
    final formatted = parsed.toInt().toString().replaceAllMapped(
      RegExp(r'(\d+?)(?=(\d\d)+(\d)(?!\d))'),
      (m) => '${m[1]},',
    );
    return '₹ $formatted';
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1080 / 1350,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cardWidth = constraints.maxWidth;
          final cardHeight = constraints.maxHeight;

          // Proportional circle centers & diameters (aligned to 1080x1350 template)
          // Exact pixel coordinates on 1080x1350:
          // Left circle: Center X = 219.0, Center Y = 650.5, Diameter = 292.0
          // Right circle: Center X = 851.0, Center Y = 650.5, Diameter = 292.0
          final leftCenterX = cardWidth * (219.0 / 1080.0);
          final rightCenterX = cardWidth * (851.0 / 1080.0);
          final avatarCenterY = cardHeight * (650.5 / 1350.0);
          final avatarDiameter = cardWidth * (292.0 / 1080.0);

          final backgroundUrl =
              (templateBackgroundUrl != null &&
                  templateBackgroundUrl!.isNotEmpty)
              ? templateBackgroundUrl!
              : defaultTemplateUrl;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              // 1. Background Template
              Positioned.fill(
                child: Image.network(
                  backgroundUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: const Color(0xFF1E293B),
                    alignment: Alignment.center,
                    child: const Text(
                      'Template unavailable',
                      style: TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return Container(
                      color: Colors.white,
                      alignment: Alignment.center,
                      child: const CircularProgressIndicator(
                        color: Color(0xFF0038A8),
                        strokeWidth: 2,
                      ),
                    );
                  },
                ),
              ),

              // 2. Left User Avatar (Current User)
              Positioned(
                left: leftCenterX - (avatarDiameter / 2),
                top: avatarCenterY - (avatarDiameter / 2),
                width: avatarDiameter,
                height: avatarDiameter,
                child: _buildAvatar(
                  imageUrl: myAvatarUrl,
                  name: myName,
                  diameter: avatarDiameter,
                  fallbackColor: const Color(0xFF0038A8),
                ),
              ),

              // 3. Right User Avatar (Peer)
              Positioned(
                left: rightCenterX - (avatarDiameter / 2),
                top: avatarCenterY - (avatarDiameter / 2),
                width: avatarDiameter,
                height: avatarDiameter,
                child: _buildAvatar(
                  imageUrl: peerAvatarUrl,
                  name: peerName,
                  diameter: avatarDiameter,
                  fallbackColor: const Color(0xFFB90E0A),
                ),
              ),

              // 4. Left User Details (Name -> City -> Business Name)
              Positioned(
                left: leftCenterX - (cardWidth * 0.38 / 2),
                width: cardWidth * 0.38,
                top: cardHeight * (836.0 / 1350.0),
                height: cardHeight * 0.092,
                child: _buildUserDetailsColumn(
                  name: myName,
                  city: myCity,
                  companyName: myCompanyName,
                  cardWidth: cardWidth,
                  cardHeight: cardHeight,
                  isLeft: true,
                ),
              ),

              // 5. Right User Details (Name -> City -> Business Name)
              Positioned(
                left: rightCenterX - (cardWidth * 0.38 / 2),
                width: cardWidth * 0.38,
                top: cardHeight * (836.0 / 1350.0),
                height: cardHeight * 0.092,
                child: _buildUserDetailsColumn(
                  name: peerName,
                  city: peerCity,
                  companyName: peerCompanyName,
                  cardWidth: cardWidth,
                  cardHeight: cardHeight,
                  isLeft: false,
                ),
              ),

              // 6. Deal Value (Inside the central white card below "DEAL VALUE")
              if (dealValue != null && dealValue!.trim().isNotEmpty)
                Positioned(
                  left: cardWidth * 0.37,
                  width: cardWidth * 0.26,
                  top: cardHeight * 0.738,
                  height: cardHeight * 0.052,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _formattedDealValue,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: TextStyle(
                          color: const Color(0xFF0038A8),
                          fontWeight: FontWeight.w500,
                          fontSize: cardWidth * 0.032,
                          letterSpacing: 0.1,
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

  Widget _buildAvatar({
    required String? imageUrl,
    required String name,
    required double diameter,
    required Color fallbackColor,
  }) {
    final bool isNetwork =
        imageUrl != null &&
        imageUrl.isNotEmpty &&
        (imageUrl.startsWith('http://') || imageUrl.startsWith('https://'));

    return Container(
      width: diameter,
      height: diameter,
      decoration: const BoxDecoration(shape: BoxShape.circle),
      child: ClipOval(
        child: isNetwork
            ? Image.network(
                imageUrl,
                width: diameter,
                height: diameter,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _buildInitialsAvatar(name, diameter, fallbackColor),
              )
            : (imageUrl != null &&
                      imageUrl.isNotEmpty &&
                      File(imageUrl).existsSync()
                  ? Image.file(
                      File(imageUrl),
                      width: diameter,
                      height: diameter,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildInitialsAvatar(name, diameter, fallbackColor),
                    )
                  : _buildInitialsAvatar(name, diameter, fallbackColor)),
      ),
    );
  }

  Widget _buildInitialsAvatar(String name, double diameter, Color bgColor) {
    final initials = _getInitials(name);
    return Container(
      width: diameter,
      height: diameter,
      color: bgColor,
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
          fontSize: diameter * 0.35,
        ),
      ),
    );
  }

  Widget _buildUserDetailsColumn({
    required String name,
    required String? city,
    required String? companyName,
    required double cardWidth,
    required double cardHeight,
    required bool isLeft,
  }) {
    final titleColor = isLeft
        ? const Color(0xFF0038A8)
        : const Color(0xFFB90E0A);
    final cleanName = name.trim().toUpperCase();
    final cleanCity = city?.trim() ?? '';
    final cleanCompany = companyName?.trim() ?? '';

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: cardWidth * 0.38,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                cleanName,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: titleColor,
                  fontWeight: FontWeight.w500,
                  fontSize: cardWidth * 0.029,
                  letterSpacing: 0.2,
                  height: 1.1,
                ),
              ),
            ),
            if (cleanCity.isNotEmpty) ...[
              SizedBox(height: cardHeight * 0.0035),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  cleanCity,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFF475569),
                    fontWeight: FontWeight.w500,
                    fontSize: cardWidth * 0.022,
                    height: 1.1,
                  ),
                ),
              ),
            ],
            if (cleanCompany.isNotEmpty) ...[
              SizedBox(height: cardHeight * 0.0035),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  cleanCompany,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: titleColor,
                    fontWeight: FontWeight.w500,
                    fontSize: cardWidth * 0.022,
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].length >= 2) {
      return parts[0].substring(0, 2).toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return '';
  }
}
