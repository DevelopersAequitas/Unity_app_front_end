import 'package:flutter/material.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/advertiser_package_entity.dart';
import 'advertiser_package_item.dart';

class AdvertiserExtendSheet extends StatefulWidget {
  final String brandName;
  final String? validTo;
  final ValueChanged<AdvertiserPackageEntity> onPackageSelected;

  const AdvertiserExtendSheet({
    super.key,
    required this.brandName,
    this.validTo,
    required this.onPackageSelected,
  });

  static Future<void> show(BuildContext context, {required String brandName, String? validTo, required ValueChanged<AdvertiserPackageEntity> onPackageSelected}) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => AdvertiserExtendSheet(brandName: brandName, validTo: validTo, onPackageSelected: onPackageSelected),
    );
  }

  @override
  State<AdvertiserExtendSheet> createState() => _AdvertiserExtendSheetState();
}

class _AdvertiserExtendSheetState extends State<AdvertiserExtendSheet> {
  List<AdvertiserPackageEntity> _packages = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  Future<void> _loadPackages() async {
    try {
      final list = await AppDependencies.instance.getAdvertiserPackagesUseCase();
      if (mounted) setState(() => _packages = list.where((p) => p.isActive).toList());
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    try {
      final dt = DateTime.parse(raw).toLocal();
      const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${dt.day} ${m[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return raw.split('T').first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

    return Container(
      decoration: BoxDecoration(color: surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(width: 40, height: 4, decoration: BoxDecoration(color: textSec.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2))),
          ),
          const SizedBox(height: 14),
          Text('Extend Campaign', style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(
            widget.validTo != null && widget.validTo!.isNotEmpty ? 'Current validity ends on: ${_formatDate(widget.validTo)}' : 'Choose a package to extend ${widget.brandName}.',
            style: AppTypography.bodySmall.copyWith(color: textSec),
          ),
          const SizedBox(height: 14),
          if (_isLoading)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator(color: AppColor.primaryBlue)))
          else if (_packages.isEmpty)
            Padding(padding: const EdgeInsets.all(16), child: Text('No active packages found.', style: AppTypography.bodySmall.copyWith(color: textSec), textAlign: TextAlign.center))
          else
            ..._packages.map((pkg) => AdvertiserPackageItem(
                  package: pkg,
                  onTap: () {
                    Navigator.pop(context);
                    widget.onPackageSelected(pkg);
                  },
                )),
          const SizedBox(height: 12),
          OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 42), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: AppTypography.labelMedium.copyWith(fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
