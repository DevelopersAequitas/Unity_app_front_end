import '../../domain/entities/brand_partner_application_entity.dart';

class BrandPartnerApplicationModel {
  final String id;
  final String applicationNumber;
  final String status;
  final String? verificationCode;
  final String? createdAt;
  final String? emailVerifiedAt;

  final String? companyName;
  final String? brandName;
  final String? packageName;
  final double? price;
  final String? paymentStatus;
  final bool isPaid;
  final String? subscriptionId;
  final bool isPublished;
  final String? publicationStatus;
  final String? startDate;
  final String? endDate;
  final String? nextAction;

  const BrandPartnerApplicationModel({
    required this.id,
    required this.applicationNumber,
    required this.status,
    this.verificationCode,
    this.createdAt,
    this.emailVerifiedAt,
    this.companyName,
    this.brandName,
    this.packageName,
    this.price,
    this.paymentStatus,
    this.isPaid = false,
    this.subscriptionId,
    this.isPublished = false,
    this.publicationStatus,
    this.startDate,
    this.endDate,
    this.nextAction,
  });

  factory BrandPartnerApplicationModel.fromJson(Map<String, dynamic> json) {
    final statusVal = (json['status'] ?? json['application_status'])
            ?.toString() ??
        'submitted';
    final paymentStatus = (json['payment_status'] ??
            (json['payment'] is Map ? json['payment']['status'] : null) ??
            (json['subscription'] is Map
                ? json['subscription']['status']
                : null) ??
            json['subscription_status'])
        ?.toString();
    final isPaid = json['is_paid'] == true ||
        json['paid'] == true ||
        (paymentStatus != null &&
            (paymentStatus.toLowerCase() == 'paid' ||
                paymentStatus.toLowerCase() == 'captured' ||
                paymentStatus.toLowerCase() == 'completed' ||
                paymentStatus.toLowerCase() == 'active')) ||
        statusVal.toLowerCase() == 'active' ||
        statusVal.toLowerCase() == 'paid' ||
        statusVal.toLowerCase() == 'completed' ||
        statusVal.toLowerCase() == 'published' ||
        statusVal.toLowerCase() == 'live';

    final pubStatus = (json['publication_status'] ??
            (json['subscription'] is Map
                ? json['subscription']['publication_status']
                : null))
        ?.toString();
    final isPublished = json['is_published'] == true ||
        (pubStatus != null && pubStatus.toLowerCase() == 'published') ||
        statusVal.toLowerCase() == 'published' ||
        statusVal.toLowerCase() == 'active';

    final startDate = (json['start_date'] ??
            json['preferred_start_date'] ??
            json['valid_from'])
        ?.toString();
    final endDate = (json['end_date'] ??
            json['expiry_date'] ??
            json['valid_to'])
        ?.toString();
    final nextAction = json['next_action']?.toString();

    final pkg = json['package'] is Map<String, dynamic>
        ? json['package'] as Map<String, dynamic>
        : null;
    final comp = json['company'] is Map<String, dynamic>
        ? json['company'] as Map<String, dynamic>
        : null;

    return BrandPartnerApplicationModel(
      id: (json['id'] ?? json['application_id'])?.toString() ?? '',
      applicationNumber: (json['application_number'] ??
              json['application_no'] ??
              json['application_number_formatted'])
          ?.toString() ??
          '',
      status: statusVal,
      verificationCode:
          (json['verification_code'] ?? json['code'])?.toString(),
      createdAt: json['created_at']?.toString(),
      emailVerifiedAt: json['email_verified_at']?.toString(),
      companyName:
          (comp?['company_name'] ?? json['company_name'])?.toString(),
      brandName: (comp?['brand_name'] ?? json['brand_name'])?.toString(),
      packageName: (pkg?['name'] ?? json['package_name'])?.toString(),
      price: double.tryParse((pkg?['price'] ??
              json['amount_due'] ??
              json['amount'] ??
              json['price'] ??
              '')
          ?.toString() ??
          ''),
      paymentStatus: paymentStatus,
      isPaid: isPaid,
      subscriptionId: (json['subscription_id'] ??
              (json['subscription'] is Map
                  ? json['subscription']['id']
                  : null))
          ?.toString(),
      isPublished: isPublished,
      publicationStatus: pubStatus,
      startDate: startDate,
      endDate: endDate,
      nextAction: nextAction,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'application_number': applicationNumber,
        'status': status,
        'verification_code': verificationCode,
        'created_at': createdAt,
        'email_verified_at': emailVerifiedAt,
        'company_name': companyName,
        'brand_name': brandName,
        'package_name': packageName,
        'price': price,
        'payment_status': paymentStatus,
        'is_paid': isPaid,
        'subscription_id': subscriptionId,
        'is_published': isPublished,
        'publication_status': publicationStatus,
        'start_date': startDate,
        'end_date': endDate,
        'next_action': nextAction,
      };

  bool get isPublishedLive =>
      isPublished ||
      (publicationStatus != null &&
          publicationStatus!.toLowerCase() == 'published') ||
      status.toLowerCase() == 'active' ||
      status.toLowerCase() == 'published';

  bool get isPaidPendingPublish => isPaid && !isPublishedLive;

  bool get isLive => isPublishedLive;

  BrandPartnerApplicationModel copyWith({
    String? id,
    String? applicationNumber,
    String? status,
    String? verificationCode,
    String? createdAt,
    String? emailVerifiedAt,
    String? companyName,
    String? brandName,
    String? packageName,
    double? price,
    String? paymentStatus,
    bool? isPaid,
    String? subscriptionId,
    bool? isPublished,
    String? publicationStatus,
    String? startDate,
    String? endDate,
    String? nextAction,
  }) =>
      BrandPartnerApplicationModel(
        id: id ?? this.id,
        applicationNumber: applicationNumber ?? this.applicationNumber,
        status: status ?? this.status,
        verificationCode: verificationCode ?? this.verificationCode,
        createdAt: createdAt ?? this.createdAt,
        emailVerifiedAt: emailVerifiedAt ?? this.emailVerifiedAt,
        companyName: companyName ?? this.companyName,
        brandName: brandName ?? this.brandName,
        packageName: packageName ?? this.packageName,
        price: price ?? this.price,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        isPaid: isPaid ?? this.isPaid,
        subscriptionId: subscriptionId ?? this.subscriptionId,
        isPublished: isPublished ?? this.isPublished,
        publicationStatus: publicationStatus ?? this.publicationStatus,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        nextAction: nextAction ?? this.nextAction,
      );

  BrandPartnerApplicationEntity toEntity() => BrandPartnerApplicationEntity(
        id: id,
        applicationNumber: applicationNumber,
        status: status,
        verificationCode: verificationCode,
        createdAt: createdAt,
        emailVerifiedAt: emailVerifiedAt,
        companyName: companyName,
        brandName: brandName,
        packageName: packageName,
        price: price,
        paymentStatus: paymentStatus,
        isPaid: isPaid,
        subscriptionId: subscriptionId,
        isPublished: isPublished,
        publicationStatus: publicationStatus,
        startDate: startDate,
        endDate: endDate,
        nextAction: nextAction,
      );
}
