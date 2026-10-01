import 'package:equatable/equatable.dart';
import 'circle_category_entity.dart';

class CircleSubcategoriesResult extends Equatable {
  final List<CircleCategoryEntity> categories;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final bool hasMore;

  const CircleSubcategoriesResult({
    required this.categories,
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage = 30,
    this.total = 0,
    this.hasMore = false,
  });

  @override
  List<Object?> get props => [
        categories,
        currentPage,
        lastPage,
        perPage,
        total,
        hasMore,
      ];
}
