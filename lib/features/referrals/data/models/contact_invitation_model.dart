import '../../domain/entities/contact_invitation_entity.dart';

class ContactInvitationItemModel extends ContactInvitationItemEntity {
  const ContactInvitationItemModel({
    required super.id,
    required super.contactName,
    required super.contactPhone,
    super.mobileNormalized,
    super.contactEmail,
    super.contactPostId,
    super.status,
    super.whatsappStatus,
    super.whatsappSentAt,
    required super.createdAt,
    super.errorMessage,
  });

  factory ContactInvitationItemModel.fromJson(Map<String, dynamic> json) {
    return ContactInvitationItemModel(
      id: json['id']?.toString() ?? '',
      contactName: json['contact_name']?.toString() ?? 'Contact',
      contactPhone: json['contact_phone']?.toString() ??
          json['phone']?.toString() ??
          '',
      mobileNormalized: json['mobile_normalized']?.toString(),
      contactEmail: json['contact_email']?.toString() ??
          json['email']?.toString(),
      contactPostId: json['contact_post_id']?.toString(),
      status: json['status']?.toString() ?? 'sent',
      whatsappStatus: json['whatsapp_status']?.toString() ??
          json['status']?.toString() ??
          'pending',
      whatsappSentAt: json['whatsapp_sent_at']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
      errorMessage: json['error_message']?.toString(),
    );
  }

  ContactInvitationItemEntity toEntity() => this;
}

class ContactInvitationResultModel extends ContactInvitationResultEntity {
  const ContactInvitationResultModel({
    super.totalSelected,
    super.totalCompleted,
    super.totalFailed,
    super.invitations,
  });

  factory ContactInvitationResultModel.fromJson(Map<String, dynamic> json) {
    final list = json['invitations'] is List ? json['invitations'] as List : [];
    final invitations = list
        .whereType<Map<String, dynamic>>()
        .map((e) => ContactInvitationItemModel.fromJson(e))
        .toList();

    return ContactInvitationResultModel(
      totalSelected: (json['total_selected'] as num?)?.toInt() ?? invitations.length,
      totalCompleted: (json['total_completed'] as num?)?.toInt() ??
          invitations.where((e) => e.isCompleted).length,
      totalFailed: (json['total_failed'] as num?)?.toInt() ??
          invitations.where((e) => e.isFailed).length,
      invitations: invitations,
    );
  }

  ContactInvitationResultEntity toEntity() => this;
}

class ContactInvitationHistoryModel extends ContactInvitationHistoryEntity {
  const ContactInvitationHistoryModel({
    super.items,
    super.currentPage,
    super.lastPage,
    super.perPage,
    super.total,
    super.totalInvitations,
    super.totalCompleted,
    super.totalNotCompleted,
  });

  factory ContactInvitationHistoryModel.fromJson(Map<String, dynamic> json) {
    final itemsList = json['items'] is List ? json['items'] as List : [];
    final items = itemsList
        .whereType<Map<String, dynamic>>()
        .map((e) => ContactInvitationItemModel.fromJson(e))
        .toList();

    final pagination = json['pagination'] is Map<String, dynamic>
        ? json['pagination'] as Map<String, dynamic>
        : <String, dynamic>{};
    final summary = json['summary'] is Map<String, dynamic>
        ? json['summary'] as Map<String, dynamic>
        : <String, dynamic>{};

    return ContactInvitationHistoryModel(
      items: items,
      currentPage: (pagination['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (pagination['last_page'] as num?)?.toInt() ?? 1,
      perPage: (pagination['per_page'] as num?)?.toInt() ?? 20,
      total: (pagination['total'] as num?)?.toInt() ?? items.length,
      totalInvitations: (summary['total_invitations'] as num?)?.toInt() ?? items.length,
      totalCompleted: (summary['total_completed'] as num?)?.toInt() ??
          items.where((e) => e.isCompleted).length,
      totalNotCompleted: (summary['total_not_completed'] as num?)?.toInt() ??
          items.where((e) => !e.isCompleted).length,
    );
  }

  ContactInvitationHistoryEntity toEntity() => this;
}

class ContactInvitationStatsModel extends ContactInvitationStatsEntity {
  const ContactInvitationStatsModel({
    super.totalInvitations,
    super.completed,
    super.notCompleted,
  });

  factory ContactInvitationStatsModel.fromJson(Map<String, dynamic> json) {
    return ContactInvitationStatsModel(
      totalInvitations: (json['total_invitations'] as num?)?.toInt() ?? 0,
      completed: (json['completed'] as num?)?.toInt() ?? 0,
      notCompleted: (json['not_completed'] as num?)?.toInt() ?? 0,
    );
  }

  ContactInvitationStatsEntity toEntity() => this;
}
