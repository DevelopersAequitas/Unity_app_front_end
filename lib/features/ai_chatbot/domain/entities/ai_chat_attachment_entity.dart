import 'package:equatable/equatable.dart';

class AiChatAttachmentItemEntity extends Equatable {
  final String id;
  final String title;
  final String subtitle;
  final String meta;
  final String? imageUrl;
  final String? route;
  final Map<String, dynamic>? routeParams;
  final String buttonLabel;

  const AiChatAttachmentItemEntity({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.meta = '',
    this.imageUrl,
    this.route,
    this.routeParams,
    this.buttonLabel = 'View Details',
  });

  @override
  List<Object?> get props => [
        id,
        title,
        subtitle,
        meta,
        imageUrl,
        route,
        routeParams,
        buttonLabel,
      ];
}

class AiChatAttachmentEntity extends Equatable {
  final String type;
  final String title;
  final List<AiChatAttachmentItemEntity> items;

  const AiChatAttachmentEntity({
    required this.type,
    this.title = '',
    this.items = const [],
  });

  @override
  List<Object?> get props => [type, title, items];
}

