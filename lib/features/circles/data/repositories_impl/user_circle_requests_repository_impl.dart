import '../../domain/entities/user_circle_request_entity.dart';
import '../../domain/entities/user_circle_request_subcategory_entity.dart';
import '../../domain/repositories/user_circle_requests_repository.dart';
import '../datasources/user_circle_requests_remote_datasource.dart';

class UserCircleRequestsRepositoryImpl implements UserCircleRequestsRepository {
  final UserCircleRequestsRemoteDataSource remoteDataSource;

  UserCircleRequestsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<UserCircleRequestConfigEntity> getConfig() {
    return remoteDataSource.getConfig();
  }

  @override
  Future<PeerCheckEntity> checkPeer(String phone) {
    return remoteDataSource.checkPeer(phone);
  }

  @override
  Future<UserCircleRequestEntity> submitRequest(Map<String, dynamic> body) {
    return remoteDataSource.submitRequest(body);
  }

  @override
  Future<List<UserCircleRequestEntity>> getMyRequests() {
    return remoteDataSource.getMyRequests();
  }

  @override
  Future<UserCircleRequestEntity> getRequestDetail(String id) {
    return remoteDataSource.getRequestDetail(id);
  }

  @override
  Future<UserCircleRequestEntity> updateRecommendedPeers(
    String id,
    List<RecommendedPeerEntity> peers,
  ) {
    final list = peers.map((p) => p.toJson()).toList();
    return remoteDataSource.updateRecommendedPeers(id, list);
  }

  @override
  Future<bool> cancelRequest(String id) {
    return remoteDataSource.cancelRequest(id);
  }

  @override
  Future<UserCircleRequestSubcategoriesResultEntity> getCategorySubcategories(
    int categoryId, {
    String? requestId,
    List<int>? takenIds,
  }) {
    return remoteDataSource.getCategorySubcategories(
      categoryId,
      requestId: requestId,
      takenIds: takenIds,
    );
  }
}
