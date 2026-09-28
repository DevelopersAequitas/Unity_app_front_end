import 'package:equatable/equatable.dart';

class ContactInvitationItemEntity extends Equatable {
  final String id;
  final String contactName;
  final String contactPhone;
  final String? mobileNormalized;
  final String? contactEmail;
  final String? contactPostId;
  final String status;
  final String whatsappStatus;
  final String? whatsappSentAt;
  final String createdAt;
  final String? errorMessage;

  const ContactInvitationItemEntity({
    required this.id,
    required this.contactName,
    required this.contactPhone,
    this.mobileNormalized,
    this.contactEmail,
    this.contactPostId,
    this.status = 'sent',
    this.whatsappStatus = 'pending',
    this.whatsappSentAt,
    required this.createdAt,
    this.errorMessage,
  });

  bool get isCompleted =>
      whatsappStatus.toLowerCase() == 'completed' ||
      status.toLowerCase() == 'completed' ||
      status.toLowerCase() == 'delivered' ||
      status.toLowerCase() == 'sent';

  bool get isFailed =>
      whatsappStatus.toLowerCase() == 'not_completed' ||
      whatsappStatus.toLowerCase() == 'failed' ||
      status.toLowerCase() == 'failed';

  @override
  List<Object?> get props => [
        id,
        contactName,
        contactPhone,
        mobileNormalized,
        contactEmail,
        contactPostId,
        status,
        whatsappStatus,
        whatsappSentAt,
        createdAt,
        errorMessage,
      ];
}

class ContactInvitationResultEntity extends Equatable {
  final int totalSelected;
  final int totalCompleted;
  final int totalFailed;
  final List<ContactInvitationItemEntity> invitations;

  const ContactInvitationResultEntity({
    this.totalSelected = 0,
    this.totalCompleted = 0,
    this.totalFailed = 0,
    this.invitations = const [],
  });

  @override
  List<Object?> get props => [
        totalSelected,
        totalCompleted,
        totalFailed,
        invitations,
      ];
}

class ContactInvitationHistoryEntity extends Equatable {
  final List<ContactInvitationItemEntity> items;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final int totalInvitations;
  final int totalCompleted;
  final int totalNotCompleted;

  const ContactInvitationHistoryEntity({
    this.items = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage = 20,
    this.total = 0,
    this.totalInvitations = 0,
    this.totalCompleted = 0,
    this.totalNotCompleted = 0,
  });

  ContactInvitationHistoryEntity copyWith({
    List<ContactInvitationItemEntity>? items,
    int? currentPage,
    int? lastPage,
    int? perPage,
    int? total,
    int? totalInvitations,
    int? totalCompleted,
    int? totalNotCompleted,
  }) {
    return ContactInvitationHistoryEntity(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      perPage: perPage ?? this.perPage,
      total: total ?? this.total,
      totalInvitations: totalInvitations ?? this.totalInvitations,
      totalCompleted: totalCompleted ?? this.totalCompleted,
      totalNotCompleted: totalNotCompleted ?? this.totalNotCompleted,
    );
  }

  @override
  List<Object?> get props => [
        items,
        currentPage,
        lastPage,
        perPage,
        total,
        totalInvitations,
        totalCompleted,
        totalNotCompleted,
      ];
}

class ContactInvitationStatsEntity extends Equatable {
  final int totalInvitations;
  final int completed;
  final int notCompleted;

  const ContactInvitationStatsEntity({
    this.totalInvitations = 0,
    this.completed = 0,
    this.notCompleted = 0,
  });

  @override
  List<Object?> get props => [totalInvitations, completed, notCompleted];
}
