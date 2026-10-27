import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/create_advertiser_payment_order_usecase.dart';
import '../../domain/usecases/get_advertiser_packages_usecase.dart';
import '../../domain/usecases/get_brand_partner_application_usecase.dart';
import '../../domain/usecases/get_my_brand_partner_applications_usecase.dart';
import '../../domain/usecases/submit_brand_partner_application_usecase.dart';
import '../../domain/usecases/upload_brand_partner_asset_usecase.dart';
import '../../domain/usecases/verify_advertiser_payment_usecase.dart';
import '../../domain/usecases/verify_brand_partner_email_usecase.dart';
import 'brand_partner_event.dart';
import 'brand_partner_state.dart';

class BrandPartnerBloc extends Bloc<BrandPartnerEvent, BrandPartnerState> {
  final GetAdvertiserPackagesUseCase getPackagesUseCase;
  final SubmitBrandPartnerApplicationUseCase submitApplicationUseCase;
  final GetBrandPartnerApplicationUseCase getApplicationUseCase;
  final GetMyBrandPartnerApplicationsUseCase getMyApplicationsUseCase;
  final UploadBrandPartnerAssetUseCase uploadAssetUseCase;
  final CreateAdvertiserPaymentOrderUseCase createPaymentOrderUseCase;
  final VerifyAdvertiserPaymentUseCase verifyPaymentUseCase;
  final VerifyBrandPartnerEmailUseCase? verifyEmailUseCase;

  BrandPartnerBloc({
    required this.getPackagesUseCase,
    required this.submitApplicationUseCase,
    required this.getApplicationUseCase,
    required this.getMyApplicationsUseCase,
    required this.uploadAssetUseCase,
    required this.createPaymentOrderUseCase,
    required this.verifyPaymentUseCase,
    this.verifyEmailUseCase,
  }) : super(const BrandPartnerState()) {
    on<BrandPartnerPackagesFetchRequested>(_onPackagesFetchRequested);
    on<BrandPartnerPackageSelected>((e, emit) => emit(state.copyWith(selectedPackage: e.package)));
    on<BrandPartnerApplicationSubmitted>(_onApplicationSubmitted);
    on<BrandPartnerStatusCheckRequested>(_onStatusCheckRequested);
    on<BrandPartnerMyApplicationsFetchRequested>(_onMyApplicationsFetchRequested);
    on<BrandPartnerAssetUploadRequested>(_onAssetUploadRequested);
    on<BrandPartnerPaymentOrderRequested>(_onPaymentOrderRequested);
    on<BrandPartnerPaymentVerifyRequested>(_onPaymentVerifyRequested);
    on<BrandPartnerStepChanged>((e, emit) => emit(state.copyWith(currentStep: e.step)));
    on<BrandPartnerResetRequested>((e, emit) => emit(const BrandPartnerState()));
  }

  Future<void> _onPackagesFetchRequested(
      BrandPartnerPackagesFetchRequested event, Emitter<BrandPartnerState> emit) async {
    emit(state.copyWith(status: BrandPartnerStatus.loadingPackages, clearError: true));
    try {
      final pkgs = await getPackagesUseCase();
      final def = pkgs.firstWhere(
        (p) => p.durationMonths == 1,
        orElse: () => pkgs.isNotEmpty ? pkgs.first : state.selectedPackage!,
      );
      emit(state.copyWith(
        status: BrandPartnerStatus.packagesLoaded,
        packages: pkgs,
        selectedPackage: state.selectedPackage ?? def,
      ));
    } catch (e) {
      emit(state.copyWith(status: BrandPartnerStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _onApplicationSubmitted(
      BrandPartnerApplicationSubmitted event, Emitter<BrandPartnerState> emit) async {
    emit(state.copyWith(status: BrandPartnerStatus.submittingApplication, clearError: true));
    try {
      final app = await submitApplicationUseCase(event.data);
      if (event.logoPath?.isNotEmpty == true) {
        try { await uploadAssetUseCase(applicationId: app.id, assetType: 'logo', filePath: event.logoPath!); } catch (_) {}
      }
      if (event.bannerPath?.isNotEmpty == true) {
        try { await uploadAssetUseCase(applicationId: app.id, assetType: 'banner', filePath: event.bannerPath!); } catch (_) {}
      }
      emit(state.copyWith(status: BrandPartnerStatus.applicationSubmitted, application: app, successMessage: 'Application submitted for review.'));
    } catch (e) {
      emit(state.copyWith(status: BrandPartnerStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _onStatusCheckRequested(
      BrandPartnerStatusCheckRequested event, Emitter<BrandPartnerState> emit) async {
    try {
      final app = await getApplicationUseCase(event.applicationId);
      final cur = state.application;
      final merged = (app.applicationNumber.isEmpty && cur != null)
          ? app.copyWith(applicationNumber: cur.applicationNumber)
          : app;
      if (merged.isLive) {
        emit(state.copyWith(
          status: BrandPartnerStatus.paymentSuccess,
          application: merged,
        ));
      } else if (merged.isApprovedOnly) {
        emit(state.copyWith(
          status: BrandPartnerStatus.applicationApproved,
          application: merged,
        ));
      } else {
        emit(state.copyWith(application: merged));
      }
    } catch (_) {}
  }

  Future<void> _onMyApplicationsFetchRequested(
      BrandPartnerMyApplicationsFetchRequested event, Emitter<BrandPartnerState> emit) async {
    emit(state.copyWith(status: BrandPartnerStatus.loadingMyApplications, clearError: true));
    try {
      final list = await getMyApplicationsUseCase();
      emit(state.copyWith(status: BrandPartnerStatus.myApplicationsLoaded, myApplications: list));
    } catch (e) {
      emit(state.copyWith(status: BrandPartnerStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _onAssetUploadRequested(
      BrandPartnerAssetUploadRequested event, Emitter<BrandPartnerState> emit) async {
    if (state.application == null) return;
    emit(state.copyWith(status: BrandPartnerStatus.uploadingAsset));
    try {
      final a = await uploadAssetUseCase(applicationId: state.application!.id, assetType: event.assetType, filePath: event.filePath);
      emit(event.assetType == 'logo' ? state.copyWith(status: BrandPartnerStatus.assetUploaded, uploadedLogo: a) : state.copyWith(status: BrandPartnerStatus.assetUploaded, uploadedBanner: a));
    } catch (e) {
      emit(state.copyWith(status: BrandPartnerStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _onPaymentOrderRequested(
      BrandPartnerPaymentOrderRequested event, Emitter<BrandPartnerState> emit) async {
    final appId = event.applicationId ?? state.application?.id;
    if (appId == null) return;
    emit(state.copyWith(status: BrandPartnerStatus.creatingOrder, clearError: true));
    try {
      final order = await createPaymentOrderUseCase(appId);
      emit(state.copyWith(status: BrandPartnerStatus.orderCreated, paymentOrder: order));
    } catch (e) {
      emit(state.copyWith(status: BrandPartnerStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _onPaymentVerifyRequested(
      BrandPartnerPaymentVerifyRequested event, Emitter<BrandPartnerState> emit) async {
    emit(state.copyWith(status: BrandPartnerStatus.verifyingPayment, clearError: true));
    try {
      final r = await verifyPaymentUseCase(
        paymentId: event.paymentId, razorpayOrderId: event.razorpayOrderId,
        razorpayPaymentId: event.razorpayPaymentId, razorpaySignature: event.razorpaySignature,
      );
      emit(state.copyWith(status: BrandPartnerStatus.paymentSuccess, paymentResult: r, currentStep: 3, successMessage: 'Payment verified!'));
    } catch (e) {
      emit(state.copyWith(status: BrandPartnerStatus.failure, errorMessage: e.toString()));
    }
  }
}
