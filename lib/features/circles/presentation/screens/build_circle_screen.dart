import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unity_app/core/router/app_router.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/widgets/app_common_bar.dart';
import 'package:unity_app/core/widgets/app_gradient_background.dart';
import 'package:unity_app/core/widgets/app_snack_bar.dart';
import 'package:unity_app/core/widgets/common_peer_selector_sheet.dart';
import 'package:unity_app/core/widgets/contact_picker_sheet.dart';
import 'package:unity_app/features/peers/domain/usecases/get_member_profile_usecase.dart';
import 'package:unity_app/features/profile/domain/entities/profile_entity.dart';
import 'package:unity_app/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:unity_app/features/circles/domain/entities/circle_category_entity.dart';
import 'package:unity_app/features/circles/domain/entities/user_circle_request_entity.dart';
import 'package:unity_app/features/circles/domain/usecases/check_circle_request_peer_usecase.dart';
import 'package:unity_app/features/circles/presentation/bloc/build_circle/build_circle_bloc.dart';
import 'package:unity_app/features/circles/presentation/bloc/build_circle/build_circle_event.dart';
import 'package:unity_app/features/circles/presentation/bloc/build_circle/build_circle_state.dart';
import 'package:unity_app/features/circles/presentation/widgets/build_circle/build_circle_declarations_section.dart';
import 'package:unity_app/features/circles/presentation/widgets/build_circle/build_circle_form_data.dart';
import 'package:unity_app/features/circles/presentation/widgets/build_circle/build_circle_form_sections.dart';
import 'package:unity_app/features/circles/presentation/widgets/build_circle/build_circle_hero_card.dart';
import 'package:unity_app/features/circles/presentation/widgets/build_circle/build_circle_history_banner.dart';
import 'package:unity_app/features/circles/presentation/widgets/build_circle/build_circle_peer_picker_coordinator.dart';
import 'package:unity_app/features/circles/presentation/widgets/build_circle/build_circle_peers_container.dart';
import 'package:unity_app/features/circles/presentation/widgets/build_circle/build_circle_pending_view.dart';
import 'package:unity_app/features/circles/presentation/widgets/build_circle/build_circle_submit_button.dart';

class BuildCircleScreen extends StatefulWidget {
  final bool isTab;
  const BuildCircleScreen({super.key, this.isTab = false});

  @override
  State<BuildCircleScreen> createState() => _BuildCircleScreenState();
}

class _BuildCircleScreenState extends State<BuildCircleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _formData = BuildCircleFormData();
  final List<RecommendedPeerEntity> _peers = [];
  final ScrollController _scrollController = ScrollController();
  final _step1Key = GlobalKey();
  final _step2Key = GlobalKey();
  final _step3Key = GlobalKey();
  final _step4Key = GlobalKey();
  final _step5Key = GlobalKey();
  final _step6Key = GlobalKey();
  bool _prefilled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => FocusManager.instance.primaryFocus?.unfocus());
    context.read<BuildCircleBloc>().add(const BuildCircleInitialDataRequested());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _formData.dispose();
    super.dispose();
  }

  void _scrollToKey(GlobalKey key) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final targetContext = key.currentContext;
      if (targetContext != null) {
        Scrollable.ensureVisible(
          targetContext,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOut,
          alignment: 0.05,
        );
      }
    });
  }

  Future<void> _checkAndAdd(
    String? n,
    String? p,
    String? b,
    ProfileEntity? prof,
    List<CircleCategoryEntity> cats, {
    String source = 'manual',
  }) async {
    await BuildCirclePeerPickerCoordinator.checkAndAdd(
      context: context,
      name: n,
      phone: p,
      biz: b,
      profile: prof,
      founderCategoryId: int.tryParse(_formData.category?.id ?? ''),
      founderCategoryName: _formData.category?.name,
      founderSubcategoryId: _formData.founderSubcategory?.id,
      source: source,
      categories: cats,
      existingPeers: _peers,
      onPeerAdded: (peer) => setState(() => _peers.add(peer)),
      checkPeerUseCase: context.read<CheckCircleRequestPeerUseCase>(),
    );
  }

  bool _ensureCategorySelected() {
    if (_formData.category == null) {
      _scrollToKey(_step1Key);
      AppSnackBar.showInfo(context, 'Please select an Industry Category in Step 1 first.');
      return false;
    }
    return true;
  }

  Future<void> _pickFromApp(ProfileEntity? prof, List<CircleCategoryEntity> cats) async {
    if (!_ensureCategorySelected()) return;
    final peer = await CommonPeerSelectorSheet.show(context, title: 'Select App Peer', requirePro: false);
    if (peer == null || !mounted) return;
    if (prof != null && peer.id == prof.id) {
      AppSnackBar.showError(context, 'You cannot recommend yourself.');
      return;
    }
    String? phone;
    try {
      phone = (await context.read<GetMemberProfileUseCase>().call(peer.id)).phone;
    } catch (_) {}
    if (mounted) _checkAndAdd(peer.displayName, phone, peer.companyName, prof, cats, source: 'app');
  }

  Future<void> _pickFromContacts(ProfileEntity? prof, List<CircleCategoryEntity> cats) async {
    if (!_ensureCategorySelected()) return;
    final c = await ContactPickerSheet.pickContact(context);
    if (c != null && mounted) _checkAndAdd(c.name, c.phone, null, prof, cats, source: 'contacts');
  }

  void _submit() {
    // 1. Circle Basics
    if (_formData.category == null) {
      _scrollToKey(_step1Key);
      AppSnackBar.showError(context, 'Step 1: Please select an Industry Category.');
      return;
    }
    if (_formData.nameCtrl.text.trim().isEmpty) {
      _scrollToKey(_step1Key);
      _formKey.currentState?.validate();
      AppSnackBar.showError(context, 'Step 1: Please enter a Circle Name.');
      return;
    }

    // 2. Founder Profile
    if (_formData.founderNameCtrl.text.trim().isEmpty) {
      _scrollToKey(_step2Key);
      _formKey.currentState?.validate();
      AppSnackBar.showError(context, 'Step 2: Please enter your Founder Name.');
      return;
    }
    if (_formData.founderSubcategory == null) {
      _scrollToKey(_step2Key);
      AppSnackBar.showError(context, 'Step 2: Please select your Founder Subcategory (Takes Seat 1 of 40).');
      return;
    }
    if (_formData.bizCtrl.text.trim().isEmpty) {
      _scrollToKey(_step2Key);
      _formKey.currentState?.validate();
      AppSnackBar.showError(context, 'Step 2: Please enter your Business / Enterprise Name.');
      return;
    }
    if (_formData.yearsCtrl.text.trim().isEmpty) {
      _scrollToKey(_step2Key);
      _formKey.currentState?.validate();
      AppSnackBar.showError(context, 'Step 2: Please enter Years in Business.');
      return;
    }
    if (_formData.leadershipExpCtrl.text.trim().isEmpty) {
      _scrollToKey(_step2Key);
      _formKey.currentState?.validate();
      AppSnackBar.showError(context, 'Step 2: Please share your Leadership Experience.');
      return;
    }

    // 3. Meeting Plan
    if (_formData.preferredDay.trim().isEmpty) {
      _scrollToKey(_step3Key);
      AppSnackBar.showError(context, 'Step 3: Please select a Preferred Meeting Day.');
      return;
    }
    if (_formData.preferredWeek.trim().isEmpty) {
      _scrollToKey(_step3Key);
      AppSnackBar.showError(context, 'Step 3: Please select Week of Month.');
      return;
    }
    if (_formData.preferredTimeSlot.trim().isEmpty) {
      _scrollToKey(_step3Key);
      AppSnackBar.showError(context, 'Step 3: Please select a Preferred Time Slot.');
      return;
    }
    if (_formData.localityCtrl.text.trim().isEmpty) {
      _scrollToKey(_step3Key);
      _formKey.currentState?.validate();
      AppSnackBar.showError(context, 'Step 3: Please enter Area / Locality.');
      return;
    }
    if (_formData.languageCtrl.text.trim().isEmpty) {
      _scrollToKey(_step3Key);
      _formKey.currentState?.validate();
      AppSnackBar.showError(context, 'Step 3: Please enter Meeting Language.');
      return;
    }

    // 4. Leadership (Optional - validate if not skipped)
    if (!_formData.skipLeadership) {
      if (_formData.directorNameCtrl.text.trim().isEmpty ||
          _formData.directorPhoneCtrl.text.trim().isEmpty) {
        _scrollToKey(_step4Key);
        _formKey.currentState?.validate();
        AppSnackBar.showError(
          context,
          'Step 4: Please enter Circle Director details or tap Skip.',
        );
        return;
      }
    }

    // 5. Recommended Peers
    if (_peers.isEmpty) {
      _scrollToKey(_step5Key);
      AppSnackBar.showError(
        context,
        'Step 5: Please add at least 1 recommended peer to begin.',
      );
      return;
    }
    final incompleteCount = _peers.where((p) => !p.isComplete).length;
    if (incompleteCount > 0) {
      _scrollToKey(_step5Key);
      AppSnackBar.showError(
        context,
        'Step 5: $incompleteCount recommended peer(s) are incomplete. Please ensure name, phone, and category are filled.',
      );
      return;
    }

    // 6. Declarations
    if (!_formData.rulebookAccepted ||
        !_formData.oneMemberPerCat ||
        !_formData.permissionToShare ||
        !_formData.allInfoTrue) {
      _scrollToKey(_step6Key);
      AppSnackBar.showError(
        context,
        'Step 6: Please accept all 4 declarations before submitting.',
      );
      return;
    }

    // Form-wide fallback validation
    if (!_formKey.currentState!.validate()) {
      AppSnackBar.showError(context, 'Please fix the fields highlighted in red.');
      return;
    }

    context.read<BuildCircleBloc>().add(
          BuildCircleSubmitRequested(_formData.toPayload(_peers)),
        );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.select<ProfileBloc, ProfileEntity?>((b) => b.state.profile);
    if (!_prefilled && profile != null) {
      _formData.prefill(profile);
      _prefilled = true;
    }

    final formBody = BlocConsumer<BuildCircleBloc, BuildCircleState>(
      listenWhen: (p, c) => (p.submittedRequestId != c.submittedRequestId && c.submittedRequestId != null) || (c.errorMessage != null && p.errorMessage != c.errorMessage),
      listener: (context, state) {
        if (state.errorMessage != null) {
          AppSnackBar.showError(context, state.errorMessage!);
        } else if (state.submittedRequestId != null) {
          AppSnackBar.showSuccess(context, 'Circle request submitted successfully!');
          Navigator.pushNamed(context, AppRoutes.circleRequestDetail, arguments: state.submittedRequestId!);
        }
      },
      builder: (context, state) {
        if (state.status == BuildCircleStatus.loading && state.config == null) {
          return const Center(child: CircularProgressIndicator(color: AppColor.primaryBlue));
        }

        final active = state.activeRequest;
        if (active != null) {
          return BuildCirclePendingView(
            request: active,
            onRefresh: () => context.read<BuildCircleBloc>().add(const BuildCircleInitialDataRequested()),
          );
        }

        final cats = state.config?.categories ?? const [];
        final minReq = state.config?.minimumRecommendedPeersRequired ?? 40;
        final recent = state.myRequests.firstOrNull;

        return SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: SafeArea(
            bottom: true,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (recent != null) BuildCircleHistoryBanner(request: recent),
                  // BuildCircleHeroCard(minRequired: minReq),
                  const SizedBox(height: 14),
                  BuildCircleFormSections(
                    step1Key: _step1Key,
                    step2Key: _step2Key,
                    step3Key: _step3Key,
                    step4Key: _step4Key,
                    formData: _formData,
                    categories: cats,
                    onCategoryChanged: (cat) => setState(() {
                      _formData.category = cat;
                      _formData.founderSubcategory = null;
                    }),
                    onFounderSubcategoryChanged: (sub) => setState(() => _formData.founderSubcategory = sub),
                    onCircleTypeChanged: (t) => setState(() {
                      _formData.circleType = t;
                      _formData.category = null;
                      _formData.founderSubcategory = null;
                    }),
                    onFormatChanged: (m) => setState(() => _formData.mode = m),
                    onDayChanged: (d) => setState(() => _formData.preferredDay = d),
                    onWeekChanged: (w) => setState(() => _formData.preferredWeek = w),
                    onTimeSlotChanged: (s) => setState(() => _formData.preferredTimeSlot = s),
                    onTargetDaysChanged: (t) => setState(() => _formData.targetDays = t),
                    onSkipLeadershipChanged: (skip) => setState(() => _formData.skipLeadership = skip),
                  ),
                  const SizedBox(height: 14),
                  KeyedSubtree(
                    key: _step5Key,
                    child: BuildCirclePeersContainer(
                      peers: _peers,
                      minRequired: minReq,
                      onPickFromApp: () => _pickFromApp(profile, cats),
                      onPickFromContacts: () => _pickFromContacts(profile, cats),
                      onAddManually: () {
                        if (!_ensureCategorySelected()) return;
                        _checkAndAdd(null, null, null, profile, cats, source: 'manual');
                      },
                      onRemovePeer: (i) => setState(() => _peers.removeAt(i)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  KeyedSubtree(
                    key: _step6Key,
                    child: BuildCircleDeclarationsSection(
                      rulebookAccepted: _formData.rulebookAccepted,
                      onRulebookChanged: (v) => setState(() => _formData.rulebookAccepted = v),
                      oneMemberPerCategory: _formData.oneMemberPerCat,
                      onOneMemberChanged: (v) => setState(() => _formData.oneMemberPerCat = v),
                      permissionToShare: _formData.permissionToShare,
                      onPermissionChanged: (v) => setState(() => _formData.permissionToShare = v),
                      allInfoTrue: _formData.allInfoTrue,
                      onAllInfoChanged: (v) => setState(() => _formData.allInfoTrue = v),
                    ),
                  ),
                  const SizedBox(height: 20),
                  BuildCircleSubmitButton(state: state, count: _peers.where((p) => p.isComplete).length, minRequired: minReq, onSubmit: _submit),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (widget.isTab) return formBody;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppCommonBar(title: 'Build Your Own Circle', showBack: true, showChat: false, showNotifications: false, showProfile: false, onBackTap: () => Navigator.pop(context)),
      body: AppGradientBackground(child: formBody),
    );
  }
}
