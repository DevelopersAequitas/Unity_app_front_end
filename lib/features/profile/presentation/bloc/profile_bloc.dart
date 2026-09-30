import 'dart:async';
import 'dart:math' as math;
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/events/peers_event_bus.dart';
import '../../../../core/utils/invite_share_helper.dart';
import '../../domain/usecases/get_profile_usecase.dart';
import '../utils/profile_completeness_calculator.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetProfileUseCase getProfileUseCase;
  StreamSubscription<PeerBusEvent>? _busSubscription;

  ProfileBloc({required this.getProfileUseCase}) : super(const ProfileState()) {
    on<ProfileFetchRequested>(_onFetchRequested);
    on<ProfileRefreshRequested>(_onRefreshRequested);
    on<ProfileLocallyUpdated>(_onLocallyUpdated);

    _busSubscription = PeersEventBus.instance.stream.listen((event) {
      if (event is PeerBookmarkToggledEvent) {
        if (state.profile != null) {
          final current = state.profile!;
          final nextCount = event.isBookmarked
              ? current.bookmarkCount + 1
              : math.max(0, current.bookmarkCount - 1);
          add(ProfileLocallyUpdated(current.copyWith(bookmarkCount: nextCount)));
        }
      } else if (event is PeerBookmarkCountSyncedEvent) {
        if (state.profile != null && state.profile!.bookmarkCount != event.totalCount) {
          add(ProfileLocallyUpdated(state.profile!.copyWith(bookmarkCount: event.totalCount)));
        }
      } else if (event is PeerBlockedEvent) {
        add(const ProfileRefreshRequested());
      } else if (event is PeerConnectionAcceptedEvent) {
        if (state.profile != null) {
          final current = state.profile!;
          add(ProfileLocallyUpdated(current.copyWith(connectionCount: current.connectionCount + 1)));
        }
      }
    });
  }

  @override
  Future<void> close() {
    _busSubscription?.cancel();
    return super.close();
  }

  Future<void> _onFetchRequested(
    ProfileFetchRequested event,
    Emitter<ProfileState> emit,
  ) async {
    if (state.profile == null) {
      emit(state.copyWith(status: ProfileStatus.loading));
    }
    try {
      final profile = await getProfileUseCase(forceRefresh: event.forceRefresh);
      if (profile.referralCode != null && profile.referralCode!.isNotEmpty) {
        InviteShareHelper.setCachedReferralCode(profile.referralCode);
      }
      final completeness = ProfileCompletenessCalculator.calculate(profile);
      emit(state.copyWith(
        status: ProfileStatus.success,
        profile: profile,
        completeness: completeness,
        errorMessage: null,
      ));
    } catch (e) {
      if (state.profile != null) {
        emit(state.copyWith(errorMessage: e.toString()));
      } else {
        emit(state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: e.toString(),
        ));
      }
    }
  }

  Future<void> _onRefreshRequested(
    ProfileRefreshRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(isRefreshing: true));
    try {
      final profile = await getProfileUseCase(forceRefresh: true);
      if (profile.referralCode != null && profile.referralCode!.isNotEmpty) {
        InviteShareHelper.setCachedReferralCode(profile.referralCode);
      }
      final completeness = ProfileCompletenessCalculator.calculate(profile);
      emit(state.copyWith(
        status: ProfileStatus.success,
        profile: profile,
        completeness: completeness,
        isRefreshing: false,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        isRefreshing: false,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onLocallyUpdated(
    ProfileLocallyUpdated event,
    Emitter<ProfileState> emit,
  ) {
    if (event.updatedProfile.referralCode != null && event.updatedProfile.referralCode!.isNotEmpty) {
      InviteShareHelper.setCachedReferralCode(event.updatedProfile.referralCode);
    }
    final completeness = ProfileCompletenessCalculator.calculate(event.updatedProfile);
    emit(state.copyWith(
      status: ProfileStatus.success,
      profile: event.updatedProfile,
      completeness: completeness,
      errorMessage: null,
    ));
    getProfileUseCase.saveLocally(event.updatedProfile);
  }
}
