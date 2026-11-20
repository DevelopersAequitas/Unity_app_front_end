import 'package:equatable/equatable.dart';

class TimelineAuthorEntity extends Equatable {
  final String id;
  final String displayName;
  final String? firstName;
  final String? lastName;
  final String? profilePhotoUrl;
  final bool isVerified;
  final String? designation;
  final String? companyName;
  final String? level4Category;
  final String? city;
  final bool isPro;
  final int? lifeImpactedCount;

  const TimelineAuthorEntity({
    required this.id,
    required this.displayName,
    this.firstName,
    this.lastName,
    this.profilePhotoUrl,
    this.isVerified = false,
    this.designation,
    this.companyName,
    this.level4Category,
    this.city,
    this.isPro = false,
    this.lifeImpactedCount,
  });

  bool get isGenie {
    final lowerName = displayName.toLowerCase();
    final isSystemAccount =
        (companyName == null || companyName!.isEmpty) &&
        (designation == null || designation!.isEmpty) &&
        (level4Category == null || level4Category!.isEmpty);
    return lowerName.contains('genie') ||
        lowerName.contains('peers global') ||
        (isSystemAccount && lowerName.contains('peers'));
  }

  @override
  List<Object?> get props => [
    id,
    displayName,
    firstName,
    lastName,
    profilePhotoUrl,
    isVerified,
    designation,
    companyName,
    level4Category,
    city,
    isPro,
    lifeImpactedCount,
  ];
}
