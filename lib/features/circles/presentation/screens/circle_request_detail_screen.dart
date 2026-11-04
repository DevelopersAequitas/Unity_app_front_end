import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';
import 'package:unity_app/core/widgets/app_common_bar.dart';
import 'package:unity_app/core/widgets/app_gradient_background.dart';
import 'package:unity_app/core/widgets/app_snack_bar.dart';
import 'package:unity_app/core/widgets/common_peer_selector_sheet.dart';
import 'package:unity_app/core/widgets/contact_picker_sheet.dart';
import 'package:unity_app/features/peers/domain/usecases/get_member_profile_usecase.dart';
import 'package:unity_app/features/profile/domain/entities/profile_entity.dart';
import 'package:unity_app/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:unity_app/features/circles/domain/entities/user_circle_request_entity.dart';
import 'package:unity_app/features/circles/presentation/bloc/build_circle/build_circle_bloc.dart';
import 'package:unity_app/features/circles/presentation/bloc/build_circle/build_circle_event.dart';
import 'package:unity_app/features/circles/presentation/bloc/build_circle/build_circle_state.dart';
import 'package:unity_app/features/circles/domain/usecases/check_circle_request_peer_usecase.dart';
import 'package:unity_app/features/circles/presentation/widgets/build_circle/build_circle_peer_picker_coordinator.dart';
import 'package:unity_app/features/circles/presentation/widgets/circle_request_detail/circle_request_detail_add_sheet.dart';
import 'package:unity_app/features/circles/presentation/widgets/circle_request_detail/circle_request_detail_cancel_button.dart';
import 'package:unity_app/features/circles/presentation/widgets/circle_request_detail/circle_request_detail_header.dart';
import 'package:unity_app/features/circles/presentation/widgets/circle_request_detail/circle_request_detail_info_card.dart';
import 'package:unity_app/features/circles/presentation/widgets/circle_request_detail/circle_request_detail_metrics.dart';
import 'package:unity_app/features/circles/presentation/widgets/circle_request_detail/circle_request_detail_peer_tile.dart';
import 'package:unity_app/features/circles/presentation/widgets/circle_request_detail/circle_request_detail_search_bar.dart';
import 'package:unity_app/features/circles/presentation/widgets/circle_request_detail/circle_request_detail_tracking_header.dart';

class CircleRequestDetailScreen extends StatefulWidget {
  final String requestId;
  const CircleRequestDetailScreen({super.key, required this.requestId});

  @override
  State<CircleRequestDetailScreen> createState() =>
      _CircleRequestDetailScreenState();
}

class _CircleRequestDetailScreenState extends State<CircleRequestDetailScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<BuildCircleBloc>().add(
      BuildCircleDetailRequested(widget.requestId),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _checkAndAdd(
    UserCircleRequestEntity req,
    String? n,
    String? p,
    String? b,
    ProfileEntity? prof,
  ) async {
    final bloc = context.read<BuildCircleBloc>();
    final cats = bloc.state.config?.categories ?? [];
    final currentPeers =
        bloc.state.detailRequest?.recommendedPeers ?? req.recommendedPeers;
    await BuildCirclePeerPickerCoordinator.checkAndAdd(
      context: context,
      name: n,
      phone: p,
      biz: b,
      profile: prof,
      founderCategoryId: req.categoryId,
      founderCategoryName: req.category?.name,
      requestId: req.id,
      categories: cats,
      existingPeers: currentPeers,
      onPeerAdded: (peer) => bloc.add(
        BuildCircleUpdatePeersRequested(
          id: req.id,
          peers: [...currentPeers, peer],
        ),
      ),
      checkPeerUseCase: context.read<CheckCircleRequestPeerUseCase>(),
    );
  }

  void _showAddSheet(UserCircleRequestEntity req, ProfileEntity? prof) {
    CircleRequestDetailAddSheet.show(
      context,
      onPickAppPeer: () async {
        final p = await CommonPeerSelectorSheet.show(
          context,
          title: 'Select App Peer',
          requirePro: false,
        );
        if (p == null || !mounted) return;
        String? phone;
        try {
          phone = (await context.read<GetMemberProfileUseCase>().call(
            p.id,
          )).phone;
        } catch (_) {}
        if (mounted)
          _checkAndAdd(req, p.displayName, phone, p.companyName, prof);
      },
      onPickContact: () async {
        final c = await ContactPickerSheet.pickContact(context);
        if (c != null && mounted)
          _checkAndAdd(req, c.name, c.phone, null, prof);
      },
      onManual: () => _checkAndAdd(req, null, null, null, prof),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.select<ProfileBloc, ProfileEntity?>(
      (b) => b.state.profile,
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppCommonBar(
        title: 'Circle Proposal Tracking',
        showBack: true,
        showChat: false,
        showNotifications: false,
        showProfile: false,
        onBackTap: () => Navigator.pop(context),
      ),
      body: AppGradientBackground(
        child: BlocConsumer<BuildCircleBloc, BuildCircleState>(
          listenWhen: (prev, curr) =>
              (curr.errorMessage != null &&
                  prev.errorMessage != curr.errorMessage) ||
              ((prev.status == BuildCircleStatus.updatingPeers ||
                      prev.status == BuildCircleStatus.submitting) &&
                  curr.status == BuildCircleStatus.success &&
                  curr.successMessage != null),
          listener: (context, state) {
            if (state.errorMessage != null)
              AppSnackBar.showError(context, state.errorMessage!);
            if (state.successMessage != null)
              AppSnackBar.showSuccess(context, state.successMessage!);
          },
          builder: (context, state) {
            final request =
                state.detailRequest ??
                (state.activeRequest?.id == widget.requestId
                    ? state.activeRequest
                    : state.myRequests
                          .where((r) => r.id == widget.requestId)
                          .firstOrNull);

            if (request == null) {
              if (state.status == BuildCircleStatus.loading) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColor.primaryBlue),
                );
              }
              return Center(
                child: Text(
                  'Proposal not found.',
                  style: AppTypography.titleMedium,
                ),
              );
            }

            final filteredPeers = request.recommendedPeers.where((p) {
              if (_searchQuery.trim().isEmpty) return true;
              final q = _searchQuery.toLowerCase();
              return p.name.toLowerCase().contains(q) ||
                  (p.phone ?? '').contains(q) ||
                  (p.email ?? '').toLowerCase().contains(q);
            }).toList();

            return RefreshIndicator(
              onRefresh: () async => context.read<BuildCircleBloc>().add(
                BuildCircleDetailRequested(widget.requestId),
              ),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  CircleRequestDetailHeader(request: request),
                  const SizedBox(height: 14),
                  CircleRequestDetailInfoCard(request: request),
                  const SizedBox(height: 16),
                  CircleRequestDetailTrackingHeader(
                    count: request.recommendedPeers.length,
                    isPending: request.isPending,
                    onAddPeer: () => _showAddSheet(request, profile),
                  ),
                  const SizedBox(height: 10),
                  CircleRequestDetailSearchBar(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                  ),
                  const SizedBox(height: 10),
                  ...filteredPeers.map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: CircleRequestDetailPeerTile(peer: p),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (request.isPending)
                    CircleRequestDetailCancelButton(requestId: request.id),
                  const SizedBox(height: 32),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

