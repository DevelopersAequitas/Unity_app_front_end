import '../../../../core/utils/app_date_formatter.dart';
import '../../domain/entities/deactivated_post_entity.dart';

class DeactivatedPostMediaModel extends DeactivatedPostMediaEntity {
  const DeactivatedPostMediaModel({
    required super.id,
    required super.url,
    required super.type,
  });

  factory DeactivatedPostMediaModel.fromJson(Map<String, dynamic> json) {
    return DeactivatedPostMediaModel(
      id: (json['id'] ?? '').toString(),
      url: (json['url'] ?? json['file_url'] ?? json['media_url'] ?? '').toString(),
      type: (json['type'] ?? json['mime_type'] ?? 'image').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'url': url,
      'type': type,
    };
  }
}

class DeactivatedPostPeerModel extends DeactivatedPostPeerEntity {
  const DeactivatedPostPeerModel({
    required super.id,
    required super.name,
    required super.email,
    super.company,
    super.city,
    super.avatar,
    super.circle,
  });

  factory DeactivatedPostPeerModel.fromJson(Map<String, dynamic> json) {
    return DeactivatedPostPeerModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? json['display_name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      company: json['company'] as String?,
      city: json['city'] as String?,
      avatar: json['avatar'] as String?,
      circle: json['circle'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'company': company,
      'city': city,
      'avatar': avatar,
      'circle': circle,
    };
  }
}

class DeactivatedPostModel extends DeactivatedPostEntity {
  const DeactivatedPostModel({
    required super.id,
    required super.userId,
    super.peer,
    super.title,
    super.contentText,
    super.media,
    super.mediaUrl,
    super.visibility,
    super.moderationStatus,
    super.active,
    super.isActive,
    super.status,
    super.reason,
    super.deactivationRemarks,
    super.coinsReversed,
    super.impactReversed,
    super.decreaseSummary,
    super.deactivatedAt,
    super.deactivatedBy,
    super.createdAt,
    super.updatedAt,
  });

  static int _parseInt(dynamic val) {
    if (val == null) return 0;
    if (val is num) return val.toInt();
    return int.tryParse(val.toString()) ?? 0;
  }

  static bool _parseBool(dynamic val) {
    if (val == null) return false;
    if (val is bool) return val;
    if (val is num) return val == 1;
    final str = val.toString().toLowerCase().trim();
    return str == 'true' || str == '1';
  }

  static DateTime? _parseDate(dynamic val) {
    if (val == null) return null;
    try {
      return AppDateFormatter.parseUtc(val) ?? DateTime.tryParse(val.toString());
    } catch (_) {
      return DateTime.tryParse(val.toString());
    }
  }

  factory DeactivatedPostModel.fromJson(Map<String, dynamic> json) {
    List<DeactivatedPostMediaModel> mediaList = [];
    if (json['media'] is List) {
      for (final m in json['media'] as List) {
        if (m is Map<String, dynamic>) {
          mediaList.add(DeactivatedPostMediaModel.fromJson(m));
        }
      }
    }

    DeactivatedPostPeerModel? peerModel;
    if (json['peer'] is Map<String, dynamic>) {
      peerModel = DeactivatedPostPeerModel.fromJson(json['peer'] as Map<String, dynamic>);
    }

    return DeactivatedPostModel(
      id: (json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? '').toString(),
      peer: peerModel,
      title: (json['title'] ?? '').toString(),
      contentText: (json['content_text'] ?? json['content'] ?? '').toString(),
      media: mediaList,
      mediaUrl: json['media_url'] as String?,
      visibility: (json['visibility'] ?? 'public').toString(),
      moderationStatus: (json['moderation_status'] ?? '').toString(),
      active: _parseBool(json['active']),
      isActive: _parseBool(json['is_active']),
      status: (json['status'] ?? 'inactive').toString(),
      reason: (json['reason'] ?? '').toString(),
      deactivationRemarks: (json['deactivation_remarks'] ?? json['remarks'] ?? '').toString(),
      coinsReversed: _parseInt(json['coins_reversed']),
      impactReversed: _parseInt(json['impact_reversed']),
      decreaseSummary: (json['decrease_summary'] ?? '').toString(),
      deactivatedAt: _parseDate(json['deactivated_at']),
      deactivatedBy: (json['deactivated_by'] ?? '').toString(),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
    );
  }
}

class DeactivatedPostsPaginationModel extends DeactivatedPostsPaginationEntity {
  const DeactivatedPostsPaginationModel({
    super.currentPage,
    super.lastPage,
    super.perPage,
    super.total,
  });

  factory DeactivatedPostsPaginationModel.fromJson(Map<String, dynamic> json) {
    return DeactivatedPostsPaginationModel(
      currentPage: (json['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (json['last_page'] as num?)?.toInt() ?? 1,
      perPage: (json['per_page'] as num?)?.toInt() ?? 15,
      total: (json['total'] as num?)?.toInt() ?? 0,
    );
  }
}

class DeactivatedPostsResponseModel {
  final bool success;
  final String message;
  final List<DeactivatedPostModel> items;
  final DeactivatedPostsPaginationModel pagination;

  const DeactivatedPostsResponseModel({
    this.success = true,
    this.message = '',
    this.items = const [],
    this.pagination = const DeactivatedPostsPaginationModel(),
  });

  factory DeactivatedPostsResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic> ? json['data'] as Map<String, dynamic> : json;

    final rawItems = data['items'] ?? data['data'];
    List<DeactivatedPostModel> postItems = [];
    if (rawItems is List) {
      for (final it in rawItems) {
        if (it is Map<String, dynamic>) {
          postItems.add(DeactivatedPostModel.fromJson(it));
        }
      }
    }

    DeactivatedPostsPaginationModel pag = const DeactivatedPostsPaginationModel();
    if (data['pagination'] is Map<String, dynamic>) {
      pag = DeactivatedPostsPaginationModel.fromJson(data['pagination'] as Map<String, dynamic>);
    } else if (json['pagination'] is Map<String, dynamic>) {
      pag = DeactivatedPostsPaginationModel.fromJson(json['pagination'] as Map<String, dynamic>);
    }

    return DeactivatedPostsResponseModel(
      success: json['success'] == true,
      message: (json['message'] ?? '').toString(),
      items: postItems,
      pagination: pag,
    );
  }
}

