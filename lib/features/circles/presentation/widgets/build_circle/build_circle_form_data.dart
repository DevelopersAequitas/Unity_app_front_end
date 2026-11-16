import 'package:flutter/material.dart';
import 'package:unity_app/features/circles/domain/entities/circle_category_entity.dart';
import 'package:unity_app/features/circles/domain/entities/user_circle_request_entity.dart';
import 'package:unity_app/features/circles/domain/entities/user_circle_request_subcategory_entity.dart';
import 'package:unity_app/features/profile/domain/entities/profile_entity.dart';

class BuildCircleFormData {
  String circleType = 'industry';
  final nameCtrl = TextEditingController(),
      cityCtrl = TextEditingController(),
      descCtrl = TextEditingController();
  final whyCtrl = TextEditingController(),
      idealMemberCtrl = TextEditingController(),
      problemSolvedCtrl = TextEditingController();
  final founderNameCtrl = TextEditingController(),
      bizCtrl = TextEditingController(),
      yearsCtrl = TextEditingController();
  final linkedinCtrl = TextEditingController(),
      leadershipExpCtrl = TextEditingController();
  final localityCtrl = TextEditingController(),
      languageCtrl = TextEditingController(text: 'English');
  final directorNameCtrl = TextEditingController(),
      directorPhoneCtrl = TextEditingController();
  final chair1NameCtrl = TextEditingController(),
      chair1PhoneCtrl = TextEditingController();
  final chair2NameCtrl = TextEditingController(),
      chair2PhoneCtrl = TextEditingController();
  final chair3NameCtrl = TextEditingController(),
      chair3PhoneCtrl = TextEditingController();

  CircleCategoryEntity? category;
  UserCircleRequestSubcategoryEntity? founderSubcategory;
  String mode = 'hybrid',
      frequency = 'monthly',
      preferredDay = 'Wednesday',
      preferredWeek = '1',
      preferredTimeSlot = '07:30 AM - 09:30 AM';
  int targetDays = 30;
  bool skipLeadership = true;
  bool rulebookAccepted = true,
      oneMemberPerCat = true,
      permissionToShare = true,
      allInfoTrue = true;

  void prefill(ProfileEntity? profile) {
    if (profile == null) return;
    if (founderNameCtrl.text.isEmpty) {
      founderNameCtrl.text = profile.displayName;
    }
    if (bizCtrl.text.isEmpty && profile.companyName != null) {
      bizCtrl.text = profile.companyName!;
    }
    if (cityCtrl.text.isEmpty && profile.city?.name != null) {
      cityCtrl.text = profile.city!.name;
    }
    final web = profile.businessWebsite ?? profile.socialLinks?.linkedin;
    if (linkedinCtrl.text.isEmpty && web != null) linkedinCtrl.text = web;
    if (yearsCtrl.text.isEmpty && profile.experienceYears != null) {
      yearsCtrl.text = profile.experienceYears.toString();
    }
    if (leadershipExpCtrl.text.isEmpty && profile.leadershipRoles.isNotEmpty) {
      leadershipExpCtrl.text = profile.leadershipRoles.join(', ');
    }
  }

  void dispose() {
    nameCtrl.dispose();
    cityCtrl.dispose();
    descCtrl.dispose();
    whyCtrl.dispose();
    idealMemberCtrl.dispose();
    problemSolvedCtrl.dispose();
    founderNameCtrl.dispose();
    bizCtrl.dispose();
    yearsCtrl.dispose();
    linkedinCtrl.dispose();
    leadershipExpCtrl.dispose();
    localityCtrl.dispose();
    languageCtrl.dispose();
    directorNameCtrl.dispose();
    directorPhoneCtrl.dispose();
    chair1NameCtrl.dispose();
    chair1PhoneCtrl.dispose();
    chair2NameCtrl.dispose();
    chair2PhoneCtrl.dispose();
    chair3NameCtrl.dispose();
    chair3PhoneCtrl.dispose();
  }

  Map<String, dynamic> toPayload(List<RecommendedPeerEntity> peers) {
    final catId = int.tryParse(category?.id ?? '1') ?? 1;
    final years = int.tryParse(yearsCtrl.text.trim()) ?? 1;
    final bizName = bizCtrl.text.trim().isNotEmpty
        ? bizCtrl.text.trim()
        : 'Apex Properties';
    return {
      'circle_type': circleType,
      'circle_name': nameCtrl.text.trim(),
      'category_id': catId,
      'city': cityCtrl.text.trim().isNotEmpty
          ? cityCtrl.text.trim()
          : 'Ahmedabad',
      'country': 'India',
      'founder_business_name': bizName,
      'founder_category_id': catId,
      if (founderSubcategory != null)
        'founder_subcategory_id': founderSubcategory!.id,
      'meeting_mode': mode,
      'target_first_meeting_days': targetDays,
      'declarations_accepted':
          rulebookAccepted &&
          oneMemberPerCat &&
          permissionToShare &&
          allInfoTrue,
      'meeting_frequency': frequency,
      'description': descCtrl.text.trim().isNotEmpty
          ? descCtrl.text.trim()
          : 'Chartering a new circle.',
      'why_circle': whyCtrl.text.trim().isNotEmpty
          ? whyCtrl.text.trim()
          : 'Growing demand for organized networking.',
      'ideal_member': idealMemberCtrl.text.trim().isNotEmpty
          ? idealMemberCtrl.text.trim()
          : 'Active founders & business owners.',
      'problem_solved': problemSolvedCtrl.text.trim().isNotEmpty
          ? problemSolvedCtrl.text.trim()
          : 'Collaborative business dealmaking.',
      'founder_profile': {
        'name': founderNameCtrl.text.trim(),
        'business_name': bizName,
        'years_in_business': years,
        if (linkedinCtrl.text.trim().isNotEmpty)
          'website_linkedin': linkedinCtrl.text.trim(),
        'founder_category_id': catId,
        if (founderSubcategory != null)
          'founder_subcategory_id': founderSubcategory!.id,
        'leadership_experience': leadershipExpCtrl.text.trim().isNotEmpty
            ? leadershipExpCtrl.text.trim()
            : 'Experienced business leader',
      },
      'meeting_plan': {
        'format': mode,
        'preferred_day': preferredDay,
        'preferred_week': preferredWeek,
        'preferred_time_slot': preferredTimeSlot,
        'locality': localityCtrl.text.trim().isNotEmpty
            ? localityCtrl.text.trim()
            : 'Central Business District',
        'language': languageCtrl.text.trim().isNotEmpty
            ? languageCtrl.text.trim()
            : 'English',
        'target_first_meeting_days': targetDays,
      },
      'leadership': {
        'skipped': skipLeadership,
        if (!skipLeadership) ...{
          if (directorNameCtrl.text.trim().isNotEmpty)
            'director_name': directorNameCtrl.text.trim(),
          if (directorPhoneCtrl.text.trim().isNotEmpty)
            'director_phone': directorPhoneCtrl.text.trim(),
          if (chair1NameCtrl.text.trim().isNotEmpty)
            'chair_1_name': chair1NameCtrl.text.trim(),
          if (chair1PhoneCtrl.text.trim().isNotEmpty)
            'chair_1_phone': chair1PhoneCtrl.text.trim(),
          if (chair2NameCtrl.text.trim().isNotEmpty)
            'chair_2_name': chair2NameCtrl.text.trim(),
          if (chair2PhoneCtrl.text.trim().isNotEmpty)
            'chair_2_phone': chair2PhoneCtrl.text.trim(),
          if (chair3NameCtrl.text.trim().isNotEmpty)
            'chair_3_name': chair3NameCtrl.text.trim(),
          if (chair3PhoneCtrl.text.trim().isNotEmpty)
            'chair_3_phone': chair3PhoneCtrl.text.trim(),
        },
      },
      'declarations': {
        'rulebook_accepted': rulebookAccepted,
        'one_member_per_category': oneMemberPerCat,
        'permission_to_share_contacts': permissionToShare,
        'all_info_is_true': allInfoTrue,
      },
      'recommended_peers': peers.map((p) => p.toJson()).toList(),
    };
  }
}
