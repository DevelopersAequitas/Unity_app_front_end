import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../domain/entities/membership_plan_entity.dart';

/// Hostinger-style luxury pricing card for Peers Pro membership.
/// Features a dark obsidian hero aesthetic for the featured plan,
/// bold focal monthly pricing with strikethrough original rates,
/// a promo bonus box with gift badge, and an authentic feature checklist (✓ / -).
class PaywallPlanCard extends StatelessWidget {
  final MembershipPlanEntity plan;
  final bool isSelected;
  final bool isCurrentPlan;
  final bool isFeatured;
  final VoidCallback onChoose;
  final VoidCallback? onSelect;
  final bool isCreatingOrder;

  const PaywallPlanCard({
    super.key,
    required this.plan,
    required this.isSelected,
    this.isCurrentPlan = false,
    this.isFeatured = false,
    required this.onChoose,
    this.onSelect,
    this.isCreatingOrder = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final isAnnual =
        plan.planCode == '013' ||
        (plan.name.toLowerCase().contains('year') &&
            !plan.name.toLowerCase().contains('2'));
    final isTwoYear =
        plan.planCode == '014' ||
        plan.name.toLowerCase().contains('2-year') ||
        plan.name.toLowerCase().contains('2 year');
    final isMonthly = !isAnnual && !isTwoYear;

    // Dynamic pricing calculations directly from plan
    final priceFormatted = plan.formattedBasePrice;
    final int months = plan.effectiveMonths;
    final String pricePerMonth = plan.formattedMonthlyPrice;

    final String billingTerm = months > 1
        ? 'Today you pay $priceFormatted for $months months (${plan.formattedTotalAmount} incl. GST). Cancel anytime.'
        : 'Today you pay $priceFormatted for 1 month (${plan.formattedTotalAmount} incl. GST). Cancel anytime.';
    final String subtitle = plan.description.isNotEmpty
        ? plan.description
        : (isMonthly
              ? 'Get started with verified peer networking. Best for simple connections.'
              : (isTwoYear
                    ? 'Maximum validity, highest 2-year cost lock, and priority community recognition.'
                    : 'Unlimited messaging, circle seat access, plus global networking for maximum growth.'));

    final cardBg = isDark ? AppColor.darkSurface : Colors.white;

    final borderColor = isSelected
        ? const Color(0xFF6366F1)
        : (isDark ? AppColor.darkBorder : const Color(0xFFE2E8F0));

    final textColorPri = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;

    final textColorSec = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    // Feature items matching Hostinger checklist
    final checklist = _buildPlanChecklist(
      isMonthly: isMonthly,
      isAnnual: isAnnual,
      isTwoYear: isTwoYear,
    );

    return GestureDetector(
      onTap: onSelect,
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: borderColor, width: isSelected ? 1.8 : 1.0),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? const Color(0xFF6366F1).withValues(alpha: 0.16)
                  : Colors.black.withValues(alpha: isDark ? 0.3 : 0.06),
              blurRadius: isSelected ? 16 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(23),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Header: Plan Title + Current Plan Chip
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isFeatured) ...[
                                const Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 16,
                                  color: Color(0xFF6366F1),
                                ),
                                const SizedBox(width: 6),
                              ],
                              Flexible(
                                child: Text(
                                  plan.name.trim(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: textColorPri,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isCurrentPlan)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3.5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF10B981,
                              ).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(
                                  0xFF10B981,
                                ).withValues(alpha: 0.4),
                              ),
                            ),
                            child: const Text(
                              'Current Plan',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF10B981),
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // 2. Tagline / Subtitle
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                        color: textColorSec,
                        height: 1.35,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 3. Price Display (Dynamic Big Focal Price)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          pricePerMonth,
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: textColorPri,
                            letterSpacing: -0.8,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '/month',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: textColorSec,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // 4. Action Button (Hostinger "Choose plan" button)
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: isCreatingOrder ? null : onChoose,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSelected
                              ? const Color(0xFF6366F1)
                              : (isDark
                                    ? Colors.white.withValues(alpha: 0.08)
                                    : Colors.transparent),
                          foregroundColor: isSelected
                              ? Colors.white
                              : const Color(0xFF6366F1),
                          elevation: 0,
                          side: isSelected
                              ? BorderSide.none
                              : const BorderSide(
                                  color: Color(0xFF6366F1),
                                  width: 1.5,
                                ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isCreatingOrder
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                isCurrentPlan ? 'Current Plan' : 'Choose plan',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF4F46E5),
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // 5. Billing terms note
                    Center(
                      child: Text(
                        billingTerm,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: textColorSec,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Divider(
                height: 1,
                color: isDark ? AppColor.darkBorder : const Color(0xFFE2E8F0),
              ),

              // 7. Feature Checklist (Hostinger checkmark / dash style)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  children: checklist.map((item) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.5),
                      child: Row(
                        children: [
                          Icon(
                            item.isIncluded
                                ? Icons.check_rounded
                                : Icons.remove_rounded,
                            size: 16,
                            color: item.isIncluded
                                ? const Color(0xFF10B981)
                                : textColorSec.withValues(alpha: 0.45),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              item.title,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: item.isIncluded
                                    ? FontWeight.w500
                                    : FontWeight.w400,
                                color: item.isIncluded
                                    ? textColorPri
                                    : textColorSec.withValues(alpha: 0.55),
                              ),
                            ),
                          ),
                          if (item.tag != null) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF10B981,
                                ).withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                item.tag!,
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF10B981),
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<_ChecklistItem> _buildPlanChecklist({
    required bool isMonthly,
    required bool isAnnual,
    required bool isTwoYear,
  }) {
    return [
      _ChecklistItem(title: 'Direct 1-on-1 Peer Messaging', isIncluded: true),
      _ChecklistItem(title: 'Exclusive Circle Seat Access', isIncluded: true),
      _ChecklistItem(title: 'Global Online & Offline Events', isIncluded: true),
      _ChecklistItem(title: 'Post & Discover Business Leads', isIncluded: true),
      _ChecklistItem(
        title: 'High-Trust Business Collaborations',
        isIncluded: true,
      ),
      _ChecklistItem(title: 'Multi-Year Cost Savings', isIncluded: !isMonthly),
      _ChecklistItem(
        title: 'Pro Recognition Badge across Network',
        isIncluded: !isMonthly,
      ),
      _ChecklistItem(
        title: 'VIP Community Recognition & Priority Seats',
        isIncluded: isTwoYear,
        tag: isTwoYear ? 'VIP' : null,
      ),
    ];
  }
}

class _ChecklistItem {
  final String title;
  final bool isIncluded;
  final String? tag;

  _ChecklistItem({required this.title, required this.isIncluded, this.tag});
}
