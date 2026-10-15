import '../../domain/entities/store_policy_entity.dart';

class StorePolicyModel {
  final String id;
  final String key;
  final int version;
  final String title;
  final String content;
  final String status;
  final String? publishedAt;

  const StorePolicyModel({
    required this.id,
    required this.key,
    required this.version,
    required this.title,
    required this.content,
    required this.status,
    this.publishedAt,
  });

  factory StorePolicyModel.fromJson(Map<String, dynamic> json) {
    final body = json['body']?.toString();
    final content = json['content']?.toString() ?? body ?? '';
    return StorePolicyModel(
      id: json['id']?.toString() ?? '',
      key: json['key']?.toString() ?? '',
      version: json['version'] is num ? (json['version'] as num).toInt() : 1,
      title: json['title']?.toString() ?? 'Store Policy',
      content: content,
      status: json['status']?.toString() ?? 'PUBLISHED',
      publishedAt: json['published_at']?.toString(),
    );
  }

  StorePolicyEntity toEntity() => StorePolicyEntity(
        id: id,
        key: key,
        version: version,
        title: title,
        content: content,
        status: status,
        publishedAt: publishedAt,
      );
}
