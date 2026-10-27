import '../entities/advertiser_dashboard_entity.dart';
import '../entities/advertiser_package_entity.dart';
import '../entities/advertiser_payment_order_entity.dart';
import '../entities/advertiser_payment_result_entity.dart';
import '../entities/brand_partner_application_entity.dart';
import '../entities/brand_partner_asset_entity.dart';

abstract class BrandPartnerRepository {
  Future<List<AdvertiserPackageEntity>> getPackages();

  Future<BrandPartnerApplicationEntity> submitApplication(
    Map<String, dynamic> data,
  );

  Future<BrandPartnerApplicationEntity> verifyEmail({
    required String applicationId,
    required String code,
  });

  Future<BrandPartnerAssetEntity> uploadAsset({
    required String applicationId,
    required String assetType,
    required String filePath,
  });

  Future<AdvertiserPaymentOrderEntity> createPaymentOrder(
    String applicationId,
  );

  Future<AdvertiserPaymentOrderEntity> extendSubscription({
    required String packageId,
    String? partnerId,
    String? subscriptionId,
    String? applicationId,
    int durationMonths = 1,
  });

  Future<AdvertiserPaymentResultEntity> verifyPayment({
    required String paymentId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  });

  Future<BrandPartnerApplicationEntity> getApplication(String applicationId);

  Future<List<BrandPartnerApplicationEntity>> getMyApplications();

  Future<AdvertiserDashboardEntity> getDashboard();
}
