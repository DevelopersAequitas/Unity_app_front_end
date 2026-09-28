import 'package:equatable/equatable.dart';

abstract class ContactInvitationsEvent extends Equatable {
  const ContactInvitationsEvent();

  @override
  List<Object?> get props => [];
}

class LoadDeviceContactsEvent extends ContactInvitationsEvent {
  const LoadDeviceContactsEvent();
}

class SearchContactsEvent extends ContactInvitationsEvent {
  final String query;

  const SearchContactsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class ToggleContactSelectionEvent extends ContactInvitationsEvent {
  final String contactId;

  const ToggleContactSelectionEvent(this.contactId);

  @override
  List<Object?> get props => [contactId];
}

class SelectAllContactsEvent extends ContactInvitationsEvent {
  final bool selectAll;

  const SelectAllContactsEvent(this.selectAll);

  @override
  List<Object?> get props => [selectAll];
}

class SendContactInvitationsEvent extends ContactInvitationsEvent {
  final String? userId;
  final String invitationMessage;
  final List<dynamic>? contactPostIds;

  const SendContactInvitationsEvent({
    this.userId,
    required this.invitationMessage,
    this.contactPostIds,
  });

  @override
  List<Object?> get props => [userId, invitationMessage, contactPostIds];
}

class LoadContactInvitationHistoryEvent extends ContactInvitationsEvent {
  final String? userId;
  final String status;
  final String? search;
  final bool isRefresh;

  const LoadContactInvitationHistoryEvent({
    this.userId,
    this.status = 'all',
    this.search,
    this.isRefresh = false,
  });

  @override
  List<Object?> get props => [userId, status, search, isRefresh];
}

class LoadMoreContactInvitationHistoryEvent extends ContactInvitationsEvent {
  final String? userId;

  const LoadMoreContactInvitationHistoryEvent({this.userId});

  @override
  List<Object?> get props => [userId];
}

class LoadContactInvitationStatsEvent extends ContactInvitationsEvent {
  final String userId;

  const LoadContactInvitationStatsEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}
