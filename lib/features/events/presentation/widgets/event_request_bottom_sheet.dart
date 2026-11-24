import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:unity_app/core/widgets/app_snack_bar.dart';
import '../../../../core/cache/app_cache_keys.dart';
import '../../../../core/cache/hive_cache_store.dart';
import '../../../../core/services/deep_link_service.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/primary_pill_button.dart';
import '../../../circles/domain/entities/flat_open_category_item.dart';

class EventRequestBottomSheet extends StatefulWidget {
  final bool isVisitor;
  final String? initialCity;
  final FlatOpenCategoryItem? selectedCategory;
  final VoidCallback? onSelectCategory;
  final Function(String reason, String couponCode, String referralCode)
  onSubmit;
  final String? title;
  final String? subtitle;
  final String? buttonLabel;
  final bool isDirectPayment;
  final String? initialReferralCode;

  const EventRequestBottomSheet({
    super.key,
    this.isVisitor = false,
    this.initialCity,
    this.selectedCategory,
    this.onSelectCategory,
    required this.onSubmit,
    this.title,
    this.subtitle,
    this.buttonLabel,
    this.isDirectPayment = false,
    this.initialReferralCode,
  });

  @override
  State<EventRequestBottomSheet> createState() =>
      _EventRequestBottomSheetState();
}

class _EventRequestBottomSheetState extends State<EventRequestBottomSheet> {
  final _reasonController = TextEditingController();
  final _couponController = TextEditingController();
  late final TextEditingController _referralCodeController;
  String? _reasonError;
  bool _isAutoFilledFromLink = false;

  @override
  void initState() {
    super.initState();
    final initialRef = (widget.initialReferralCode?.trim().isNotEmpty == true)
        ? widget.initialReferralCode!.trim().toUpperCase()
        : (DeepLinkService.instance.queuedReferralCode?.trim().isNotEmpty ==
                  true
              ? DeepLinkService.instance.queuedReferralCode!
                    .trim()
                    .toUpperCase()
              : '');
    _referralCodeController = TextEditingController(text: initialRef);
    if (initialRef.isNotEmpty) {
      _isAutoFilledFromLink = true;
    } else {
      _checkCachedReferral();
    }
  }

  Future<void> _checkCachedReferral() async {
    try {
      final cached =
          await HiveCacheStore().get<String>(
            AppCacheBoxes.authBox,
            'pending_event_referral_code',
          ) ??
          await HiveCacheStore().get<String>(
            AppCacheBoxes.authBox,
            'pending_referral_code',
          );
      if (cached != null && cached.trim().isNotEmpty && mounted) {
        if (_referralCodeController.text.trim().isEmpty) {
          setState(() {
            _referralCodeController.text = cached.trim().toUpperCase();
            _isAutoFilledFromLink = true;
          });
        }
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _reasonController.dispose();
    _couponController.dispose();
    _referralCodeController.dispose();
    super.dispose();
  }

  void _submit() {
    final reason = _reasonController.text.trim();
    if (widget.isVisitor && widget.selectedCategory == null) {
      AppSnackBar.showError(context, 'Please select your business category');
      return;
    }
    if (reason.isEmpty) {
      setState(() {
        _reasonError = 'Reason for attending is required';
      });
      AppSnackBar.showError(context, 'Please enter a reason for attending');
      return;
    }
    final coupon = _couponController.text.trim();
    final refCode = _referralCodeController.text.trim().toUpperCase();
    if (refCode.isNotEmpty) {
      DeepLinkService.instance.queueReferralCode(refCode);
    }
    Navigator.pop(context);
    widget.onSubmit(reason, coupon, refCode);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = AppColor.primaryBlue;
    final bottomInset = math.max(
      MediaQuery.viewInsetsOf(context).bottom,
      math.max(
        MediaQuery.viewPaddingOf(context).bottom,
        MediaQuery.paddingOf(context).bottom,
      ),
    );

    return Padding(
      padding: EdgeInsets.only(
        bottom: bottomInset,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? AppColor.darkBorder : AppColor.lightBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.title ??
                    (widget.isVisitor
                        ? (widget.isDirectPayment
                              ? 'Register & Pay'
                              : 'Register as Visitor')
                        : 'Request to Attend Event'),
                style: AppTypography.titleMedium.copyWith(
                  color: isDark
                      ? AppColor.darkTextPrimary
                      : AppColor.lightTextPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.subtitle ??
                    (widget.isDirectPayment
                        ? 'Select your business category and reason to proceed directly with payment.'
                        : 'Submit your category and reason for event registration.'),
                style: AppTypography.bodySmall.copyWith(
                  color: isDark
                      ? AppColor.darkTextSecondary
                      : AppColor.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 16),
              // Category Picker if visitor (not own circle)
              if (widget.isVisitor) ...[
                Text(
                  'Your Business Category *',
                  style: AppTypography.labelSmall.copyWith(
                    color: isDark
                        ? AppColor.darkTextSecondary
                        : AppColor.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: widget.onSelectCategory,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColor.darkBackground
                          : AppColor.lightBackground,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isDark
                            ? AppColor.darkBorder
                            : AppColor.lightBorder,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.category_outlined, size: 18, color: primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.selectedCategory?.name ??
                                'Select your category in this circle',
                            style: AppTypography.bodyLarge.copyWith(
                              color: widget.selectedCategory != null
                                  ? (isDark
                                        ? AppColor.darkTextPrimary
                                        : AppColor.lightTextPrimary)
                                  : (isDark
                                        ? AppColor.darkTextSecondary
                                        : AppColor.lightTextSecondary),
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              // Reason Input (Required)
              Text(
                'Reason for Attending *',
                style: AppTypography.labelSmall.copyWith(
                  color: isDark
                      ? AppColor.darkTextSecondary
                      : AppColor.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _reasonController,
                maxLines: 2,
                onChanged: (_) {
                  if (_reasonError != null) {
                    setState(() => _reasonError = null);
                  }
                },
                decoration: InputDecoration(
                  hintText: 'e.g. Exploring business collaborations...',
                  errorText: _reasonError,
                  filled: true,
                  fillColor: isDark
                      ? AppColor.darkBackground
                      : AppColor.lightBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: isDark
                          ? AppColor.darkBorder
                          : AppColor.lightBorder,
                    ),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
              // Referral / Inviter Code Input (Optional)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Invited by (Referral Code)',
                    style: AppTypography.labelSmall.copyWith(
                      color: isDark
                          ? AppColor.darkTextSecondary
                          : AppColor.lightTextSecondary,
                    ),
                  ),
                  if (_isAutoFilledFromLink &&
                      _referralCodeController.text.trim().isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            size: 12,
                            color: Color(0xFF10B981),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Auto-applied from link',
                            style: AppTypography.labelSmall.copyWith(
                              color: const Color(0xFF10B981),
                              fontWeight: FontWeight.w600,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Text(
                      'Optional',
                      style: AppTypography.labelSmall.copyWith(
                        color: isDark
                            ? AppColor.darkTextSecondary.withValues(alpha: 0.6)
                            : AppColor.lightTextSecondary.withValues(
                                alpha: 0.6,
                              ),
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _referralCodeController,
                textCapitalization: TextCapitalization.characters,
                onChanged: (_) {
                  setState(() {
                    _isAutoFilledFromLink = false;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Enter referral code (e.g. PEER123)',
                  prefixIcon: const Icon(
                    Icons.person_add_alt_1_outlined,
                    size: 18,
                  ),
                  suffixIcon: _referralCodeController.text.trim().isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 16),
                          onPressed: () {
                            setState(() {
                              _referralCodeController.clear();
                              _isAutoFilledFromLink = false;
                            });
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: isDark
                      ? AppColor.darkBackground
                      : AppColor.lightBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: isDark
                          ? AppColor.darkBorder
                          : AppColor.lightBorder,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Coupon Code Input
              Text(
                'Have a Coupon Code?',
                style: AppTypography.labelSmall.copyWith(
                  color: isDark
                      ? AppColor.darkTextSecondary
                      : AppColor.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _couponController,
                textCapitalization: TextCapitalization.characters,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Enter coupon code (e.g. PEERSVIP)',
                  prefixIcon: const Icon(
                    Icons.confirmation_number_outlined,
                    size: 18,
                  ),
                  filled: true,
                  fillColor: isDark
                      ? AppColor.darkBackground
                      : AppColor.lightBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: isDark
                          ? AppColor.darkBorder
                          : AppColor.lightBorder,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Submit Button
              PrimaryPillButton(
                label: _couponController.text.trim().isNotEmpty
                    ? 'Apply & Proceed'
                    : (widget.buttonLabel ??
                          (widget.isDirectPayment
                              ? 'Proceed to Pay'
                              : 'Submit Request')),
                onPressed: _submit,
                gradient: widget.isDirectPayment
                    ? const LinearGradient(
                        colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
                      )
                    : AppColor.brandGradient,
                showArrow: false,
                height: 48,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
