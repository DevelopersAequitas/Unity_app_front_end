import '../../domain/entities/circle_category_entity.dart';
import '../../domain/entities/circle_closed_category_entity.dart';
import '../../domain/entities/circle_entity.dart';
import '../../domain/entities/circle_join_request_entity.dart';
import '../../domain/entities/circle_leader_entity.dart';
import '../../domain/entities/circle_member_entity.dart';
import '../../domain/entities/circle_open_category_entity.dart';
import '../../domain/entities/circle_package_entity.dart';
import '../../domain/entities/circle_payment_order_entity.dart';
import '../../domain/entities/circle_subcategories_result.dart';
import '../../domain/repositories/circles_repository.dart';
import '../datasources/circles_local_datasource.dart';
import '../datasources/circles_remote_datasource.dart';

class CirclesRepositoryImpl implements CirclesRepository {
  final CirclesRemoteDataSource remoteDataSource;
  final CirclesLocalDataSource localDataSource;

  CirclesRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<CircleEntity>> getMyCircles() async {
    try {
      final models = await remoteDataSource.getMyCircles();
      await localDataSource.cacheMyCircles(models);
      return models;
    } catch (_) {
      final cached = await localDataSource.getCachedMyCircles();
      if (cached.isNotEmpty) return cached;
      rethrow;
    }
  }

  @override
  Future<List<CircleEntity>> getJoinedCircles() async {
    try {
      final models = await remoteDataSource.getJoinedCircles();
      return models;
    } catch (_) {
      final cached = await localDataSource.getCachedMyCircles();
      if (cached.isNotEmpty) return cached;
      rethrow;
    }
  }

  @override
  Future<CirclePackageEntity> getCirclePackage(String circleId) async {
    return await remoteDataSource.getCirclePackage(circleId);
  }

  @override
  Future<List<CircleCategoryEntity>> getCircleCategories() async {
    try {
      final models = await remoteDataSource.getCircleCategories();
      await localDataSource.cacheCircleCategories(models);
      return models;
    } catch (_) {
      final cached = await localDataSource.getCachedCircleCategories();
      if (cached.isNotEmpty) return cached;
      rethrow;
    }
  }

  @override
  Future<CircleEntity> getCircleDetail(String id) async {
    return await remoteDataSource.getCircleDetail(id);
  }

  @override
  Future<List<CircleMemberEntity>> getCircleMembers(String circleId) async {
    return await remoteDataSource.getCircleMembers(circleId);
  }

  @override
  Future<List<CircleLeaderEntity>> getCircleLeaders(String circleId) async {
    return await remoteDataSource.getCircleLeaders(circleId);
  }

  @override
  Future<List<CircleLeaderEntity>> getRegionalLeaders(String circleId) async {
    return await remoteDataSource.getRegionalLeaders(circleId);
  }

  @override
  Future<CircleSubcategoriesResult> getCategorySubcategories(
    String categoryId, {
    int page = 1,
    int perPage = 30,
    String? search,
  }) async {
    return await remoteDataSource.getCategorySubcategories(
      categoryId,
      page: page,
      perPage: perPage,
      search: search,
    );
  }

  @override
  Future<List<CircleOpenCategoryEntity>> getCircleOpenCategories(String circleId) async {
    return await remoteDataSource.getCircleOpenCategories(circleId);
  }

  @override
  Future<List<CircleClosedCategoryEntity>> getCircleClosedCategories(String circleId) async {
    return await remoteDataSource.getCircleClosedCategories(circleId);
  }

  @override
  Future<CircleJoinRequestEntity> submitJoinRequest({
    String? circleId,
    required String reason,
    dynamic categoryId,
    dynamic level4CategoryId,
    bool isOtherCategory = false,
    String? customCategoryName,
  }) async {
    return await remoteDataSource.submitJoinRequest(
      circleId: circleId,
      reason: reason,
      categoryId: categoryId,
      level4CategoryId: level4CategoryId,
      isOtherCategory: isOtherCategory,
      customCategoryName: customCategoryName,
    );
  }

  @override
  Future<List<CircleJoinRequestEntity>> getMyJoinRequests() async {
    return await remoteDataSource.getMyJoinRequests();
  }

  @override
  Future<CircleJoinRequestEntity> getCircleJoinRequestStatus(String requestId) async {
    return await remoteDataSource.getCircleJoinRequestStatus(requestId);
  }

  @override
  Future<bool> cancelCircleJoinRequest(String requestId) async {
    return await remoteDataSource.cancelCircleJoinRequest(requestId);
  }

  @override
  Future<CirclePaymentOrderEntity> createCircleJoinPaymentOrder(
    String requestId,
  ) async {
    return await remoteDataSource.createCircleJoinPaymentOrder(requestId);
  }

  @override
  Future<String> getCircleCheckoutUrl(String circleId) async {
    return await remoteDataSource.getCircleCheckoutUrl(circleId);
  }

  @override
  Future<CircleJoinRequestEntity> markCircleJoinRequestPaid(
    String requestId,
  ) async {
    return await remoteDataSource.markCircleJoinRequestPaid(requestId);
  }

  @override
  Future<CircleJoinRequestEntity> verifyPaymentCircleJoinRequest(
    String requestId, {
    String? razorpayPaymentId,
    String? razorpayOrderId,
    String? razorpaySignature,
    String? hostedPageId,
  }) async {
    return await remoteDataSource.verifyPaymentCircleJoinRequest(
      requestId,
      razorpayPaymentId: razorpayPaymentId,
      razorpayOrderId: razorpayOrderId,
      razorpaySignature: razorpaySignature,
      hostedPageId: hostedPageId,
    );
  }

  @override
  Future<bool> leaveCircle(String circleId) async {
    return await remoteDataSource.leaveCircle(circleId);
  }

  @override
  Future<List<CircleEntity>> getCachedMyCircles() =>
      localDataSource.getCachedMyCircles();

  @override
  Future<List<CircleCategoryEntity>> getCachedCircleCategories() =>
      localDataSource.getCachedCircleCategories();
}

