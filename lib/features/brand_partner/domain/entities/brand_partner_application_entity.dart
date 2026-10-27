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
  });

  bool get isLive =>
      isPaid ||
      status.toLowerCase().contains('active') ||
      status.toLowerCase().contains('published') ||
      status.toLowerCase().contains('paid') ||
      status.toLowerCase().contains('completed') ||
      status.toLowerCase().contains('live');

  bool get isApprovedOnly =>
      !isLive &&
      (status.toLowerCase().contains('approved') ||
          status.toLowerCase().contains('pending_payment'));

  bool get isUnderReview => !isLive && !isApprovedOnly;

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
  }) => BrandPartnerApplicationEntity(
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
  ];
}
