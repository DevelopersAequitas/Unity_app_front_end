import 'package:equatable/equatable.dart';

class StoreCategoryEntity extends Equatable {
  final String id;
  final String name;
  final String slug;
  final String description;
  final String iconUrl;
  final String imageUrl;
  final int displayOrder;
  final bool isActive;
  final int productsCount;

  const StoreCategoryEntity({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.iconUrl,
    required this.imageUrl,
    required this.displayOrder,
    required this.isActive,
    required this.productsCount,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        slug,
        description,
        iconUrl,
        imageUrl,
        displayOrder,
        isActive,
        productsCount,
      ];
}
