import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../../core/constants/app_environment.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../widgets/liquid_glass_background.dart';
import '../widgets/my_qr_code_view_liquid.dart';
import '../widgets/qr_scanner_view.dart';

class PeersQrScreen extends StatefulWidget {
  final int initialTabIndex;

  const PeersQrScreen({super.key, this.initialTabIndex = 1});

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
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final profile = context.watch<ProfileBloc>().state.profile;
    final authUser = context.watch<AuthBloc>().state.user;
    final isDev = AppEnvironment.isDevAccount(
      email: profile?.email ?? authUser?.email,
      phone: profile?.phone ?? profile?.secondaryMobile ?? authUser?.phone,
    );

    if (!isDev) {
      return _buildStandardQrScreen(context, isDark);
    }

    return _buildLiquidQrScreen(context, isDark);
  }

  Widget _buildStandardQrScreen(BuildContext context, bool isDark) {
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: textColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Peers QR',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: ResponsiveContainer(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1E293B)
                        : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding: const EdgeInsets.all(4),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      gradient: AppColor.brandGradient,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColor.primaryBlue.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    labelColor: Colors.white,
                    unselectedLabelColor:
                        isDark ? Colors.white70 : const Color(0xFF64748B),
                    labelStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    tabs: const [
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.crop_free_rounded, size: 18),
                            SizedBox(width: 6),
                            Text('Scan QR Code'),
                          ],
                        ),
                      ),
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.qr_code_2_rounded, size: 18),
                            SizedBox(width: 6),
                            Text('My QR Code'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: const [QrScannerView(), MyQrCodeView()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLiquidQrScreen(BuildContext context, bool isDark) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: LiquidGlassBackground(
        child: SafeArea(
          bottom: false,
          child: ResponsiveContainer(
            child: Column(
              children: [
                _buildHeader(context, isDark),
                _buildLiquidTabBar(isDark),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: const [QrScannerView(), MyQrCodeView()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          GlassIconButton(
            icon: Icon(
              Icons.arrow_back_rounded,
              size: 20,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
            size: 44,
            useOwnLayer: true,
            onPressed: () => Navigator.pop(context),
            settings: LiquidGlassSettings(
              thickness: 24,
              blur: 6,
              refractiveIndex: 1.33,
              bodyMode: GlassBodyMode.clear,
              fresnelStrength: 0.65,
              ambientStrength: 0.25,
              specularSharpness: GlassSpecularSharpness.sharp,
              glassColor: isDark
                  ? const Color(0x20FFFFFF)
                  : const Color(0x30FFFFFF),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'Peers QR',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
                letterSpacing: -0.3,
              ),
            ),
          ),
          GlassIconButton(
            icon: Icon(
              Icons.more_horiz_rounded,
              size: 20,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
            size: 44,
            useOwnLayer: true,
            onPressed: () {},
            settings: LiquidGlassSettings(
              thickness: 24,
              blur: 6,
              refractiveIndex: 1.33,
              bodyMode: GlassBodyMode.clear,
              fresnelStrength: 0.65,
              ambientStrength: 0.25,
              specularSharpness: GlassSpecularSharpness.sharp,
              glassColor: isDark
                  ? const Color(0x20FFFFFF)
                  : const Color(0x30FFFFFF),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiquidTabBar(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: GlassSegmentedControl(
        segments: const [
          GlassSegment(
            icon: Icon(Icons.crop_free_rounded, size: 18),
            label: 'Scan QR Code',
          ),
          GlassSegment(
            icon: Icon(Icons.qr_code_2_rounded, size: 18),
            label: 'My QR Code',
          ),
        ],
        selectedIndex: _tabController.index,
        onSegmentSelected: (index) {
          _tabController.animateTo(index);
          setState(() {});
        },
        useOwnLayer: true,
        height: 48,
        borderRadius: 24,
        indicatorBorderRadius: 20,
        backgroundColor: isDark
            ? const Color(0x30000000)
            : const Color(0x25FFFFFF),
        indicatorColor: isDark
            ? const Color(0x35FFFFFF)
            : const Color(0x60FFFFFF),
        selectedTextStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: isDark ? Colors.white : const Color(0xFF1D4ED8),
        ),
        unselectedTextStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white70 : const Color(0xFF64748B),
        ),
        selectedIconColor: isDark ? Colors.white : const Color(0xFF1D4ED8),
        unselectedIconColor: isDark ? Colors.white70 : const Color(0xFF64748B),
        indicatorShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        settings: LiquidGlassSettings(
          thickness: 24,
          blur: 6,
          refractiveIndex: 1.33,
          bodyMode: GlassBodyMode.clear,
          fresnelStrength: 0.65,
          ambientStrength: 0.25,
          specularSharpness: GlassSpecularSharpness.sharp,
          glassColor: isDark
              ? const Color(0x18FFFFFF)
              : const Color(0x25FFFFFF),
        ),
        indicatorSettings: const LiquidGlassSettings(
          thickness: 20,
          blur: 6,
          refractiveIndex: 1.33,
          bodyMode: GlassBodyMode.clear,
          specularSharpness: GlassSpecularSharpness.sharp,
        ),
      ),
    );



  }
}

