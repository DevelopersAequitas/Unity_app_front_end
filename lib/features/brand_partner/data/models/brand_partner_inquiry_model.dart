import '../../domain/entities/brand_partner_inquiry_entity.dart';

class BrandPartnerInquiryModel extends BrandPartnerInquiryEntity {
  const BrandPartnerInquiryModel({
    required super.id,
    required super.name,
    required super.phone,
    required super.email,
    required super.message,
    super.createdAt,
    super.status,
  });

  factory BrandPartnerInquiryModel.fromJson(Map<String, dynamic> json) {
    return BrandPartnerInquiryModel(
      id: (json['id'] ?? json['inquiry_id'] ?? '').toString(),
      name: (json['name'] ?? json['user_name'] ?? json['applicant_name'] ?? 'Peer').toString(),
      phone: (json['phone'] ?? json['phone_number'] ?? json['mobile_number'] ?? '').toString(),
      email: (json['email'] ?? json['user_email'] ?? '').toString(),
      message: (json['message'] ?? json['requirement'] ?? json['notes'] ?? '').toString(),
      createdAt: json['created_at']?.toString(),
      status: json['status']?.toString(),
    );
  }

  BrandPartnerInquiryEntity toEntity() => BrandPartnerInquiryEntity(
    id: id,
    name: name,
    phone: phone,
    email: email,
    message: message,
    createdAt: createdAt,
    status: status,
  );
}
