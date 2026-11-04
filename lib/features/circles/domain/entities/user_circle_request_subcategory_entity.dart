import 'package:equatable/equatable.dart';

class UserCircleRequestSubcategoryEntity extends Equatable {
  final int id;
  final int categoryId;
  final String name;
  final String? slug;
  final bool isLocked;
  final String? lockedBy;
  final bool isSelectable;

  const UserCircleRequestSubcategoryEntity({
    required this.id,
    required this.categoryId,
    required this.name,
    this.slug,
    this.isLocked = false,
    this.lockedBy,
    this.isSelectable = true,
  });

  @override
  List<Object?> get props => [
        id,
        categoryId,
        name,
        slug,
        isLocked,
        lockedBy,
        isSelectable,
      ];
}

class UserCircleRequestSubcategoriesResultEntity extends Equatable {
  final int categoryId;
  final String categoryName;
  final int total;
  final int lockedCount;
  final List<UserCircleRequestSubcategoryEntity> items;

  const UserCircleRequestSubcategoriesResultEntity({
    required this.categoryId,
    required this.categoryName,
    this.total = 0,
    this.lockedCount = 0,
    this.items = const [],
  });

  @override
  List<Object?> get props => [categoryId, categoryName, total, lockedCount, items];
}

