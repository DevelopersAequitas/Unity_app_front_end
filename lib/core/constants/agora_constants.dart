class AgoraConstants {
  AgoraConstants._();

  /// Agora App ID (can be overridden by backend API response)
  static const String appId = '04b5c87098d7489eb586cb20d72af487';
  static const String defaultAppId = appId;

  /// Default round duration in seconds (fallback if backend doesn't specify)
  static const int defaultRoundDurationSeconds = 300;
}
