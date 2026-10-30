import 'package:equatable/equatable.dart';

class AiChatOptionEntity extends Equatable {
  final String id;
  final String title;
  final String subtitle;
  final String prompt;
  final String iconName;
  final String? route;

  const AiChatOptionEntity({
    required this.id,
    required this.title,
    this.subtitle = '',
    required this.prompt,
    this.iconName = 'sparkles',
    this.route,
  });

  @override
  List<Object?> get props => [id, title, subtitle, prompt, iconName, route];
}

