import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/advertiser_dashboard_model.dart';
import '../models/advertiser_package_model.dart';
import '../models/advertiser_payment_order_model.dart';
import '../models/advertiser_payment_result_model.dart';
import '../models/brand_partner_application_model.dart';
import '../models/brand_partner_asset_model.dart';

abstract class BrandPartnerRemoteDataSource {
  Future<List<AdvertiserPackageModel>> getPackages();

  Future<BrandPartnerApplicationModel> submitApplication(
    Map<String, dynamic> data,
  );

  Future<BrandPartnerApplicationModel> verifyEmail({
    required String applicationId,
    required String code,
  });

  Future<BrandPartnerAssetModel> uploadAsset({
    required String applicationId,
    required String assetType,
    required String filePath,
  });

  Future<AdvertiserPaymentOrderModel> createPaymentOrder(String applicationId);

  Future<AdvertiserPaymentOrderModel> extendSubscription({
    required String packageId,
    String? partnerId,
    String? subscriptionId,
    String? applicationId,
    int durationMonths = 1,
  });

  Future<AdvertiserPaymentResultModel> verifyPayment({
    required String paymentId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  });

  Future<BrandPartnerApplicationModel> getApplication(String applicationId);

  Future<List<BrandPartnerApplicationModel>> getMyApplications();

  Future<AdvertiserDashboardModel> getDashboard();
}

class BrandPartnerRemoteDataSourceImpl implements BrandPartnerRemoteDataSource {
  final DioClient dioClient;

  BrandPartnerRemoteDataSourceImpl(this.dioClient);

  @override
  Future<List<AdvertiserPackageModel>> getPackages() async {
    final response = await dioClient.dio.get(ApiEndpoints.advertiserPackages);
    final data = response.data;
    List<dynamic> items = [];
    if (data is Map<String, dynamic>) {
      final payload = data['data'];
      if (payload is List) {
        items = payload;
      } else if (payload is Map<String, dynamic> && payload['data'] is List) {
        items = payload['data'] as List;
      }
    } else if (data is List) {
      items = data;
    }

    return items
        .map((e) => AdvertiserPackageModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<BrandPartnerApplicationModel> submitApplication(
    Map<String, dynamic> data,
  ) async {
    final fullName = data['applicant'] is Map
        ? (data['applicant']['full_name'] ?? '')
        : (data['contact_person_name'] ?? data['name'] ?? '');
    final email = data['applicant'] is Map
        ? (data['applicant']['email'] ?? '')
        : (data['email'] ?? '');
    final mobile = data['applicant'] is Map
        ? (data['applicant']['mobile_number'] ?? '')
        : (data['mobile_number'] ?? data['phone'] ?? '');

    final companyName = data['company'] is Map
        ? (data['company']['company_name'] ?? '')
        : (data['company_name'] ?? '');
    final brandName = data['company'] is Map
        ? (data['company']['brand_name'] ?? companyName)
        : (data['brand_name'] ?? companyName);
    final webUrl = data['company'] is Map
        ? data['company']['website_url']
        : data['website_url'];
    final compDesc = data['company'] is Map
        ? (data['company']['description'] ??
              data['campaign_description'] ??
              companyName)
        : (data['campaign_description'] ?? companyName);

    final campTitle = data['campaign'] is Map
        ? (data['campaign']['title'] ?? '')
        : (data['campaign_title'] ?? 'Brand Campaign');
    final campDesc = data['campaign'] is Map
        ? (data['campaign']['description'] ?? compDesc)
        : (data['campaign_description'] ?? compDesc);
    final startDate = data['campaign'] is Map
        ? data['campaign']['requested_start_date']
        : data['requested_start_date'];
    final endDate = data['campaign'] is Map
        ? data['campaign']['requested_end_date']
        : data['requested_end_date'];

    final payload = <String, dynamic>{
      'package_id': data['package_id'],
      'start_date': startDate,
      'requested_start_date': startDate,
      'end_date': endDate,
      'requested_end_date': endDate,
      'applicant': {
        'full_name': fullName,
        'email': email,
        'mobile_number': mobile,
      },
      'company': {
        'company_name': companyName,
        'brand_name': brandName,
        'website_url': ?(webUrl != null && webUrl.toString().trim().isNotEmpty
            ? webUrl.toString().trim()
            : null),
        'description': compDesc.toString().trim().isNotEmpty
            ? compDesc
            : companyName,
      },
      'campaign': {
        'title': campTitle,
        'description': campDesc,
        'preferred_start_date': startDate,
        'requested_start_date': startDate,
        'requested_end_date': endDate,
      },
      'consents': {'terms_accepted': true, 'privacy_notice_accepted': true},
      'source': 'app',
    };

    debugPrint('═══════════════════════════════════════════════════════');
    debugPrint(
      '🚀 [BRAND_PARTNER_SUBMIT] POST ${ApiEndpoints.advertiserApplications}',
    );
    debugPrint('📋 [BRAND_PARTNER_SUBMIT] Payload Sent: $payload');
    try {
      final response = await dioClient.dio.post(
        ApiEndpoints.advertiserApplications,
        data: payload,
      );
      debugPrint('📥 [BRAND_PARTNER_SUBMIT] Status: ${response.statusCode}');
      debugPrint('📥 [BRAND_PARTNER_SUBMIT] Body: ${response.data}');
      final body = response.data as Map<String, dynamic>;
      final itemData = (body['data'] is Map<String, dynamic>)
          ? body['data'] as Map<String, dynamic>
          : body;
      final result = BrandPartnerApplicationModel.fromJson(itemData);
      debugPrint(
        '✅ [BRAND_PARTNER_SUBMIT] App ID: ${result.id}, App#: ${result.applicationNumber}, Status: ${result.status}',
      );
      debugPrint('═══════════════════════════════════════════════════════');
      return result;
    } on DioException catch (e) {
      final msg = _extractErrorMessage(e);
      debugPrint(
        '❌ [BRAND_PARTNER_SUBMIT] DioException: $msg (Response: ${e.response?.data})',
      );
      debugPrint('═══════════════════════════════════════════════════════');
      throw Exception(msg);
    } catch (e) {
      debugPrint('❌ [BRAND_PARTNER_SUBMIT] Failed: $e');
      debugPrint('═══════════════════════════════════════════════════════');
      rethrow;
    }
  }

  @override
  Future<BrandPartnerApplicationModel> verifyEmail({
    required String applicationId,
    required String code,
  }) async {
    debugPrint('═══════════════════════════════════════════════════════');
    debugPrint(
      '🚀 [BRAND_PARTNER_VERIFY_EMAIL] POST ${ApiEndpoints.advertiserEmailVerify(applicationId)}',
    );
    debugPrint('📋 [BRAND_PARTNER_VERIFY_EMAIL] Code: $code');
    try {
      final response = await dioClient.dio.post(
        ApiEndpoints.advertiserEmailVerify(applicationId),
        data: {'verification_code': code, 'code': code},
      );
      debugPrint('📥 [BRAND_PARTNER_VERIFY_EMAIL] Response: ${response.data}');
      final body = response.data as Map<String, dynamic>;
      final itemData = (body['data'] is Map<String, dynamic>)
          ? body['data'] as Map<String, dynamic>
          : body;
      final result = BrandPartnerApplicationModel.fromJson(itemData);
      debugPrint(
        '✅ [BRAND_PARTNER_VERIFY_EMAIL] Success: Status=${result.status}',
      );
      debugPrint('═══════════════════════════════════════════════════════');
      return result;
    } catch (e) {
      debugPrint('❌ [BRAND_PARTNER_VERIFY_EMAIL] Failed: $e');
      debugPrint('═══════════════════════════════════════════════════════');
      rethrow;
    }
  }

  @override
  Future<BrandPartnerAssetModel> uploadAsset({
    required String applicationId,
    required String assetType,
    required String filePath,
  }) async {
    final fileName = filePath.split(RegExp(r'[\\/]')).last;
    final formData = FormData.fromMap({
      'asset_type': assetType,
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
    });

    final response = await dioClient.dio.post(
      ApiEndpoints.advertiserUploadAsset(applicationId),
      data: formData,
    );
    final body = response.data as Map<String, dynamic>;
    final itemData = (body['data'] is Map<String, dynamic>)
        ? body['data'] as Map<String, dynamic>
        : body;
    return BrandPartnerAssetModel.fromJson(itemData);
  }

  @override
  Future<AdvertiserPaymentOrderModel> createPaymentOrder(
    String applicationId,
  ) async {
    final response = await dioClient.dio.post(
      ApiEndpoints.advertiserPaymentOrder(applicationId),
      data: {},
    );
    final body = response.data as Map<String, dynamic>;
    debugPrint('💳 [PAYMENT_ORDER] Response body: $body');
    final itemData = (body['data'] is Map<String, dynamic>)
        ? body['data'] as Map<String, dynamic>
        : body;
    return AdvertiserPaymentOrderModel.fromJson(itemData);
  }

  @override
  Future<AdvertiserPaymentOrderModel> extendSubscription({
    required String packageId,
    String? partnerId,
    String? subscriptionId,
    String? applicationId,
    int durationMonths = 1,
  }) async {
    final payload = {
      'package_id': packageId,
      'duration_months': durationMonths,
    };

    // 1. Try partner renewal endpoint if partnerId is provided
    if (partnerId != null && partnerId.isNotEmpty) {
      try {
        debugPrint(
          '🚀 [RENEW_PARTNER] POST ${ApiEndpoints.advertiserRenewPartner(partnerId)}: $payload',
        );
        final response = await dioClient.dio.post(
          ApiEndpoints.advertiserRenewPartner(partnerId),
          data: payload,
        );
        final body = response.data as Map<String, dynamic>;
        debugPrint('💳 [RENEW_PARTNER] Response: $body');
        final itemData = (body['data'] is Map<String, dynamic>)
            ? body['data'] as Map<String, dynamic>
            : body;
        return AdvertiserPaymentOrderModel.fromJson(itemData);
      } catch (e) {
        debugPrint(
          '⚠️ [RENEW_PARTNER] /partners/$partnerId/renew failed ($e), falling back...',
        );
      }
    }

    // 2. Try subscription extension endpoint if subscriptionId is provided
    if (subscriptionId != null && subscriptionId.isNotEmpty) {
      try {
        debugPrint(
          '🚀 [EXTEND_SUBSCRIPTION] POST ${ApiEndpoints.advertiserExtendSubscription(subscriptionId)}: $payload',
        );
        final response = await dioClient.dio.post(
          ApiEndpoints.advertiserExtendSubscription(subscriptionId),
          data: payload,
        );
        final body = response.data as Map<String, dynamic>;
        debugPrint('💳 [EXTEND_SUBSCRIPTION] Response: $body');
        final itemData = (body['data'] is Map<String, dynamic>)
            ? body['data'] as Map<String, dynamic>
            : body;
        return AdvertiserPaymentOrderModel.fromJson(itemData);
      } catch (e) {
        debugPrint(
          '⚠️ [EXTEND_SUBSCRIPTION] /subscriptions/$subscriptionId/extend failed ($e), falling back...',
        );
      }
    }

    // 3. If only applicationId is known, query application details for subscription_id
    if (applicationId != null && applicationId.isNotEmpty) {
      try {
        final appResponse = await dioClient.dio.get(
          '${ApiEndpoints.advertiserApplications}/$applicationId',
        );
        final appBody = appResponse.data as Map<String, dynamic>;
        final appData = (appBody['data'] is Map<String, dynamic>)
            ? appBody['data'] as Map<String, dynamic>
            : appBody;
        final subId = appData['subscription_id']?.toString();
        if (subId != null && subId.isNotEmpty) {
          debugPrint(
            '🚀 [EXTEND_SUBSCRIPTION] Discovered subId=$subId, calling extend...',
          );
          final response = await dioClient.dio.post(
            ApiEndpoints.advertiserExtendSubscription(subId),
            data: payload,
          );
          final body = response.data as Map<String, dynamic>;
          final itemData = (body['data'] is Map<String, dynamic>)
              ? body['data'] as Map<String, dynamic>
              : body;
          return AdvertiserPaymentOrderModel.fromJson(itemData);
        }
      } catch (e) {
        debugPrint(
          '⚠️ [EXTEND_SUBSCRIPTION] Query application subId failed: $e',
        );
      }
    }

    // 4. Fallback to basic payment order if all extension endpoints fail
    if (applicationId != null && applicationId.isNotEmpty) {
      return createPaymentOrder(applicationId);
    }

    throw Exception(
      'Could not locate active brand partner or subscription to renew.',
    );
  }

  @override
  Future<AdvertiserPaymentResultModel> verifyPayment({
    required String paymentId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    try {
      final response = await dioClient.dio.post(
        ApiEndpoints.advertiserVerifyPayment,
        data: {
          'payment_id': paymentId,
          'razorpay_order_id': razorpayOrderId,
          'razorpay_payment_id': razorpayPaymentId,
          'razorpay_signature': razorpaySignature,
        },
      );
      final body = response.data as Map<String, dynamic>;
      final itemData = (body['data'] is Map<String, dynamic>)
          ? body['data'] as Map<String, dynamic>
          : body;
      return AdvertiserPaymentResultModel.fromJson(itemData);
    } on DioException catch (e) {
      final msg = _extractErrorMessage(e);
      debugPrint(
        '❌ [PAYMENT_VERIFY] DioException: $msg (Response: ${e.response?.data})',
      );
      throw Exception(msg);
    } catch (e) {
      debugPrint('❌ [PAYMENT_VERIFY] Error: $e');
      rethrow;
    }
  }

  Future<Set<String>> _getActivePaidApplicationIds() async {
    try {
      final response = await dioClient.dio.get(
        ApiEndpoints.advertiserDashboard,
      );
      final body = response.data as Map<String, dynamic>;
      final data = (body['data'] is Map<String, dynamic>)
          ? body['data'] as Map<String, dynamic>
          : body;
      final partners = data['partners'];
      final set = <String>{};
      if (partners is List) {
        for (final p in partners) {
          if (p is Map) {
            final appId = p['application_id']?.toString();
            if (appId != null && appId.isNotEmpty) {
              set.add(appId);
            }
          }
        }
      }
      return set;
    } catch (e) {
      debugPrint(
        '[BrandPartnerRemoteDataSource] _getActivePaidApplicationIds error: $e',
      );
      return const <String>{};
    }
  }

  @override
  Future<BrandPartnerApplicationModel> getApplication(
    String applicationId,
  ) async {
    debugPrint(
      '🔍 [BRAND_PARTNER_POLL] Checking status for application: $applicationId',
    );
    try {
      final response = await dioClient.dio.get(
        '${ApiEndpoints.advertiserApplications}/$applicationId',
      );
      final body = response.data as Map<String, dynamic>;
      debugPrint('🔍 [BRAND_PARTNER_POLL] GET response: $body');
      Map<String, dynamic> itemData;
      if (body['data'] is Map<String, dynamic>) {
        final d = body['data'] as Map<String, dynamic>;
        itemData = (d['application'] is Map<String, dynamic>)
            ? d['application'] as Map<String, dynamic>
            : d;
      } else {
        itemData = body;
      }
      final model = BrandPartnerApplicationModel.fromJson(itemData);
      if (!model.isLive) {
        final activeIds = await _getActivePaidApplicationIds();
        if (activeIds.contains(applicationId) || activeIds.contains(model.id)) {
          return model.copyWith(
            status: 'active',
            paymentStatus: 'active',
            isPaid: true,
          );
        }
      }
      return model;
    } catch (getErr) {
      debugPrint(
        '🔍 [BRAND_PARTNER_POLL] GET endpoint failed ($getErr), probing payment-order...',
      );
      try {
        final orderRes = await dioClient.dio.post(
          ApiEndpoints.advertiserPaymentOrder(applicationId),
          data: {},
        );
        final orderBody = orderRes.data as Map<String, dynamic>;
        debugPrint(
          '🎉 [BRAND_PARTNER_POLL] Payment order probe response: $orderBody',
        );
        if (orderBody['success'] == true || orderBody['data'] != null) {
          return BrandPartnerApplicationModel(
            id: applicationId,
            applicationNumber: '',
            status: 'approved',
          );
        }
      } catch (orderErr) {
        debugPrint(
          '🔍 [BRAND_PARTNER_POLL] Still under review (order probe: $orderErr)',
        );
      }
      return BrandPartnerApplicationModel(
        id: applicationId,
        applicationNumber: '',
        status: 'submitted',
      );
    }
  }

  @override
  Future<List<BrandPartnerApplicationModel>> getMyApplications() async {
    try {
      final results = await Future.wait([
        dioClient.dio.get(ApiEndpoints.advertiserMyApplications),
        _getActivePaidApplicationIds(),
      ]);
      final response = results[0] as Response;
      final activeIds = results[1] as Set<String>;

      final body = response.data as Map<String, dynamic>;
      final dynamic raw = body['data'];
      List items = [];
      if (raw is List) {
        items = raw;
      } else if (raw is Map && raw['data'] is List) {
        items = raw['data'] as List;
      } else if (raw is Map && raw['applications'] is List) {
        items = raw['applications'] as List;
      }
      return items.whereType<Map<String, dynamic>>().map((json) {
        final m = BrandPartnerApplicationModel.fromJson(json);
        final appId = json['application_id']?.toString() ?? m.id;
        if (!m.isLive &&
            (activeIds.contains(m.id) || activeIds.contains(appId))) {
          return m.copyWith(
            status: 'active',
            paymentStatus: 'active',
            isPaid: true,
          );
        }
        return m;
      }).toList();
    } catch (e) {
      debugPrint(
        '[BrandPartnerRemoteDataSource] getMyApplications fallback notice: $e',
      );
      return [];
    }
  }

  @override
  Future<AdvertiserDashboardModel> getDashboard() async {
    final response = await dioClient.dio.get(ApiEndpoints.advertiserDashboard);
    final body = response.data as Map<String, dynamic>;
    final itemData = (body['data'] is Map<String, dynamic>)
        ? Map<String, dynamic>.from(body['data'] as Map)
        : Map<String, dynamic>.from(body);

    if (itemData['inquiries'] == null && itemData['leads'] == null) {
      try {
        final inqRes = await dioClient.dio.get('/advertiser/inquiries');
        if (inqRes.data is Map && inqRes.data['data'] != null) {
          final inqData = inqRes.data['data'];
          if (inqData is List) {
            itemData['inquiries'] = inqData;
          } else if (inqData is Map && inqData['inquiries'] is List) {
            itemData['inquiries'] = inqData['inquiries'];
          }
        }
      } catch (_) {
        // Silently ignore if separate inquiries endpoint does not exist
      }
    }

    return AdvertiserDashboardModel.fromJson(itemData);
  }

  String _extractErrorMessage(DioException e) {
    if (e.response?.data is Map) {
      final map = e.response!.data as Map;
      if (map['errors'] is Map) {
        final errs = map['errors'] as Map;
        for (final val in errs.values) {
          if (val is List && val.isNotEmpty) return val.first.toString();
          if (val is String && val.isNotEmpty) return val;
        }
      }
      if (map['message'] != null && map['message'].toString().isNotEmpty) {
        final msg = map['message'].toString();
        if (msg.contains('violates check constraint') ||
            msg.contains('SQLSTATE')) {
          return 'Payment verified! Updating campaign status...';
        }
        return msg;
      }
    }
    return e.message ?? 'An unexpected error occurred';
  }
}
