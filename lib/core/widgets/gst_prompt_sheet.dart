import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/profile/data/datasources/profile_remote_datasource.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../features/profile/presentation/bloc/profile_event.dart';
import '../cache/hive_cache_store.dart';
import '../network/dio_client.dart';
import '../theme/app_color.dart';
import 'app_snack_bar.dart';

import 'package:flutter/services.dart';

/// Formatter that automatically converts all typed input to uppercase
class _UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}

/// Modal bottom sheet to prompt for GST Number before initiating a payment
/// if not already added to the user's profile.
class GstPromptSheet extends StatefulWidget {
  final ValueChanged<String?> onComplete;

  const GstPromptSheet({super.key, required this.onComplete});

  /// Entry point to check if GST is present in Profile.
  /// If present, calls [onProceed(gstNumber)] directly without showing UI.
  /// If missing/null, displays the bottom sheet.
  static void ensureGstNumber(
    BuildContext context, {
    required void Function(String? gstNumber) onProceed,
  }) {
    final profile = context.read<ProfileBloc>().state.profile;
    final currentGst = profile?.gstNumber?.trim();

    if (currentGst != null && currentGst.isNotEmpty) {
      // Already has GST number in profile, proceed immediately without asking
      onProceed(currentGst);
      return;
    }

    // Otherwise show bottom sheet asking to add GST
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => GstPromptSheet(
        onComplete: (gst) {
          onProceed(gst);
        },
      ),
    );
  }

  @override
  State<GstPromptSheet> createState() => _GstPromptSheetState();
}

class _GstPromptSheetState extends State<GstPromptSheet> {
  final TextEditingController _gstController = TextEditingController();
  bool _isUpdating = false;

  @override
  void dispose() {
    _gstController.dispose();
    super.dispose();
  }

  Future<void> _handleSaveGst() async {
    final rawGst = _gstController.text.trim().toUpperCase();
    if (rawGst.isEmpty) {
      _handleSkip();
      return;
    }

    if (rawGst.length != 15) {
      AppSnackBar.showError(context, 'Please enter a valid 15-character GST number');
      return;
    }

    setState(() => _isUpdating = true);

    try {
      final dioClient = DioClient(cacheStore: HiveCacheStore());
      final profileSource = ProfileRemoteDataSourceImpl(dioClient: dioClient);

      final updatedProfile = await profileSource.updateProfile({
        'gst_number': rawGst,
      });

      if (mounted) {
        context.read<ProfileBloc>().add(ProfileLocallyUpdated(updatedProfile));
        Navigator.of(context).pop();
        widget.onComplete(rawGst);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUpdating = false);
        AppSnackBar.showError(context, 'Failed to update GST number: $e');
      }
    }
  }

  void _handleSkip() {
    Navigator.of(context).pop();
    widget.onComplete(null);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 20, 24, 24 + bottomInset),
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 44,
              height: 4,
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Title & subtitle
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColor.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: AppColor.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add GST Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Get business tax invoice for this payment',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.7)
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // GST text field
          TextFormField(
            controller: _gstController,
            textCapitalization: TextCapitalization.characters,
            maxLength: 15,
            autocorrect: false,
            enableSuggestions: false,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
              _UpperCaseTextFormatter(),
            ],
            enabled: !_isUpdating,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
            decoration: InputDecoration(
              labelText: 'GST Number',
              hintText: '24AAAAA0000A1Z5',
              counterText: '',
              prefixIcon: const Icon(Icons.business_outlined, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: isDark ? AppColor.darkBorder : const Color(0xFFE2E8F0),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: AppColor.primary,
                  width: 1.5,
                ),
              ),
              filled: true,
              fillColor: isDark ? AppColor.darkBackground : const Color(0xFFF8FAFC),
            ),
          ),
          const SizedBox(height: 20),

          if (_isUpdating)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Updating your GST number in profile...',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white70 : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _handleSkip,
                    style: OutlinedButton.styleFrom(
                      foregroundColor:
                          isDark ? Colors.white70 : const Color(0xFF475569),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Skip / Continue'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _handleSaveGst,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Save & Proceed',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
