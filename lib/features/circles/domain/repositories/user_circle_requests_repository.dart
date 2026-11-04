import '../entities/user_circle_request_entity.dart';
import '../entities/user_circle_request_subcategory_entity.dart';

abstract class UserCircleRequestsRepository {
  Future<UserCircleRequestConfigEntity> getConfig();
  Future<PeerCheckEntity> checkPeer(String phone);
  Future<UserCircleRequestEntity> submitRequest(Map<String, dynamic> body);
  Future<List<UserCircleRequestEntity>> getMyRequests();
  Future<UserCircleRequestEntity> getRequestDetail(String id);
  Future<UserCircleRequestEntity> updateRecommendedPeers(
    String id,
    List<RecommendedPeerEntity> peers,
  );
  Future<bool> cancelRequest(String id);
  Future<UserCircleRequestSubcategoriesResultEntity> getCategorySubcategories(
    int categoryId, {
    String? requestId,
    List<int>? takenIds,
  });
}
