import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';
import 'package:unity_app/core/widgets/app_snack_bar.dart';
import 'package:unity_app/features/circles/domain/entities/circle_category_entity.dart';
import 'package:unity_app/features/circles/domain/entities/user_circle_request_subcategory_entity.dart';
import 'package:unity_app/features/circles/domain/usecases/get_user_circle_request_subcategories_usecase.dart';
import 'build_circle_picker_sheet.dart';

class BuildCircleFounderSection extends StatefulWidget {
  final TextEditingController founderNameController;
  final TextEditingController businessNameController;
  final TextEditingController yearsInBusinessController;
  final TextEditingController websiteLinkedinController;
  final TextEditingController leadershipExperienceController;
  final CircleCategoryEntity? selectedCategory;
  final UserCircleRequestSubcategoryEntity? founderSubcategory;
  final ValueChanged<UserCircleRequestSubcategoryEntity?> onSubcategoryChanged;

  const BuildCircleFounderSection({
    super.key,
    required this.founderNameController,
    required this.businessNameController,
    required this.yearsInBusinessController,
    required this.websiteLinkedinController,
    required this.leadershipExperienceController,
    this.selectedCategory,
    this.founderSubcategory,
    required this.onSubcategoryChanged,
    String? selectedCategoryName,
  });

  @override
  State<BuildCircleFounderSection> createState() =>
      _BuildCircleFounderSectionState();
}

class _BuildCircleFounderSectionState extends State<BuildCircleFounderSection> {
  bool _loadingSubcats = false;

  InputDecoration _dec(String lbl, [String? hint]) => InputDecoration(
    labelText: lbl,
    hintText: hint,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColor.lightBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColor.lightBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColor.primaryBlue, width: 1.5),
    ),
  );

  Future<void> _pickSubcategory() async {
    final cat = widget.selectedCategory;
    if (cat == null) {
      AppSnackBar.showError(
        context,
        'Please select a Category in Step 1 first.',
      );
      return;
    }
    final catId = int.tryParse(cat.id);
    if (catId == null) return;

    setState(() => _loadingSubcats = true);
    List<UserCircleRequestSubcategoryEntity> items = [];
    try {
      final useCase = context.read<GetUserCircleRequestSubcategoriesUseCase>();
      final res = await useCase(catId);
      items = res.items;
    } catch (_) {
      items = [];
    }
    if (!mounted) return;
    setState(() => _loadingSubcats = false);

    if (items.isEmpty) {
      AppSnackBar.showInfo(
        context,
        'No subcategories available for ${cat.name}.',
      );
      return;
    }

    final chosen =
        await BuildCirclePickerSheet.show<UserCircleRequestSubcategoryEntity>(
          context,
          title: 'Select Subcategory',
          items: items,
          selectedItem: items
              .where((s) => s.id == widget.founderSubcategory?.id)
              .firstOrNull,
          itemLabel: (s) => s.isLocked
              ? '${s.name} (Locked${s.lockedBy != null ? " by ${s.lockedBy}" : ""})'
              : s.name,
        );

    if (chosen != null && mounted) {
      if (chosen.isLocked) {
        AppSnackBar.showError(
          context,
          '${chosen.name} is locked by ${chosen.lockedBy ?? "another member"}.',
        );
        return;
      }
      widget.onSubcategoryChanged(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  gradient: AppColor.brandGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '2. Your Profile',
                style: AppTypography.titleSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: widget.founderNameController,
            decoration: _dec('Founder Full Name *', 'Your full name'),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Please enter your name'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: widget.businessNameController,
            decoration: _dec(
              'Business / Enterprise Name *',
              'e.g. Skyline Properties',
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Please enter your business name'
                : null,
          ),
          const SizedBox(height: 12),
          // Founder Subcategory Picker
          InkWell(
            onTap: _loadingSubcats ? null : _pickSubcategory,
            borderRadius: BorderRadius.circular(10),
            child: InputDecorator(
              decoration:
                  _dec(
                    'Your Subcategory in this Circle (Takes Seat 1 of 40)',
                  ).copyWith(
                    suffixIcon: _loadingSubcats
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: Padding(
                              padding: EdgeInsets.all(12.0),
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.founderSubcategory != null)
                                IconButton(
                                  icon: const Icon(Icons.clear, size: 16),
                                  onPressed: () =>
                                      widget.onSubcategoryChanged(null),
                                ),
                              const Icon(
                                Icons.keyboard_arrow_down,
                                color: AppColor.lightTextSecondary,
                              ),
                            ],
                          ),
                  ),
              child: Text(
                widget.founderSubcategory?.name ??
                    (widget.selectedCategory == null
                        ? 'Select Category in Step 1 first'
                        : 'Choose Subcategory in ${widget.selectedCategory!.name}'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: widget.founderSubcategory != null
                    ? AppTypography.bodySmall.copyWith(
                        color: AppColor.lightTextPrimary,
                      )
                    : AppTypography.bodySmall.copyWith(
                        color: AppColor.lightTextSecondary,
                      ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: widget.yearsInBusinessController,
            keyboardType: TextInputType.number,
            decoration: _dec('Years in Business *', 'e.g. 10'),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Please enter years in business'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: widget.websiteLinkedinController,
            decoration: _dec(
              'Website or LinkedIn URL',
              'https://linkedin.com/in/...',
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: widget.leadershipExperienceController,
            maxLines: 2,
            decoration: _dec(
              'Why you? Leadership experience *',
              'e.g. Past President of City Association, 10+ yrs leading teams',
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Please share your leadership experience'
                : null,
          ),
        ],
      ),
    );
  }
}
