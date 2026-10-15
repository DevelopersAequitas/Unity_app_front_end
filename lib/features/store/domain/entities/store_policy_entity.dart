class StorePolicyEntity {
  final String id;
  final String key;
  final int version;
  final String title;
  final String content;
  final String status;
  final String? publishedAt;

  const StorePolicyEntity({
    required this.id,
    required this.key,
    required this.version,
    required this.title,
    required this.content,
    required this.status,
    this.publishedAt,
  });
}
