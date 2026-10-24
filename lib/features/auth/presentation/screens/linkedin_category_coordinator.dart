import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/models/linkedin_profile_model.dart';
import '../../domain/entities/category_item_entity.dart';
import '../bloc/register_bloc.dart';
import '../bloc/register_event.dart';
import '../bloc/register_state.dart';
import 'register_form_controllers.dart';

class LinkedInCategoryResult {
  final int? mainCategoryId;
  final String? mainCategoryName;
  final int? categoryId;
  final String? categoryName;
  final bool isOtherCategory;
  final String? pendingSubCategoryName;

  const LinkedInCategoryResult({
    this.mainCategoryId,
    this.mainCategoryName,
    this.categoryId,
    this.categoryName,
    this.isOtherCategory = false,
    this.pendingSubCategoryName,
  });
}

class LinkedInCategoryCoordinator {
  final AuthRemoteDataSource _remoteDataSource;

  LinkedInCategoryCoordinator({AuthRemoteDataSource? remoteDataSource})
      : _remoteDataSource =
            remoteDataSource ?? AuthRemoteDataSourceImpl(dioClient: DioClient());

  Future<LinkedInCategoryResult?> detectCategory({
    required BuildContext context,
    required String company,
    required LinkedInProfileModel profile,
    required RegisterState state,
    bool showSnackbar = false,
  }) async {
    try {
      final suggestion = await _remoteDataSource.suggestCategory(
        companyName: company,
        description:
            'LinkedIn Member: ${profile.fullName}. Headline: ${profile.headline ?? ''}',
      );

      if (suggestion != null && suggestion.mainCategoryName.isNotEmpty) {
        final sMain = suggestion.suggestedMainCategory;
        final matched = state.mainCategories.where((c) {
          final idMatch =
              sMain.id != null && c.id.toString() == sMain.id.toString();
          final nameMatch = sMain.name.isNotEmpty &&
              (c.name.toLowerCase().contains(sMain.name.toLowerCase()) ||
                  sMain.name.toLowerCase().contains(c.name.toLowerCase()));
          return idMatch || nameMatch;
        }).firstOrNull;

        if (matched != null) {
          final mId = matched.id is int
              ? matched.id as int
              : int.tryParse(matched.id.toString());
          if (context.mounted && mId != null) {
            context.read<RegisterBloc>().add(RegisterSubcategoriesRequested(mId));
          }
          if (showSnackbar && context.mounted) {
            AppSnackBar.showSuccess(
              context,
              'PG Genie detected: ${matched.name}',
            );
          }
          return LinkedInCategoryResult(
            mainCategoryId: mId,
            mainCategoryName: matched.name,
            pendingSubCategoryName:
                suggestion.suggestedSubCategory.name?.trim().isNotEmpty == true
                    ? suggestion.suggestedSubCategory.name!.trim()
                    : null,
          );
        }
      }
    } catch (_) {
      if (showSnackbar && context.mounted) {
        AppSnackBar.showError(
          context,
          'PG Genie could not detect category. Please choose manually.',
        );
      }
    }
    return null;
  }

  static Future<LinkedInCategoryResult?> pickMainCategory(
    BuildContext context,
    RegisterState state,
    int? currentMainId,
  ) async {
    final picked = await RegisterFormControllers.pickCategory(
      context,
      title: 'Select Industry / Interests',
      categories: state.mainCategories,
      selectedId: currentMainId,
    );
    if (picked != null) {
      final mId = picked.id is int
          ? picked.id as int
          : int.tryParse(picked.id.toString());
      if (context.mounted && mId != null) {
        context.read<RegisterBloc>().add(RegisterSubcategoriesRequested(mId));
      }
      return LinkedInCategoryResult(
        mainCategoryId: mId,
        mainCategoryName: picked.name,
      );
    }
    return null;
  }

  static Future<LinkedInCategoryResult?> pickSubCategory(
    BuildContext context,
    RegisterState state,
    int? currentSubId,
    bool isOtherCategory,
  ) async {
    final picked = await RegisterFormControllers.pickCategory(
      context,
      title: 'Select Business Category',
      categories: state.subCategories,
      selectedId: isOtherCategory ? 'other' : currentSubId,
    );
    if (picked != null) {
      final isOther = picked.isOther ||
          picked.id == 'other' ||
          picked.name.trim().toLowerCase() == 'other' ||
          picked.name.trim().toLowerCase() == 'others';
      return LinkedInCategoryResult(
        isOtherCategory: isOther,
        categoryId: isOther
            ? null
            : (picked.id is int
                ? picked.id as int
                : int.tryParse(picked.id.toString())),
        categoryName: isOther ? 'Other' : picked.name,
      );
    }
    return null;
  }

  static CategoryItemEntity? matchSubcategoryByName(
    List<CategoryItemEntity> subs,
    String? queryName,
  ) {
    if (queryName == null || queryName.trim().isEmpty) return null;
    final q = queryName.trim().toLowerCase();
    return subs.where((s) {
      final n = s.name.trim().toLowerCase();
      return n == q || n.contains(q) || q.contains(n);
    }).firstOrNull;
  }
}
