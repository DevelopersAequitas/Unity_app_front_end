import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/utils/paywall_gate_helper.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../highlights/presentation/screens/recommend_peer_screen.dart';
import '../../../profile/domain/entities/profile_entity.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../domain/entities/circle_category_entity.dart';
import '../bloc/circles_bloc.dart';
import '../bloc/circles_event.dart';
import '../bloc/circles_state.dart';
import '../widgets/active_request_prompt_sheet.dart';
import '../widgets/circles_bottom_bar.dart';
import '../widgets/circles_skeleton_loader.dart';
import '../widgets/join_circle_view.dart';
import '../widgets/my_circles_view.dart';
import '../widgets/my_requests_view.dart';
import 'build_circle_screen.dart';

class CirclesScreen extends StatefulWidget {
  final int initialTabIndex;
  final String? highlightCircleName;
  const CirclesScreen({
    super.key,
    this.initialTabIndex = 0,
    this.highlightCircleName,
  });

  @override
  State<CirclesScreen> createState() => _CirclesScreenState();
}

class _CirclesScreenState extends State<CirclesScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<CirclesBloc>();
    final targetTab =
        (widget.highlightCircleName != null &&
            widget.highlightCircleName!.isNotEmpty)
        ? 1
        : widget.initialTabIndex;
    if (targetTab != 0) {
      bloc.add(CirclesTabChanged(targetTab));
    }
    if (bloc.state.status == CirclesStatus.initial) {
      bloc.add(const CirclesFetchRequested());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchClose() {
    setState(() {
      _isSearching = false;
      _searchController.clear();
    });
    context.read<CirclesBloc>().add(const CirclesSearchChanged(''));
  }

  String _getAppTitle(int activeTab) {
    if (activeTab == 0) return 'My Circles';
    if (activeTab == 1) return 'Join a Circle';
    if (activeTab == 2) return 'My Requests';
    if (activeTab == 3) return 'Recommend a Peer';
    if (activeTab == 4) return 'Build Your Circle';
    return 'Circles';
  }

  String _getSearchHint(int activeTab) {
    if (activeTab == 0) return 'Search my circles by name, category...';
    if (activeTab == 1) return 'Search categories, sectors...';
    return 'Search my requests...';
  }

  void _handleCategoryTap(CircleCategoryEntity category, CirclesState state) {
    final req = state.getJoinRequestForCategory(category);
    final joinedCircle = state.getJoinedCircleForCategory(category);
    final isAlreadyJoined =
        joinedCircle != null ||
        (req != null && (req.isMember || req.isApproved || req.isPaid));

    if (isAlreadyJoined) {
      ActiveRequestPromptSheet.show(
        context: context,
        categoryName: category.name,
        request: req,
        joinedCircle: joinedCircle,
        isJoined: true,
        onSeeRequest: req != null
            ? () {
                Navigator.pop(context);
                _navigateToStatus(
                  req.id,
                  req.categoryName.isNotEmpty
                      ? req.categoryName
                      : category.name,
                );
              }
            : null,
        onViewCircle: () {
          Navigator.pop(context);
          if (joinedCircle != null) {
            if (!PaywallGateHelper.checkPro(
              context,
              message: 'Upgrade to Pro to view Circle details.',
            )) {
              return;
            }
            Navigator.pushNamed(
              context,
              AppRoutes.circleDetails,
              arguments: joinedCircle,
            ).then((_) {
              if (mounted) {
                context.read<CirclesBloc>().add(
                  const CirclesRefreshRequested(),
                );
              }
            });
          } else {
            // Switch to My Circles tab
            context.read<CirclesBloc>().add(const CirclesTabChanged(0));
          }
        },
      );
    } else if (req != null && req.isActive) {
      ActiveRequestPromptSheet.show(
        context: context,
        categoryName: category.name,
        request: req,
        joinedCircle: null,
        isJoined: false,
        onSeeRequest: () {
          Navigator.pop(context);
          _navigateToStatus(
            req.id,
            req.categoryName.isNotEmpty ? req.categoryName : category.name,
          );
        },
        onSubmitAgain: () {
          Navigator.pop(context);
          _initiateJoinFlow(category, state);
        },
      );
    } else {
      _initiateJoinFlow(category, state);
    }
  }

  void _initiateJoinFlow(CircleCategoryEntity category, CirclesState state) {
    final totalJoined = state.myCircles.length;
    final totalActiveRequests = state.activeJoinRequests.length;

    if (totalJoined >= 3) {
      AppSnackBar.showInfo(
        context,
        'You have reached the maximum limit of 3 joined circles.',
      );
      return;
    }

    if (totalActiveRequests >= 3) {
      AppSnackBar.showInfo(
        context,
        'You can have a maximum of 3 active circle join requests at a time.',
      );
      return;
    }

    if ((totalJoined + totalActiveRequests) >= 3) {
      AppSnackBar.showInfo(
        context,
        'You can join or request up to 3 circles in total ($totalJoined joined, $totalActiveRequests pending).',
      );
      return;
    }

    final profile = context.read<ProfileBloc>().state.profile;
    if (profile != null && _isSameMainBusinessCategory(category, profile)) {
      if (profile.isOtherCategory ||
          (profile.otherCategoryName != null &&
              profile.otherCategoryName!.trim().isNotEmpty)) {
        final customName =
            (profile.otherCategoryName != null &&
                profile.otherCategoryName!.trim().isNotEmpty)
            ? profile.otherCategoryName!.trim()
            : (profile.businessSubCategory ?? profile.businessCategory);

        Navigator.pushNamed(
          context,
          AppRoutes.circleJoin,
          arguments: {
            'circleId': category.id.toString(),
            'defaultSectorName': category.name,
            'defaultSectorId': category.id.toString(),
            'isOtherCategory': true,
            'customCategoryName': customName,
          },
        ).then((_) {
          if (mounted) {
            context.read<CirclesBloc>().add(const CirclesRefreshRequested());
          }
        });
        return;
      }

      String subCatName = '';
      String subCatId = profile.businessCategoryId?.toString() ?? '';

      if (profile.businessSubCategory != null &&
          profile.businessSubCategory!.trim().isNotEmpty) {
        subCatName = profile.businessSubCategory!.trim();
      } else if (profile.businessCategory != null &&
          profile.businessCategory!.trim().isNotEmpty) {
        subCatName = profile.businessCategory!.trim();
      } else {
        for (final pc in profile.categories) {
          if (pc.level4 != null && pc.level4!.trim().isNotEmpty) {
            subCatName = pc.level4!.trim();
            break;
          } else if (pc.level3 != null && pc.level3!.trim().isNotEmpty) {
            subCatName = pc.level3!.trim();
            break;
          } else if (pc.level2 != null && pc.level2!.trim().isNotEmpty) {
            subCatName = pc.level2!.trim();
            break;
          }
        }
      }

      if (subCatName.isNotEmpty) {
        Navigator.pushNamed(
          context,
          AppRoutes.circleJoin,
          arguments: {
            'circleId': category.id.toString(),
            'defaultSectorName': category.name,
            'defaultSectorId': category.id.toString(),
            'preselectedCategory': CircleCategoryEntity(
              id: subCatId,
              name: subCatName,
            ),
            'isOtherCategory': false,
          },
        ).then((_) {
          if (mounted) {
            context.read<CirclesBloc>().add(const CirclesRefreshRequested());
          }
        });
        return;
      }
    }

    _navigateToSubcategories(category.id.toString(), category.name);
  }

  bool _isSameMainBusinessCategory(
    CircleCategoryEntity category,
    ProfileEntity profile,
  ) {
    if (profile.mainBusinessCategoryId != null &&
        profile.mainBusinessCategoryId.toString() == category.id.toString()) {
      return true;
    }
    if (profile.businessCategoryId != null &&
        profile.businessCategoryId.toString() == category.id.toString()) {
      return true;
    }

    for (final cat in profile.categories) {
      if (cat.circleId.isNotEmpty && cat.circleId == category.id.toString()) {
        return true;
      }
    }

    String normalize(String? text) {
      if (text == null) return '';
      var s = text.toLowerCase().trim();
      s = s.replaceAll(RegExp(r'\s+circles?$'), '');
      s = s.replaceAll(RegExp(r'[^a-z0-9]'), '');
      return s;
    }

    final catNorm = normalize(category.name);
    if (catNorm.isEmpty) return false;

    final mainNorm = normalize(profile.mainBusinessCategory);
    if (mainNorm.isNotEmpty &&
        (mainNorm == catNorm ||
            mainNorm.contains(catNorm) ||
            catNorm.contains(mainNorm))) {
      return true;
    }

    final businessCatNorm = normalize(profile.businessCategory);
    if (businessCatNorm.isNotEmpty &&
        (businessCatNorm == catNorm ||
            businessCatNorm.contains(catNorm) ||
            catNorm.contains(businessCatNorm))) {
      return true;
    }

    for (final cat in profile.categories) {
      final cNameNorm = normalize(cat.circleName);
      final l1Norm = normalize(cat.level1);
      if ((cNameNorm.isNotEmpty &&
              (cNameNorm == catNorm ||
                  cNameNorm.contains(catNorm) ||
                  catNorm.contains(cNameNorm))) ||
          (l1Norm.isNotEmpty &&
              (l1Norm == catNorm ||
                  l1Norm.contains(catNorm) ||
                  catNorm.contains(l1Norm)))) {
        return true;
      }
    }

    return false;
  }

  void _navigateToStatus(String requestId, String circleName) {
    Navigator.pushNamed(
      context,
      AppRoutes.joinRequestStatus,
      arguments: {'requestId': requestId, 'circleName': circleName},
    ).then((_) {
      if (mounted) {
        context.read<CirclesBloc>().add(const CirclesRefreshRequested());
      }
    });
  }

  void _navigateToSubcategories(String circleId, String circleName) {
    Navigator.pushNamed(
      context,
      AppRoutes.circleSubcategories,
      arguments: {'circleId': circleId, 'circleName': circleName},
    ).then((_) {
      if (mounted) {
        context.read<CirclesBloc>().add(const CirclesRefreshRequested());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CirclesBloc, CirclesState>(
      listenWhen: (prev, curr) =>
          curr.errorMessage != null && prev.errorMessage != curr.errorMessage,
      listener: (context, state) {
        if (state.errorMessage != null) {
          AppSnackBar.showError(context, state.errorMessage!);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColor.transparent,
          appBar: AppCommonBar(
            title: _getAppTitle(state.activeTab),
            showBack: Navigator.canPop(context),
            showSearch: state.activeTab != 3 && state.activeTab != 4,
            showChat: true,
            showNotifications: true,
            showProfile: true,
            isSearching: _isSearching,
            searchController: _searchController,
            searchHint: _getSearchHint(state.activeTab),
            onSearchTap: () => setState(() => _isSearching = true),
            onSearchClose: _onSearchClose,
            onSearchChanged: (query) {
              context.read<CirclesBloc>().add(CirclesSearchChanged(query));
            },
            onNotificationsTap: () {
              Navigator.of(context).pushNamed(AppRoutes.notifications);
            },
            onProfileTap: () {
              Navigator.of(context).pushNamed(AppRoutes.profile);
            },
            onBackTap: () => Navigator.of(context).pop(),
          ),

          bottomNavigationBar: CirclesBottomBar(
            activeTab: state.activeTab,
            myCirclesCount: state.myCircles.length,
            myRequestsCount: state.activeJoinRequests.length,
            onTabSelected: (index) {
              context.read<CirclesBloc>().add(CirclesTabChanged(index));
            },
          ),
          body: AppGradientBackground(
            child: ResponsiveContainer(
              child: state.activeTab == 4
                  ? const BuildCircleScreen(isTab: true)
                  : state.activeTab == 3
                      ? const RecommendPeerScreen(isTab: true)
                      : RefreshIndicator(
                      color: AppColor.primaryBlue,
                      onRefresh: () async {
                        context.read<CirclesBloc>().add(
                          const CirclesRefreshRequested(),
                        );
                      },
                      child: CustomScrollView(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          const SliverToBoxAdapter(child: SizedBox(height: 12)),
                          if (state.status == CirclesStatus.loading &&
                              state.myCircles.isEmpty &&
                              state.categories.isEmpty &&
                              state.myJoinRequests.isEmpty)
                            const CirclesSkeletonLoader()
                          else if (state.status == CirclesStatus.error &&
                              state.myCircles.isEmpty &&
                              state.categories.isEmpty &&
                              state.myJoinRequests.isEmpty)
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: AppErrorView(
                                title: 'Unable to Load Circles',
                                message: state.errorMessage,
                                onRetry: () => context.read<CirclesBloc>().add(
                                  const CirclesRefreshRequested(),
                                ),
                                screenName: 'Circles',
                              ),
                            )
                          else if (state.activeTab == 0)
                            MyCirclesView(
                              circles: state.filteredMyCircles,
                              searchQuery: state.searchQuery,
                              onCircleTap: (circle) {
                                if (!PaywallGateHelper.checkPro(
                                  context,
                                  message:
                                      'Upgrade to Pro to view Circle details.',
                                )) {
                                  return;
                                }
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.circleDetails,
                                  arguments: circle,
                                );
                              },
                              onExploreTap: () {
                                context.read<CirclesBloc>().add(
                                  const CirclesTabChanged(1),
                                );
                              },
                            )
                          else if (state.activeTab == 1)
                            JoinCircleView(
                              industryCategories: state.industryCategories,
                              interestCategories: state.interestCategories,
                              highlightCircleName: widget.highlightCircleName,
                              joinRequestResolver: (category) =>
                                  state.getJoinRequestForCategory(category),
                              isJoinedResolver: (category) =>
                                  state.isCircleJoined(category),
                              onCategoryTap: (cat) =>
                                  _handleCategoryTap(cat, state),
                            )
                          else
                            MyRequestsView(
                              requests: state.filteredMyJoinRequests,
                              searchQuery: state.searchQuery,
                              onRequestTap: (req) => _navigateToStatus(
                                req.id,
                                req.categoryName.isNotEmpty
                                    ? req.categoryName
                                    : req.circleName,
                              ),
                              onExploreTap: () {
                                context.read<CirclesBloc>().add(
                                  const CirclesTabChanged(1),
                                );
                              },
                            ),
                          SliverToBoxAdapter(
                            child: SizedBox(
                              height:
                                  24 + MediaQuery.of(context).padding.bottom,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
