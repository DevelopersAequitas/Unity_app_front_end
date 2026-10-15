import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../domain/entities/store_policy_entity.dart';
import '../../domain/repositories/store_repository.dart';

class StorePolicySheet extends StatefulWidget {
  final String policyKey;
  final String? initialTitle;

  const StorePolicySheet({super.key, required this.policyKey, this.initialTitle});

  static Future<void> show(BuildContext context, {required String policyKey, String? title, String? policyType}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StorePolicySheet(policyKey: policyKey, initialTitle: title),
    );
  }

  @override
  State<StorePolicySheet> createState() => _StorePolicySheetState();
}

class _StorePolicySheetState extends State<StorePolicySheet> {
  StorePolicyEntity? _policy;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    try {
      final res = await context.read<StoreRepository>().getStorePolicy(widget.policyKey);
      if (mounted) setState(() { _policy = res; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final title = _policy?.title ?? widget.initialTitle ?? 'Store Policy';

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
      decoration: BoxDecoration(color: bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
              Expanded(
                child: Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: textPri)),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 20),
                onPressed: () => Navigator.of(context).pop(),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          if (_policy != null)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColor.primaryBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'Version ${_policy!.version} • ${_policy!.status}',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColor.primaryBlue),
              ),
            ),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Flexible(
            child: SingleChildScrollView(
              child: _loading
                  ? const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator(strokeWidth: 2)))
                  : _error != null
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: Center(
                            child: Text(_error!, style: TextStyle(fontSize: 13, color: AppColor.error, fontWeight: FontWeight.w400)),
                          ),
                        )
                      : SelectableText(
                          _policy!.content.isNotEmpty ? _policy!.content : 'No details available.',
                          style: TextStyle(fontSize: 13.5, height: 1.5, color: textSec, fontWeight: FontWeight.w400),
                        ),
            ),
          ),
        ],
      ),
    );
  }
}
