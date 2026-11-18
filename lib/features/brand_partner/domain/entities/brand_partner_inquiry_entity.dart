import 'package:equatable/equatable.dart';

class BrandPartnerInquiryEntity extends Equatable {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String message;
  final String? createdAt;
  final String? status;

  const BrandPartnerInquiryEntity({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.message,
    this.createdAt,
    this.status,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    phone,
    email,
    message,
    createdAt,
    status,
  ];
}
