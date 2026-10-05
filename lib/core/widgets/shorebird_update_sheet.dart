import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../services/shorebird_update_service.dart';
import '../theme/app_color.dart';

void showShorebirdUpdateModal(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColor.transparent,
    isScrollControlled: true,
    builder: (context) => const ShorebirdUpdateSheet(),
  );
}

class ShorebirdUpdateSheet extends StatelessWidget {
  const ShorebirdUpdateSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final updateService = ShorebirdUpdateService.instance;

    return ValueListenableBuilder<ShorebirdState>(
      valueListenable: updateService.stateNotifier,
      builder: (context, state, _) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: AppColor.lightSurface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: AppColor.lightBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                state.isRestartRequired
                    ? 'Update Ready'
                    : (state.isDownloading
                        ? 'Downloading Update'
                        : 'App Updates'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColor.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                state.message ??
                    (state.currentPatchNumber != null
                        ? 'Current Patch #${state.currentPatchNumber}'
                        : 'Running latest base version'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColor.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 24),
              if (state.isRestartRequired)
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColor.lightBorder),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Later',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColor.lightTextSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            updateService.restartApp();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColor.success,
                            foregroundColor: AppColor.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Restart Now',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              else if (state.isDownloading || state.isChecking)
                const SizedBox(
                  height: 44,
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else
                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (kDebugMode && !updateService.isAvailable) {
                        await updateService.simulateUpdateFlowForDebug();
                      } else {
                        await updateService.checkForUpdateAndApply(
                          silent: false,
                          autoDownload: true,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primaryBlue,
                      foregroundColor: AppColor.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      (kDebugMode && !updateService.isAvailable)
                          ? 'Test Update Flow (Debug)'
                          : 'Check for Patches',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
