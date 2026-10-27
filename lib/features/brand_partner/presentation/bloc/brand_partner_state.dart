import 'package:equatable/equatable.dart';
import '../../domain/entities/advertiser_package_entity.dart';
import '../../domain/entities/advertiser_payment_order_entity.dart';
import '../../domain/entities/advertiser_payment_result_entity.dart';
import '../../domain/entities/brand_partner_application_entity.dart';
import '../../domain/entities/brand_partner_asset_entity.dart';

enum BrandPartnerStatus {
  initial,
  loadingPackages,
  packagesLoaded,
  submittingApplication,
  applicationSubmitted,
  checkingStatus,
  applicationApproved,
  uploadingAsset,
  assetUploaded,
  creatingOrder,
  orderCreated,
  verifyingPayment,
  paymentSuccess,
  loadingMyApplications,
  myApplicationsLoaded,
  failure,
}

class BrandPartnerState extends Equatable {
  final BrandPartnerStatus status;
  final List<AdvertiserPackageEntity> packages;
  final AdvertiserPackageEntity? selectedPackage;
  final int currentStep;
  final BrandPartnerApplicationEntity? application;
  final List<BrandPartnerApplicationEntity> myApplications;
  final BrandPartnerAssetEntity? uploadedLogo;
  final BrandPartnerAssetEntity? uploadedBanner;
  final AdvertiserPaymentOrderEntity? paymentOrder;
  final AdvertiserPaymentResultEntity? paymentResult;
  final String? errorMessage;
  final String? successMessage;

  const BrandPartnerState({
    this.status = BrandPartnerStatus.initial,
    this.packages = const [],
    this.selectedPackage,
    this.currentStep = 0,
    this.application,
    this.myApplications = const [],
    this.uploadedLogo,
    this.uploadedBanner,
    this.paymentOrder,
    this.paymentResult,
    this.errorMessage,
    this.successMessage,
  });

  BrandPartnerState copyWith({
    BrandPartnerStatus? status,
    List<AdvertiserPackageEntity>? packages,
    AdvertiserPackageEntity? selectedPackage,
    int? currentStep,
    BrandPartnerApplicationEntity? application,
    List<BrandPartnerApplicationEntity>? myApplications,
    BrandPartnerAssetEntity? uploadedLogo,
    BrandPartnerAssetEntity? uploadedBanner,
    AdvertiserPaymentOrderEntity? paymentOrder,
    AdvertiserPaymentResultEntity? paymentResult,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
  }) => BrandPartnerState(
    status: status ?? this.status,
    packages: packages ?? this.packages,
    selectedPackage: selectedPackage ?? this.selectedPackage,
    currentStep: currentStep ?? this.currentStep,
    application: application ?? this.application,
    myApplications: myApplications ?? this.myApplications,
    uploadedLogo: uploadedLogo ?? this.uploadedLogo,
    uploadedBanner: uploadedBanner ?? this.uploadedBanner,
    paymentOrder: paymentOrder ?? this.paymentOrder,
    paymentResult: paymentResult ?? this.paymentResult,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    successMessage: successMessage ?? this.successMessage,
  );

  @override
  List<Object?> get props => [
    status, packages, selectedPackage, currentStep, application, myApplications,
    uploadedLogo, uploadedBanner, paymentOrder, paymentResult, errorMessage, successMessage,
  ];
}
