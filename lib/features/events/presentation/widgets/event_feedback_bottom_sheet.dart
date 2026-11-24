import 'package:dio/dio.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/utils/app_error_handler.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/primary_pill_button.dart';
import '../../domain/entities/event_entity.dart';
import '../../domain/repositories/events_repository.dart';

class EventFeedbackBottomSheet extends StatefulWidget {
  final EventEntity event;
  final Function(int rating, String feedback)? onSubmitted;

  const EventFeedbackBottomSheet({
    super.key,
    required this.event,
    this.onSubmitted,
  });

  static Future<void> show(
    BuildContext context, {
    required EventEntity event,
    Function(int rating, String feedback)? onSubmitted,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RepositoryProvider.value(
        value: context.read<EventsRepository>(),
        child: EventFeedbackBottomSheet(event: event, onSubmitted: onSubmitted),
      ),
    );
  }

  @override
  State<EventFeedbackBottomSheet> createState() =>
      _EventFeedbackBottomSheetState();
}

class _EventFeedbackBottomSheetState extends State<EventFeedbackBottomSheet> {
  int _selectedRating = 5;
  final TextEditingController _feedbackController = TextEditingController();
  final Set<String> _selectedTags = {};
  bool? _wouldRecommend = true;
  bool _isSubmitting = false;

  static const List<String> _feedbackTags = [
    'Great Networking',
    'Inspiring Speakers',
    'Valuable Insights',
    'Well Organized',
    'Relevant Topics',
    'Business Opportunities',
    'Great Venue',
  ];

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  String _getRatingLabel(int rating) {
    switch (rating) {
      case 1:
        return 'Poor';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Very Good';
      case 5:
        return 'Excellent';
      default:
        return 'Tap or slide to rate';
    }
  }

  Color _getRatingColor(int rating) {
    switch (rating) {
      case 1:
        return const Color(0xFFEF4444);
      case 2:
        return const Color(0xFFF97316);
      case 3:
        return const Color(0xFFF59E0B);
      case 4:
        return const Color(0xFF10B981);
      case 5:
        return const Color(0xFF059669);
      default:
        return AppColor.primaryBlue;
    }
  }

  Future<void> _submitFeedback() async {
    if (_selectedRating <= 0) {
      AppSnackBar.showError(context, 'Please select a star rating first.');
      return;
    }

    setState(() => _isSubmitting = true);
    HapticFeedback.mediumImpact();

    try {
      final repo = context.read<EventsRepository>();
      final success = await repo.submitEventFeedback(
        eventId: widget.event.eventId,
        occurrenceId: widget.event.occurrenceId,
        rating: _selectedRating,
        feedback: _feedbackController.text.trim(),
        tags: _selectedTags.toList(),
        wouldRecommend: _wouldRecommend,
      );

      if (!mounted) return;

      if (success) {
        widget.onSubmitted?.call(
          _selectedRating,
          _feedbackController.text.trim(),
        );
        Navigator.of(context).pop();
        AppSnackBar.showSuccess(
          context,
          'Thank you! Your feedback has been shared with the organizers.',
        );
      } else {
        AppSnackBar.showError(
          context,
          'Could not submit feedback. Please try again.',
        );
      }
    } catch (e) {
      if (!mounted) return;
      final msg = AppErrorHandler.toUserFriendlyMessage(e);
      final lower = msg.toLowerCase();
      if (lower.contains('already') || lower.contains('duplicate')) {
        widget.onSubmitted?.call(
          _selectedRating,
          _feedbackController.text.trim(),
        );
        Navigator.of(context).pop();
        AppSnackBar.showSuccess(
          context,
          'Feedback has already been submitted for this event.',
        );
      } else if (lower.contains('attend') ||
          lower.contains('register') ||
          (e is DioException && e.response?.statusCode == 403)) {
        Navigator.of(context).pop();
        AppSnackBar.showError(
          context,
          msg.isNotEmpty
              ? msg
              : 'You must attend or register for the event to submit feedback.',
        );
      } else {
        AppSnackBar.showError(context, msg);
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final textPrimary = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final textSecondary = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 14,
        bottom: bottomInset > 0
            ? bottomInset + 16
            : 24 +
                  math.max(
                    MediaQuery.paddingOf(context).bottom,
                    MediaQuery.viewPaddingOf(context).bottom,
                  ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Drag Handle & Close Button
              Row(
                children: [
                  const SizedBox(width: 30),
                  const Spacer(),
                  Container(
                    width: 44,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: borderColor,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColor.darkSurfaceSubtle
                            : AppColor.lightSurfaceMuted,
                        shape: BoxShape.circle,
                        border: Border.all(color: borderColor, width: 0.8),
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: 17,
                        color: textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Title and Event Name
              Text(
                'Event Feedback',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                widget.event.title.isNotEmpty
                    ? widget.event.title
                    : 'How was your event experience?',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: textSecondary,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),

              // Interactive Star Rating Bar with Swipe Auto-Fill / Unfill
              Center(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const double starSize = 38.0;
                    const double starPadding = 5.0;
                    const double starUnitWidth = starSize + (starPadding * 2);
                    const double totalBarWidth = starUnitWidth * 5;

                    void updateRatingFromOffset(Offset localPosition) {
                      final clampedX = localPosition.dx.clamp(
                        0.0,
                        totalBarWidth,
                      );
                      final newRating = ((clampedX / totalBarWidth) * 5)
                          .ceil()
                          .clamp(1, 5);
                      if (newRating != _selectedRating) {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedRating = newRating);
                      }
                    }

                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (details) =>
                          updateRatingFromOffset(details.localPosition),
                      onHorizontalDragStart: (details) =>
                          updateRatingFromOffset(details.localPosition),
                      onHorizontalDragUpdate: (details) =>
                          updateRatingFromOffset(details.localPosition),
                      child: SizedBox(
                        width: totalBarWidth,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (index) {
                            final starIndex = index + 1;
                            final isSelected = starIndex <= _selectedRating;
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: starPadding,
                              ),
                              child: AnimatedScale(
                                scale: isSelected ? 1.15 : 1.0,
                                duration: const Duration(milliseconds: 150),
                                child: Icon(
                                  isSelected
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  size: starSize,
                                  color: isSelected
                                      ? const Color(0xFFF59E0B)
                                      : (isDark
                                            ? Colors.white24
                                            : const Color(0xFFCBD5E1)),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _getRatingColor(
                      _selectedRating,
                    ).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getRatingLabel(_selectedRating),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _getRatingColor(_selectedRating),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Quick Tag Chips
              Text(
                'What stood out the most?',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _feedbackTags.map((tag) {
                  final isTagSelected = _selectedTags.contains(tag);
                  return FilterChip(
                    label: Text(tag),
                    labelStyle: TextStyle(
                      fontSize: 11.5,
                      fontWeight: isTagSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isTagSelected
                          ? AppColor.primaryBlue
                          : textSecondary,
                    ),
                    selected: isTagSelected,
                    selectedColor: AppColor.primaryBlue.withValues(alpha: 0.1),
                    backgroundColor: isDark
                        ? AppColor.darkSurfaceSubtle
                        : AppColor.lightSurfaceMuted,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isTagSelected
                            ? AppColor.primaryBlue
                            : borderColor,
                        width: isTagSelected ? 1.2 : 0.8,
                      ),
                    ),
                    showCheckmark: false,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    onSelected: (selected) {
                      HapticFeedback.lightImpact();
                      setState(() {
                        if (selected) {
                          _selectedTags.add(tag);
                        } else {
                          _selectedTags.remove(tag);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Feedback Text Area
              Text(
                'Detailed Experience & Suggestions',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColor.darkSurfaceSubtle
                      : AppColor.lightSurfaceMuted,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor, width: 0.8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: TextField(
                  controller: _feedbackController,
                  maxLines: 4,
                  minLines: 3,
                  style: TextStyle(fontSize: 13, color: textPrimary),
                  decoration: InputDecoration(
                    hintText:
                        'Share your experience, takeaways, or any feedback for future editions...',
                    hintStyle: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColor.darkTextDisabled
                          : AppColor.lightTextDisabled,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Would you recommend?
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Would you recommend Peers events to others?',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ChoiceChip(
                        label: const Text('Yes'),
                        labelStyle: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _wouldRecommend == true
                              ? AppColor.primaryBlue
                              : textSecondary,
                        ),
                        selected: _wouldRecommend == true,
                        selectedColor: AppColor.primaryBlue.withValues(
                          alpha: 0.12,
                        ),
                        backgroundColor: isDark
                            ? AppColor.darkSurfaceSubtle
                            : AppColor.lightSurfaceMuted,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: _wouldRecommend == true
                                ? AppColor.primaryBlue
                                : borderColor,
                          ),
                        ),
                        showCheckmark: false,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _wouldRecommend = true);
                        },
                      ),
                      const SizedBox(width: 6),
                      ChoiceChip(
                        label: const Text('No'),
                        labelStyle: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _wouldRecommend == false
                              ? const Color(0xFFEF4444)
                              : textSecondary,
                        ),
                        selected: _wouldRecommend == false,
                        selectedColor: const Color(
                          0xFFEF4444,
                        ).withValues(alpha: 0.12),
                        backgroundColor: isDark
                            ? AppColor.darkSurfaceSubtle
                            : AppColor.lightSurfaceMuted,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: _wouldRecommend == false
                                ? const Color(0xFFEF4444)
                                : borderColor,
                          ),
                        ),
                        showCheckmark: false,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _wouldRecommend = false);
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Submit Button
              PrimaryPillButton(
                label: 'Submit Feedback',
                iconData: Icons.check_circle_rounded,
                isLoading: _isSubmitting,
                onPressed: _isSubmitting ? null : _submitFeedback,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
