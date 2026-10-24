class AiCategorySuggestionModel {
  final int? mainCategoryId;
  final String mainCategoryName;
  final int? subCategoryId;
  final String? subCategoryName;
  final double confidence;
  final String reasoning;

  const AiCategorySuggestionModel({
    this.mainCategoryId,
    required this.mainCategoryName,
    this.subCategoryId,
    this.subCategoryName,
    required this.confidence,
    required this.reasoning,
  });

  ({int? id, String name}) get suggestedMainCategory =>
      (id: mainCategoryId, name: mainCategoryName);

  ({int? id, String? name}) get suggestedSubCategory =>
      (id: subCategoryId, name: subCategoryName);

  factory AiCategorySuggestionModel.fromJson(Map<String, dynamic> json) {
    final main = (json['suggested_main_category'] as Map<String, dynamic>?) ?? {};
    final sub = (json['suggested_sub_category'] as Map<String, dynamic>?) ?? {};

    return AiCategorySuggestionModel(
      mainCategoryId: main['id'] != null ? int.tryParse(main['id'].toString()) : null,
      mainCategoryName: (main['name'] as String?)?.trim() ?? '',
      subCategoryId: sub['id'] != null ? int.tryParse(sub['id'].toString()) : null,
      subCategoryName: (sub['name'] as String?)?.trim(),
      confidence: (json['confidence'] is num) ? (json['confidence'] as num).toDouble() : 0.0,
      reasoning: (json['reasoning'] as String?)?.trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'suggested_main_category': {
        'id': mainCategoryId,
        'name': mainCategoryName,
      },
      'suggested_sub_category': {
        'id': subCategoryId,
        'name': subCategoryName,
      },
      'confidence': confidence,
      'reasoning': reasoning,
    };
  }
}
