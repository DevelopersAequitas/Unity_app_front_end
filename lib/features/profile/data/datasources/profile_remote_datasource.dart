import 'dart:io';
import 'package:dio/dio.dart';
import 'package:unity_app/core/utils/media_url_utils.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../../home/data/models/timeline_item_model.dart';
import '../../../home/domain/entities/timeline_item_entity.dart';
import '../models/follower_model.dart';
import '../models/profile_model.dart';
import '../models/profile_views_result_model.dart';

abstract class ProfileRemoteDataSource {
  Future<ProfileModel> getProfile();
  Future<ProfileModel> updateProfile(Map<String, dynamic> data);
  Future<List<TimelineItemEntity>> getUserPosts({int page = 1});
  Future<List<Map<String, dynamic>>> getUserPostsRaw({int page = 1});
  Future<List<TimelineItemEntity>> getSavedPosts({int page = 1});
  Future<List<Map<String, dynamic>>> getSavedPostsRaw({int page = 1});
  Future<String> uploadFile(
    File file, {
    void Function(double progress)? onProgress,
  });
  Future<List<FollowerModel>> getFollowers({
    String? userId,
    int page = 1,
    String? search,
  });
  Future<void> followUser(String userId);
  Future<void> unfollowUser(String userId);
  Future<void> recordProfileView(String viewedId);
  Future<ProfileViewsResultModel> getProfileViews({
    int page = 1,
    int perPage = 20,
  });
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final DioClient dioClient;

  ProfileRemoteDataSourceImpl({required this.dioClient});

  @override
  Future<ProfileModel> getProfile() async {
    try {
      final response = await dioClient.dio.get(ApiEndpoints.profile);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final Map<String, dynamic> rawMap = Map<String, dynamic>.from(
            data['data'] is Map<String, dynamic> ? data['data'] : data,
          );

          // If referral_code is missing in profile payload, fetch from validate endpoint
          if (rawMap['referral_code'] == null ||
              rawMap['referral_code'].toString().trim().isEmpty) {
            try {
              final refResp = await dioClient.dio.get(
                ApiEndpoints.referralsValidate,
              );
              final rawRef = refResp.data['data'];
              final refData = rawRef is Map
                  ? Map<String, dynamic>.from(rawRef)
                  : <String, dynamic>{};
              if (refData['referral_code'] != null) {
                rawMap['referral_code'] = refData['referral_code'];
              }
              if (refData['referral_link'] != null) {
                rawMap['referral_link'] = refData['referral_link'];
              }
            } catch (_) {}
          }

          // If bookmark_count is missing in profile payload, fetch real total from bookmarkedPeers endpoint
          final hasExplicitBookmarkCount =
              rawMap['bookmark_count'] != null ||
              rawMap['bookmarks_count'] != null ||
              rawMap['bookmarksCount'] != null ||
              rawMap['bookmarkCount'] != null ||
              rawMap['bookmarked_count'] != null ||
              rawMap['bookmarked_peers_count'] != null;

          if (!hasExplicitBookmarkCount) {
            try {
              final bmResp = await dioClient.dio.get(
                ApiEndpoints.bookmarkedPeers,
                queryParameters: {'page': 1, 'per_page': 15},
              );
              final bmData = bmResp.data;
              if (bmData is Map<String, dynamic>) {
                final totalVal =
                    bmData['total'] ??
                    bmData['total_users'] ??
                    bmData['total_user'] ??
                    bmData['meta']?['total'] ??
                    bmData['pagination']?['total'] ??
                    (bmData['data'] is List
                        ? (bmData['data'] as List).length
                        : null);
                if (totalVal != null) {
                  rawMap['bookmark_count'] =
                      int.tryParse(totalVal.toString()) ?? totalVal;
                }
              }
            } catch (_) {}
          }

          try {
            final viewsResp = await dioClient.dio.get(
              ApiEndpoints.profileViews,
              queryParameters: {'page': 1, 'per_page': 1},
            );
            final viewsData = viewsResp.data;
            if (viewsData is Map<String, dynamic>) {
              final d = viewsData['data'] is Map
                  ? viewsData['data'] as Map
                  : viewsData;
              final totalVal =
                  d['total_views'] ??
                  d['total'] ??
                  d['pagination']?['total'] ??
                  viewsData['total_views'] ??
                  viewsData['total'] ??
                  viewsData['pagination']?['total'];
              if (totalVal != null) {
                final parsed = int.tryParse(totalVal.toString()) ?? 0;
                rawMap['total_views'] = parsed;
                rawMap['profile_views_count'] = parsed;
              }
            }
          } catch (_) {}

          return ProfileModel.fromJson(rawMap);
        }
        throw const ApiException(message: 'Invalid profile response format');
      }
      throw ApiException(
        message: 'Failed to fetch profile',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.error is ApiException) {
        throw e.error as ApiException;
      }
      throw ApiException(message: e.message ?? 'Failed to fetch profile');
    }
  }

  @override
  Future<ProfileModel> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await dioClient.dio.put(
        ApiEndpoints.profile,
        data: data,
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final respData = response.data;
        if (respData is Map<String, dynamic>) {
          if (respData.containsKey('data') &&
              respData['data'] is Map<String, dynamic>) {
            return ProfileModel.fromJson(respData);
          }
          return await getProfile();
        }
        return await getProfile();
      }
      throw ApiException(
        message: 'Failed to update profile',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.error is ApiException) {
        throw e.error as ApiException;
      }
      throw ApiException(message: e.message ?? 'Failed to update profile');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getUserPostsRaw({int page = 1}) async {
    final List<Map<String, dynamic>> allPosts = [];
    final Set<String> seenIds = {};

    try {
      final response = await dioClient.dio.get(
        ApiEndpoints.profilePosts,
        queryParameters: {'page': page},
      );
      if (response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300) {
        final data = response.data;
        if (data is Map) {
          final dynamic innerData = data['data'] ?? data;
          List? rawItems;
          if (innerData is Map) {
            rawItems = (innerData['items'] ?? innerData['data']) as List?;
          } else if (innerData is List) {
            rawItems = innerData;
          }
          rawItems ??= (data['items'] ?? data['posts']) as List?;

          if (rawItems != null) {
            for (final e in rawItems) {
              if (e is Map) {
                final map = Map<String, dynamic>.from(e);
                final id = (map['id'] ?? '').toString();
                if (id.isNotEmpty) seenIds.add(id);
                allPosts.add(map);
              }
            }
          }
        }
      }
    } catch (_) {}

    // On first page, also fetch and blend activity creatives if available
    if (page == 1) {
      try {
        Response? creativesResp;
        try {
          creativesResp = await dioClient.dio.get(
            ApiEndpoints.myActivityCreatives,
          );
        } catch (_) {
          creativesResp = await dioClient.dio.get(
            ApiEndpoints.activityCreatives,
          );
        }

        if (creativesResp.statusCode != null &&
            creativesResp.statusCode! >= 200 &&
            creativesResp.statusCode! < 300) {
          final cData = creativesResp.data;
          if (cData is Map) {
            final dynamic inner = cData['data'] ?? cData;
            List? cItems;
            if (inner is Map) {
              cItems = (inner['items'] ?? inner['data']) as List?;
            } else if (inner is List) {
              cItems = inner;
            }
            cItems ??= cData['items'] as List?;

            if (cItems != null) {
              for (final item in cItems) {
                if (item is Map) {
                  final cMap = Map<String, dynamic>.from(item);
                  final cId = (cMap['id'] ?? '').toString();
                  final postId = (cMap['post_id'] ?? '').toString();

                  final rawCreativeUrl =
                      cMap['creative_url'] ??
                      cMap['creative_image'] ??
                      cMap['creative_image_url'] ??
                      cMap['image_url'] ??
                      cMap['image'] ??
                      (cMap['creative_file_id'] != null
                          ? '${ApiEndpoints.baseUrl}/files/${cMap['creative_file_id']}'
                          : (cMap['file_id'] != null
                                ? '${ApiEndpoints.baseUrl}/files/${cMap['file_id']}'
                                : null));
                  final creativeUrl = rawCreativeUrl != null
                      ? MediaUrlUtils.resolve(rawCreativeUrl.toString())
                      : null;

                  // 1. If an existing post in allPosts matches this postId or cId, enrich its media!
                  bool matchedExisting = false;
                  if (postId.isNotEmpty) {
                    for (int i = 0; i < allPosts.length; i++) {
                      final pId = (allPosts[i]['id'] ?? '').toString();
                      if (pId == postId) {
                        matchedExisting = true;
                        if (creativeUrl != null && creativeUrl.isNotEmpty) {
                          allPosts[i]['creative_url'] = creativeUrl;
                          allPosts[i]['creative_file_id'] =
                              cMap['creative_file_id'];
                          final existingMedia = allPosts[i]['media'];
                          if (existingMedia == null ||
                              (existingMedia is List &&
                                  existingMedia.isEmpty)) {
                            allPosts[i]['media'] = [
                              {'url': creativeUrl, 'type': 'image'},
                            ];
                          }
                        }
                        break;
                      }
                    }
                  }

                  if (matchedExisting) {
                    continue;
                  }

                  // 2. Avoid duplicate creative items
                  if (cId.isNotEmpty && seenIds.contains(cId)) {
                    continue;
                  }
                  if (cId.isNotEmpty) seenIds.add(cId);

                  // 3. Normalize creative item as a timeline item map
                  final title = (cMap['title'] ?? 'Activity Creative')
                      .toString();
                  final desc = (cMap['description'] ?? '').toString();
                  final contentText =
                      (desc.isNotEmpty &&
                          desc != 'Creative generated from Flutter')
                      ? '$title\n$desc'
                      : title;

                  final normalizedMap = <String, dynamic>{
                    'id': cId,
                    'post_id': postId,
                    'type': 'activity_creative',
                    'post_type': 'creative',
                    'content_text': contentText,
                    'creative_url': creativeUrl,
                    'creative_file_id': cMap['creative_file_id'],
                    'media': (creativeUrl != null && creativeUrl.isNotEmpty)
                        ? [
                            {'url': creativeUrl, 'type': 'image'},
                          ]
                        : [],
                    'likes_count': cMap['likes_count'] ?? 0,
                    'comments_count': cMap['comments_count'] ?? 0,
                    'created_at':
                        cMap['created_at'] ?? DateTime.now().toIso8601String(),
                    'is_verified': true,
                  };

                  allPosts.add(normalizedMap);
                }
              }
            }
          }
        }
      } catch (_) {}

      // Sort combined posts chronologically by created_at descending
      allPosts.sort((a, b) {
        final aDateStr = (a['created_at'] ?? a['createdAt'] ?? '').toString();
        final bDateStr = (b['created_at'] ?? b['createdAt'] ?? '').toString();
        final aDate =
            DateTime.tryParse(aDateStr) ??
            DateTime.fromMillisecondsSinceEpoch(0);
        final bDate =
            DateTime.tryParse(bDateStr) ??
            DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
    }

    return allPosts;
  }

  @override
  Future<List<TimelineItemEntity>> getUserPosts({int page = 1}) async {
    final raw = await getUserPostsRaw(page: page);
    return raw
        .map((json) => TimelineItemModel.fromJson(json).toEntity())
        .toList();
  }

  @override
  Future<List<Map<String, dynamic>>> getSavedPostsRaw({int page = 1}) async {
    try {
      final response = await dioClient.dio.get(
        ApiEndpoints.savedPosts,
        queryParameters: {'page': page, 'per_page': 20},
      );
      if (response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300) {
        final data = response.data;
        if (data is Map) {
          final dynamic innerData = data['data'] ?? data;
          List? rawItems;
          if (innerData is Map) {
            rawItems = (innerData['items'] ?? innerData['data']) as List?;
          } else if (innerData is List) {
            rawItems = innerData;
          }
          rawItems ??= (data['items'] ?? data['posts']) as List?;

          if (rawItems != null) {
            return rawItems
                .map((e) => e is Map ? Map<String, dynamic>.from(e) : null)
                .whereType<Map<String, dynamic>>()
                .toList();
          }
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<TimelineItemEntity>> getSavedPosts({int page = 1}) async {
    final raw = await getSavedPostsRaw(page: page);
    return raw.map((json) {
      final map = Map<String, dynamic>.from(json);
      map.putIfAbsent('is_saved', () => true);
      return TimelineItemModel.fromJson(map).toEntity();
    }).toList();
  }

  @override
  Future<String> uploadFile(
    File file, {
    void Function(double progress)? onProgress,
  }) async {
    try {
      final fileName = file.path.split(RegExp(r'[/\\]')).last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path, filename: fileName),
      });

      final response = await dioClient.dio.post(
        ApiEndpoints.fileUpload,
        data: formData,
        options: Options(
          sendTimeout: const Duration(minutes: 5),
          receiveTimeout: const Duration(minutes: 5),
        ),
        onSendProgress: (sent, total) {
          if (total > 0 && onProgress != null) {
            onProgress(sent / total);
          }
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final fileId =
              data['data']?['id'] ??
              data['id'] ??
              data['file_id'] ??
              data['data']?['file_id'];
          if (fileId != null) {
            return fileId.toString();
          }
        }
        throw const ApiException(message: 'File uploaded but ID missing');
      }
      throw ApiException(
        message: 'Failed to upload file',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.error is ApiException) {
        throw e.error as ApiException;
      }
      throw ApiException(message: e.message ?? 'Failed to upload file');
    }
  }

  @override
  Future<List<FollowerModel>> getFollowers({
    String? userId,
    int page = 1,
    String? search,
  }) async {
    try {
      final response = await dioClient.dio.get(
        ApiEndpoints.myFollowers,
        queryParameters: {
          'page': page,
          'per_page': 30,
          if (search != null && search.trim().isNotEmpty) 'q': search.trim(),
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        List<dynamic> raw = [];
        if (data is Map<String, dynamic>) {
          final inner = data['data'];
          if (inner is List) {
            raw = inner;
          } else if (inner is Map<String, dynamic>) {
            raw =
                (inner['items'] ??
                        inner['data'] ??
                        inner['followers'] ??
                        inner['users'])
                    as List? ??
                [];
          } else if (data['items'] is List) {
            raw = data['items'] as List;
          } else if (data['followers'] is List) {
            raw = data['followers'] as List;
          }
        } else if (data is List) {
          raw = data;
        }

        return raw
            .whereType<Map>()
            .map(
              (item) => FollowerModel.fromJson(Map<String, dynamic>.from(item)),
            )
            .where((f) => f.id.isNotEmpty)
            .toList();
      }
      return [];
    } on DioException catch (e) {
      if (e.error is ApiException) {
        throw e.error as ApiException;
      }
      throw ApiException(message: e.message ?? 'Failed to load followers');
    }
  }

  @override
  Future<void> followUser(String userId) async {
    try {
      final response = await dioClient.dio.post(
        ApiEndpoints.followUser(userId),
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ApiException(
          message: 'Failed to follow user',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.error is ApiException) {
        throw e.error as ApiException;
      }
      throw ApiException(message: e.message ?? 'Failed to follow user');
    }
  }

  @override
  Future<void> unfollowUser(String userId) async {
    try {
      final response = await dioClient.dio.delete(
        ApiEndpoints.unfollowUser(userId),
      );
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ApiException(
          message: 'Failed to unfollow user',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.error is ApiException) {
        throw e.error as ApiException;
      }
      throw ApiException(message: e.message ?? 'Failed to unfollow user');
    }
  }

  @override
  Future<void> recordProfileView(String viewedId) async {
    try {
      final response = await dioClient.dio.post(
        ApiEndpoints.profileView,
        data: {'viewed_id': viewedId, 'user_id': viewedId, 'peer_id': viewedId},
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ApiException(
          message: 'Failed to record profile view',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.error is ApiException) {
        throw e.error as ApiException;
      }
      // Silently ignore or rethrow if needed
    }
  }

  @override
  Future<ProfileViewsResultModel> getProfileViews({
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final response = await dioClient.dio.get(
        ApiEndpoints.profileViews,
        queryParameters: {'page': page, 'per_page': perPage},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return ProfileViewsResultModel.fromJson(data);
        }
        return const ProfileViewsResultModel(totalViews: 0, views: []);
      }
      throw ApiException(
        message: 'Failed to load profile views',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.error is ApiException) {
        throw e.error as ApiException;
      }
      throw ApiException(message: e.message ?? 'Failed to load profile views');
    }
  }
}
