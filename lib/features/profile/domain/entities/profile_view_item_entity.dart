import 'package:equatable/equatable.dart';
import '../../../peers/domain/entities/peer_entity.dart';

class ProfileViewItemEntity extends Equatable {
  final String id;
  final DateTime? viewedAt;
  final PeerEntity viewer;

  const ProfileViewItemEntity({
    required this.id,
    this.viewedAt,
    required this.viewer,
  });

  ProfileViewItemEntity copyWith({
    String? id,
    DateTime? viewedAt,
    PeerEntity? viewer,
  }) {
    return ProfileViewItemEntity(
      id: id ?? this.id,
      viewedAt: viewedAt ?? this.viewedAt,
      viewer: viewer ?? this.viewer,
    );
  }

  @override
  List<Object?> get props => [id, viewedAt, viewer];
}
