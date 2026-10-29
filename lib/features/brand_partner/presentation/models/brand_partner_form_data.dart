import 'package:equatable/equatable.dart';

class BrandPartnerFormData extends Equatable {
  final String companyName;
  final String brandName;
  final String contactPersonName;
  final String email;
  final String mobileNumber;
  final String? websiteUrl;
  final String campaignTitle;
  final String campaignDescription;
  final String? logoPath;
  final String? bannerPath;

  const BrandPartnerFormData({
    required this.companyName,
    required this.brandName,
    required this.contactPersonName,
    required this.email,
    required this.mobileNumber,
    this.websiteUrl,
    required this.campaignTitle,
    required this.campaignDescription,
    this.logoPath,
    this.bannerPath,
  });

  @override
  List<Object?> get props => [
        companyName,
        brandName,
        contactPersonName,
        email,
        mobileNumber,
        websiteUrl,
        campaignTitle,
        campaignDescription,
        logoPath,
        bannerPath,
      ];
}
