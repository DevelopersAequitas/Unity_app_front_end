import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/shorebird_update_sheet.dart';
import 'settings_section_card.dart';
import 'settings_switch_tile.dart';

class SettingsAppUpdatesCard extends StatelessWidget {
  final bool autoUpdateApp;
  final bool allowUpdatesOverAnyNetwork;
  final bool notifyUpdateAvailable;
  final ValueChanged<bool> onAutoUpdateChanged;
  final ValueChanged<bool> onAllowAnyNetworkChanged;
  final ValueChanged<bool> onNotifyUpdateChanged;

  const SettingsAppUpdatesCard({
    super.key,
    required this.autoUpdateApp,
    required this.allowUpdatesOverAnyNetwork,
    required this.notifyUpdateAvailable,
    required this.onAutoUpdateChanged,
    required this.onAllowAnyNetworkChanged,
    required this.onNotifyUpdateChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SettingsSectionCard(
      title: 'App Update Settings',
      subtitle: 'Configure automatic app update downloads & network preferences',
      children: [
        SettingsSwitchTile(
          icon: Icons.system_update_alt_outlined,
          title: 'Auto-update Unity App',
          subtitle: 'Automatically download latest feature patches in background',
          value: autoUpdateApp,
          onChanged: onAutoUpdateChanged,
        ),
        const Divider(height: 1, color: AppColor.lightSurfaceSubtle, indent: 64),
        SettingsSwitchTile(
          icon: Icons.wifi_tethering_outlined,
          title: 'Allow Updates Over Any Network',
          subtitle: 'Use mobile data to download updates when Wi-Fi is unavailable',
          value: autoUpdateApp ? allowUpdatesOverAnyNetwork : false,
          onChanged: autoUpdateApp ? onAllowAnyNetworkChanged : null,
        ),
        const Divider(height: 1, color: AppColor.lightSurfaceSubtle, indent: 64),
        SettingsSwitchTile(
          icon: Icons.notifications_active_outlined,
          title: 'Update Available Notifications',
          subtitle: 'Get notified as soon as a new app update is ready to install',
          value: notifyUpdateAvailable,
          onChanged: onNotifyUpdateChanged,
        ),
        const Divider(height: 1, color: AppColor.lightSurfaceSubtle, indent: 64),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColor.primaryBlue.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.cloud_sync_outlined,
              color: AppColor.primaryBlue,
              size: 20,
            ),
          ),
          title: const Text(
            'Check for Updates',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColor.lightTextPrimary,
            ),
          ),
          subtitle: const Text(
            'Manually check and apply latest patches',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: AppColor.lightTextSecondary,
            ),
          ),
          trailing: const Icon(
            Icons.chevron_right,
            color: AppColor.lightTextSecondary,
            size: 20,
          ),
          onTap: () => showShorebirdUpdateModal(context),
        ),
      ],
    );
  }
}
