import 'package:flutter/material.dart';
import 'package:unity_app/core/widgets/app_snack_bar.dart';
import 'package:unity_app/features/profile/domain/entities/profile_entity.dart';
import 'package:unity_app/features/circles/domain/entities/user_circle_request_entity.dart';

class BuildCirclePeerHelper {
  BuildCirclePeerHelper._();

  static String normPhone(String? p) {
    if (p == null) return '';
    final d = p.replaceAll(RegExp(r'\D'), '');
    return d.length >= 10 ? d.substring(d.length - 10) : d;
  }

  static bool isSelf(String? phone, String? email, ProfileEntity? user) {
    if (user == null) return false;
    final p10 = normPhone(phone);
    final up10 = normPhone(user.phone);
    if (p10.isNotEmpty && p10 == up10) return true;
    final eNorm = email?.trim().toLowerCase() ?? '';
    final ueNorm = (user.email ?? '').trim().toLowerCase();
    return eNorm.isNotEmpty && eNorm == ueNorm;
  }

  static RecommendedPeerEntity? validate({
    required BuildContext context,
    required String name,
    String? phone,
    String? email,
    String? businessName,
    int? categoryId,
    String? categoryName,
    int? subcategoryId,
    String? subcategoryName,
    String? source,
    String? interestLevel,
    int? founderCategoryId,
    int? founderSubcategoryId,
    bool isPeer = false,
    int activeCirclesCount = 0,
    String? statusTag,
    required ProfileEntity? profile,
    required List<RecommendedPeerEntity> existingPeers,
  }) {
    final cName = name.trim();
    final cPhone = phone?.trim() ?? '';
    final cBiz = businessName?.trim() ?? '';
    if (cName.isEmpty) {
      AppSnackBar.showError(context, 'Peer name cannot be empty');
      return null;
    }
    final p10 = normPhone(cPhone);
    if (p10.length != 10) {
      AppSnackBar.showError(context, 'Please enter a valid 10-digit mobile number');
      return null;
    }
    if (cBiz.isEmpty) {
      AppSnackBar.showError(context, 'Please enter business / firm name for $cName');
      return null;
    }
    if (categoryId == null) {
      AppSnackBar.showError(context, 'Please select an industry category for $cName');
      return null;
    }
    if (isSelf(cPhone, email, profile)) {
      AppSnackBar.showError(context, 'You cannot recommend yourself.');
      return null;
    }
    if (existingPeers.any((p) => normPhone(p.phone) == p10)) {
      AppSnackBar.showError(context, 'Phone $p10 is already in the list.');
      return null;
    }
    if (founderSubcategoryId != null && subcategoryId != null && subcategoryId == founderSubcategoryId) {
      AppSnackBar.showError(context, 'This subcategory is reserved for the Circle Founder.');
      return null;
    }
    if (subcategoryId != null) {
      if (existingPeers.any((p) => p.subcategoryId == subcategoryId)) {
        AppSnackBar.showError(context, 'This subcategory is already assigned to another peer in this circle.');
        return null;
      }
    }

    return RecommendedPeerEntity(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: cName,
      phone: p10,
      email: email?.trim(),
      businessName: cBiz,
      categoryId: categoryId,
      categoryName: categoryName,
      subcategoryId: subcategoryId,
      subcategoryName: subcategoryName,
      source: source ?? 'manual',
      interestLevel: interestLevel ?? 'high',
      isPeer: isPeer,
      activeCirclesCount: activeCirclesCount,
      statusTag: statusTag,
    );
  }
}
