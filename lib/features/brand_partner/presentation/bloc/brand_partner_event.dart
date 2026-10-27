import 'package:equatable/equatable.dart';
import '../../domain/entities/advertiser_package_entity.dart';

abstract class BrandPartnerEvent extends Equatable {
  const BrandPartnerEvent();

  @override
  List<Object?> get props => [];
}

class BrandPartnerPackagesFetchRequested extends BrandPartnerEvent {
  const BrandPartnerPackagesFetchRequested();
}

class BrandPartnerPackageSelected extends BrandPartnerEvent {
  final AdvertiserPackageEntity package;

  const BrandPartnerPackageSelected(this.package);

  @override
  List<Object?> get props => [package];
}

class BrandPartnerApplicationSubmitted extends BrandPartnerEvent {
  final Map<String, dynamic> data;
  final String? logoPath;
  final String? bannerPath;

  const BrandPartnerApplicationSubmitted({
    required this.data,
    this.logoPath,
    this.bannerPath,
  });

  @override
  List<Object?> get props => [data, logoPath, bannerPath];
}

class BrandPartnerStatusCheckRequested extends BrandPartnerEvent {
  final String applicationId;

  const BrandPartnerStatusCheckRequested(this.applicationId);

  @override
  List<Object?> get props => [applicationId];
}

class BrandPartnerAssetUploadRequested extends BrandPartnerEvent {
  final String assetType;
  final String filePath;

  const BrandPartnerAssetUploadRequested({
    required this.assetType,
    required this.filePath,
  });

  @override
  List<Object?> get props => [assetType, filePath];
}

class BrandPartnerPaymentOrderRequested extends BrandPartnerEvent {
  final String? applicationId;
  const BrandPartnerPaymentOrderRequested([this.applicationId]);
  @override
  List<Object?> get props => [applicationId];
}

class BrandPartnerPaymentVerifyRequested extends BrandPartnerEvent {
  final String paymentId;
  final String razorpayOrderId;
  final String razorpayPaymentId;
  final String razorpaySignature;

  const BrandPartnerPaymentVerifyRequested({
    required this.paymentId,
    required this.razorpayOrderId,
    required this.razorpayPaymentId,
    required this.razorpaySignature,
  });

  @override
  List<Object?> get props => [paymentId, razorpayOrderId, razorpayPaymentId, razorpaySignature];
}

class BrandPartnerStepChanged extends BrandPartnerEvent {
  final int step;
  const BrandPartnerStepChanged(this.step);
  @override
  List<Object?> get props => [step];
}

class BrandPartnerMyApplicationsFetchRequested extends BrandPartnerEvent {
  const BrandPartnerMyApplicationsFetchRequested();
}

class BrandPartnerResetRequested extends BrandPartnerEvent {
  const BrandPartnerResetRequested();
}
