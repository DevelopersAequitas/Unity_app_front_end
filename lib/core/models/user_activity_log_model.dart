import 'package:equatable/equatable.dart';

class UserActivityLogModel extends Equatable {
  final String id;
  final String? userId;
  final String activityType;
  final String? action;
  final String? description;
  final String? module;
  final String status;
  final String? ipAddress;
  final String? platform;
  final String? appVersion;
  final Map<String, dynamic>? deviceInfo;
  final Map<String, dynamic>? properties;
  final DateTime? createdAt;

  const UserActivityLogModel({
    required this.id,
    this.userId,
    required this.activityType,
    this.action,
    this.description,
    this.module,
    this.status = 'success',
    this.ipAddress,
    this.platform,
    this.appVersion,
    this.deviceInfo,
    this.properties,
    this.createdAt,
  });

  factory UserActivityLogModel.fromJson(Map<String, dynamic> json) {
    return UserActivityLogModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      userId: json['user_id']?.toString(),
      activityType: (json['activity_type'] ?? '').toString(),
      action: json['action']?.toString(),
      description: json['description']?.toString(),
      module: json['module']?.toString(),
      status: (json['status'] ?? 'success').toString(),
      ipAddress: json['ip_address']?.toString(),
      platform: json['platform']?.toString(),
      appVersion: json['app_version']?.toString(),
      deviceInfo: json['device_info'] is Map<String, dynamic>
          ? json['device_info'] as Map<String, dynamic>
          : null,
      properties: json['properties'] is Map<String, dynamic>
          ? json['properties'] as Map<String, dynamic>
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (userId != null) 'user_id': userId,
      'activity_type': activityType,
      if (action != null) 'action': action,
      if (description != null) 'description': description,
      if (module != null) 'module': module,
      'status': status,
      if (ipAddress != null) 'ip_address': ipAddress,
      if (platform != null) 'platform': platform,
      if (appVersion != null) 'app_version': appVersion,
      if (deviceInfo != null) 'device_info': deviceInfo,
      if (properties != null) 'properties': properties,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        activityType,
        action,
        description,
        module,
        status,
        ipAddress,
        platform,
        appVersion,
        deviceInfo,
        properties,
        createdAt,
      ];
}
