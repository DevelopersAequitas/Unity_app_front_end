enum AppFlavor {
  dev,
  prod;

  bool get isDev => this == AppFlavor.dev;
  bool get isProd => this == AppFlavor.prod;

  /// Retained for compatibility; all builds are now Peers Global.
  bool get isPeersGlobal => true;
}
