import '../../domain/entities/advertiser_package_entity.dart';

class AdvertiserPackageModel {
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

  const AdvertiserPackageModel({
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

  factory AdvertiserPackageModel.fromJson(Map<String, dynamic> json) {
    int duration = 1;
    if (json['duration_months'] != null) {
      duration = (json['duration_months'] as num).toInt();
    } else if (json['duration_days'] != null) {
      final days = (json['duration_days'] as num).toInt();
      duration = (days / 30).ceil().clamp(1, 12);
    }

    final rawFeatures = json['features'];
    final featuresList = <String>[];
    if (rawFeatures is List) {
      for (final f in rawFeatures) {
        if (f != null) featuresList.add(f.toString());
      }
    }

    return AdvertiserPackageModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Standard Advertiser',
      slug: json['slug']?.toString(),
      description: json['description']?.toString(),
      durationMonths: duration,
      price: (json['price'] as num?)?.toDouble() ?? 5000.0,
      currency: json['currency']?.toString() ?? 'INR',
      features: featuresList,
      bannerPlacement: json['banner_placement']?.toString(),
      maxBannerAssets: (json['max_banner_assets'] as num?)?.toInt() ?? 2,
      isActive: json['is_active'] == true || json['is_active'] == 1,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'slug': slug,
    'description': description,
    'duration_months': durationMonths,
    'price': price,
    'currency': currency,
    'features': features,
    'banner_placement': bannerPlacement,
    'max_banner_assets': maxBannerAssets,
    'is_active': isActive,
  };

  AdvertiserPackageEntity toEntity() => AdvertiserPackageEntity(
    id: id,
    name: name,
    slug: slug,
    description: description,
    durationMonths: durationMonths,
    price: price,
    currency: currency,
    features: features,
    bannerPlacement: bannerPlacement,
    maxBannerAssets: maxBannerAssets,
    isActive: isActive,
  );
}
