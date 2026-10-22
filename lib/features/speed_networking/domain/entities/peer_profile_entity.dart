import 'package:equatable/equatable.dart';

class PeerProfileEntity extends Equatable {
  final String id;
  final String name;
  final String designation;
  final String company;
  final String avatarUrl;
  final String city;
  final String bio;
  final String industry;
  final List<String> skills;
  final String connectionStatus;

  const PeerProfileEntity({
    required this.id,
    required this.name,
    required this.designation,
    required this.company,
    required this.avatarUrl,
    required this.city,
    required this.bio,
    required this.industry,
    required this.skills,
    required this.connectionStatus,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        designation,
        company,
        avatarUrl,
        city,
        bio,
        industry,
        skills,
        connectionStatus,
      ];
}
