import 'package:equatable/equatable.dart';
import '../../../peers/domain/entities/peer_entity.dart';

class AskLeaderboardItemModel extends Equatable {
  final String userId;
  final String displayName;
  final String? firstName;
  final String? lastName;
  final String? avatarUrl;
  final int count;
  final String giverBadge;
  final int rank;
  final String? companyName;
  final String? city;
  final String? designation;
  final String? category;
  final bool isVerified;
  final bool isBookmarked;
  final bool isFollowing;
  final bool isPro;
  final String connectionStatus;
  final String flowCode;

  const AskLeaderboardItemModel({
    required this.userId,
    required this.displayName,
    this.firstName,
    this.lastName,
    this.avatarUrl,
    required this.count,
    required this.giverBadge,
    required this.rank,
    this.companyName,
    this.city,
    this.designation,
    this.category,
    this.isVerified = false,
    this.isBookmarked = false,
    this.isFollowing = false,
    this.isPro = false,
    this.connectionStatus = 'none',
    this.flowCode = 'help',
  });

  factory AskLeaderboardItemModel.fromJson(
    Map<String, dynamic> json, {
    String flowCode = 'help',
  }) {
    final user = json['user'] is Map ? json['user'] as Map<String, dynamic> : null;
    final id = json['user_id']?.toString() ??
        user?['id']?.toString() ??
        json['id']?.toString() ??
        '';
    final name = json['display_name']?.toString() ??
        user?['display_name']?.toString() ??
        json['name']?.toString() ??
        'Peer';
    final firstName = json['first_name']?.toString() ?? user?['first_name']?.toString();
    final lastName = json['last_name']?.toString() ?? user?['last_name']?.toString();
    final avatar = json['avatar_url']?.toString() ??
        user?['avatar_url']?.toString() ??
        user?['profile_photo_url']?.toString() ??
        json['avatar']?.toString();
    final badge = json['giver_badge']?.toString() ??
        json['badge']?.toString() ??
        json['badge_text']?.toString() ??
        'Active Contributor';
    final rankVal = int.tryParse(json['rank']?.toString() ?? '') ?? 1;

    final countVal = int.tryParse(json['help_rendered_count']?.toString() ?? '') ??
        int.tryParse(json['collaborations_count']?.toString() ?? '') ??
        int.tryParse(json['referrals_count']?.toString() ?? '') ??
        int.tryParse(json['count']?.toString() ?? '') ??
        int.tryParse(json['score']?.toString() ?? '') ??
        0;

    final company = json['company_name']?.toString() ??
        user?['company_name']?.toString() ??
        json['company']?.toString();
    final cityVal = json['city']?.toString() ??
        user?['city']?.toString() ??
        user?['location']?.toString();
    final designation = json['designation']?.toString() ??
        user?['designation']?.toString();
    final category = json['category']?.toString() ??
        user?['category']?.toString() ??
        user?['level4_category']?.toString();
    final isVerified = (json['is_verified'] ?? user?['is_verified']) == true;
    final isPro = (json['is_pro'] ?? user?['is_pro']) == true;
    final isBookmarked = (json['is_bookmarked'] ??
            json['is_bookmark'] ??
            user?['is_bookmarked'] ??
            user?['is_bookmark']) ==
        true;
    final isFollowing = (json['is_following'] ?? user?['is_following']) == true;
    final connectionStatus = (json['connection_status'] ?? user?['connection_status'])?.toString() ?? 'none';

    return AskLeaderboardItemModel(
      userId: id,
      displayName: name,
      firstName: firstName,
      lastName: lastName,
      avatarUrl: avatar,
      count: countVal,
      giverBadge: badge,
      rank: rankVal,
      companyName: company,
      city: cityVal,
      designation: designation,
      category: category,
      isVerified: isVerified,
      isBookmarked: isBookmarked,
      isFollowing: isFollowing,
      isPro: isPro,
      connectionStatus: connectionStatus,
      flowCode: flowCode,
    );
  }

  PeerEntity toPeerEntity() {
    return PeerEntity(
      id: userId,
      displayName: displayName,
      firstName: firstName,
      lastName: lastName,
      profilePhotoUrl: avatarUrl != null && avatarUrl!.isNotEmpty ? avatarUrl : null,
      companyName: companyName != null && companyName!.isNotEmpty ? companyName : null,
      city: city != null && city!.isNotEmpty ? city : null,
      designation: designation != null && designation!.isNotEmpty ? designation : null,
      category: category != null && category!.isNotEmpty ? category : null,
      isVerified: isVerified,
      isBookmarked: isBookmarked,
      isFollowing: isFollowing,
      isPro: isPro,
      connectionStatus: connectionStatus,
    );
  }

  String get metricLabel {
    final c = flowCode.toLowerCase();
    if (c == 'collaboration') {
      return '$count ${count == 1 ? 'Collaboration' : 'Collaborations'}';
    } else if (c == 'referral') {
      return '$count ${count == 1 ? 'Introduction' : 'Introductions'}';
    } else if (c == 'help') {
      return '$count Help Rendered';
    } else {
      return '$count ${count == 1 ? 'Ask' : 'Asks'}';
    }
  }

  @override
  List<Object?> get props => [
        userId,
        displayName,
        firstName,
        lastName,
        avatarUrl,
        count,
        giverBadge,
        rank,
        companyName,
        city,
        designation,
        category,
        isVerified,
        isBookmarked,
        isFollowing,
        isPro,
        connectionStatus,
        flowCode,
      ];
}
