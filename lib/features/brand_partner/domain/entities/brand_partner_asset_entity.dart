import 'package:equatable/equatable.dart';

class BrandPartnerAssetEntity extends Equatable {
  final String assetId;
  final String assetType;
  final String filePath;
  final String fileUrl;
  final int? fileSizeBytes;
  final String reviewStatus;

  const BrandPartnerAssetEntity({
    required this.assetId,
    required this.assetType,
    required this.filePath,
    required this.fileUrl,
    this.fileSizeBytes,
    this.reviewStatus = 'pending_review',
  });

  @override
  List<Object?> get props => [
    assetId,
    assetType,
    filePath,
    fileUrl,
    fileSizeBytes,
    reviewStatus,
  ];
}
