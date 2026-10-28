import '../../../../core/cache/app_cache_keys.dart';
import '../../../../core/cache/cache_store.dart';
import '../models/brand_partner_model.dart';
import '../models/timeline_feed_response_model.dart';

abstract class HomeLocalDataSource {
  Future<void> cacheTimelineFeed(Map<String, dynamic> json);
  Future<TimelineFeedResponseModel?> getCachedTimelineFeed();
  Future<void> cacheBrandPartners(List<Map<String, dynamic>> jsonList);
  Future<List<BrandPartnerModel>> getCachedBrandPartners();
  Future<bool> hasViewedBrandPartner(String partnerId, {String? accountId});
  Future<void> markBrandPartnerViewed(String partnerId, {String? accountId});
}

class HomeLocalDataSourceImpl implements HomeLocalDataSource {
  final CacheStore cacheStore;

  HomeLocalDataSourceImpl({required this.cacheStore});

  @override
  Future<void> cacheTimelineFeed(Map<String, dynamic> json) async {
    await cacheStore.set(
      AppCacheBoxes.homeFeedBox,
      AppCacheKeys.timelineFeed,
      json,
    );
  }

  @override
  Future<TimelineFeedResponseModel?> getCachedTimelineFeed() async {
    final cached = await cacheStore.get<Map<String, dynamic>>(
      AppCacheBoxes.homeFeedBox,
      AppCacheKeys.timelineFeed,
    );
    if (cached != null) {
      try {
        return TimelineFeedResponseModel.fromJson(cached);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  @override
  Future<void> cacheBrandPartners(List<Map<String, dynamic>> jsonList) async {
    await cacheStore.set(
      AppCacheBoxes.homeFeedBox,
      AppCacheKeys.brandPartners,
      jsonList,
    );
  }

  @override
  Future<List<BrandPartnerModel>> getCachedBrandPartners() async {
    final cached = await cacheStore.get<List<dynamic>>(
      AppCacheBoxes.homeFeedBox,
      AppCacheKeys.brandPartners,
    );
    if (cached != null) {
      return cached
          .whereType<Map<String, dynamic>>()
          .map((e) => BrandPartnerModel.fromJson(e))
          .toList();
    }
    return [];
  }

  Future<String?> _getCurrentAccountId() async {
    try {
      final userMap = await cacheStore.get<Map<String, dynamic>>(
        AppCacheBoxes.authBox,
        AppCacheKeys.authUser,
      );
      if (userMap != null) {
        final id = userMap['id']?.toString() ??
            userMap['user_id']?.toString() ??
            userMap['email']?.toString();
        if (id != null && id.isNotEmpty) return id;
      }
    } catch (_) {}
    return null;
  }

  String _getViewedKey(String? accountId) {
    if (accountId != null && accountId.isNotEmpty) {
      return 'viewed_brand_partners_$accountId';
    }
    return 'viewed_brand_partners_default';
  }

  @override
  Future<bool> hasViewedBrandPartner(String partnerId, {String? accountId}) async {
    try {
      final resolvedAccountId = accountId ?? await _getCurrentAccountId();
      final key = _getViewedKey(resolvedAccountId);
      final list = await cacheStore.get<List<dynamic>>(
        AppCacheBoxes.homeFeedBox,
        key,
      );
      if (list != null && list.map((e) => e.toString()).contains(partnerId)) {
        return true;
      }
    } catch (_) {}
    return false;
  }

  @override
  Future<void> markBrandPartnerViewed(String partnerId, {String? accountId}) async {
    try {
      final resolvedAccountId = accountId ?? await _getCurrentAccountId();
      final key = _getViewedKey(resolvedAccountId);
      final currentList = (await cacheStore.get<List<dynamic>>(
                AppCacheBoxes.homeFeedBox,
                key,
              ) ??
              <dynamic>[])
          .map((e) => e.toString())
          .toSet();
      currentList.add(partnerId);
      await cacheStore.set(
        AppCacheBoxes.homeFeedBox,
        key,
        currentList.toList(),
      );
    } catch (_) {}
  }
}
