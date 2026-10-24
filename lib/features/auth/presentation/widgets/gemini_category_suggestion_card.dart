import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../data/models/ai_category_suggestion_model.dart';

class GeminiCategorySuggestionCard extends StatelessWidget {
  final AiCategorySuggestionModel? suggestion;
  final bool isLoading;
  final VoidCallback onSuggest;
  final VoidCallback onApply;
  final bool isApplied;

  const GeminiCategorySuggestionCard({
    super.key,
    required this.suggestion,
    required this.isLoading,
    required this.onSuggest,
    required this.onApply,
    this.isApplied = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isLoading) {
      return Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColor.darkSurfaceSubtle : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF8B5CF6).withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B5CF6)),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Gemini AI is analyzing your business profile...',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF8B5CF6),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (suggestion == null) {
      return Container(
        margin: const EdgeInsets.only(bottom: 14),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onSuggest,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                    const Color(0xFF3B82F6).withValues(alpha: 0.12),
                  ],
                ),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFF8B5CF6).withValues(alpha: 0.35),
                  width: 0.9,
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.auto_awesome,
                    size: 16,
                    color: Color(0xFF8B5CF6),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'AI Auto-Suggest Category & Subcategory',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF8B5CF6),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 11,
                    color: Color(0xFF8B5CF6),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final confidencePercent = (suggestion!.confidence * 100).toInt();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurfaceSubtle : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isApplied
              ? AppColor.primaryGreen
              : const Color(0xFF8B5CF6).withValues(alpha: 0.45),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8B5CF6).withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  size: 13,
                  color: Color(0xFF8B5CF6),
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'Gemini AI Category Match',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF8B5CF6),
                  letterSpacing: -0.1,
                ),
              ),
              const Spacer(),
              if (confidencePercent > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: isApplied
                        ? AppColor.primaryGreen.withValues(alpha: 0.15)
                        : const Color(0xFF8B5CF6).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isApplied ? 'Applied' : '$confidencePercent% match',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isApplied
                          ? AppColor.primaryGreen
                          : const Color(0xFF8B5CF6),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),

          // Main category
          Text(
            suggestion!.mainCategoryName,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),

          // Subcategory if present
          if (suggestion!.subCategoryName != null &&
              suggestion!.subCategoryName!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              'Domain: ${suggestion!.subCategoryName}',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: isDark ? AppColor.darkTextSecondary : const Color(0xFF64748B),
              ),
            ),
          ],

          if (suggestion!.reasoning.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              suggestion!.reasoning,
              style: TextStyle(
                fontSize: 11,
                fontStyle: FontStyle.italic,
                color: isDark ? AppColor.darkTextSecondary : const Color(0xFF64748B),
                height: 1.25,
              ),
            ),
          ],

          const SizedBox(height: 8),

          // Action buttons
          Row(
            children: [
              if (!isApplied)
                ElevatedButton.icon(
                  onPressed: onApply,
                  icon: const Icon(Icons.check_rounded, size: 14),
                  label: const Text('Apply Match'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B5CF6),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: onSuggest,
                style: TextButton.styleFrom(
                  foregroundColor: isDark ? Colors.white70 : const Color(0xFF64748B),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                child: const Text('Re-analyze'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
