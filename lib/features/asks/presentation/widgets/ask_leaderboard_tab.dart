import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../data/datasources/asks_remote_datasource.dart';
import '../../data/models/ask_leaderboard_item_model.dart';
import 'ask_leaderboard_tile.dart';

class AskLeaderboardTab extends StatefulWidget {
  final String flowCode;

  const AskLeaderboardTab({
    super.key,
    this.flowCode = 'help',
  });

  @override
  State<AskLeaderboardTab> createState() => _AskLeaderboardTabState();
}

class _AskLeaderboardTabState extends State<AskLeaderboardTab> {
  String _timeFilter = 'all';
  bool _isLoading = false;
  String? _errorMessage;
  List<AskLeaderboardItemModel> _items = [];

  static const _filters = [
    {'label': 'All Time', 'value': 'all'},
    {'label': 'This Month', 'value': 'month'},
    {'label': 'This Week', 'value': 'week'},
  ];

  @override
  void initState() {
    super.initState();
    _fetchLeaderboard();
  }

  @override
  void didUpdateWidget(covariant AskLeaderboardTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.flowCode != widget.flowCode) {
      _fetchLeaderboard();
    }
  }

  Future<void> _fetchLeaderboard() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final ds = context.read<AsksRemoteDataSource>();
      final result = await ds.getLeaderboard(
        flowCode: widget.flowCode,
        timeFilter: _timeFilter,
      );

      if (mounted) {
        setState(() {
          _items = result;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        const SizedBox(height: 8),
        _buildFilterRow(isDark),
        const SizedBox(height: 8),
        Expanded(child: _buildBody(isDark)),
      ],
    );
  }

  Widget _buildFilterRow(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: _filters.map((f) {
          final isSelected = _timeFilter == f['value'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(f['label']!),
              selected: isSelected,
              onSelected: (selected) {
                if (selected && _timeFilter != f['value']) {
                  setState(() => _timeFilter = f['value']!);
                  _fetchLeaderboard();
                }
              },
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isSelected
                    ? Colors.white
                    : (isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary),
              ),
              selectedColor: AppColor.primaryBlue,
              backgroundColor: isDark ? AppColor.darkSurface : AppColor.lightSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected
                      ? AppColor.primaryBlue
                      : (isDark ? AppColor.darkBorder : AppColor.lightBorder),
                  width: 0.8,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBody(bool isDark) {
    if (_isLoading && _items.isEmpty) {
      return const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2, color: AppColor.primaryBlue),
        ),
      );
    }

    if (_errorMessage != null && _items.isEmpty) {
      return AppErrorView(
        title: 'Unable to Load Leaderboard',
        message: _errorMessage,
        onRetry: _fetchLeaderboard,
        screenName: 'Asks Leaderboard',
      );
    }

    return RefreshIndicator(
      color: AppColor.primaryBlue,
      onRefresh: _fetchLeaderboard,
      child: _items.isEmpty
          ? ListView(
              children: [
                const SizedBox(height: 60),
                Center(
                  child: Text(
                    'No leaderboard rankings yet',
                    style: AppTypography.bodyMedium.copyWith(
                      color: isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary,
                    ),
                  ),
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.only(top: 4, bottom: 88),
              itemCount: _items.length,
              itemBuilder: (context, index) => AskLeaderboardTile(item: _items[index]),
            ),
    );
  }
}
