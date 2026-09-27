import 'package:flutter/material.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../widgets/gallery_bottom_nav.dart';
import '../widgets/gallery_photos_view.dart';
import '../widgets/gallery_videos_view.dart';

class EventGalleryScreen extends StatefulWidget {
  final int initialTabIndex;

  const EventGalleryScreen({
    super.key,
    this.initialTabIndex = 0,
  });

  @override
  State<EventGalleryScreen> createState() => _EventGalleryScreenState();
}

class _EventGalleryScreenState extends State<EventGalleryScreen> {
  late int _selectedTab;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTabIndex;
    _pageController = PageController(initialPage: widget.initialTabIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabChanged(int index) {
    if (_selectedTab == index) return;
    setState(() => _selectedTab = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  String get _screenTitle {
    switch (_selectedTab) {
      case 1:
        return 'Event Images';
      case 2:
        return 'Event Videos';
      case 0:
      default:
        return 'Event Gallery';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppCommonBar(
        showBack: true,
        title: _screenTitle,
      ),
      body: AppGradientBackground(
        child: PageView(
          controller: _pageController,
          onPageChanged: (index) {
            setState(() => _selectedTab = index);
          },
          children: const [
            GalleryPhotosView(onlyImages: false),
            GalleryPhotosView(onlyImages: true),
            GalleryVideosView(),
          ],
        ),
      ),
      bottomNavigationBar: GalleryBottomNav(
        currentIndex: _selectedTab,
        onTabSelected: _onTabChanged,
      ),
    );
  }
}
