import 'package:flutter/material.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../domain/entities/circle_entity.dart';
import '../widgets/circle_detail/circle_detail_about.dart';
import '../widgets/circle_detail/circle_detail_category_status.dart';
import '../widgets/circle_detail/circle_detail_focus_areas.dart';
import '../widgets/circle_detail/circle_detail_header.dart';
import '../widgets/circle_detail/circle_detail_leadership.dart';
import '../widgets/circle_detail/circle_detail_meeting_cards.dart';
import '../widgets/circle_detail/circle_detail_peers_preview.dart';
import 'circle_directory_pdf_preview_screen.dart';

class CircleDetailScreen extends StatefulWidget {
  final CircleEntity? circle;
  final bool scrollToPeers;
  final bool highlightPeers;

  const CircleDetailScreen({
    super.key,
    this.circle,
    this.scrollToPeers = false,
    this.highlightPeers = false,
  });

  @override
  State<CircleDetailScreen> createState() => _CircleDetailScreenState();
}

class _CircleDetailScreenState extends State<CircleDetailScreen> {
  final GlobalKey _peersKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    if (widget.scrollToPeers) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 350), () {
          _scrollToPeersSection();
        });
      });
    }
  }

  void _scrollToPeersSection() {
    if (!mounted) return;
    final targetContext = _peersKey.currentContext;
    if (targetContext != null && targetContext.mounted) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        alignment: 0.0,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.circle == null) {
      return Scaffold(
        appBar: AppCommonBar(
          title: 'Circle Details',
          showBack: true,
          showSearch: false,
          showNotifications: false,
          showProfile: false,
          onBackTap: () => Navigator.of(context).pop(),
        ),
        body: const Center(child: Text('Circle details not found')),
      );
    }

    final entity = widget.circle!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppCommonBar(
        title: entity.name,
        showBack: true,
        showSearch: false,
        showNotifications: false,
        showProfile: false,
        onBackTap: () => Navigator.of(context).pop(),
        actions: [
          IconButton(
            icon: Icon(Icons.picture_as_pdf_rounded, size: 20, color: iconColor),
            tooltip: 'Preview Directory',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => CircleDirectoryPdfPreviewScreen(circle: entity),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(
              Icons.chat_bubble_outline_rounded,
              size: 20,
              color: iconColor,
            ),
            tooltip: 'Circle Chat',
            onPressed: () => Navigator.of(context).pushNamed(
              AppRoutes.circleChat,
              arguments: {'circle_id': entity.id, 'circle_name': entity.name},
            ),
          ),
        ],
      ),
      body: AppGradientBackground(
        child: ResponsiveContainer(
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                CircleDetailHeader(circle: entity),
                const SizedBox(height: 14),
                CircleDetailAbout(circle: entity),
                const SizedBox(height: 14),
                CircleDetailFocusAreas(circle: entity),
                const SizedBox(height: 14),
                CircleDetailCategoryStatus(circle: entity),
                const SizedBox(height: 14),
                CircleDetailLeadership(circle: entity),
                const SizedBox(height: 14),
                CircleDetailPeersPreview(
                  key: _peersKey,
                  circle: entity,
                  isHighlighted: widget.highlightPeers,
                ),
                const SizedBox(height: 14),
                CircleDetailMeetingCards(circle: entity),
                SizedBox(height: 32 + MediaQuery.of(context).padding.bottom),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
