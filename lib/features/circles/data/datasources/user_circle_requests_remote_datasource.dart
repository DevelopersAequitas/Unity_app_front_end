import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/user_circle_request_model.dart';
import '../models/user_circle_request_subcategory_model.dart';

abstract class UserCircleRequestsRemoteDataSource {
  Future<UserCircleRequestConfigModel> getConfig();
  Future<PeerCheckModel> checkPeer(String phone);
  Future<UserCircleRequestModel> submitRequest(Map<String, dynamic> body);
  Future<List<UserCircleRequestModel>> getMyRequests();
  Future<UserCircleRequestModel> getRequestDetail(String id);
  Future<UserCircleRequestModel> updateRecommendedPeers(
    String id,
    List<Map<String, dynamic>> peers,
  );
  Future<bool> cancelRequest(String id);
  Future<UserCircleRequestSubcategoriesResultModel> getCategorySubcategories(
    int categoryId, {
    String? requestId,
    List<int>? takenIds,
  });
}

class UserCircleRequestsRemoteDataSourceImpl
    implements UserCircleRequestsRemoteDataSource {
  final DioClient dioClient;

  UserCircleRequestsRemoteDataSourceImpl({required this.dioClient});

  @override
  Future<UserCircleRequestConfigModel> getConfig() async {
    final response =
        await dioClient.dio.get(ApiEndpoints.userCircleRequestsConfig);
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final configData = data['data'] is Map<String, dynamic>
          ? data['data'] as Map<String, dynamic>
          : data;
      return UserCircleRequestConfigModel.fromJson(configData);
    }
    return const UserCircleRequestConfigModel();
  }

  @override
  Future<PeerCheckModel> checkPeer(String phone) async {
    final response = await dioClient.dio.post(
      ApiEndpoints.checkUserCircleRequestPeer,
      data: {'phone': phone},
    );
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final inner = data['data'] is Map<String, dynamic>
          ? data['data'] as Map<String, dynamic>
          : data;
      return PeerCheckModel.fromJson(inner);
    }
    return const PeerCheckModel();
  }

  @override
  Future<UserCircleRequestModel> submitRequest(Map<String, dynamic> body) async {
    final response = await dioClient.dio.post(
      ApiEndpoints.userCircleRequests,
      data: body,
    );
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final reqData = data['data'] is Map<String, dynamic>
          ? data['data'] as Map<String, dynamic>
          : data;
      return UserCircleRequestModel.fromJson(reqData);
    }
    throw Exception('Failed to submit circle request: invalid response format');
  }

  @override
  Future<List<UserCircleRequestModel>> getMyRequests() async {
    final response =
        await dioClient.dio.get(ApiEndpoints.myUserCircleRequests);
    final data = response.data;
    List<dynamic> items = [];
    if (data is Map<String, dynamic>) {
      final inner = data['data'];
      if (inner is Map<String, dynamic>) {
        if (inner['items'] is List) {
          items = inner['items'] as List;
        } else if (inner['requests'] is List) {
          items = inner['requests'] as List;
        }
      } else if (inner is List) {
        items = inner;
      } else if (data['items'] is List) {
        items = data['items'] as List;
      }
    } else if (data is List) {
      items = data;
    }

    return items
        .whereType<Map<String, dynamic>>()
        .map((j) => UserCircleRequestModel.fromJson(j))
        .toList();
  }

  @override
  Future<UserCircleRequestModel> getRequestDetail(String id) async {
    final response =
        await dioClient.dio.get(ApiEndpoints.userCircleRequestDetail(id));
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final detailData = data['data'] is Map<String, dynamic>
          ? data['data'] as Map<String, dynamic>
          : data;
      return UserCircleRequestModel.fromJson(detailData);
    }
    throw Exception('Failed to load request detail');
  }

  @override
  Future<UserCircleRequestModel> updateRecommendedPeers(
    String id,
    List<Map<String, dynamic>> peers,
  ) async {
    final response = await dioClient.dio.put(
      ApiEndpoints.updateUserCircleRequestPeers(id),
      data: {'recommended_peers': peers},
    );
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final reqData = data['data'] is Map<String, dynamic>
          ? data['data'] as Map<String, dynamic>
          : data;
      final rawPeers = reqData['recommended_peers'] ??
          reqData['recommendedPeers'] ??
          reqData['nominees'] ??
          reqData['peers'];
      if (rawPeers is List && rawPeers.isNotEmpty) {
        return UserCircleRequestModel.fromJson(reqData);
      }
    }
    return await getRequestDetail(id);
  }

  @override
  Future<bool> cancelRequest(String id) async {
    final response =
        await dioClient.dio.patch(ApiEndpoints.cancelUserCircleRequest(id));
    return response.statusCode == 200 || response.statusCode == 204;
  }
  @override
  Future<UserCircleRequestSubcategoriesResultModel> getCategorySubcategories(
    int categoryId, {
    String? requestId,
    List<int>? takenIds,
  }) async {
    final endpoint = ApiEndpoints.userCircleRequestCategorySubcategories(
      categoryId,
      requestId: requestId,
      takenIds: takenIds,
    );
    final response = await dioClient.dio.get(endpoint);
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final inner = data['data'] is Map<String, dynamic>
          ? data['data'] as Map<String, dynamic>
          : data;
      return UserCircleRequestSubcategoriesResultModel.fromJson(inner);
    }
    return UserCircleRequestSubcategoriesResultModel(
      categoryId: categoryId,
      categoryName: '',
      items: const [],
    );
  }
}