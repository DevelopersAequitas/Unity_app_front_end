import 'package:share_plus/share_plus.dart';
import '../../../../core/constants/app_environment.dart';
import '../../../../core/utils/invite_share_helper.dart';
import '../../domain/entities/intro_video_entity.dart';

class ShortsShareHelper {
  ShortsShareHelper._();

  static Future<void> shareIntroVideo(IntroVideoEntity video) async {
    final link = AppEnvironment.getShortsDeepLink(
      videoId: (video.introVideoId != null && video.introVideoId!.isNotEmpty)
          ? video.introVideoId
          : video.id,
      peerId: video.userId,
    );
    final peerName = video.name.isNotEmpty ? video.name : video.displayName;
    final company = (video.companyName != null && video.companyName!.isNotEmpty)
        ? ' (${video.companyName})'
        : '';
    final footer = InviteShareHelper.getInviteFooter();

    final text = "🎬 Check out $peerName's$company Introduction Pitch Video on ${AppEnvironment.appName}:\n"
        "$link\n\n"
        "$footer";

    SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: "Watch $peerName's Introduction on ${AppEnvironment.appName}",
      ),
    );
  }
}
