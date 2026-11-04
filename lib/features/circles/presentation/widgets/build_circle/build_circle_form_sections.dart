import 'package:flutter/material.dart';
import 'package:unity_app/features/circles/domain/entities/circle_category_entity.dart';
import 'package:unity_app/features/circles/domain/entities/user_circle_request_subcategory_entity.dart';
import 'build_circle_details_section.dart';
import 'build_circle_form_data.dart';
import 'build_circle_founder_section.dart';
import 'build_circle_leadership_section.dart';
import 'build_circle_meeting_plan_section.dart';
import 'build_circle_purpose_section.dart';

class BuildCircleFormSections extends StatelessWidget {
  final GlobalKey? step1Key;
  final GlobalKey? step2Key;
  final GlobalKey? step3Key;
  final GlobalKey? step4Key;
  final BuildCircleFormData formData;
  final List<CircleCategoryEntity> categories;
  final ValueChanged<CircleCategoryEntity?> onCategoryChanged;
  final ValueChanged<UserCircleRequestSubcategoryEntity?>
  onFounderSubcategoryChanged;
  final ValueChanged<String> onCircleTypeChanged;
  final ValueChanged<String> onFormatChanged;
  final ValueChanged<String> onDayChanged;
  final ValueChanged<String> onWeekChanged;
  final ValueChanged<String> onTimeSlotChanged;
  final ValueChanged<int> onTargetDaysChanged;
  final ValueChanged<bool> onSkipLeadershipChanged;

  const BuildCircleFormSections({
    super.key,
    this.step1Key,
    this.step2Key,
    this.step3Key,
    this.step4Key,
    required this.formData,
    required this.categories,
    required this.onCategoryChanged,
    required this.onFounderSubcategoryChanged,
    required this.onCircleTypeChanged,
    required this.onFormatChanged,
    required this.onDayChanged,
    required this.onWeekChanged,
    required this.onTimeSlotChanged,
    required this.onTargetDaysChanged,
    required this.onSkipLeadershipChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Circle Basics
        KeyedSubtree(
          key: step1Key,
          child: BuildCircleDetailsSection(
            circleType: formData.circleType,
            onCircleTypeChanged: onCircleTypeChanged,
            circleNameController: formData.nameCtrl,
            cityController: formData.cityCtrl,
            descriptionController: formData.descCtrl,
            categories: categories,
            selectedCategory: formData.category,
            onCategoryChanged: onCategoryChanged,
          ),
        ),
        const SizedBox(height: 14),
        BuildCirclePurposeSection(
          whyCircleController: formData.whyCtrl,
          idealMemberController: formData.idealMemberCtrl,
          problemSolvedController: formData.problemSolvedCtrl,
        ),
        const SizedBox(height: 14),

        // 2. Founder Profile (Prefilled)
        KeyedSubtree(
          key: step2Key,
          child: BuildCircleFounderSection(
            founderNameController: formData.founderNameCtrl,
            businessNameController: formData.bizCtrl,
            yearsInBusinessController: formData.yearsCtrl,
            websiteLinkedinController: formData.linkedinCtrl,
            selectedCategory: formData.category,
            founderSubcategory: formData.founderSubcategory,
            onSubcategoryChanged: onFounderSubcategoryChanged,
            leadershipExperienceController: formData.leadershipExpCtrl,
          ),
        ),
        const SizedBox(height: 14),

        // 3. Meeting Plan
        KeyedSubtree(
          key: step3Key,
          child: BuildCircleMeetingPlanSection(
            format: formData.mode,
            onFormatChanged: onFormatChanged,
            preferredDay: formData.preferredDay,
            onDayChanged: onDayChanged,
            preferredWeek: formData.preferredWeek,
            onWeekChanged: onWeekChanged,
            preferredTimeSlot: formData.preferredTimeSlot,
            onTimeSlotChanged: onTimeSlotChanged,
            localityController: formData.localityCtrl,
            languageController: formData.languageCtrl,
            targetDays: formData.targetDays,
            onTargetDaysChanged: onTargetDaysChanged,
          ),
        ),
        const SizedBox(height: 14),

        // 4. Leadership (Optional)
        KeyedSubtree(
          key: step4Key,
          child: BuildCircleLeadershipSection(
            isSkipped: formData.skipLeadership,
            onSkipChanged: onSkipLeadershipChanged,
            directorNameController: formData.directorNameCtrl,
            directorPhoneController: formData.directorPhoneCtrl,
            chair1NameController: formData.chair1NameCtrl,
            chair1PhoneController: formData.chair1PhoneCtrl,
            chair2NameController: formData.chair2NameCtrl,
            chair2PhoneController: formData.chair2PhoneCtrl,
            chair3NameController: formData.chair3NameCtrl,
            chair3PhoneController: formData.chair3PhoneCtrl,
          ),
        ),
      ],
    );
  }
}
