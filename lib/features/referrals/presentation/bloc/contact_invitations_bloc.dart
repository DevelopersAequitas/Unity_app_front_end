import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../domain/usecases/get_contact_invitation_history_usecase.dart';
import '../../domain/usecases/get_contact_invitation_stats_usecase.dart';
import '../../domain/usecases/send_contact_invitations_usecase.dart';
import 'contact_invitations_event.dart';
import 'contact_invitations_state.dart';

class ContactInvitationsBloc
    extends Bloc<ContactInvitationsEvent, ContactInvitationsState> {
  final SendContactInvitationsUseCase sendContactInvitationsUseCase;
  final GetContactInvitationHistoryUseCase getContactInvitationHistoryUseCase;
  final GetContactInvitationStatsUseCase getContactInvitationStatsUseCase;

  ContactInvitationsBloc({
    required this.sendContactInvitationsUseCase,
    required this.getContactInvitationHistoryUseCase,
    required this.getContactInvitationStatsUseCase,
  }) : super(const ContactInvitationsState()) {
    on<LoadDeviceContactsEvent>(_onLoadDeviceContacts);
    on<SearchContactsEvent>(_onSearchContacts);
    on<ToggleContactSelectionEvent>(_onToggleContactSelection);
    on<SelectAllContactsEvent>(_onSelectAllContacts);
    on<SendContactInvitationsEvent>(_onSendContactInvitations);
    on<LoadContactInvitationHistoryEvent>(_onLoadContactInvitationHistory);
    on<LoadMoreContactInvitationHistoryEvent>(_onLoadMoreContactInvitationHistory);
    on<LoadContactInvitationStatsEvent>(_onLoadContactInvitationStats);
  }

  Future<void> _onLoadDeviceContacts(
    LoadDeviceContactsEvent event,
    Emitter<ContactInvitationsState> emit,
  ) async {
    emit(state.copyWith(
      isLoadingContacts: true,
      isPermissionDenied: false,
    ));

    try {
      final status = await Permission.contacts.request();
      if (!status.isGranted) {
        emit(state.copyWith(
          isLoadingContacts: false,
          isPermissionDenied: true,
        ));
        return;
      }

      final rawList = await FlutterContacts.getAll(
        properties: {
          ContactProperty.name,
          ContactProperty.phone,
          ContactProperty.email,
        },
      );

      final List<DeviceContactItem> items = [];
      final Set<String> seenNumbers = {};

      for (final contact in rawList) {
        if (contact.phones.isEmpty) continue;
        final name = contact.displayName?.trim() ?? '';
        if (name.isEmpty) continue;

        for (final phone in contact.phones) {
          final normalized = phone.number.replaceAll(RegExp(r'\s+'), '');
          if (normalized.isEmpty || seenNumbers.contains(normalized)) continue;
          seenNumbers.add(normalized);

          final email = contact.emails.isNotEmpty
              ? contact.emails.first.address.trim()
              : null;

          items.add(DeviceContactItem(
            id: '${contact.id}_$normalized',
            displayName: name,
            phoneNumber: phone.number.trim(),
            email: (email != null && email.isNotEmpty) ? email : null,
          ));
        }
      }

      // Sort alphabetically by display name
      items.sort((a, b) =>
          a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()));

      emit(state.copyWith(
        isLoadingContacts: false,
        isPermissionDenied: false,
        allContacts: items,
        filteredContacts: items,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingContacts: false,
      ));
    }
  }

  void _onSearchContacts(
    SearchContactsEvent event,
    Emitter<ContactInvitationsState> emit,
  ) {
    final query = event.query.trim().toLowerCase();
    if (query.isEmpty) {
      emit(state.copyWith(
        contactSearchQuery: '',
        filteredContacts: state.allContacts,
      ));
      return;
    }

    final filtered = state.allContacts.where((c) {
      final nameMatch = c.displayName.toLowerCase().contains(query);
      final phoneMatch = c.phoneNumber.replaceAll(RegExp(r'\s+'), '').contains(query);
      final emailMatch = c.email?.toLowerCase().contains(query) ?? false;
      return nameMatch || phoneMatch || emailMatch;
    }).toList();

    emit(state.copyWith(
      contactSearchQuery: event.query,
      filteredContacts: filtered,
    ));
  }

  void _onToggleContactSelection(
    ToggleContactSelectionEvent event,
    Emitter<ContactInvitationsState> emit,
  ) {
    final updated = Set<String>.from(state.selectedContactIds);
    if (updated.contains(event.contactId)) {
      updated.remove(event.contactId);
    } else {
      updated.add(event.contactId);
    }
    emit(state.copyWith(selectedContactIds: updated));
  }

  void _onSelectAllContacts(
    SelectAllContactsEvent event,
    Emitter<ContactInvitationsState> emit,
  ) {
    final updated = Set<String>.from(state.selectedContactIds);
    if (event.selectAll) {
      for (final contact in state.filteredContacts) {
        updated.add(contact.id);
      }
    } else {
      for (final contact in state.filteredContacts) {
        updated.remove(contact.id);
      }
    }
    emit(state.copyWith(selectedContactIds: updated));
  }

  Future<void> _onSendContactInvitations(
    SendContactInvitationsEvent event,
    Emitter<ContactInvitationsState> emit,
  ) async {
    final selected = state.selectedContacts;
    if (selected.isEmpty) return;

    emit(state.copyWith(
      sendStatus: ContactSendStatus.loading,
      sendErrorMessage: null,
    ));

    try {
      final contactsData = selected.map((c) => c.toApiMap()).toList();
      final result = await sendContactInvitationsUseCase(
        userId: event.userId,
        invitationMessage: event.invitationMessage,
        contacts: contactsData,
        contactPostIds: event.contactPostIds,
      );

      emit(state.copyWith(
        sendStatus: ContactSendStatus.success,
        sendResult: result,
        selectedContactIds: {}, // Clear selection on success
      ));
    } catch (e) {
      emit(state.copyWith(
        sendStatus: ContactSendStatus.failure,
        sendErrorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> _onLoadContactInvitationHistory(
    LoadContactInvitationHistoryEvent event,
    Emitter<ContactInvitationsState> emit,
  ) async {
    emit(state.copyWith(
      historyStatus: event.isRefresh
          ? state.historyStatus
          : ContactHistoryStatus.loading,
      historyFilterStatus: event.status,
      historySearchQuery: event.search ?? '',
      historyErrorMessage: null,
    ));

    try {
      final history = await getContactInvitationHistoryUseCase(
        userId: event.userId,
        status: event.status,
        search: event.search,
        page: 1,
        perPage: 20,
      );

      emit(state.copyWith(
        historyStatus: ContactHistoryStatus.success,
        history: history,
        hasMoreHistory: history.currentPage < history.lastPage,
      ));
    } catch (e) {
      emit(state.copyWith(
        historyStatus: ContactHistoryStatus.failure,
        historyErrorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> _onLoadMoreContactInvitationHistory(
    LoadMoreContactInvitationHistoryEvent event,
    Emitter<ContactInvitationsState> emit,
  ) async {
    final currentHistory = state.history;
    if (currentHistory == null ||
        state.isLoadingMoreHistory ||
        !state.hasMoreHistory) {
      return;
    }

    emit(state.copyWith(isLoadingMoreHistory: true));

    try {
      final nextPage = currentHistory.currentPage + 1;
      final nextHistory = await getContactInvitationHistoryUseCase(
        userId: event.userId,
        status: state.historyFilterStatus,
        search: state.historySearchQuery,
        page: nextPage,
        perPage: 20,
      );

      final combinedItems = [
        ...currentHistory.items,
        ...nextHistory.items,
      ];

      final updatedHistory = currentHistory.copyWith(
        items: combinedItems,
        currentPage: nextHistory.currentPage,
        lastPage: nextHistory.lastPage,
        total: nextHistory.total,
        totalInvitations: nextHistory.totalInvitations,
        totalCompleted: nextHistory.totalCompleted,
        totalNotCompleted: nextHistory.totalNotCompleted,
      );

      emit(state.copyWith(
        isLoadingMoreHistory: false,
        history: updatedHistory,
        hasMoreHistory: nextHistory.currentPage < nextHistory.lastPage,
      ));
    } catch (e) {
      emit(state.copyWith(isLoadingMoreHistory: false));
    }
  }

  Future<void> _onLoadContactInvitationStats(
    LoadContactInvitationStatsEvent event,
    Emitter<ContactInvitationsState> emit,
  ) async {
    emit(state.copyWith(isLoadingStats: true));

    try {
      final stats = await getContactInvitationStatsUseCase(
        userId: event.userId,
      );
      emit(state.copyWith(
        isLoadingStats: false,
        stats: stats,
      ));
    } catch (e) {
      emit(state.copyWith(isLoadingStats: false));
    }
  }
}
