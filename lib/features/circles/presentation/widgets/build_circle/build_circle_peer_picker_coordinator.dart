import 'package:flutter/material.dart';
import 'package:unity_app/core/widgets/app_snack_bar.dart';
import 'package:unity_app/features/profile/domain/entities/profile_entity.dart';
import 'package:unity_app/features/circles/domain/entities/circle_category_entity.dart';
import 'package:unity_app/features/circles/domain/entities/user_circle_request_entity.dart';
import 'package:unity_app/features/circles/domain/usecases/check_circle_request_peer_usecase.dart';
import 'build_circle_manual_dialog.dart';
import 'build_circle_peer_helper.dart';

class BuildCirclePeerPickerCoordinator {
  BuildCirclePeerPickerCoordinator._();

  static Future<void> checkAndAdd({
    required BuildContext context,
    String? name,
    String? phone,
    String? biz,
    int? catId,
    ProfileEntity? profile,
    int? founderCategoryId,
    String? founderCategoryName,
    int? founderSubcategoryId,
    String? requestId,
    String source = 'manual',
    required List<CircleCategoryEntity> categories,
    required List<RecommendedPeerEntity> existingPeers,
    required ValueChanged<RecommendedPeerEntity> onPeerAdded,
    required CheckCircleRequestPeerUseCase checkPeerUseCase,
  }) async {
    final takenIds = existingPeers
        .map((p) => p.subcategoryId)
        .whereType<int>()
        .toList();
    if (founderSubcategoryId != null && !takenIds.contains(founderSubcategoryId)) {
      takenIds.add(founderSubcategoryId);
    }

    final defaultCatId = founderCategoryId ?? catId;
    final defaultCatName = founderCategoryName ??
        categories
            .where((c) =>
                int.tryParse(c.id) == defaultCatId ||
                c.id == defaultCatId?.toString())
            .firstOrNull
            ?.name;

    void openManual({
      String? n,
      String? p,
      String? b,
      int? cId,
      String? cName,
      int? sId,
      String? sName,
    }) {
      final selectedCatId = founderCategoryId ?? cId ?? defaultCatId;
      final selectedCatName = founderCategoryName ?? cName ?? defaultCatName;

      BuildCircleManualDialog.show(
        context,
        initialName: n,
        initialPhone: p,
        initialBusiness: b,
        initialCategoryId: selectedCatId,
        initialCategoryName: selectedCatName,
        initialSubcategoryId: sId,
        initialSubcategoryName: sName,
        isCategoryLocked: founderCategoryId != null || defaultCatId != null,
        requestId: requestId,
        takenIds: takenIds,
        categories: categories,
        onAdd: (nm, ph, bz, c, cn, subId, subName, intLvl) {
          final item = BuildCirclePeerHelper.validate(
            context: context,
            name: nm,
            phone: ph,
            businessName: bz,
            categoryId: selectedCatId ?? c,
            categoryName: selectedCatName ?? cn,
            subcategoryId: subId,
            subcategoryName: subName,
            source: source,
            interestLevel: intLvl,
            founderCategoryId: founderCategoryId,
            founderSubcategoryId: founderSubcategoryId,
            profile: profile,
            existingPeers: existingPeers,
          );
          if (item != null) {
            onPeerAdded(item);
            AppSnackBar.showSuccess(context, 'Added ${item.name}');
          }
        },
      );
    }

    if (phone == null || phone.isEmpty) {
      openManual(n: name, cId: defaultCatId, cName: defaultCatName);
      return;
    }

    PeerCheckEntity? check;
    try {
      check = await checkPeerUseCase(phone);
    } catch (_) {}

    if (!context.mounted) return;

    final fName = check?.name ?? name ?? '';
    final fBiz = check?.businessName ?? biz;
    final fCatId = founderCategoryId ?? defaultCatId;
    final fCatName = founderCategoryName ?? defaultCatName;
    final fSubId = (check?.categoryId == fCatId) ? check?.subcategoryId : null;
    final fSubName = (check?.categoryId == fCatId) ? check?.subcategoryName : null;

    if (fBiz == null || fBiz.isEmpty || fSubId == null) {
      openManual(
        n: fName,
        p: phone,
        b: fBiz,
        cId: fCatId,
        cName: fCatName,
        sId: fSubId,
        sName: fSubName,
      );
      return;
    }

    final item = BuildCirclePeerHelper.validate(
      context: context,
      name: fName,
      phone: phone,
      businessName: fBiz,
      categoryId: fCatId,
      categoryName: fCatName,
      subcategoryId: fSubId,
      subcategoryName: fSubName,
      source: source,
      isPeer: check?.isPeer ?? false,
      activeCirclesCount: check?.activeCirclesCount ?? 0,
      statusTag: check?.statusTag,
      profile: profile,
      founderCategoryId: founderCategoryId,
      founderSubcategoryId: founderSubcategoryId,
      existingPeers: existingPeers,
    );
    if (item != null) {
      onPeerAdded(item);
      AppSnackBar.showSuccess(
        context,
        'Added ${item.name} (${item.statusTag ?? "Complete"})',
      );
    }
  }
}
