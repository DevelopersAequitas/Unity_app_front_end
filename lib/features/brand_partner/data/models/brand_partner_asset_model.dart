import '../../domain/entities/brand_partner_asset_entity.dart';

class BrandPartnerAssetModel {
  final String assetId;
  final String assetType;
  final String filePath;
  final String fileUrl;
  final int? fileSizeBytes;
  final String reviewStatus;

  const BrandPartnerAssetModel({
    required this.assetId,
    required this.assetType,
    required this.filePath,
    required this.fileUrl,
    this.fileSizeBytes,
    this.reviewStatus = 'pending_review',
  });

  factory BrandPartnerAssetModel.fromJson(Map<String, dynamic> json) {
    return BrandPartnerAssetModel(
      assetId: json['asset_id']?.toString() ?? json['id']?.toString() ?? '',
      assetType: json['asset_type']?.toString() ?? 'logo',
      filePath: json['file_path']?.toString() ?? '',
      fileUrl: json['file_url']?.toString() ?? '',
      fileSizeBytes: (json['file_size_bytes'] as num?)?.toInt(),
      reviewStatus: json['review_status']?.toString() ?? 'pending_review',
    );
  }

  Map<String, dynamic> toJson() => {
    'asset_id': assetId,
    'asset_type': assetType,
    'file_path': filePath,
    'file_url': fileUrl,
    'file_size_bytes': fileSizeBytes,
    'review_status': reviewStatus,
  };

  BrandPartnerAssetEntity toEntity() => BrandPartnerAssetEntity(
    assetId: assetId,
    assetType: assetType,
    filePath: filePath,
    fileUrl: fileUrl,
    fileSizeBytes: fileSizeBytes,
    reviewStatus: reviewStatus,
  );
}
