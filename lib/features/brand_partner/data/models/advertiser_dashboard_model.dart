import '../../domain/entities/advertiser_dashboard_entity.dart';
import '../../domain/entities/brand_partner_inquiry_entity.dart';
import 'brand_partner_inquiry_model.dart';

class AdvertiserDashboardModel {
  final int activePartners;
  final int activeSubscriptions;
  final String? companyName;
  final String? brandName;
  final String? publicationStatus;
  final String? validFrom;
  final String? validTo;
  final int impressions;
  final int clicks;
  final int uniqueReach;
  final double ctrPercentage;
  final int callbackRequests;
  final List<BrandPartnerInquiryEntity>? inquiries;
  final List<AdvertiserPartnerItem> partners;

  List<BrandPartnerInquiryEntity> get safeInquiries => inquiries ?? const [];

  const AdvertiserDashboardModel({
    this.activePartners = 0,
    this.activeSubscriptions = 0,
    this.companyName,
    this.brandName,
    this.publicationStatus,
    this.validFrom,
    this.validTo,
    this.impressions = 0,
    this.clicks = 0,
    this.uniqueReach = 0,
    this.ctrPercentage = 0.0,
    this.callbackRequests = 0,
    this.inquiries,
    this.partners = const [],
  });

  factory AdvertiserDashboardModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? campaign = json['current_campaign'] as Map<String, dynamic>?;
    Map<String, dynamic>? metrics = json['metrics'] as Map<String, dynamic>?;

    final partnersList = <AdvertiserPartnerItem>[];
    if (json['partners'] is List) {
      for (final p in json['partners'] as List) {
        if (p is Map<String, dynamic>) {
          final m = p['metrics'] as Map<String, dynamic>?;
          final partnerInquiries = <BrandPartnerInquiryEntity>[];
          final rawInq = p['inquiries'] ?? p['leads'] ?? p['callback_requests_list'];
          if (rawInq is List) {
            for (final inq in rawInq) {
              if (inq is Map<String, dynamic>) {
                partnerInquiries.add(BrandPartnerInquiryModel.fromJson(inq).toEntity());
              }
            }
          }

          partnersList.add(AdvertiserPartnerItem(
            brandPartnerId: p['brand_partner_id']?.toString(),
            applicationId: p['application_id']?.toString(),
            subscriptionId: (p['subscription_id'] ?? p['subscription']?['id'])?.toString(),
            brandName: p['brand_name']?.toString(),
            subscriptionStatus: p['subscription_status']?.toString(),
            publicationStatus: p['publication_status']?.toString(),
            validFrom: p['valid_from']?.toString(),
            validTo: p['valid_to']?.toString(),
            totalViews: (m?['total_views'] ?? m?['impressions'] as num?)?.toInt() ?? 0,
            uniqueViews: (m?['unique_views'] ?? m?['unique_reach'] as num?)?.toInt() ?? 0,
            totalClicks: (m?['total_clicks'] ?? m?['clicks'] as num?)?.toInt() ?? 0,
            uniqueClicks: (m?['unique_clicks'] as num?)?.toInt() ?? 0,
            ctrPercent: (m?['ctr_percent'] ?? m?['ctr_percentage'] as num?)?.toDouble() ?? 0.0,
            callbackRequests: (m?['callback_requests'] ?? m?['callback_requests_count'] ?? m?['total_leads'] as num?)?.toInt() ?? 0,
            inquiries: partnerInquiries,
          ));
        }
      }
    }

    final topInquiries = <BrandPartnerInquiryEntity>[];
    final rawTopInquiries = json['inquiries'] ?? json['leads'] ?? json['callback_requests_list'] ?? campaign?['inquiries'] ?? campaign?['leads'];
    if (rawTopInquiries is List) {
      for (final inq in rawTopInquiries) {
        if (inq is Map<String, dynamic>) {
          topInquiries.add(BrandPartnerInquiryModel.fromJson(inq).toEntity());
        }
      }
    } else if (topInquiries.isEmpty && partnersList.isNotEmpty) {
      for (final p in partnersList) {
        topInquiries.addAll(p.safeInquiries);
      }
    }

    if (campaign == null && partnersList.isNotEmpty) {
      final first = partnersList.first;
      campaign = {
        'company_name': first.brandName,
        'brand_name': first.brandName,
        'publication_status': first.publicationStatus,
        'valid_from': first.validFrom,
        'valid_to': first.validTo,
      };
      metrics ??= {
        'impressions': first.totalViews,
        'clicks': first.totalClicks,
        'unique_reach': first.uniqueViews,
        'ctr_percentage': first.ctrPercent,
        'callback_requests': first.callbackRequests,
      };
    }

    return AdvertiserDashboardModel(
      activePartners: (json['active_partners'] as num?)?.toInt() ?? partnersList.length,
      activeSubscriptions: (json['active_subscriptions'] as num?)?.toInt() ?? partnersList.length,
      companyName: campaign?['company_name']?.toString(),
      brandName: campaign?['brand_name']?.toString(),
      publicationStatus: campaign?['publication_status']?.toString(),
      validFrom: campaign?['valid_from']?.toString(),
      validTo: campaign?['valid_to']?.toString(),
      impressions: (metrics?['impressions'] ?? metrics?['total_views'] as num?)?.toInt() ?? 0,
      clicks: (metrics?['clicks'] ?? metrics?['total_clicks'] as num?)?.toInt() ?? 0,
      uniqueReach: (metrics?['unique_reach'] ?? metrics?['unique_views'] as num?)?.toInt() ?? 0,
      ctrPercentage: (metrics?['ctr_percentage'] ?? metrics?['ctr_percent'] as num?)?.toDouble() ?? 0.0,
      callbackRequests: (metrics?['callback_requests'] ?? metrics?['callback_requests_count'] ?? metrics?['total_leads'] as num?)?.toInt() ?? 0,
      inquiries: topInquiries,
      partners: partnersList,
    );
  }

  AdvertiserDashboardEntity toEntity() => AdvertiserDashboardEntity(
    activePartners: activePartners,
    activeSubscriptions: activeSubscriptions,
    companyName: companyName,
    brandName: brandName,
    publicationStatus: publicationStatus,
    validFrom: validFrom,
    validTo: validTo,
    impressions: impressions,
    clicks: clicks,
    uniqueReach: uniqueReach,
    ctrPercentage: ctrPercentage,
    callbackRequests: callbackRequests,
    inquiries: inquiries,
    partners: partners,
  );
}
