import 'package:equatable/equatable.dart';
import '../../domain/entities/register_params.dart';

sealed class RegisterEvent extends Equatable {
  const RegisterEvent();

  @override
  List<Object?> get props => [];
}

class RegisterDraftLoadRequested extends RegisterEvent {
  const RegisterDraftLoadRequested();
}

class RegisterStepChanged extends RegisterEvent {
  final int step;
  const RegisterStepChanged(this.step);

  @override
  List<Object?> get props => [step];
}

class RegisterDraftSaveRequested extends RegisterEvent {
  final RegisterParams params;
  const RegisterDraftSaveRequested(this.params);

  @override
  List<Object?> get props => [params];
}

class RegisterMainCategoriesRequested extends RegisterEvent {
  const RegisterMainCategoriesRequested();
}

class RegisterSubcategoriesRequested extends RegisterEvent {
  final dynamic parentId;
  const RegisterSubcategoriesRequested(this.parentId);

  @override
  List<Object?> get props => [parentId];
}

class RegisterReferralCodeValidationRequested extends RegisterEvent {
  final String code;
  const RegisterReferralCodeValidationRequested(this.code);

  @override
  List<Object?> get props => [code];
}

class RegisterReferralCodeCleared extends RegisterEvent {
  const RegisterReferralCodeCleared();
}

class RegisterStep1Submitted extends RegisterEvent {
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String countryCode;
  final String dob;
  final String? profilePhotoId;
  final String? cityId;
  final String city;
  final String? linkedInCode;
  final String? linkedInToken;
  final String? linkedInRedirectUri;

  /// When true (single-step signup) the account is created right after
  /// step-1 validation instead of moving to the business step.
  final bool registerImmediately;
  final String? referralCode;
  final String? phoneVerificationToken;

  const RegisterStep1Submitted({
    this.phoneVerificationToken,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.countryCode,
    required this.dob,
    this.profilePhotoId,
    this.cityId,
    required this.city,
    this.linkedInCode,
    this.linkedInToken,
    this.linkedInRedirectUri,
    this.registerImmediately = false,
    this.referralCode,
  });

  @override
  List<Object?> get props => [
    firstName,
    lastName,
    email,
    phone,
    countryCode,
    dob,
    profilePhotoId,
    cityId,
    city,
    linkedInCode,
    linkedInToken,
    linkedInRedirectUri,
    registerImmediately,
    referralCode,
    phoneVerificationToken,
  ];
}

class RegisterStep2Submitted extends RegisterEvent {
  final String companyName;
  final String? designation;
  final int? mainCategoryId;
  final String? mainCategoryName;
  final int? categoryId;
  final String? categoryName;
  final int? level1Id;
  final int? level2Id;
  final int? level3Id;
  final int? level4Id;
  final bool isOtherCategory;
  final String? otherCategoryName;
  final String companyAddress;
  final String? referralCode;
  final double? latitude;
  final double? longitude;
  final String? linkedInCode;
  final String? linkedInToken;
  final String? linkedInRedirectUri;

  const RegisterStep2Submitted({
    required this.companyName,
    this.designation,
    this.mainCategoryId,
    this.mainCategoryName,
    this.categoryId,
    this.categoryName,
    this.level1Id,
    this.level2Id,
    this.level3Id,
    this.level4Id,
    this.isOtherCategory = false,
    this.otherCategoryName,
    required this.companyAddress,
    this.referralCode,
    this.latitude,
    this.longitude,
    this.linkedInCode,
    this.linkedInToken,
    this.linkedInRedirectUri,
  });

  @override
  List<Object?> get props => [
    companyName,
    designation,
    mainCategoryId,
    mainCategoryName,
    categoryId,
    categoryName,
    level1Id,
    level2Id,
    level3Id,
    level4Id,
    isOtherCategory,
    otherCategoryName,
    companyAddress,
    referralCode,
    latitude,
    longitude,
    linkedInCode,
    linkedInToken,
    linkedInRedirectUri,
  ];
}

class RegisterLinkedInSubmitted extends RegisterEvent {
  final String companyName;
  final String? designation;
  final int? mainCategoryId;
  final String? mainCategoryName;
  final int? categoryId;
  final String? categoryName;
  final bool isOtherCategory;
  final String? otherCategoryName;
  final String? referralCode;
  final String? profilePhotoUrl;
  final String? linkedInCode;
  final String? linkedInToken;
  final String? linkedInRedirectUri;

  const RegisterLinkedInSubmitted({
    required this.companyName,
    this.designation,
    this.mainCategoryId,
    this.mainCategoryName,
    this.categoryId,
    this.categoryName,
    this.isOtherCategory = false,
    this.otherCategoryName,
    this.referralCode,
    this.profilePhotoUrl,
    this.linkedInCode,
    this.linkedInToken,
    this.linkedInRedirectUri,
  });

  @override
  List<Object?> get props => [
    companyName,
    designation,
    mainCategoryId,
    mainCategoryName,
    categoryId,
    categoryName,
    isOtherCategory,
    otherCategoryName,
    referralCode,
    profilePhotoUrl,
    linkedInCode,
    linkedInToken,
    linkedInRedirectUri,
  ];
}

class RegisterPreviousStepRequested extends RegisterEvent {
  const RegisterPreviousStepRequested();
}

class RegisterResetState extends RegisterEvent {
  const RegisterResetState();
}
