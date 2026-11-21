import 'package:equatable/equatable.dart';

class BrandPartnerApplicationEntity extends Equatable {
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

  const BrandPartnerApplicationEntity({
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

  bool get isPublishedLive =>
      isPublished ||
      (publicationStatus != null &&
          publicationStatus!.toLowerCase() == 'published') ||
      status.toLowerCase() == 'active' ||
      status.toLowerCase() == 'published';

  bool get isPaidPendingPublish => isPaid && !isPublishedLive;

  bool get isLive => isPublishedLive;

  bool get isPaymentPending =>
      !isPaid &&
      (status.toLowerCase().contains('approved') ||
          status.toLowerCase().contains('pending_payment') ||
          (paymentStatus != null &&
              paymentStatus!.toLowerCase() == 'pending') ||
          (nextAction != null &&
              nextAction!.toLowerCase().contains('payment')));

  bool get isApprovedOnly => isPaymentPending;

  bool get isUnderReview =>
      !isLive && !isPaidPendingPublish && !isPaymentPending;

  BrandPartnerApplicationEntity copyWith({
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
      BrandPartnerApplicationEntity(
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

  @override
  List<Object?> get props => [
        id,
        applicationNumber,
        status,
        verificationCode,
        createdAt,
        emailVerifiedAt,
        companyName,
        brandName,
        packageName,
        price,
        paymentStatus,
        isPaid,
        subscriptionId,
        isPublished,
        publicationStatus,
        startDate,
        endDate,
        nextAction,
      ];
}
