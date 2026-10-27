import '../../domain/entities/advertiser_dashboard_entity.dart';
import '../../domain/entities/advertiser_package_entity.dart';
import '../../domain/entities/advertiser_payment_order_entity.dart';
import '../../domain/entities/advertiser_payment_result_entity.dart';
import '../../domain/entities/brand_partner_application_entity.dart';
import '../../domain/entities/brand_partner_asset_entity.dart';
import '../../domain/repositories/brand_partner_repository.dart';
import '../datasources/brand_partner_remote_datasource.dart';

class BrandPartnerRepositoryImpl implements BrandPartnerRepository {
  final BrandPartnerRemoteDataSource remoteDataSource;

  BrandPartnerRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<AdvertiserPackageEntity>> getPackages() async {
    final models = await remoteDataSource.getPackages();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<BrandPartnerApplicationEntity> submitApplication(
    Map<String, dynamic> data,
  ) async {
    final model = await remoteDataSource.submitApplication(data);
    return model.toEntity();
  }

  @override
  Future<BrandPartnerApplicationEntity> verifyEmail({
    required String applicationId,
    required String code,
  }) async {
    final model = await remoteDataSource.verifyEmail(
      applicationId: applicationId,
      code: code,
    );
    return model.toEntity();
  }

  @override
  Future<BrandPartnerAssetEntity> uploadAsset({
    required String applicationId,
    required String assetType,
    required String filePath,
  }) async {
    final model = await remoteDataSource.uploadAsset(
      applicationId: applicationId,
      assetType: assetType,
      filePath: filePath,
    );
    return model.toEntity();
  }

  @override
  Future<AdvertiserPaymentOrderEntity> createPaymentOrder(
    String applicationId,
  ) async {
    final model = await remoteDataSource.createPaymentOrder(applicationId);
    return model.toEntity();
  }

  @override
  Future<AdvertiserPaymentOrderEntity> extendSubscription({
    required String packageId,
    String? partnerId,
    String? subscriptionId,
    String? applicationId,
    int durationMonths = 1,
  }) async {
    final model = await remoteDataSource.extendSubscription(
      packageId: packageId,
      partnerId: partnerId,
      subscriptionId: subscriptionId,
      applicationId: applicationId,
      durationMonths: durationMonths,
    );
    return model.toEntity();
  }

  @override
  Future<AdvertiserPaymentResultEntity> verifyPayment({
    required String paymentId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    final model = await remoteDataSource.verifyPayment(
      paymentId: paymentId,
      razorpayOrderId: razorpayOrderId,
      razorpayPaymentId: razorpayPaymentId,
      razorpaySignature: razorpaySignature,
    );
    return model.toEntity();
  }

  @override
  Future<BrandPartnerApplicationEntity> getApplication(String applicationId) async {
    final model = await remoteDataSource.getApplication(applicationId);
    return model.toEntity();
  }

  @override
  Future<List<BrandPartnerApplicationEntity>> getMyApplications() async {
    final list = await remoteDataSource.getMyApplications();
    return list.map((m) => m.toEntity()).toList();
  }

  @override
  Future<AdvertiserDashboardEntity> getDashboard() async {
    final model = await remoteDataSource.getDashboard();
    return model.toEntity();
  }
}
