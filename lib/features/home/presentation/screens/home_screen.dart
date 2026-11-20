import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:unity_app/core/router/app_router.dart';
import 'package:unity_app/features/home/presentation/utils/home_tour_helper.dart';
import '../../../peers/presentation/bloc/peers_bloc.dart';
import '../../../peers/presentation/bloc/peers_event.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile_event.dart';
import '../../../profile/presentation/bloc/profile_state.dart';
import '../../../circles/presentation/bloc/circles_bloc.dart';
import '../../../circles/presentation/bloc/circles_event.dart';
import '../../../circles/presentation/bloc/circles_state.dart';
import '../../../events/data/services/event_popup_service.dart';
import '../../../events/presentation/widgets/speed_networking_banner_card.dart';
import '../../../highlights/presentation/bloc/highlights_bloc.dart';
import '../../../highlights/presentation/bloc/highlights_event.dart';
import '../../../highlights/presentation/bloc/highlights_state.dart';
import '../../../shorts/presentation/screens/shorts_screen.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/cache/app_cache_keys.dart';
import '../../../../core/services/deep_link_service.dart';
import '../../../../core/services/push_notification_service.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/offline_prompt_dialog.dart';
import '../../../../core/widgets/app_highlight_wrapper.dart';
import '../../domain/entities/timeline_item_entity.dart';
import '../../data/models/timeline_cards_config_model.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import '../../../../core/services/app_navigation_service.dart';
import '../widgets/home_bottom_nav_bar.dart';
import '../widgets/home_brand_partners_section.dart';
import '../widgets/home_directory_cards_section.dart';
import '../widgets/home_metric_cards.dart';
import '../widgets/home_quick_actions.dart';
import '../widgets/home_create_speed_dial.dart';
import '../widgets/home_skeleton_loader.dart';
import '../widgets/home_timeline_header.dart';
import '../widgets/timeline_card.dart';
import '../utils/timeline_post_sync_helper.dart';
import '../utils/timeline_feed_composer.dart';
import '../../../asks/presentation/widgets/home_ask_flows_section.dart';
import '../../../asks/presentation/widgets/ask_flow_selection_overlay.dart';
import '../../../asks/presentation/bloc/ask_flows_bloc.dart';
import '../../../asks/presentation/bloc/ask_flows_event.dart';
import '../../../asks/presentation/bloc/ask_flows_state.dart';
import '../../../referrals/presentation/widgets/referral_floating_badge.dart';
import '../../../referrals/presentation/widgets/referral_promotional_feed_card.dart';
import '../../../referrals/presentation/screens/polaroid_refer_and_earn_screen.dart';
import '../../../../core/models/referral_campaign_config.dart';
import '../../../ai_chatbot/presentation/bloc/ai_chatbot_bloc.dart';
import '../../../ai_chatbot/presentation/bloc/ai_chatbot_event.dart';
import '../../../ai_chatbot/presentation/widgets/ai_chatbot_floating_button.dart';
import '../../../ai_chatbot/presentation/widgets/ai_chatbot_home_banner.dart';

class HomeScreen extends StatefulWidget {
  final String? highlightPostId;

  const HomeScreen({super.key, this.highlightPostId});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final PageController _pageController = PageController();
  final GlobalKey<SpeedNetworkingBannerCardState> _speedNetworkingKey =
      GlobalKey<SpeedNetworkingBannerCardState>();
  final Map<String, GlobalKey> _postKeys = {};
  Timer? _debounceTimer;
  Timer? _floatingBadgeTimer;
  Timer? _autoOpenBadgeTimer;
  Timer? _timelineConfigPollTimer;
  ReferralCampaignConfig? _referralConfig;
  bool _showReferralBadge = false;
  int _currentNavIndex = 0;
  bool _isSearching = false;
  bool _hasScrolledToTarget = false;
  String? _activeHighlightPostId;
  DateTime? _lastBackPressTime;

  final TimelineFeedComposer _feedComposer = TimelineFeedComposer();
  final Set<String> _dismissedFeedCardKeys = {};
  List<TimelineItemEntity>? _lastFeedItems;
  List<InterleavedFeedItem> _composedFeed = [];

  List<InterleavedFeedItem> _getComposedFeed(List<TimelineItemEntity> posts) {
    if (_lastFeedItems == null ||
        _lastFeedItems!.length != posts.length ||
        (_lastFeedItems!.isNotEmpty &&
            posts.isNotEmpty &&
            _lastFeedItems!.first.id != posts.first.id)) {
      _lastFeedItems = List.from(posts);

      _composedFeed = _feedComposer.composeFeedFromContext(
        context,
        posts: posts,
        dismissedCardKeys: _dismissedFeedCardKeys,
      );
    }
    return _composedFeed;
  }

  bool _hasQueuedOrDeepLinkEvent = false;
  final HomeTourHelper _tourHelper = HomeTourHelper();
  GlobalKey? _currentTourKey;
  bool _isTourNavigating = false;
  bool _isTourScrollingTransition = false;

  bool get _shouldSuppressStartupFlows =>
      _hasQueuedOrDeepLinkEvent ||
      DeepLinkService.instance.shouldSuppressStartupPopups ||
      PushNotificationService.instance.hasPendingNotification ||
      (widget.highlightPostId != null &&
          widget.highlightPostId!.trim().isNotEmpty);

  void _onDeepLinkActivated() {
    if (!mounted || !DeepLinkService.instance.shouldSuppressStartupPopups) {
      return;
    }
    _hasQueuedOrDeepLinkEvent = true;
    _floatingBadgeTimer?.cancel();
    _autoOpenBadgeTimer?.cancel();
    if (_showReferralBadge) {
      setState(() => _showReferralBadge = false);
    }
  }

  static const _tabTitles = [
    'Home',
    'Peers',
    'Highlights',
    'Circles',
    'Shorts',
  ];

  @override
  void initState() {
    super.initState();
    _activeHighlightPostId = widget.highlightPostId;
    if (DeepLinkService.instance.shouldSuppressStartupPopups) {
      _hasQueuedOrDeepLinkEvent = true;
    }
    DeepLinkService.instance.deepLinkActiveNotifier.addListener(
      _onDeepLinkActivated,
    );
    _scrollController.addListener(_onScroll);

    // Guard: Do not fetch protected data if user is not authenticated
    final authState = context.read<AuthBloc>().state;
    bool isAuthed =
        authState is AuthAuthenticated || authState is AuthVerifySuccess;
    if (!isAuthed) {
      try {
        if (Hive.isBoxOpen(AppCacheBoxes.authBox)) {
          final token = Hive.box(
            AppCacheBoxes.authBox,
          ).get(AppCacheKeys.authToken);
          if (token != null && token.toString().trim().isNotEmpty) {
            isAuthed = true;
          }
        }
      } catch (_) {}
    }

    if (!isAuthed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.welcome);
        }
      });
      return;
    }

    // Initial fetch for Home feed & Ask flows
    final homeBloc = context.read<HomeBloc>();
    if (homeBloc.state.status == HomeFeedStatus.initial) {
      homeBloc.add(const HomeFeedFetchRequested());
    }
    final circlesBloc = context.read<CirclesBloc>();
    if (circlesBloc.state.status == CirclesStatus.initial) {
      circlesBloc.add(const CirclesFetchRequested());
    }
    AppNavigationService.instance.registerTabSwitcher(_onSwitchTabFromService);
    final askFlowsBloc = context.read<AskFlowsBloc>();
    if (askFlowsBloc.state.status == AskFlowsStatus.initial ||
        askFlowsBloc.state.flows.isEmpty) {
      askFlowsBloc.add(const AskFlowsFetchRequested());
    }
    final peersBloc = context.read<PeersBloc>();
    if (peersBloc.state.allPeers.isEmpty) {
      peersBloc.add(const PeersFetchRequested());
    }

    _loadReferralConfig();
    WidgetsBinding.instance.addObserver(this);
    TimelineCardsConfigService.instance.configNotifier.addListener(
      _onTimelineCardsConfigChanged,
    );
    _loadTimelineCardsConfig(forceRefresh: true);
    _timelineConfigPollTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) {
        if (mounted) {
          _loadTimelineCardsConfig(forceRefresh: true);
        }
      },
    );

    // Ensure any tap (Next button, tooltip, target, or barrier) routes through _handleTourNext
    HomeTourHelper.defaultOnNextTap = _handleTourNext;

    // Register showcaseview for home tour (v5.x requirement)
    ShowcaseView.register(
      blurValue: 1.5,
      scrollDuration: Duration.zero,
      disableBarrierInteraction: true,
      globalTooltipActionConfig: const TooltipActionConfig(
        position: TooltipActionPosition.inside,
        alignment: MainAxisAlignment.spaceBetween,
      ),
      globalTooltipActions: [
        TooltipActionButton(
          type: TooltipDefaultActionType.previous,
          name: 'Previous',
          onTap: _handleTourPrevious,
          backgroundColor: Colors.white.withValues(alpha: 0.12),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.20),
            width: 0.8,
          ),
          borderRadius: BorderRadius.circular(20),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          textStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 12.5,
          ),
          leadIcon: const ActionButtonIcon(
            icon: Icon(Icons.arrow_back_rounded, color: Colors.white, size: 14),
          ),
        ),
        TooltipActionButton(
          type: TooltipDefaultActionType.next,
          name: 'Next',
          onTap: _handleTourNext,
          backgroundColor: AppColor.primaryPink,
          borderRadius: BorderRadius.circular(20),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          textStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12.5,
          ),
          tailIcon: const ActionButtonIcon(
            icon: Icon(
              Icons.arrow_forward_rounded,
              color: Colors.white,
              size: 14,
            ),
          ),
        ),
      ],
      onFinish: () {
        HomeTourHelper.markTourSeen();
      },
      onDismiss: (_) {
        if (!_isTourScrollingTransition) {
          HomeTourHelper.markTourSeen();
        }
      },
      onStart: (index, key) {
        _currentTourKey = key;
        _handleTourStepScroll(key);
      },
    );

    // Sequential startup flow: shows pending deep links, overlays, and event popups first,
    // and ONLY starts the feature tour after all popups are dismissed!
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _handleStartupFlowsAndTour();
    });
  }

  Future<void> _handleStartupFlowsAndTour() async {
    // Pre-fetch dynamic admin toggle in parallel
    HomeTourHelper.isTourEnabledByAdmin();

    // 1. Dispatch pending push notification or deep link routes
    final hasPendingEvent = await DeepLinkService.instance
        .hasPendingQueuedEvent();
    if (!mounted) return;
    if (hasPendingEvent ||
        DeepLinkService.instance.hasPendingDeepLink ||
        DeepLinkService.instance.shouldSuppressStartupPopups) {
      _hasQueuedOrDeepLinkEvent = true;
    }
    final suppressBeforeReady = _shouldSuppressStartupFlows;
    PushNotificationService.instance.onAppReadyForNavigation();
    DeepLinkService.instance.onAppReadyForNavigation();
    DeepLinkService.instance.checkAndDispatchPendingEvent(context);

    if (suppressBeforeReady || _shouldSuppressStartupFlows) {
      return;
    }

    // 2. Ask Flows overlay (if eligible, show and wait for user to dismiss)
    if (!AskFlowSelectionOverlay.hasShownInSession) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted ||
          _shouldSuppressStartupFlows ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      AskFlowSelectionOverlay.hasShownInSession = true;
      await AskFlowSelectionOverlay.show(context);
    }

    if (!mounted || _shouldSuppressStartupFlows) return;

    // 3. Event popup: show if available and AWAIT until user closes it!
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted ||
        _shouldSuppressStartupFlows ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    await EventPopupService.instance.showEventPopupIfAvailable(context);

    if (!mounted || _shouldSuppressStartupFlows) return;

    // 4. All popups have finished & closed! Settle dismiss animations
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted || _shouldSuppressStartupFlows) return;

    // 5. Now that all popups have shown and closed, start the Feature Tour!
    _checkAndStartTour();
  }

  Future<void> _loadReferralConfig() async {
    try {
      final config = await ReferralCampaignService.fetchConfig(
        forceRefresh: true,
      );
      if (!mounted) return;
      setState(() => _referralConfig = config);

      final hasPendingEvent = await DeepLinkService.instance
          .hasPendingQueuedEvent();
      final isDeepLinking = _shouldSuppressStartupFlows || hasPendingEvent;

      if (config.showFloatingBadge && !isDeepLinking) {
        _floatingBadgeTimer?.cancel();
        _floatingBadgeTimer = Timer(
          Duration(seconds: config.floatingBadgeDelaySeconds),
          () {
            if (mounted && !_shouldSuppressStartupFlows) {
              setState(() => _showReferralBadge = true);
            }
          },
        );
      }

      if (config.autoOpenBadgeScreen &&
          !isDeepLinking &&
          !HomeTourHelper.isTourTestingMode) {
        _autoOpenBadgeTimer?.cancel();
        _autoOpenBadgeTimer = Timer(
          Duration(seconds: config.autoOpenDelaySeconds),
          () {
            if (mounted &&
                !_shouldSuppressStartupFlows &&
                ModalRoute.of(context)?.isCurrent == true) {
              _openReferralBadgeScreen(config);
            }
          },
        );
      }
    } catch (e) {
      debugPrint("Failed to load referral config: $e");
    }
  }

  Future<void> _loadTimelineCardsConfig({bool forceRefresh = true}) async {
    try {
      await TimelineCardsConfigService.instance.fetchConfig(
        forceRefresh: forceRefresh,
      );
      if (mounted) {
        _lastFeedItems = null;
        setState(() {});
      }
    } catch (e) {
      debugPrint("Failed to load timeline cards config: $e");
    }
  }

  void _onTimelineCardsConfigChanged() {
    if (mounted) {
      setState(() {
        _lastFeedItems = null;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadTimelineCardsConfig(forceRefresh: true);
    }
  }

  void _openReferralBadgeScreen(ReferralCampaignConfig config) {
    if (!mounted ||
        ModalRoute.of(context)?.isCurrent != true ||
        _shouldSuppressStartupFlows) {
      return;
    }
    final profile = context.read<ProfileBloc>().state.profile;
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            PolaroidReferAndEarnScreen(
              referralCode: profile?.referralCode,
              userName: profile?.displayName ?? profile?.firstName,
              userImageUrl: profile?.profilePhotoUrl,
              rewardTitle: config.rewardTitle,
              rewardSubtitle: config.rewardSubtitle,
              rewardImageUrl: config.rewardImageUrl,
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.92, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.highlightPostId != oldWidget.highlightPostId) {
      setState(() {
        _activeHighlightPostId = widget.highlightPostId;
        _hasScrolledToTarget = false;
      });
    }
  }

  void _checkAndScrollToHighlightPost(List<TimelineItemEntity> items) {
    if (_hasScrolledToTarget ||
        _activeHighlightPostId == null ||
        _activeHighlightPostId!.isEmpty) {
      return;
    }

    final targetIndex = items.indexWhere(
      (p) => p.id.toString() == _activeHighlightPostId,
    );
    if (targetIndex == -1) return;

    final key = _postKeys[_activeHighlightPostId];
    if (key == null || key.currentContext == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _checkAndScrollToHighlightPost(items);
      });
      return;
    }

    _hasScrolledToTarget = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;

      final currentCtx = key.currentContext;
      if (currentCtx != null && currentCtx.mounted) {
        Scrollable.ensureVisible(
          currentCtx,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
          alignment: 0.15,
        );
      }
    });
  }

  @override
  void dispose() {
    DeepLinkService.instance.deepLinkActiveNotifier.removeListener(
      _onDeepLinkActivated,
    );
    if (HomeTourHelper.defaultOnNextTap == _handleTourNext) {
      HomeTourHelper.defaultOnNextTap = null;
    }
    try {
      ShowcaseView.get().unregister();
    } catch (_) {}
    AppNavigationService.instance.unregisterTabSwitcher();
    WidgetsBinding.instance.removeObserver(this);
    TimelineCardsConfigService.instance.configNotifier.removeListener(
      _onTimelineCardsConfigChanged,
    );
    _timelineConfigPollTimer?.cancel();
    _floatingBadgeTimer?.cancel();
    _autoOpenBadgeTimer?.cancel();
    _debounceTimer?.cancel();
    _searchController.dispose();
    _pageController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (currentScroll >= (maxScroll - 300)) {
      final homeBloc = context.read<HomeBloc>();
      if (!homeBloc.state.isLoadingMore && homeBloc.state.pagination.hasMore) {
        homeBloc.add(const HomeFeedLoadMoreRequested());
      }
    }
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      if (_currentNavIndex == 0) {
        context.read<HomeBloc>().add(HomeSearchChanged(query));
      } else if (_currentNavIndex == 1) {
        context.read<PeersBloc>().add(PeersSearchChanged(query));
      } else if (_currentNavIndex == 3) {
        context.read<CirclesBloc>().add(CirclesSearchChanged(query));
      } else if (_currentNavIndex == 4) {
        context.read<HighlightsBloc>().add(HighlightsSearchChanged(query));
      }
    });
  }

  void _onSearchClose() {
    _debounceTimer?.cancel();
    _searchController.clear();
    setState(() => _isSearching = false);
    // Clear search in current tab
    if (_currentNavIndex == 0) {
      context.read<HomeBloc>().add(const HomeSearchChanged(''));
    } else if (_currentNavIndex == 1) {
      context.read<PeersBloc>().add(const PeersSearchChanged(''));
    } else if (_currentNavIndex == 3) {
      context.read<CirclesBloc>().add(const CirclesSearchChanged(''));
    } else if (_currentNavIndex == 4) {
      context.read<HighlightsBloc>().add(const HighlightsSearchChanged(''));
    }
  }

  void _onTabSelected(int index) {
    // Don't close search on tab switch — clear search query for old tab first
    if (_isSearching && index != _currentNavIndex) {
      _debounceTimer?.cancel();
      _searchController.clear();
      // Clear old tab's search
      if (_currentNavIndex == 0) {
        context.read<HomeBloc>().add(const HomeSearchChanged(''));
      } else if (_currentNavIndex == 1) {
        context.read<PeersBloc>().add(const PeersSearchChanged(''));
      } else if (_currentNavIndex == 4) {
        context.read<HighlightsBloc>().add(const HighlightsSearchChanged(''));
      }
    }
    if (index == 0 && _currentNavIndex == 0) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
      return;
    }
    if (index == 1) {
      Navigator.pushNamed(context, AppRoutes.peers);
      return;
    }
    if (index == 2) {
      Navigator.pushNamed(context, AppRoutes.highlights);
      return;
    }
    if (index == 3) {
      final circlesBloc = context.read<CirclesBloc>();
      if (circlesBloc.state.status == CirclesStatus.initial) {
        circlesBloc.add(const CirclesFetchRequested());
      }
      Navigator.pushNamed(context, AppRoutes.circles);
      return;
    }
    setState(() => _currentNavIndex = index);
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
    }
    if (index == 4) {
      final highlightsBloc = context.read<HighlightsBloc>();
      if (highlightsBloc.state.status == HighlightsStatus.initial) {
        highlightsBloc.add(const HighlightsFetchRequested());
      }
    }
  }

  void _onSwitchTabFromService(
    int tabIndex, {
    String? searchQuery,
    int? circlesSubTab,
  }) {
    if (tabIndex == 1) {
      Navigator.pushNamed(
        context,
        AppRoutes.peers,
        arguments: searchQuery != null ? {'searchQuery': searchQuery} : null,
      );
      return;
    }
    if (tabIndex == 3) {
      final circlesBloc = context.read<CirclesBloc>();
      if (circlesBloc.state.status == CirclesStatus.initial) {
        circlesBloc.add(const CirclesFetchRequested());
      }
      if (circlesSubTab != null) {
        circlesBloc.add(CirclesTabChanged(circlesSubTab));
      }
      Navigator.pushNamed(
        context,
        AppRoutes.circles,
        arguments: circlesSubTab != null
            ? {'initialTabIndex': circlesSubTab}
            : null,
      );
      return;
    }
    _onTabSelected(tabIndex);
  }

  void _handleBackPress() {
    if (_isSearching) {
      _onSearchClose();
      return;
    }

    if (_currentNavIndex != 0) {
      _onTabSelected(0);
      return;
    }

    final now = DateTime.now();
    if (_lastBackPressTime == null ||
        now.difference(_lastBackPressTime!) > const Duration(seconds: 2)) {
      _lastBackPressTime = now;
      AppSnackBar.showInfo(context, 'Press back again to exit');
    } else {
      SystemNavigator.pop();
    }
  }

  String get _currentTitle {
    if (_currentNavIndex == 2) return '';
    return _tabTitles[_currentNavIndex];
  }

  void _checkAndStartTour({int attempt = 0}) {
    if (_shouldSuppressStartupFlows) return;
    Future.delayed(const Duration(milliseconds: 300), () async {
      if (!mounted || _shouldSuppressStartupFlows) return;

      // If an overlay/dialog (Ask Flows / Event popup) is currently on top, retry until it's dismissed
      final isCurrent = ModalRoute.of(context)?.isCurrent ?? true;
      if (!isCurrent) {
        if (attempt < 40) {
          _checkAndStartTour(attempt: attempt + 1);
        }
        return;
      }

      // Dynamic Admin Panel toggle check: if admin disabled it, DO NOT show!
      final isEnabledByAdmin =
          (await HomeTourHelper.fetchTourConfig()).hasAnyStepEnabled;
      if (!mounted || _shouldSuppressStartupFlows) return;
      if (!isEnabledByAdmin) {
        debugPrint(
          '[HomeTour] Tour is disabled in the Admin Panel toggle. Skipping showcase.',
        );
        return;
      }

      final hasSeen = await HomeTourHelper.hasSeenTourAsync();
      if (!mounted || _shouldSuppressStartupFlows) return;
      debugPrint('[HomeTour] Checking tour status: hasSeen=$hasSeen');
      if (!hasSeen) {
        try {
          final activeKeys = _tourHelper.getActiveTourKeys();
          if (activeKeys.isNotEmpty) {
            if (activeKeys.first == _tourHelper.timelineKey) {
              final ctx = HomeTourHelper.getTargetContext(
                _tourHelper.timelineKey,
              );
              if (ctx != null && ctx.mounted) {
                await Scrollable.ensureVisible(
                  ctx,
                  duration: const Duration(milliseconds: 750),
                  curve: Curves.easeInOutCubic,
                  alignment: 0.18,
                );
              } else if (_scrollController.hasClients) {
                await _scrollController.animateTo(
                  750.0,
                  duration: const Duration(milliseconds: 750),
                  curve: Curves.easeInOutCubic,
                );
              }
              await Future.delayed(const Duration(milliseconds: 80));
              if (!mounted || _shouldSuppressStartupFlows) return;
            }
            if (_shouldSuppressStartupFlows) return;
            ShowcaseView.get().startShowCase(activeKeys);
            await HomeTourHelper.markTourSeen();
          }
        } catch (e) {
          debugPrint('[HomeTour] Error starting home tour: $e');
          if (attempt < 10 && !_shouldSuppressStartupFlows) {
            _checkAndStartTour(attempt: attempt + 1);
          }
        }
      }
    });
  }

  Future<void> _handleTourNext() async {
    if (_isTourNavigating) return;
    _isTourNavigating = true;

    try {
      final activeKeys = _tourHelper.getActiveTourKeys();
      final currentIndex = _currentTourKey != null
          ? activeKeys.indexOf(_currentTourKey!)
          : -1;

      if (currentIndex != -1 && currentIndex < activeKeys.length - 1) {
        final nextKey = activeKeys[currentIndex + 1];

        if (nextKey == _tourHelper.timelineKey) {
          // 1. Temporarily dismiss the showcase overlay so the user sees the clean screen
          _isTourScrollingTransition = true;
          ShowcaseView.get().dismiss();
          await Future.delayed(const Duration(milliseconds: 40));

          // 2. Smoothly scroll down from the previous section to Timeline so the user sees the scroll!
          final ctx = HomeTourHelper.getTargetContext(_tourHelper.timelineKey);
          if (ctx != null && ctx.mounted) {
            await Scrollable.ensureVisible(
              ctx,
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeInOutCubic,
              alignment: 0.18,
            );
          } else if (_scrollController.hasClients) {
            await _scrollController.animateTo(
              750.0,
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeInOutCubic,
            );
          }
          await Future.delayed(const Duration(milliseconds: 70));

          // 3. Now show the Timeline tutorial point right on the Timeline header!
          _isTourScrollingTransition = false;
          if (mounted) {
            ShowcaseView.get().startShowCase(
              activeKeys.sublist(currentIndex + 1),
            );
          }
          return;
        }

        if (nextKey == _tourHelper.askFlowsKey ||
            nextKey == _tourHelper.quickActionsKey) {
          final nextCtx = HomeTourHelper.getTargetContext(nextKey);
          if (nextCtx != null && nextCtx.mounted) {
            await Scrollable.ensureVisible(
              nextCtx,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOutCubic,
              alignment: 0.22,
            );
            await Future.delayed(const Duration(milliseconds: 40));
          }
        }
      }

      ShowcaseView.get().next();
    } catch (e) {
      debugPrint('[HomeTour] Error in _handleTourNext: $e');
      _isTourScrollingTransition = false;
      try {
        ShowcaseView.get().next();
      } catch (_) {}
    } finally {
      _isTourNavigating = false;
    }
  }

  Future<void> _handleTourPrevious() async {
    if (_isTourNavigating) return;
    _isTourNavigating = true;

    try {
      final activeKeys = _tourHelper.getActiveTourKeys();
      final currentIndex = _currentTourKey != null
          ? activeKeys.indexOf(_currentTourKey!)
          : -1;

      if (currentIndex > 0) {
        final prevKey = activeKeys[currentIndex - 1];
        if (_currentTourKey == _tourHelper.timelineKey) {
          // 1. Hide current showcase overlay so user sees smooth scroll back up
          _isTourScrollingTransition = true;
          ShowcaseView.get().dismiss();
          await Future.delayed(const Duration(milliseconds: 40));

          // 2. Smoothly scroll back up to the previous section
          final prevCtx = HomeTourHelper.getTargetContext(prevKey);
          if (prevCtx != null && prevCtx.mounted) {
            await Scrollable.ensureVisible(
              prevCtx,
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeInOutCubic,
              alignment: 0.22,
            );
          } else if (_scrollController.hasClients) {
            await _scrollController.animateTo(
              0,
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeInOutCubic,
            );
          }
          await Future.delayed(const Duration(milliseconds: 60));

          // 3. Re-open showcase from the previous step
          _isTourScrollingTransition = false;
          if (mounted) {
            ShowcaseView.get().startShowCase(
              activeKeys.sublist(currentIndex - 1),
            );
          }
          return;
        }
      }

      ShowcaseView.get().previous();
    } catch (e) {
      debugPrint('[HomeTour] Error in _handleTourPrevious: $e');
      _isTourScrollingTransition = false;
      try {
        ShowcaseView.get().previous();
      } catch (_) {}
    } finally {
      _isTourNavigating = false;
    }
  }

  void _handleTourStepScroll(GlobalKey key) {
    if (!_scrollController.hasClients) return;

    // Bottom nav bar buttons: keep scroll view at top
    if (key == _tourHelper.peersKey ||
        key == _tourHelper.circlesKey ||
        key == _tourHelper.shortsKey ||
        key == _tourHelper.impactKey) {
      if (_scrollController.offset > 20) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOutCubic,
        );
      }
      return;
    }

    // Top section: ensure scroll view at 0
    if (key == _tourHelper.directoryKey) {
      if (_scrollController.offset > 20) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOutCubic,
        );
      }
      return;
    }

    // Timeline section is already scrolled smoothly in _handleTourNext prior to showcase start
    if (key == _tourHelper.timelineKey) {
      final ctx = HomeTourHelper.getTargetContext(_tourHelper.timelineKey);
      if (ctx != null && ctx.mounted) {
        Scrollable.ensureVisible(ctx, duration: Duration.zero, alignment: 0.18);
      }
      return;
    }

    final ctx = HomeTourHelper.getTargetContext(key);
    if (ctx != null && ctx.mounted) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
        alignment: 0.22,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBackPress();
      },
      child: AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true,
          appBar: AppCommonBar(
            title: _currentTitle,
            showLogo: _currentNavIndex == 0,
            backgroundColor: _currentNavIndex == 4 ? Colors.black : null,
            foregroundColor: _currentNavIndex == 4 ? Colors.white : null,
            showSearch: _currentNavIndex != 4,
            showQr: _currentNavIndex != 4,
            showChat: _currentNavIndex != 4,
            showNotifications: _currentNavIndex != 4,
            showProfile: _currentNavIndex != 4,
            isSearching: _isSearching,
            searchController: _searchController,
            searchHint: _currentNavIndex == 4
                ? 'Search shorts...'
                : 'Search posts by name, content, category...',
            onSearchTap: () => setState(() => _isSearching = true),
            onSearchChanged: _onSearchChanged,
            onSearchClose: _onSearchClose,
            onNotificationsTap: () {
              Navigator.of(context).pushNamed(AppRoutes.notifications);
            },
            onProfileTap: () {
              Navigator.of(context).pushNamed(AppRoutes.profile);
            },
            actions: _currentNavIndex == 4
                ? [
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.editMediaPortfolio,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppColor.brandGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColor.primaryBlue.withValues(
                                alpha: 0.3,
                              ),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add_rounded,
                              color: Colors.white,
                              size: 13,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Upload Short',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                  ]
                : null,
          ),
          bottomNavigationBar: HomeBottomNavBar(
            selectedIndex: _currentNavIndex,
            onItemSelected: _onTabSelected,
            peersKey: _tourHelper.peersKey,
            circlesKey: _tourHelper.circlesKey,
            shortsKey: _tourHelper.shortsKey,
            centerButtonKey: _tourHelper.impactKey,
            onCenterTap: () =>
                Navigator.pushNamed(context, AppRoutes.highlights),
            onCreateTap: () {
              if (!OfflineGuard.check(context, actionName: 'create posts')) {
                return;
              }
              Navigator.of(context).pushNamed(AppRoutes.createPost);
            },
          ),
          floatingActionButton: _buildFloatingActionButtons(context),
          body: ResponsiveContainer(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildHomeFeedTab(),
                const SizedBox.shrink(),
                const SizedBox.shrink(),
                const SizedBox.shrink(),
                _KeepAliveTab(
                  child: ShortsScreen(isVisible: _currentNavIndex == 4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHomeFeedTab() {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (_activeHighlightPostId != null && state.items.isNotEmpty) {
          _checkAndScrollToHighlightPost(state.items);
        }

        return Stack(
          children: [
            RefreshIndicator(
              color: AppColor.primaryBlue,
              onRefresh: () async {
                _lastFeedItems = null;
                HomeTourHelper.fetchTourConfig(forceRefresh: true);
                _speedNetworkingKey.currentState?.checkActiveEvent();
                context.read<HomeBloc>().add(const HomeFeedRefreshRequested());
                context.read<ProfileBloc>().add(
                  const ProfileRefreshRequested(),
                );
                context.read<AskFlowsBloc>().add(
                  const AskFlowsRefreshRequested(),
                );
                context.read<PeersBloc>().add(const PeersRefreshRequested());
                context.read<AiChatbotBloc>().add(
                  const AiChatbotInitialized(forceRefresh: true),
                );
                _loadReferralConfig();
                _loadTimelineCardsConfig(forceRefresh: true);
              },
              child: CustomScrollView(
                controller: _scrollController,
                // ignore: deprecated_member_use
                cacheExtent: 3000.0,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: SpeedNetworkingBannerCard(
                        key: _speedNetworkingKey,
                        sectionTitle: '',
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: 12, bottom: 12),
                      child: HomeMetricCards(),
                    ),
                  ),
                  const SliverToBoxAdapter(child: AiChatbotHomeBanner()),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: HomeTourHelper.buildShowcase(
                        key: _tourHelper.directoryKey,
                        title: 'Discover Peers & Circles',
                        description:
                            'Browse directories of verified professionals and active industry circles in your domain.',
                        child: const HomeDirectoryCardsSection(),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: HomeTourHelper.buildShowcase(
                        key: _tourHelper.askFlowsKey,
                        title: 'Community Asks',
                        description:
                            'Need business advice, leads, or an introduction? Post an Ask to get quick responses.',
                        child: const HomeAskFlowsSection(),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: HomeTourHelper.buildShowcase(
                        key: _tourHelper.quickActionsKey,
                        title: 'Quick Actions',
                        description:
                            'Access bookmarks, event check-ins, and frequently used shortcuts with a single tap.',
                        child: const HomeQuickActions(),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: HomeBrandPartnersSection(
                        brandPartners: state.brandPartners,
                        onPartnerImpression: (partner) {
                          context.read<HomeBloc>().add(
                            HomeBrandPartnerViewRecorded(partner.id),
                          );
                        },
                        onPartnerTap: (partner) {
                          context.read<HomeBloc>().add(
                            HomeBrandPartnerClickRecorded(partner.id),
                          );
                          context.read<HomeBloc>().add(
                            HomeBrandPartnerViewRecorded(partner.id),
                          );
                          Navigator.pushNamed(
                            context,
                            AppRoutes.brandPartnerDetails,
                            arguments: partner,
                          );
                        },
                        onAddBrandTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.becomeBrandPartner,
                          );
                        },
                      ),
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: HomeTourHelper.buildShowcase(
                        key: _tourHelper.timelineKey,
                        title: 'Community Timeline',
                        description:
                            'Scroll through real-time updates, questions, and discussions across your network.',
                        borderRadius: BorderRadius.circular(14),
                        targetPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: HomeTimelineHeader(
                          activeFilter: state.activeFilter,
                          onFilterTap: () {},
                        ),
                      ),
                    ),
                  ),
                  if (state.status == HomeFeedStatus.loading &&
                      state.allItems.isEmpty)
                    const SliverToBoxAdapter(child: HomeSkeletonLoader())
                  else if (state.status == HomeFeedStatus.error &&
                      state.allItems.isEmpty)
                    SliverToBoxAdapter(
                      child: AppErrorView(
                        title: 'Unable to Load Feed',
                        message: state.errorMessage,
                        onRetry: () => context.read<HomeBloc>().add(
                          const HomeFeedRefreshRequested(),
                        ),
                        screenName: 'Home Feed',
                      ),
                    )
                  else if (state.items.isEmpty && state.searchQuery.isNotEmpty)
                    SliverToBoxAdapter(
                      child: _buildSearchEmptyState(state.searchQuery),
                    )
                  else if (state.items.isEmpty)
                    SliverToBoxAdapter(child: _buildEmptyFeedState())
                  else
                    Builder(
                      builder: (context) {
                        final composed = _getComposedFeed(state.items);
                        final int totalCount =
                            composed.length + (state.isLoadingMore ? 1 : 0);

                        return SliverPadding(
                          padding: EdgeInsets.zero,
                          sliver: SliverList.separated(
                            itemCount: totalCount,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              if (index == totalCount - 1 &&
                                  state.isLoadingMore) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  child: Center(
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  ),
                                );
                              }

                              if (index >= composed.length) {
                                return const SizedBox.shrink();
                              }

                              final slot = composed[index];

                              // If slot is an interactive prompt/card, render it directly
                              if (slot.customWidget != null) {
                                return slot.customWidget!;
                              }

                              // Otherwise render standard timeline post
                              final item = slot.postItem;
                              if (item == null) {
                                return const SizedBox.shrink();
                              }

                              final isTargetPost =
                                  _activeHighlightPostId != null &&
                                  item.id.toString() == _activeHighlightPostId;
                              final itemKey = _postKeys.putIfAbsent(
                                item.id.toString(),
                                () => GlobalKey(),
                              );

                              Widget card = Container(
                                key: itemKey,
                                child: TimelineCard(
                                  item: item,
                                  autoPlay: _currentNavIndex == 0,
                                  onAuthorTap: () {
                                    final author = item.author;
                                    final authorId = author?.id ?? '';
                                    if (authorId.isEmpty) return;
                                    // Skip system/org accounts (no company, designation or category)
                                    final isSystemAccount =
                                        (author?.companyName == null ||
                                            author!.companyName!.isEmpty) &&
                                        (author!.designation == null ||
                                            author.designation!.isEmpty) &&
                                        (author.level4Category == null ||
                                            author.level4Category!.isEmpty);
                                    if (isSystemAccount) return;
                                    // Determine if this is the current logged-in user
                                    final authUser = context
                                        .read<AuthBloc>()
                                        .state
                                        .user;
                                    final myId = authUser?.id ?? '';
                                    if (myId.isNotEmpty && authorId == myId) {
                                      Navigator.of(
                                        context,
                                      ).pushNamed(AppRoutes.profile);
                                    } else {
                                      Navigator.of(context).pushNamed(
                                        AppRoutes.peerProfile,
                                        arguments: authorId,
                                      );
                                    }
                                  },
                                  onLikeTap: () =>
                                      TimelinePostSyncHelper.toggleLike(
                                        context,
                                        item,
                                      ),
                                  onSaveTap: () =>
                                      TimelinePostSyncHelper.toggleSave(
                                        context,
                                        item,
                                      ),
                                ),
                              );

                              if (isTargetPost) {
                                card = AppHighlightWrapper(
                                  isHighlighted: true,
                                  borderRadius: BorderRadius.circular(8),
                                  child: card,
                                );
                              }

                              return card;
                            },
                          ),
                        );
                      },
                    ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 140 + MediaQuery.of(context).padding.bottom,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchEmptyState(String query) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 36,
              color: isDark
                  ? AppColor.darkTextSecondary
                  : AppColor.lightTextSecondary,
            ),
            const SizedBox(height: 8),
            Text(
              'No results for "$query"',
              style: AppTypography.titleMedium.copyWith(
                color: isDark
                    ? AppColor.darkTextPrimary
                    : AppColor.lightTextPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () {
                _searchController.clear();
                context.read<HomeBloc>().add(const HomeSearchChanged(''));
              },
              child: const Text('Clear search'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyFeedState() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.dynamic_feed_outlined,
                  size: 36,
                  color: isDark
                      ? AppColor.darkTextSecondary
                      : AppColor.lightTextSecondary,
                ),
                const SizedBox(height: 8),
                Text(
                  'No activity yet',
                  style: AppTypography.titleMedium.copyWith(
                    color: isDark
                        ? AppColor.darkTextPrimary
                        : AppColor.lightTextPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const ReferralPromotionalFeedCard(),
      ],
    );
  }

  Widget? _buildFloatingActionButtons(BuildContext context) {
    if (_currentNavIndex != 0) return null;

    const createPostBtn = HomeCreateSpeedDialButton();
    const aiBotBtn = AiChatbotFloatingButton();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (_showReferralBadge) ...[
          BlocBuilder<ProfileBloc, ProfileState>(
            builder: (context, profileState) {
              final profile = profileState.profile;
              return Transform.translate(
                // Double size (~112) with ~35-40% peeking in-screen above the post button
                offset: const Offset(62, 0),
                child: ReferralFloatingBadge(
                  size: 112,
                  referralCode: profile?.referralCode,
                  userName: profile?.displayName ?? profile?.firstName,
                  userImageUrl: profile?.profilePhotoUrl,
                  onTap: _referralConfig != null
                      ? () => _openReferralBadgeScreen(_referralConfig!)
                      : null,
                ),
              );
            },
          ),
          const SizedBox(height: 12),
        ],
        aiBotBtn,
        const SizedBox(height: 12),
        createPostBtn,
      ],
    );
  }
}

class _KeepAliveTab extends StatefulWidget {
  final Widget child;
  const _KeepAliveTab({required this.child});

  @override
  State<_KeepAliveTab> createState() => _KeepAliveTabState();
}

class _KeepAliveTabState extends State<_KeepAliveTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
