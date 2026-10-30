import 'package:equatable/equatable.dart';

class DeactivatedPostMediaEntity extends Equatable {
  final String id;
  final String url;
  final String type;

  const DeactivatedPostMediaEntity({
    required this.id,
    required this.url,
    required this.type,
  });

  @override
  List<Object?> get props => [id, url, type];
}

class DeactivatedPostPeerEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? company;
  final String? city;
  final String? avatar;
  final String? circle;

  const DeactivatedPostPeerEntity({
    required this.id,
    required this.name,
    required this.email,
    this.company,
    this.city,
    this.avatar,
    this.circle,
  });

  @override
  List<Object?> get props => [id, name, email, company, city, avatar, circle];
}

class DeactivatedPostEntity extends Equatable {
  final String id;
  final String userId;
  final DeactivatedPostPeerEntity? peer;
  final String title;
  final String contentText;
  final List<DeactivatedPostMediaEntity> media;
  final String? mediaUrl;
  final String visibility;
  final String moderationStatus;
  final bool active;
  final bool isActive;
  final String status;
  final String reason;
  final String deactivationRemarks;
  final int coinsReversed;
  final int impactReversed;
  final String decreaseSummary;
  final DateTime? deactivatedAt;
  final String deactivatedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const DeactivatedPostEntity({
    required this.id,
    required this.userId,
    this.peer,
    this.title = '',
    this.contentText = '',
    this.media = const [],
    this.mediaUrl,
    this.visibility = 'public',
    this.moderationStatus = 'approved',
    this.active = false,
    this.isActive = false,
    this.status = 'inactive',
    this.reason = '',
    this.deactivationRemarks = '',
    this.coinsReversed = 0,
    this.impactReversed = 0,
    this.decreaseSummary = '',
    this.deactivatedAt,
    this.deactivatedBy = '',
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        peer,
        title,
        contentText,
        media,
        mediaUrl,
        visibility,
        moderationStatus,
        active,
        isActive,
        status,
        reason,
        deactivationRemarks,
        coinsReversed,
        impactReversed,
        decreaseSummary,
        deactivatedAt,
        deactivatedBy,
        createdAt,
        updatedAt,
      ];
}

class DeactivatedPostsPaginationEntity extends Equatable {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const DeactivatedPostsPaginationEntity({
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage = 15,
    this.total = 0,
  });

  bool get hasMore => currentPage < lastPage;

  @override
  List<Object?> get props => [currentPage, lastPage, perPage, total];
}

