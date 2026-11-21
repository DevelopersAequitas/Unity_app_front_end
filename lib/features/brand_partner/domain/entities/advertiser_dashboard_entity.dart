import 'package:equatable/equatable.dart';
import 'brand_partner_inquiry_entity.dart';

class AdvertiserPartnerItem extends Equatable {
  final String? brandPartnerId;
  final String? applicationId;
  final String? subscriptionId;
  final String? brandName;
  final String? subscriptionStatus;
  final String? publicationStatus;
  final String? validFrom;
  final String? validTo;
  final int totalViews;
  final int uniqueViews;
  final int totalClicks;
  final int uniqueClicks;
  final double ctrPercent;
  final int callbackRequests;
  final List<BrandPartnerInquiryEntity>? inquiries;

  List<BrandPartnerInquiryEntity> get safeInquiries => inquiries ?? const [];

  const AdvertiserPartnerItem({
    this.brandPartnerId,
    this.applicationId,
    this.subscriptionId,
    this.brandName,
    this.subscriptionStatus,
    this.publicationStatus,
    this.validFrom,
    this.validTo,
    this.totalViews = 0,
    this.uniqueViews = 0,
    this.totalClicks = 0,
    this.uniqueClicks = 0,
    this.ctrPercent = 0.0,
    this.callbackRequests = 0,
    this.inquiries,
  });

  @override
  List<Object?> get props => [
    brandPartnerId,
    applicationId,
    subscriptionId,
    brandName,
    subscriptionStatus,
    publicationStatus,
    validFrom,
    validTo,
    totalViews,
    uniqueViews,
    totalClicks,
    uniqueClicks,
    ctrPercent,
    callbackRequests,
    inquiries,
  ];
}

class AdvertiserDashboardEntity extends Equatable {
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

  const AdvertiserDashboardEntity({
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

  AdvertiserPartnerItem? findPartnerForApplication(String? applicationId) {
    if (applicationId == null || applicationId.isEmpty) {
      return partners.isNotEmpty ? partners.first : null;
    }
    try {
      return partners.firstWhere((p) => p.applicationId == applicationId);
    } catch (_) {
      return partners.isNotEmpty ? partners.first : null;
    }
  }

  @override
  List<Object?> get props => [
    activePartners,
    activeSubscriptions,
    companyName,
    brandName,
    publicationStatus,
    validFrom,
    validTo,
    impressions,
    clicks,
    uniqueReach,
    ctrPercentage,
    callbackRequests,
    inquiries,
    partners,
  ];
}
