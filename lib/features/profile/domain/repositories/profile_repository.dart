import 'dart:io';
import '../../../home/domain/entities/timeline_item_entity.dart';
import '../entities/follower_entity.dart';
import '../entities/profile_entity.dart';
import '../entities/profile_views_result_entity.dart';

abstract class ProfileRepository {
  Future<ProfileEntity> getProfile({bool forceRefresh = false});
  Future<ProfileEntity> updateProfile(Map<String, dynamic> data);
  Future<String> requestEmailChangeOtp(String newEmail);
  Future<ProfileEntity> verifyEmailChangeOtp({
    required String newEmail,
    required String otp,
  });
  Future<String> requestPhoneChangeOtp({
    required String newPhone,
    required String countryCode,
  });
  Future<ProfileEntity> verifyPhoneChangeOtp({
    required String newPhone,
    required String countryCode,
    required String otp,
  });
  Future<List<TimelineItemEntity>> getUserPosts({int page = 1});
  Future<List<TimelineItemEntity>> getSavedPosts({int page = 1});
  Future<String> uploadFile(File file, {void Function(double progress)? onProgress});
  Future<List<FollowerEntity>> getFollowers({String? userId, int page = 1, String? search});
  Future<void> toggleFollowUser(String userId, bool isCurrentlyFollowing);
  Future<void> saveProfileLocally(ProfileEntity profile);
  Future<void> recordProfileView(String viewedId);
  Future<ProfileViewsResultEntity> getProfileViews({int page = 1, int perPage = 20});
}
