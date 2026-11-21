import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_date_picker_dialog.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/offline_prompt_dialog.dart';
import '../../../profile/domain/entities/profile_entity.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile_event.dart';
import '../utils/genie_celebration_helper.dart';

/// Bottom sheet prompting the current user to add their own Birthday or
/// Anniversary date after wishing a peer, when that date is missing from
/// their profile.
class GenieAddCelebrationDateSheet extends StatefulWidget {
  final GenieCelebrationType celebrationType;
  final ProfileEntity profile;

  const GenieAddCelebrationDateSheet({
    super.key,
    required this.celebrationType,
    required this.profile,
  });

  static Future<bool?> show(
    BuildContext context, {
    required GenieCelebrationType celebrationType,
    required ProfileEntity profile,
  }) {
    final deps = context.read<AppDependencies>();
    ProfileBloc? profileBloc;
    try {
      profileBloc = context.read<ProfileBloc>();
    } catch (_) {}

    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RepositoryProvider<AppDependencies>.value(
        value: deps,
        child: profileBloc != null
            ? BlocProvider<ProfileBloc>.value(
                value: profileBloc,
                child: GenieAddCelebrationDateSheet(
                  celebrationType: celebrationType,
                  profile: profile,
                ),
              )
            : GenieAddCelebrationDateSheet(
                celebrationType: celebrationType,
                profile: profile,
              ),
      ),
    );
  }

  @override
  State<GenieAddCelebrationDateSheet> createState() =>
      _GenieAddCelebrationDateSheetState();
}

class _GenieAddCelebrationDateSheetState
    extends State<GenieAddCelebrationDateSheet> {
  DateTime? _primaryDate;
  DateTime? _secondaryDate;
  bool _isSaving = false;

  bool get _isBirthday =>
      widget.celebrationType == GenieCelebrationType.birthday;

  bool get _isSecondaryAlsoMissing {
    final otherType = _isBirthday
        ? GenieCelebrationType.anniversary
        : GenieCelebrationType.birthday;
    return GenieCelebrationHelper.isCelebrationDateMissing(
      widget.profile,
      otherType,
    );
  }

  String _formatDisplayDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }

  String _formatIsoDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  Future<void> _pickDate({required bool isDob, required bool isPrimary}) async {
    final now = DateTime.now();
    final existing = isPrimary ? _primaryDate : _secondaryDate;
    final initialDate =
        existing ?? (isDob ? DateTime(now.year - 25, 1, 1) : DateTime(now.year - 5, 1, 1));

    final picked = await AppDatePickerDialog.show(
      context,
      title: isDob ? 'Select Date of Birth' : 'Select Anniversary Date',
      initialDate: initialDate.isAfter(now) ? now : initialDate,
      firstDate: DateTime(1940),
      lastDate: isDob ? now : DateTime(now.year + 1),
    );
    if (picked != null && mounted) {
      setState(() {
        if (isPrimary) {
          _primaryDate = picked;
        } else {
          _secondaryDate = picked;
        }
      });
    }
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    if (_primaryDate == null && _secondaryDate == null) {
      AppSnackBar.showInfo(
        context,
        _isBirthday
            ? 'Please select your Date of Birth first.'
            : 'Please select your Anniversary date first.',
      );
      return;
    }
    if (!OfflineGuard.check(context, actionName: 'update your profile')) return;

    setState(() => _isSaving = true);

    final payload = <String, dynamic>{};
    if (_isBirthday) {
      if (_primaryDate != null) {
        payload['dob'] = _formatIsoDate(_primaryDate!);
      }
      if (_secondaryDate != null) {
        payload['anniversary_date'] = _formatIsoDate(_secondaryDate!);
      }
    } else {
      if (_primaryDate != null) {
        payload['anniversary_date'] = _formatIsoDate(_primaryDate!);
      }
      if (_secondaryDate != null) {
        payload['dob'] = _formatIsoDate(_secondaryDate!);
      }
    }

    final deps = context.read<AppDependencies>();
    ProfileBloc? profileBloc;
    try {
      profileBloc = context.read<ProfileBloc>();
    } catch (_) {}

    try {
      final updatedProfile = await deps.updateProfileUseCase(payload);
      profileBloc?.add(ProfileLocallyUpdated(updatedProfile));

      if (!mounted) return;
      final savedBoth = _primaryDate != null && _secondaryDate != null;
      final successMsg = savedBoth
          ? '🎉 Birthday & Anniversary saved! Peers Global Genie will celebrate with you.'
          : (_isBirthday
              ? '🎂 Your Birthday is saved! Peers Global Genie & peers will celebrate with you.'
              : '🎉 Your Anniversary is saved! Peers Global Genie & peers will celebrate with you.');

      Navigator.of(context).pop(true);
      AppSnackBar.showSuccess(context, successMsg);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      AppSnackBar.showError(
        context,
        'Could not save date right now. Please try again.',
      );
    }
  }

  void _handleDismiss() {
    GenieCelebrationHelper.markDatePromptDismissed(widget.celebrationType);
    Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColor.darkSurface : Colors.white;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final primaryLabel = _isBirthday ? 'Date of Birth' : 'Anniversary Date';
    final primaryHint =
        _isBirthday ? 'Tap to select your birthday' : 'Tap to select your anniversary';
    final secondaryLabel =
        _isBirthday ? 'Anniversary Date (Optional)' : 'Date of Birth (Optional)';
    final secondaryHint = _isBirthday
        ? 'Add anniversary too (optional)'
        : 'Add birthday too (optional)';

    final ctaLabel = (_primaryDate != null && _secondaryDate != null)
        ? 'Save Dates'
        : (_isBirthday ? 'Save Birthday' : 'Save Anniversary');

    return SafeArea(
      top: false,
      child: Container(
        margin: EdgeInsets.only(bottom: bottomInset),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.16),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: borderColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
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
                    border: Border.all(
                      color: AppColor.primaryBlue.withValues(alpha: 0.22),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _isBirthday ? '🎂' : '🎉',
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isBirthday
                            ? 'Add Your Birthday Too!'
                            : 'Add Your Anniversary Too!',
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isBirthday
                            ? 'You haven\'t added your birthday yet. Add it now so Peers Global Genie & your community can celebrate and wish you on your special day!'
                            : 'You haven\'t added your anniversary yet. Add it now so Peers Global Genie & your community can celebrate your special milestone with you!',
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
            const SizedBox(height: 18),
            _DatePickerTile(
              label: primaryLabel,
              placeholder: primaryHint,
              value: _primaryDate != null
                  ? _formatDisplayDate(_primaryDate!)
                  : null,
              icon: _isBirthday
                  ? Icons.cake_outlined
                  : Icons.celebration_outlined,
              isDark: isDark,
              onTap: () => _pickDate(isDob: _isBirthday, isPrimary: true),
            ),
            if (_isSecondaryAlsoMissing) ...[
              const SizedBox(height: 12),
              _DatePickerTile(
                label: secondaryLabel,
                placeholder: secondaryHint,
                value: _secondaryDate != null
                    ? _formatDisplayDate(_secondaryDate!)
                    : null,
                icon: _isBirthday
                    ? Icons.celebration_outlined
                    : Icons.cake_outlined,
                isDark: isDark,
                onTap: () => _pickDate(isDob: !_isBirthday, isPrimary: false),
              ),
            ],
            const SizedBox(height: 20),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _isSaving ? null : _handleSave,
                borderRadius: BorderRadius.circular(14),
                child: Ink(
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: AppColor.brandGradient,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: AppColor.primaryBlue.withValues(alpha: 0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            ctaLabel,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _isSaving ? null : _handleDismiss,
              style: TextButton.styleFrom(
                foregroundColor: textSecondary,
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              child: const Text(
                'Maybe Later',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  final String label;
  final String placeholder;
  final String? value;
  final IconData icon;
  final bool isDark;
  final VoidCallback onTap;

  const _DatePickerTile({
    required this.label,
    required this.placeholder,
    required this.value,
    required this.icon,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null && value!.isNotEmpty;
    final borderColor = hasValue
        ? AppColor.primaryBlue
        : (isDark ? AppColor.darkBorder : AppColor.lightBorder);
    final fillColor = isDark
        ? Colors.white.withValues(alpha: 0.04)
        : const Color(0xFFF8FAFC);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: borderColor,
                  width: hasValue ? 1.3 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 19,
                    color: hasValue
                        ? AppColor.primaryBlue
                        : (isDark
                            ? AppColor.darkTextSecondary
                            : AppColor.lightTextSecondary),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      hasValue ? value! : placeholder,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: hasValue ? FontWeight.w600 : FontWeight.w400,
                        color: hasValue
                            ? (isDark ? Colors.white : AppColor.lightTextPrimary)
                            : (isDark
                                ? AppColor.darkTextSecondary
                                : AppColor.lightTextSecondary),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 17,
                    color: AppColor.primaryBlue,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
