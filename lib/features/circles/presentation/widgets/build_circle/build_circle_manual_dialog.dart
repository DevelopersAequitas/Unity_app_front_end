import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';
import 'package:unity_app/core/widgets/app_snack_bar.dart';
import 'package:unity_app/features/circles/domain/entities/circle_category_entity.dart';
import 'package:unity_app/features/circles/domain/entities/user_circle_request_subcategory_entity.dart';
import 'package:unity_app/features/circles/domain/usecases/get_user_circle_request_subcategories_usecase.dart';
import 'build_circle_peer_helper.dart';
import 'build_circle_picker_sheet.dart';

class BuildCircleManualDialog extends StatefulWidget {
  final String? initialName, initialPhone, initialBusiness;
  final int? initialCategoryId;
  final String? initialCategoryName;
  final int? initialSubcategoryId;
  final String? initialSubcategoryName;
  final bool isCategoryLocked;
  final String? requestId;
  final List<int>? takenIds;
  final List<CircleCategoryEntity> categories;
  final void Function(
    String name,
    String phone,
    String business,
    int? catId,
    String? catName,
    int? subCatId,
    String? subCatName,
    String interest,
  ) onAdd;

  const BuildCircleManualDialog({
    super.key,
    this.initialName,
    this.initialPhone,
    this.initialBusiness,
    this.initialCategoryId,
    this.initialCategoryName,
    this.initialSubcategoryId,
    this.initialSubcategoryName,
    this.isCategoryLocked = false,
    this.requestId,
    this.takenIds,
    this.categories = const [],
    required this.onAdd,
  });

  static Future<void> show(
    BuildContext context, {
    String? initialName,
    String? initialPhone,
    String? initialBusiness,
    int? initialCategoryId,
    String? initialCategoryName,
    int? initialSubcategoryId,
    String? initialSubcategoryName,
    bool isCategoryLocked = false,
    String? requestId,
    List<int>? takenIds,
    List<CircleCategoryEntity> categories = const [],
    required void Function(
      String name,
      String phone,
      String business,
      int? catId,
      String? catName,
      int? subCatId,
      String? subCatName,
      String interest,
    ) onAdd,
  }) =>
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (ctx) => BuildCircleManualDialog(
          initialName: initialName,
          initialPhone: initialPhone,
          initialBusiness: initialBusiness,
          initialCategoryId: initialCategoryId,
          initialCategoryName: initialCategoryName,
          initialSubcategoryId: initialSubcategoryId,
          initialSubcategoryName: initialSubcategoryName,
          isCategoryLocked: isCategoryLocked,
          requestId: requestId,
          takenIds: takenIds,
          categories: categories,
          onAdd: onAdd,
        ),
      );

  @override
  State<BuildCircleManualDialog> createState() =>
      _BuildCircleManualDialogState();
}

class _BuildCircleManualDialogState extends State<BuildCircleManualDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameCtrl = TextEditingController(text: widget.initialName);
  late final _phoneCtrl = TextEditingController(
      text: BuildCirclePeerHelper.normPhone(widget.initialPhone));
  late final _bizCtrl = TextEditingController(text: widget.initialBusiness);
  late final bool _isCategoryLocked;
  int? _catId;
  String? _catName;
  int? _subCatId;
  String? _subCatName;
  bool _loadingSubcats = false;

  @override
  void initState() {
    super.initState();
    _isCategoryLocked = widget.isCategoryLocked || (widget.initialCategoryId != null);
    _catId = widget.initialCategoryId;
    _catName = widget.initialCategoryName ??
        widget.categories
            .where((c) =>
                int.tryParse(c.id) == _catId || c.id == _catId?.toString())
            .firstOrNull
            ?.name;
    _subCatId = widget.initialSubcategoryId;
    _subCatName = widget.initialSubcategoryName;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _bizCtrl.dispose();
    super.dispose();
  }

  InputDecoration _dec(String lbl, [String? hint]) => InputDecoration(
        labelText: lbl,
        hintText: hint,
        isDense: true,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColor.lightBorder)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColor.lightBorder)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide:
                const BorderSide(color: AppColor.primaryBlue, width: 1.5)),
      );

  Future<void> _pickSubcategory() async {
    if (_catId == null) {
      AppSnackBar.showError(context, 'Please select an industry category first.');
      return;
    }
    setState(() => _loadingSubcats = true);
    List<UserCircleRequestSubcategoryEntity> items = [];
    try {
      final useCase = context.read<GetUserCircleRequestSubcategoriesUseCase>();
      final res = await useCase(
        _catId!,
        requestId: widget.requestId,
        takenIds: widget.takenIds,
      );
      items = res.items;
    } catch (_) {
      items = [];
    }
    if (!mounted) return;
    setState(() => _loadingSubcats = false);

    if (items.isEmpty) {
      AppSnackBar.showInfo(context, 'No subcategories available for this category.');
      return;
    }

    final chosen = await BuildCirclePickerSheet.show<UserCircleRequestSubcategoryEntity>(
      context,
      title: 'Select Subcategory',
      items: items,
      selectedItem: items.where((s) => s.id == _subCatId).firstOrNull,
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
      setState(() {
        _subCatId = chosen.id;
        _subCatName = chosen.name;
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate() || _catId == null) return;
    Navigator.pop(context);
    widget.onAdd(
      _nameCtrl.text.trim(),
      _phoneCtrl.text.trim(),
      _bizCtrl.text.trim(),
      _catId,
      _catName,
      _subCatId,
      _subCatName,
      'high',
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets;
    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        child: Container(
          decoration: const BoxDecoration(
              color: AppColor.lightSurface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    Expanded(
                      child: Text('Add Recommended Peer',
                          style: AppTypography.titleMedium
                              .copyWith(fontWeight: FontWeight.w700, fontSize: 16),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                    IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => Navigator.pop(context)),
                  ]),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: _dec('Full Name *'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter full name'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10)
                    ],
                    decoration: _dec('Phone (10 Digits) *', 'e.g. 9825012345')
                        .copyWith(counterText: ''),
                    validator: (v) => (v == null || v.trim().length != 10)
                        ? 'Enter a valid 10-digit mobile number'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _bizCtrl,
                    decoration: _dec('Business / Firm Name *', 'e.g. Sharma Architects'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter business / firm name'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  FormField<int>(
                    validator: (_) =>
                        _catId == null ? 'Please select an industry category' : null,
                    builder: (fieldState) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: _isCategoryLocked
                              ? () {
                                  AppSnackBar.showInfo(
                                    context,
                                    'Main category is fixed to this circle\'s category (${_catName ?? "Industry Category"}).',
                                  );
                                }
                              : () async {
                                  final chosen = await BuildCirclePickerSheet.show<CircleCategoryEntity>(
                                    context,
                                    title: 'Select Industry Category',
                                    items: widget.categories,
                                    selectedItem: widget.categories
                                        .where((c) =>
                                            int.tryParse(c.id) == _catId ||
                                            c.id == _catId?.toString())
                                        .firstOrNull,
                                    itemLabel: (c) => c.name,
                                  );
                                  if (chosen != null) {
                                    setState(() {
                                      _catId = int.tryParse(chosen.id);
                                      _catName = chosen.name;
                                      _subCatId = null;
                                      _subCatName = null;
                                    });
                                    fieldState.didChange(_catId);
                                  }
                                },
                          borderRadius: BorderRadius.circular(10),
                          child: InputDecorator(
                            decoration: _dec('Industry Category *').copyWith(
                              helperText: _isCategoryLocked
                                  ? 'Fixed to this circle\'s category'
                                  : null,
                              helperStyle: TextStyle(
                                fontSize: 11,
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? AppColor.darkTextSecondary
                                    : AppColor.lightTextSecondary,
                              ),
                              suffixIcon: _isCategoryLocked
                                  ? const Tooltip(
                                      message: 'Fixed to Circle Category',
                                      child: Icon(
                                        Icons.lock_outline,
                                        size: 18,
                                        color: AppColor.lightTextSecondary,
                                      ),
                                    )
                                  : const Icon(Icons.keyboard_arrow_down,
                                      color: AppColor.lightTextSecondary),
                            ),
                            child: Text(
                              _catName ?? 'Select Category',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _catName != null
                                  ? AppTypography.bodySmall
                                      .copyWith(color: AppColor.lightTextPrimary)
                                  : AppTypography.bodySmall.copyWith(
                                      color: AppColor.lightTextSecondary),
                            ),
                          ),
                        ),
                        if (fieldState.hasError)
                          Padding(
                            padding: const EdgeInsets.only(top: 4, left: 12),
                            child: Text(fieldState.errorText!,
                                style: AppTypography.labelSmall
                                    .copyWith(color: AppColor.error, fontSize: 11)),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Subcategory Selection (Seat)
                  InkWell(
                    onTap: _loadingSubcats ? null : _pickSubcategory,
                    borderRadius: BorderRadius.circular(10),
                    child: InputDecorator(
                      decoration: _dec('Subcategory').copyWith(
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
                                  if (_subCatId != null)
                                    IconButton(
                                      icon: const Icon(Icons.clear, size: 16),
                                      onPressed: () => setState(() {
                                        _subCatId = null;
                                        _subCatName = null;
                                      }),
                                    ),
                                  const Icon(Icons.keyboard_arrow_down,
                                      color: AppColor.lightTextSecondary),
                                ],
                              ),
                      ),
                      child: Text(
                        _subCatName ??
                            (_catId == null
                                ? 'Select Category First'
                                : 'Choose Subcategory (Takes a Seat)'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _subCatName != null
                            ? AppTypography.bodySmall
                                .copyWith(color: AppColor.lightTextPrimary)
                            : AppTypography.bodySmall.copyWith(
                                color: AppColor.lightTextSecondary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    decoration: BoxDecoration(
                        gradient: AppColor.brandGradient,
                        borderRadius: BorderRadius.circular(10)),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.transparent,
                          shadowColor: AppColor.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 12)),
                      onPressed: _submit,
                      child: Text('Save Peer to Proposal',
                          style: AppTypography.labelLarge.copyWith(
                              color: AppColor.white,
                              fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
