import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/profile/domain/entities/profile_entity.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../features/profile/presentation/bloc/profile_event.dart';
import '../di/app_dependencies.dart';
import '../theme/app_color.dart';
import 'app_snack_bar.dart';
import 'offline_prompt_dialog.dart';

/// Formatter that automatically converts all typed input to uppercase.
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

/// Centralized pre-payment GSTIN check & modal bottom sheet.
///
/// Use [ensureBeforePayment] (async) or [ensureGstNumber] (callback) before
/// initiating ANY paid order/checkout across the app (subscriptions, paid
/// events, circle fees, brand partner plans, speed collaboration events, or
/// any future paid service):
///
/// 1. Checks if `profile.gstNumber` is already saved (loading profile if not yet
///    in memory). If already present, proceeds immediately without showing UI.
/// 2. If missing, asks: **"Is this payment for a business?"**
///    - **No, Personal** -> proceeds directly to payment.
///    - **Yes, Business** -> prompts for 15-character Indian GSTIN, validates,
///      saves `gst_number` to `PUT /profile`, updates [ProfileBloc], and then
///      proceeds to payment so the backend reads `users.gst_number` when
///      creating the order & generating the GST invoice.
///    - **Dismiss / Cancel** -> aborts payment initiation cleanly.
class GstPromptSheet extends StatefulWidget {
  final ValueChanged<String?> onComplete;

  const GstPromptSheet({super.key, required this.onComplete});

  /// Standard Indian 15-character GSTIN format:
  /// 2 digits (state) + 5 letters + 4 digits + 1 letter + 1 alphanumeric + Z + 1 alphanumeric.
  static final RegExp gstinRegex = RegExp(
    r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$',
  );

  static String? _extractValidSavedGst(ProfileEntity? profile) {
    final raw = profile?.gstNumber?.trim();
    if (raw == null || raw.isEmpty) return null;
    final lower = raw.toLowerCase();
    if (lower == 'null' || lower == 'n/a' || lower == 'none' || lower == '-') {
      return null;
    }
    return raw.toUpperCase();
  }

  static Future<String?> _resolveCurrentProfileGst(BuildContext context) async {
    ProfileBloc? profileBloc;
    try {
      profileBloc = context.read<ProfileBloc>();
    } catch (_) {}

    final cachedProfile = profileBloc?.state.profile;
    final cachedGst = _extractValidSavedGst(cachedProfile);
    if (cachedGst != null) return cachedGst;

    // If profile hasn't been loaded into ProfileBloc yet, load it first so we
    // don't prompt users who already have a GSTIN saved on the backend.
    if (cachedProfile == null) {
      try {
        final fetched = await AppDependencies.instance.getProfileUseCase();
        profileBloc?.add(ProfileLocallyUpdated(fetched));
        return _extractValidSavedGst(fetched);
      } catch (_) {}
    }

    return null;
  }

  /// Async entry point recommended for all current & future payment flows.
  ///
  /// Returns `(proceed: true, gstNumber: ...)` when payment should continue, or
  /// `(proceed: false, gstNumber: null)` if the user dismissed/cancelled the prompt.
  static Future<({bool proceed, String? gstNumber})> ensureBeforePayment(
    BuildContext context, {
    bool isPaid = true,
    num? amount,
  }) async {
    if (!isPaid || (amount != null && amount <= 0)) {
      return (proceed: true, gstNumber: null);
    }

    final existingGst = await _resolveCurrentProfileGst(context);
    if (existingGst != null) {
      return (proceed: true, gstNumber: existingGst);
    }

    if (!context.mounted) {
      return (proceed: false, gstNumber: null);
    }

    bool didProceed = false;
    String? resolvedGst;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => GstPromptSheet(
        onComplete: (gst) {
          didProceed = true;
          resolvedGst = gst;
        },
      ),
    );

    return (proceed: didProceed, gstNumber: resolvedGst);
  }

  /// Callback-style entry point (backward-compatible with existing callers).
  ///
  /// If GSTIN is already in Profile, calls [onProceed(gstNumber)] immediately.
  /// If missing, shows the business/GSTIN prompt sheet and calls [onProceed]
  /// only if the user continues (not if they dismiss the sheet).
  static Future<void> ensureGstNumber(
    BuildContext context, {
    required void Function(String? gstNumber) onProceed,
    bool isPaid = true,
    num? amount,
  }) async {
    final result = await ensureBeforePayment(
      context,
      isPaid: isPaid,
      amount: amount,
    );
    if (result.proceed && context.mounted) {
      onProceed(result.gstNumber);
    }
  }

  @override
  State<GstPromptSheet> createState() => _GstPromptSheetState();
}

class _GstPromptSheetState extends State<GstPromptSheet> {
  final TextEditingController _gstController = TextEditingController();
  final FocusNode _gstFocusNode = FocusNode();
  bool _isBusinessStep = false;
  bool _isUpdating = false;
  String? _validationError;

  @override
  void dispose() {
    _gstController.dispose();
    _gstFocusNode.dispose();
    super.dispose();
  }

  void _selectBusinessPayment() {
    setState(() {
      _isBusinessStep = true;
      _validationError = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _gstFocusNode.requestFocus();
    });
  }

  void _selectPersonalPayment() {
    Navigator.of(context).pop();
    widget.onComplete(null);
  }

  Future<void> _handleSaveGst() async {
    final rawGst = _gstController.text.trim().toUpperCase();
    if (rawGst.isEmpty) {
      setState(() {
        _validationError = 'Please enter your 15-character GSTIN';
      });
      return;
    }

    if (rawGst.length != 15 || !GstPromptSheet.gstinRegex.hasMatch(rawGst)) {
      setState(() {
        _validationError =
            'Enter a valid 15-character GSTIN (e.g. 24AAAAA0000A1Z5)';
      });
      return;
    }

    if (!OfflineGuard.check(context, actionName: 'save GSTIN')) return;

    setState(() {
      _isUpdating = true;
      _validationError = null;
    });

    ProfileBloc? profileBloc;
    try {
      profileBloc = context.read<ProfileBloc>();
    } catch (_) {}

    try {
      final updatedProfile = await AppDependencies.instance.updateProfileUseCase(
        {'gst_number': rawGst},
      );

      profileBloc?.add(ProfileLocallyUpdated(updatedProfile));

      if (!mounted) return;
      Navigator.of(context).pop();
      AppSnackBar.showSuccess(
        context,
        'GSTIN saved to your profile for GST invoice.',
      );
      widget.onComplete(rawGst);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUpdating = false);
      AppSnackBar.showError(
        context,
        'Failed to save GSTIN: ${e.toString().replaceFirst('Exception: ', '')}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final borderColor = isDark ? AppColor.darkBorder : const Color(0xFFE2E8F0);

    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(22, 14, 22, 22 + bottomInset),
        decoration: BoxDecoration(
          color: isDark ? AppColor.darkSurface : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              if (!_isBusinessStep)
                _buildBusinessQuestionStep(
                  isDark: isDark,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  borderColor: borderColor,
                )
              else
                _buildGstinEntryStep(
                  isDark: isDark,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  borderColor: borderColor,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBusinessQuestionStep({
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
    required Color borderColor,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColor.primaryBlue.withValues(alpha: 0.14),
                    AppColor.primaryPink.withValues(alpha: 0.14),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.business_center_rounded,
                color: AppColor.primaryBlue,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Is this payment for a business?',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Add your GSTIN to your profile so a GST tax invoice is generated automatically for this and future payments.',
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _selectPersonalPayment,
                style: OutlinedButton.styleFrom(
                  foregroundColor: textPrimary,
                  side: BorderSide(color: borderColor),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'No, Personal',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _selectBusinessPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Yes, Add GSTIN',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGstinEntryStep({
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
    required Color borderColor,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: _isUpdating
                  ? null
                  : () => setState(() {
                        _isBusinessStep = false;
                        _validationError = null;
                      }),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: textPrimary,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: AppColor.primaryBlue.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.receipt_long_rounded,
                color: AppColor.primaryBlue,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add Business GSTIN',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Saved to your profile for GST billing & invoices',
                    style: TextStyle(
                      fontSize: 12,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // GSTIN text field
        TextFormField(
          controller: _gstController,
          focusNode: _gstFocusNode,
          textCapitalization: TextCapitalization.characters,
          maxLength: 15,
          autocorrect: false,
          enableSuggestions: false,
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.done,
          onChanged: (_) {
            if (_validationError != null) {
              setState(() => _validationError = null);
            }
          },
          onFieldSubmitted: (_) => _handleSaveGst(),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
            _UpperCaseTextFormatter(),
          ],
          enabled: !_isUpdating,
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
            color: textPrimary,
          ),
          decoration: InputDecoration(
            labelText: 'GSTIN (15 characters)',
            hintText: '24AAAAA0000A1Z5',
            errorText: _validationError,
            counterText: '',
            prefixIcon: const Icon(Icons.business_outlined, size: 20),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppColor.primaryBlue,
                width: 1.5,
              ),
            ),
            filled: true,
            fillColor: isDark ? AppColor.darkBackground : const Color(0xFFF8FAFC),
          ),
        ),
        const SizedBox(height: 18),

        if (_isUpdating)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColor.primaryBlue,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Saving GSTIN to your profile...',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: textSecondary,
                  ),
                ),
              ],
            ),
          )
        else ...[
          ElevatedButton(
            onPressed: _handleSaveGst,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.primaryBlue,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Save GSTIN & Proceed to Pay',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: _selectPersonalPayment,
            style: TextButton.styleFrom(
              foregroundColor: textSecondary,
              padding: const EdgeInsets.symmetric(vertical: 8),
            ),
            child: const Text(
              'Continue without GSTIN',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ],
    );
  }
}
