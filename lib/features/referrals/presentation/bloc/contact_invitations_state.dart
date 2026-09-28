import 'package:equatable/equatable.dart';
import '../../domain/entities/contact_invitation_entity.dart';

enum ContactSendStatus { initial, loading, success, failure }
enum ContactHistoryStatus { initial, loading, success, failure }

class DeviceContactItem extends Equatable {
  final String id;
  final String displayName;
  final String phoneNumber;
  final String? email;

  const DeviceContactItem({
    required this.id,
    required this.displayName,
    required this.phoneNumber,
    this.email,
  });

  Map<String, dynamic> toApiMap() {
    return {
      'contact_name': displayName,
      'phone': phoneNumber,
      'email': email,
    };
  }

  @override
  List<Object?> get props => [id, displayName, phoneNumber, email];
}

class ContactInvitationsState extends Equatable {
  // Device Contacts Picker
  final bool isLoadingContacts;
  final bool isPermissionDenied;
  final List<DeviceContactItem> allContacts;
  final List<DeviceContactItem> filteredContacts;
  final Set<String> selectedContactIds;
  final String contactSearchQuery;

  // Sending Flow
  final ContactSendStatus sendStatus;
  final ContactInvitationResultEntity? sendResult;
  final String? sendErrorMessage;

  // History & Stats Flow
  final ContactHistoryStatus historyStatus;
  final ContactInvitationHistoryEntity? history;
  final String historyFilterStatus;
  final String historySearchQuery;
  final bool isLoadingMoreHistory;
  final bool hasMoreHistory;
  final String? historyErrorMessage;

  // Stats
  final ContactInvitationStatsEntity? stats;
  final bool isLoadingStats;

  const ContactInvitationsState({
    this.isLoadingContacts = false,
    this.isPermissionDenied = false,
    this.allContacts = const [],
    this.filteredContacts = const [],
    this.selectedContactIds = const {},
    this.contactSearchQuery = '',
    this.sendStatus = ContactSendStatus.initial,
    this.sendResult,
    this.sendErrorMessage,
    this.historyStatus = ContactHistoryStatus.initial,
    this.history,
    this.historyFilterStatus = 'all',
    this.historySearchQuery = '',
    this.isLoadingMoreHistory = false,
    this.hasMoreHistory = true,
    this.historyErrorMessage,
    this.stats,
    this.isLoadingStats = false,
  });

  bool get isAllSelected =>
      filteredContacts.isNotEmpty &&
      filteredContacts.every((c) => selectedContactIds.contains(c.id));

  List<DeviceContactItem> get selectedContacts =>
      allContacts.where((c) => selectedContactIds.contains(c.id)).toList();

  ContactInvitationsState copyWith({
    bool? isLoadingContacts,
    bool? isPermissionDenied,
    List<DeviceContactItem>? allContacts,
    List<DeviceContactItem>? filteredContacts,
    Set<String>? selectedContactIds,
    String? contactSearchQuery,
    ContactSendStatus? sendStatus,
    ContactInvitationResultEntity? sendResult,
    String? sendErrorMessage,
    ContactHistoryStatus? historyStatus,
    ContactInvitationHistoryEntity? history,
    String? historyFilterStatus,
    String? historySearchQuery,
    bool? isLoadingMoreHistory,
    bool? hasMoreHistory,
    String? historyErrorMessage,
    ContactInvitationStatsEntity? stats,
    bool? isLoadingStats,
  }) {
    return ContactInvitationsState(
      isLoadingContacts: isLoadingContacts ?? this.isLoadingContacts,
      isPermissionDenied: isPermissionDenied ?? this.isPermissionDenied,
      allContacts: allContacts ?? this.allContacts,
      filteredContacts: filteredContacts ?? this.filteredContacts,
      selectedContactIds: selectedContactIds ?? this.selectedContactIds,
      contactSearchQuery: contactSearchQuery ?? this.contactSearchQuery,
      sendStatus: sendStatus ?? this.sendStatus,
      sendResult: sendResult ?? this.sendResult,
      sendErrorMessage: sendErrorMessage ?? this.sendErrorMessage,
      historyStatus: historyStatus ?? this.historyStatus,
      history: history ?? this.history,
      historyFilterStatus: historyFilterStatus ?? this.historyFilterStatus,
      historySearchQuery: historySearchQuery ?? this.historySearchQuery,
      isLoadingMoreHistory: isLoadingMoreHistory ?? this.isLoadingMoreHistory,
      hasMoreHistory: hasMoreHistory ?? this.hasMoreHistory,
      historyErrorMessage: historyErrorMessage ?? this.historyErrorMessage,
      stats: stats ?? this.stats,
      isLoadingStats: isLoadingStats ?? this.isLoadingStats,
    );
  }

  @override
  List<Object?> get props => [
        isLoadingContacts,
        isPermissionDenied,
        allContacts,
        filteredContacts,
        selectedContactIds,
        contactSearchQuery,
        sendStatus,
        sendResult,
        sendErrorMessage,
        historyStatus,
        history,
        historyFilterStatus,
        historySearchQuery,
        isLoadingMoreHistory,
        hasMoreHistory,
        historyErrorMessage,
        stats,
        isLoadingStats,
      ];
}
