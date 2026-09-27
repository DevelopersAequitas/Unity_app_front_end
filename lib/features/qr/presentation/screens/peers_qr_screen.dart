import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../widgets/my_qr_code_view.dart';
import '../widgets/qr_scanner_view.dart';

class PeersQrScreen extends StatefulWidget {
  final int initialTabIndex;

  const PeersQrScreen({super.key, this.initialTabIndex = 0});

  @override
  State<PeersQrScreen> createState() => _PeersQrScreenState();
}

class _PeersQrScreenState extends State<PeersQrScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 1),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColor.darkBackground : AppColor.lightBackground,
      appBar: AppCommonBar(
        title: 'Peers QR',
        showBack: true,
        onBackTap: () => Navigator.pop(context),
      ),
      body: AppGradientBackground(
        child: ResponsiveContainer(
          child: Column(
            children: [
              _buildTabBar(isDark),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: const [
                    QrScannerView(),
                    MyQrCodeView(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar(bool isDark) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurface : const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColor.darkBorder : Colors.transparent,
          width: 0.8,
        ),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: isDark ? const Color(0xFF334155) : Colors.white,
          borderRadius: BorderRadius.circular(9),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: AppColor.primaryBlue,
        unselectedLabelColor:
            isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary,
        labelStyle: AppTypography.titleSmall.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        unselectedLabelStyle: AppTypography.bodySmall.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        tabs: const [
          Tab(
            iconMargin: EdgeInsets.only(bottom: 2),
            icon: Icon(Icons.qr_code_scanner_rounded, size: 18),
            text: 'Scan QR Code',
          ),
          Tab(
            iconMargin: EdgeInsets.only(bottom: 2),
            icon: Icon(Icons.qr_code_2_rounded, size: 18),
            text: 'My QR Code',
          ),
        ],
      ),
    );
  }
}
