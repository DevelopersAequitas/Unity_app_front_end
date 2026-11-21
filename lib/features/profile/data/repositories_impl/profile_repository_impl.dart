import 'dart:io';
import '../../../home/data/models/timeline_item_model.dart';
import '../../../home/domain/entities/timeline_item_entity.dart';
import '../../domain/entities/follower_entity.dart';
import '../../domain/entities/profile_entity.dart';
import '../../domain/entities/profile_views_result_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_local_datasource.dart';
import '../datasources/profile_remote_datasource.dart';
import '../models/profile_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;
  final ProfileLocalDataSource localDataSource;

  ProfileRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<ProfileEntity> getProfile({bool forceRefresh = false}) async {
    ProfileModel? cached;
    if (!forceRefresh) {
      cached = await localDataSource.getCachedProfile();
      if (cached != null) {
        _refreshInBackground(cachedBookmarkCount: cached.bookmarkCount);
        return cached;
      }
    }

    try {
      final remoteProfile = await remoteDataSource.getProfile();
      ProfileModel finalProfile = remoteProfile;
      if (finalProfile.bookmarkCount == 0) {
        cached ??= await localDataSource.getCachedProfile();
        if (cached != null && cached.bookmarkCount > 0) {
          finalProfile = ProfileModel.fromEntity(
            finalProfile.copyWith(bookmarkCount: cached.bookmarkCount),
          );
        }
      }
      await localDataSource.cacheProfile(finalProfile);
      return finalProfile;
    } catch (_) {
      if (cached != null) return cached;
      rethrow;
    }
  }

  void _refreshInBackground({int? cachedBookmarkCount}) async {
    try {
      final remoteProfile = await remoteDataSource.getProfile();
      ProfileModel finalProfile = remoteProfile;
      if (finalProfile.bookmarkCount == 0 &&
          cachedBookmarkCount != null &&
          cachedBookmarkCount > 0) {
        finalProfile = ProfileModel.fromEntity(
          finalProfile.copyWith(bookmarkCount: cachedBookmarkCount),
        );
      }
      await localDataSource.cacheProfile(finalProfile);
    } catch (_) {}
  }

  @override
  Future<void> saveProfileLocally(ProfileEntity profile) async {
    try {
      final model = ProfileModel.fromEntity(profile);
      await localDataSource.cacheProfile(model);
    } catch (_) {}
  }

  @override
  Future<ProfileEntity> updateProfile(Map<String, dynamic> data) async {
    final updated = await remoteDataSource.updateProfile(data);
    await localDataSource.cacheProfile(updated);
    return updated;
  }

  @override
  Future<String> requestEmailChangeOtp(String newEmail) {
    return remoteDataSource.requestEmailChangeOtp(newEmail);
  }

  @override
  Future<ProfileEntity> verifyEmailChangeOtp({
    required String newEmail,
    required String otp,
  }) async {
    final updated = await remoteDataSource.verifyEmailChangeOtp(
      newEmail: newEmail,
      otp: otp,
    );
    await localDataSource.cacheProfile(updated);
    return updated;
  }

  @override
  Future<String> requestPhoneChangeOtp({
    required String newPhone,
    required String countryCode,
  }) {
    return remoteDataSource.requestPhoneChangeOtp(
      newPhone: newPhone,
      countryCode: countryCode,
    );
  }

  @override
  Future<ProfileEntity> verifyPhoneChangeOtp({
    required String newPhone,
    required String countryCode,
    required String otp,
  }) async {
    final updated = await remoteDataSource.verifyPhoneChangeOtp(
      newPhone: newPhone,
      countryCode: countryCode,
      otp: otp,
    );
    await localDataSource.cacheProfile(updated);
    return updated;
  }

  @override
  Future<List<TimelineItemEntity>> getUserPosts({int page = 1}) async {
    try {
      final raw = await remoteDataSource.getUserPostsRaw(page: page);
      if (page == 1 && raw.isNotEmpty) {
        await localDataSource.cacheUserPosts(raw);
      }
      return raw.map((json) => TimelineItemModel.fromJson(json).toEntity()).toList();
    } catch (e) {
      if (page == 1) {
        final cached = await localDataSource.getCachedUserPosts();
        if (cached.isNotEmpty) {
          return cached;
        }
      }
      rethrow;
    }
  }

  @override
  Future<List<TimelineItemEntity>> getSavedPosts({int page = 1}) async {
    try {
      final raw = await remoteDataSource.getSavedPostsRaw(page: page);
      if (page == 1 && raw.isNotEmpty) {
        await localDataSource.cacheSavedPosts(raw);
      }
      return raw.map((json) {
        final map = Map<String, dynamic>.from(json);
        map.putIfAbsent('is_saved', () => true);
        return TimelineItemModel.fromJson(map).toEntity();
      }).toList();
    } catch (e) {
      if (page == 1) {
        final cached = await localDataSource.getCachedSavedPosts();
        if (cached.isNotEmpty) {
          return cached;
        }
      }
      rethrow;
    }
  }

  @override
  Future<String> uploadFile(File file, {void Function(double progress)? onProgress}) async {
    return remoteDataSource.uploadFile(file, onProgress: onProgress);
  }

  @override
  Future<List<FollowerEntity>> getFollowers({
    String? userId,
    int page = 1,
    String? search,
  }) async {
    final models = await remoteDataSource.getFollowers(
      userId: userId,
      page: page,
      search: search,
    );
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> toggleFollowUser(String userId, bool isCurrentlyFollowing) async {
    if (isCurrentlyFollowing) {
      await remoteDataSource.unfollowUser(userId);
    } else {
      await remoteDataSource.followUser(userId);
    }
  }

  @override
  Future<void> recordProfileView(String viewedId) async {
    await remoteDataSource.recordProfileView(viewedId);
  }

  @override
  Future<ProfileViewsResultEntity> getProfileViews({
    int page = 1,
    int perPage = 20,
  }) async {
    return await remoteDataSource.getProfileViews(
      page: page,
      perPage: perPage,
    );
  }
}
