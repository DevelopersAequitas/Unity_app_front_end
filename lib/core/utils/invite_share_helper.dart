import 'package:share_plus/share_plus.dart';
import '../../features/profile/domain/entities/profile_entity.dart';

/// Centralized helper for referral links, invite messages, and profile card sharing.
///
/// All invite codes and peer/user share cards share the same canonical URL format:
/// `https://peersunity.com/register?ref=<REFERRAL_CODE>`
///
/// Peers Global tagline:
/// "World's first community of collaborations"
///
/// Modifying the message here updates the text across the entire app.
class InviteShareHelper {
  InviteShareHelper._();

  /// Canonical base URL for registration referrals.
  static const String registrationBaseUrl =
      'https://peersunity.com/register';

  /// Peers Global brand tagline.
  static const String brandTagline =
      "World's first community of collaborations";

  /// Generates the canonical referral URL.
  ///
  /// Example:
  /// https://peersunity.com/register?ref=CHIRA13046
  static String getReferralUrl(
    String? referralCode, {
    String? fallbackId,
  }) {
    final code = (referralCode != null && referralCode.trim().isNotEmpty)
        ? referralCode.trim()
        : (fallbackId?.trim() ?? '');

    if (code.isNotEmpty) {
      return '$registrationBaseUrl?ref=$code';
    }

    return registrationBaseUrl;
  }

  /// Resolves the referral code from available entities and fallback fields.
  static String resolveReferralCode({
    String? referralCode,
    ProfileEntity? profile,
  }) {
    if (referralCode != null && referralCode.trim().isNotEmpty) {
      return referralCode.trim();
    }

    if (profile?.referralCode != null &&
        profile!.referralCode!.trim().isNotEmpty) {
      return profile.referralCode!.trim();
    }

    return '';
  }

  /// Single centralized sharing message used across the entire app.
  ///
  /// Any change made here updates the text everywhere automatically.
  static String getShareMessage({
    required String code,
    String? referralUrl,
    String? displayName,
    bool isOwn = true,
  }) {
    final cleanCode = code.trim();
    final link = referralUrl ?? getReferralUrl(cleanCode);

    final inviter =
        (!isOwn && displayName != null && displayName.trim().isNotEmpty)
            ? displayName.trim()
            : 'me';

    final codeOwner = isOwn
        ? 'my'
        : (displayName != null && displayName.trim().isNotEmpty)
            ? "${displayName.trim()}'s"
            : 'this';

    final linkOwner = isOwn
        ? 'my'
        : (displayName != null && displayName.trim().isNotEmpty)
            ? "${displayName.trim()}'s"
            : 'this';

    return "Join $inviter on Peers Global — $brandTagline! 🚀\n\n"
        "Get 7 days of full access using $codeOwner invite code:\n"
        "👉 Invite Code: ${cleanCode.isNotEmpty ? cleanCode : 'PEERS'}\n\n"
        "Join directly using $linkOwner invite link:\n"
        "🔗 $link\n\n"
        "Connect. Collaborate. Create impact. Together we grow.";
  }

  /// Centralized share subject.
  static String getShareSubject({
    String? displayName,
    bool isOwn = true,
  }) {
    if (!isOwn &&
        displayName != null &&
        displayName.trim().isNotEmpty) {
      return 'Join ${displayName.trim()} on Peers Global';
    }

    return 'Join me on Peers Global';
  }

  /// Centralized share method using SharePlus.
  static Future<void> shareInvite({
    required String code,
    String? referralUrl,
    String? displayName,
    bool isOwn = true,
    List<XFile>? files,
  }) async {
    final text = getShareMessage(
      code: code,
      referralUrl: referralUrl,
      displayName: displayName,
      isOwn: isOwn,
    );

    final subject = getShareSubject(
      displayName: displayName,
      isOwn: isOwn,
    );

    if (files != null && files.isNotEmpty) {
      await SharePlus.instance.share(
        ShareParams(
          files: files,
          text: text,
          subject: subject,
        ),
      );
    } else {
      await SharePlus.instance.share(
        ShareParams(
          text: text,
          subject: subject,
        ),
      );
    }
  }
}