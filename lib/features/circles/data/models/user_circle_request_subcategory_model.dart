import '../../domain/entities/user_circle_request_subcategory_entity.dart';

class UserCircleRequestSubcategoryModel
    extends UserCircleRequestSubcategoryEntity {
  const UserCircleRequestSubcategoryModel({
    required super.id,
    required super.categoryId,
    required super.name,
    super.slug,
    super.isLocked = false,
    super.lockedBy,
    super.isSelectable = true,
  });

  factory UserCircleRequestSubcategoryModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'] is num
        ? (json['id'] as num).toInt()
        : int.tryParse(json['id']?.toString() ?? '') ?? 0;
    final catId = json['category_id'] is num
        ? (json['category_id'] as num).toInt()
        : int.tryParse(json['category_id']?.toString() ?? '') ?? 0;

    return UserCircleRequestSubcategoryModel(
      id: id,
      categoryId: catId,
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString(),
      isLocked: json['is_locked'] == true,
      lockedBy: json['locked_by']?.toString(),
      isSelectable: json['is_selectable'] != false,
    );
  }
}

class UserCircleRequestSubcategoriesResultModel
    extends UserCircleRequestSubcategoriesResultEntity {
  const UserCircleRequestSubcategoriesResultModel({
    required super.categoryId,
    required super.categoryName,
    super.total = 0,
    super.lockedCount = 0,
    super.items = const [],
  });

  factory UserCircleRequestSubcategoriesResultModel.fromJson(
      Map<String, dynamic> json) {
    final catId = json['category_id'] is num
        ? (json['category_id'] as num).toInt()
        : int.tryParse(json['category_id']?.toString() ?? '') ?? 0;

    final rawItems = json['items'];
    final List<UserCircleRequestSubcategoryModel> items = [];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map<String, dynamic>) {
          items.add(UserCircleRequestSubcategoryModel.fromJson(item));
        }
      }
    }

    return UserCircleRequestSubcategoriesResultModel(
      categoryId: catId,
      categoryName: json['category_name']?.toString() ?? '',
      total: json['total'] is num
          ? (json['total'] as num).toInt()
          : int.tryParse(json['total']?.toString() ?? '') ?? items.length,
      lockedCount: json['locked_count'] is num
          ? (json['locked_count'] as num).toInt()
          : int.tryParse(json['locked_count']?.toString() ?? '') ?? 0,
      items: items,
    );
  }
}

