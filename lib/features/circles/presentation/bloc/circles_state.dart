import 'package:equatable/equatable.dart';
import '../../domain/entities/circle_category_entity.dart';
import '../../domain/entities/circle_entity.dart';
import '../../domain/entities/circle_join_request_entity.dart';

enum CirclesStatus { initial, loading, success, error }

class CirclesState extends Equatable {
  final CirclesStatus status;
  final List<CircleEntity> myCircles;
  final List<CircleCategoryEntity> categories;
  final List<CircleJoinRequestEntity> myJoinRequests;
  final int activeTab; // 0 = My Circles, 1 = Join a Circle
  final String searchQuery;
  final CircleEntity? selectedCircle;
  final String? errorMessage;

  const CirclesState({
    this.status = CirclesStatus.initial,
    this.myCircles = const [],
    this.categories = const [],
    this.myJoinRequests = const [],
    this.activeTab = 0,
    this.searchQuery = '',
    this.selectedCircle,
    this.errorMessage,
  });

  CircleJoinRequestEntity? getJoinRequestForCategory(CircleCategoryEntity category) {
    if (myJoinRequests.isEmpty) return null;
    final catId = category.id.trim();
    final catName = category.name.trim().toLowerCase();
    final catSlug = category.slug?.trim().toLowerCase() ?? '';

    final matching = myJoinRequests.where((req) {
      if (req.isCancelled || req.isRejected) return false;
      if (req.categoryId.isNotEmpty && req.categoryId == catId) return true;
      if (req.categoryName.trim().toLowerCase() == catName) return true;
      if (req.circleId != null && req.circleId!.isNotEmpty && req.circleId == catId) return true;
      if (req.circleName.trim().toLowerCase() == catName) return true;
      if (catSlug.isNotEmpty) {
        if (req.categoryName.trim().toLowerCase() == catSlug ||
            req.circleName.trim().toLowerCase() == catSlug) {
          return true;
        }
      }
      return false;
    }).toList();

    if (matching.isEmpty) return null;

    // Sort matching requests by requestedAt descending so the latest request always overrides older ones
    matching.sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
    return matching.first;
  }

  CircleEntity? getJoinedCircleForCategory(CircleCategoryEntity category) {
    if (myCircles.isEmpty) return null;
    final catId = category.id.trim();
    final catName = category.name.trim().toLowerCase();
    final catSlug = category.slug?.trim().toLowerCase() ?? '';

    for (final circle in myCircles) {
      if (circle.id.trim().isNotEmpty && circle.id.trim() == catId) return circle;
      if (circle.name.trim().isNotEmpty && circle.name.trim().toLowerCase() == catName) return circle;
      if (circle.category != null && circle.category!.trim().toLowerCase() == catName) return circle;
      if (catSlug.isNotEmpty && circle.slug != null && circle.slug!.trim().toLowerCase() == catSlug) return circle;
      if (circle.circleKey != null && category.circleKey != null && circle.circleKey == category.circleKey) return circle;
    }
    return null;
  }

  bool isCircleJoined(CircleCategoryEntity category) {
    if (getJoinedCircleForCategory(category) != null) return true;
    final req = getJoinRequestForCategory(category);
    if (req != null && (req.isMember || req.isApproved || req.isPaid)) return true;
    return false;
  }

  List<CircleEntity> get filteredMyCircles {
    if (searchQuery.trim().isEmpty) return myCircles;
    final q = searchQuery.toLowerCase();
    return myCircles.where((c) {
      return c.name.toLowerCase().contains(q) ||
          (c.category?.toLowerCase().contains(q) ?? false) ||
          (c.city?.toLowerCase().contains(q) ?? false) ||
          (c.description?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  List<CircleJoinRequestEntity> get activeJoinRequests {
    final active = myJoinRequests.where((r) => r.isActive).toList();
    active.sort((a, b) => b.requestedAt.compareTo(a.requestedAt));

    // Deduplicate by category/circle so that newer requests override older requests for the same category
    final seen = <String>{};
    final result = <CircleJoinRequestEntity>[];
    for (final req in active) {
      final key = req.categoryId.isNotEmpty
          ? req.categoryId
          : (req.categoryName.isNotEmpty ? req.categoryName.toLowerCase() : (req.circleId ?? ''));
      if (key.isNotEmpty) {
        if (seen.add(key)) {
          result.add(req);
        }
      } else {
        result.add(req);
      }
    }
    return result;
  }

  List<CircleJoinRequestEntity> get filteredMyJoinRequests {
    final active = activeJoinRequests;
    if (searchQuery.trim().isEmpty) return active;
    final q = searchQuery.toLowerCase();
    return active.where((r) {
      return r.categoryName.toLowerCase().contains(q) ||
          (r.level4CategoryName?.toLowerCase().contains(q) ?? false) ||
          r.circleName.toLowerCase().contains(q) ||
          r.statusLabel.toLowerCase().contains(q) ||
          r.displayStatus.toLowerCase().contains(q) ||
          r.reasonForJoining.toLowerCase().contains(q);
    }).toList();
  }

  List<CircleCategoryEntity> get industryCategories {
    var active = categories.where((c) => c.isActive).toList();
    if (searchQuery.trim().isNotEmpty) {
      final q = searchQuery.toLowerCase();
      active = active.where((c) => c.name.toLowerCase().contains(q) || (c.slug?.toLowerCase().contains(q) ?? false)).toList();
      return active;
    }
    active.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    if (active.length <= 9) return active;
    return active.sublist(0, 9);
  }

  List<CircleCategoryEntity> get interestCategories {
    if (searchQuery.trim().isNotEmpty) {
      return const [];
    }
    final active = categories.where((c) => c.isActive).toList();
    active.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    if (active.length <= 9) return const [];
    return active.sublist(9);
  }

  CirclesState copyWith({
    CirclesStatus? status,
    List<CircleEntity>? myCircles,
    List<CircleCategoryEntity>? categories,
    List<CircleJoinRequestEntity>? myJoinRequests,
    int? activeTab,
    String? searchQuery,
    CircleEntity? selectedCircle,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CirclesState(
      status: status ?? this.status,
      myCircles: myCircles ?? this.myCircles,
      categories: categories ?? this.categories,
      myJoinRequests: myJoinRequests ?? this.myJoinRequests,
      activeTab: activeTab ?? this.activeTab,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCircle: selectedCircle ?? this.selectedCircle,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        myCircles,
        categories,
        myJoinRequests,
        activeTab,
        searchQuery,
        selectedCircle,
        errorMessage,
      ];
}
