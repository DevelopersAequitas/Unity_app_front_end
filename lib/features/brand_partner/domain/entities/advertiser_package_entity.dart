import 'package:equatable/equatable.dart';

class AdvertiserPackageEntity extends Equatable {
  final String id;
  final String name;
  final String? slug;
  final String? description;
  final int durationMonths;
  final double price;
  final String currency;
  final List<String> features;
  final String? bannerPlacement;
  final int maxBannerAssets;
  final bool isActive;

  const AdvertiserPackageEntity({
    required this.id,
    required this.name,
    this.slug,
    this.description,
    required this.durationMonths,
    required this.price,
    this.currency = 'INR',
    this.features = const [],
    this.bannerPlacement,
    this.maxBannerAssets = 2,
    this.isActive = true,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    slug,
    description,
    durationMonths,
    price,
    currency,
    features,
    bannerPlacement,
    maxBannerAssets,
    isActive,
  ];
}
