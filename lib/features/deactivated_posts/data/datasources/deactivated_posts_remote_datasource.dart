import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/deactivated_post_model.dart';

abstract class DeactivatedPostsRemoteDataSource {
  Future<DeactivatedPostsResponseModel> getDeactivatedPosts({
    int page = 1,
    int perPage = 15,
  });
}

class DeactivatedPostsRemoteDataSourceImpl
    implements DeactivatedPostsRemoteDataSource {
  final DioClient dioClient;

  DeactivatedPostsRemoteDataSourceImpl({required this.dioClient});

  Dio get _dio => dioClient.dio;

  @override
  Future<DeactivatedPostsResponseModel> getDeactivatedPosts({
    int page = 1,
    int perPage = 15,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.deactivatedPosts,
      queryParameters: {
        'page': page,
        'per_page': perPage,
      },
    );

    final data = response.data;
    if (data is Map<String, dynamic>) {
      return DeactivatedPostsResponseModel.fromJson(data);
    }
    return const DeactivatedPostsResponseModel();
  }
}

