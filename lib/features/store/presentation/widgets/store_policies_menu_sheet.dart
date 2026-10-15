import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../domain/entities/store_policy_entity.dart';
import '../../domain/repositories/store_repository.dart';
import 'store_policy_sheet.dart';

class StorePoliciesMenuSheet extends StatefulWidget {
  const StorePoliciesMenuSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => const StorePoliciesMenuSheet(),
      );

  @override
  State<StorePoliciesMenuSheet> createState() => _StorePoliciesMenuSheetState();
}

class _StorePoliciesMenuSheetState extends State<StorePoliciesMenuSheet> {
  List<StorePolicyEntity> _policies = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    context.read<StoreRepository>().getStorePolicies().then((list) {
      if (mounted) setState(() { _policies = list; _loading = false; });
    }).catchError((_) {
      if (mounted) setState(() => _loading = false);
    });
  }

  IconData _icon(String k) => k.contains('return') ? Icons.assignment_return_outlined : k.contains('refund') ? Icons.currency_exchange_outlined : k.contains('shipping') ? Icons.local_shipping_outlined : k.contains('cancel') ? Icons.cancel_outlined : k.contains('coin') ? Icons.monetization_on_outlined : k.contains('privacy') ? Icons.lock_outline_rounded : k.contains('warranty') ? Icons.verified_user_outlined : k.contains('guideline') ? Icons.groups_outlined : Icons.gavel_outlined;

  String _sub(String k) => k.contains('return') ? 'Return windows, item conditions and exchange rules' : k.contains('refund') ? 'Refund processing timelines and methods' : k.contains('shipping') ? 'Coverage, tracking, and delivery timelines' : k.contains('cancel') ? 'Rules for cancelling orders before dispatch' : k.contains('coin') ? 'Rules for earning, using, and expiring coins' : k.contains('privacy') ? 'User privacy, data protection, and security' : k.contains('warranty') ? 'Product warranty terms and coverage' : k.contains('guideline') ? 'Community standards and platform conduct' : 'General platform conditions and buying rules';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.78),
      decoration: BoxDecoration(color: bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36, height: 4,
              decoration: BoxDecoration(color: isDark ? Colors.white24 : Colors.black12, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(color: AppColor.primaryBlue.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(Icons.shield_outlined, size: 18, color: AppColor.primaryBlue),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Store Policies & Guidelines', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: textPri)),
                    Text('Customer protections, guarantees & rules', style: TextStyle(fontSize: 11.5, color: textSec, fontWeight: FontWeight.w400)),
                  ],
                ),
              ),
              IconButton(icon: const Icon(Icons.close_rounded, size: 20), onPressed: () => Navigator.of(context).pop()),
            ],
          ),
          const Divider(height: 16),
          Flexible(
            child: _loading && _policies.isEmpty
                ? const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator(strokeWidth: 2)))
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: _policies.length,
                    separatorBuilder: (_, _) => Divider(height: 1, color: border.withValues(alpha: 0.5)),
                    itemBuilder: (context, index) {
                      final item = _policies[index];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03), borderRadius: BorderRadius.circular(10)),
                          child: Icon(_icon(item.key), size: 20, color: textPri),
                        ),
                        title: Text(item.title, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: textPri)),
                        subtitle: Text(_sub(item.key), style: TextStyle(fontSize: 11.5, color: textSec, fontWeight: FontWeight.w400)),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: Colors.grey),
                        onTap: () {
                          Navigator.of(context).pop();
                          StorePolicySheet.show(context, policyKey: item.key, title: item.title);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
