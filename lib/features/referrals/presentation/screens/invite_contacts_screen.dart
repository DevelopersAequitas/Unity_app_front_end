import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/invite_share_helper.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../domain/entities/contact_invitation_entity.dart';
import '../../domain/usecases/get_contact_invitation_history_usecase.dart';
import '../../domain/usecases/get_contact_invitation_stats_usecase.dart';
import '../../domain/usecases/send_contact_invitations_usecase.dart';
import '../bloc/contact_invitations_bloc.dart';
import '../bloc/contact_invitations_event.dart';
import '../bloc/contact_invitations_state.dart';
import 'contact_invitations_history_screen.dart';

class InviteContactsScreen extends StatelessWidget {
  const InviteContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => ContactInvitationsBloc(
        sendContactInvitationsUseCase: ctx
            .read<SendContactInvitationsUseCase>(),
        getContactInvitationHistoryUseCase: ctx
            .read<GetContactInvitationHistoryUseCase>(),
        getContactInvitationStatsUseCase: ctx
            .read<GetContactInvitationStatsUseCase>(),
      )..add(const LoadDeviceContactsEvent()),
      child: const _InviteContactsView(),
    );
  }
}

class _InviteContactsView extends StatefulWidget {
  const _InviteContactsView();

  @override
  State<_InviteContactsView> createState() => _InviteContactsViewState();
}

class _InviteContactsViewState extends State<_InviteContactsView> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_messageController.text.isEmpty) {
      _initDefaultMessage();
    }
  }

  void _initDefaultMessage() {
    final profile = context.read<ProfileBloc>().state.profile;
    final code = InviteShareHelper.resolveReferralCode(profile: profile);
    final link = InviteShareHelper.getReferralUrl(
      code,
      fallbackId: profile?.id,
    );
    _messageController.text = InviteShareHelper.getShareMessage(
      code: code,
      referralUrl: link,
      displayName: profile?.displayName,
      isOwn: true,
    );
  }

  void _onSearchChanged() {
    context.read<ContactInvitationsBloc>().add(
      SearchContactsEvent(_searchController.text),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _sendInvitations() {
    final state = context.read<ContactInvitationsBloc>().state;
    if (state.selectedContactIds.isEmpty) {
      AppSnackBar.showError(
        context,
        'Please select at least one contact to invite.',
      );
      return;
    }

    final profile = context.read<ProfileBloc>().state.profile;
    final userId = profile?.userId ?? profile?.id;
    final code = InviteShareHelper.resolveReferralCode(profile: profile);
    final link = InviteShareHelper.getReferralUrl(
      code,
      fallbackId: profile?.id,
    );

    context.read<ContactInvitationsBloc>().add(
      SendContactInvitationsEvent(
        userId: userId,
        invitationMessage: _messageController.text.trim().isNotEmpty
            ? _messageController.text.trim()
            : InviteShareHelper.getShareMessage(
                code: code,
                referralUrl: link,
                displayName: profile?.displayName,
                isOwn: true,
              ),
      ),
    );
  }

  void _showResultDialog(ContactInvitationResultEntity result) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColor.lightSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: AppColor.lightBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColor.success.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: AppColor.success,
                size: 38,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Invitations Dispatched!',
              style: AppTypography.titleLarge.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColor.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'WhatsApp invite messages have been queued and triggered for your selected contacts.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColor.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColor.lightSurfaceSubtle,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColor.lightBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _ResultStatChip(
                    label: 'Selected',
                    value: result.totalSelected.toString(),
                    color: AppColor.primary,
                  ),
                  Container(width: 1, height: 30, color: AppColor.lightBorder),
                  _ResultStatChip(
                    label: 'Delivered',
                    value: result.totalCompleted.toString(),
                    color: AppColor.success,
                  ),
                  if (result.totalFailed > 0) ...[
                    Container(
                      width: 1,
                      height: 30,
                      color: AppColor.lightBorder,
                    ),
                    _ResultStatChip(
                      label: 'Failed',
                      value: result.totalFailed.toString(),
                      color: AppColor.error,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: AppColor.lightBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Done',
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColor.textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              const ContactInvitationsHistoryScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'View History',
                      style: AppTypography.labelLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ContactInvitationsBloc, ContactInvitationsState>(
      listener: (context, state) {
        if (state.sendStatus == ContactSendStatus.success &&
            state.sendResult != null) {
          _showResultDialog(state.sendResult!);
        } else if (state.sendStatus == ContactSendStatus.failure &&
            state.sendErrorMessage != null) {
          AppSnackBar.showError(context, state.sendErrorMessage!);
        }
      },
      child: Scaffold(
        backgroundColor: AppColor.background,
        appBar: AppCommonBar(
          title: 'Invite Contacts',
          actions: [
            IconButton(
              tooltip: 'Invitation History',
              icon: const Icon(
                Icons.history_rounded,
                color: AppColor.textPrimary,
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ContactInvitationsHistoryScreen(),
                  ),
                );
              },
            ),
          ],
        ),
        body: ResponsiveContainer(
          child: Column(
            children: [
              _buildHeaderRewardCard(),
              _buildMessagePreviewBox(),
              _buildSearchAndSelectionHeader(),
              Expanded(child: _buildContactsList()),
              _buildBottomActionBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderRewardCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColor.primary.withValues(alpha: 0.12),
            const Color(0xFF6366F1).withValues(alpha: 0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColor.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              'assets/images/coin.png',
              width: 28,
              height: 28,
              errorBuilder: (_, _, _) => const Icon(
                Icons.monetization_on_rounded,
                color: Color(0xFFF59E0B),
                size: 28,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Earn 1,000 Coins per invite!',
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColor.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Select contacts below to dispatch WhatsApp invites with your referral link.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColor.textSecondary,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagePreviewBox() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/images/whatsapp.png',
                width: 16,
                height: 16,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 16,
                  color: Color(0xFF25D366),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'WhatsApp Message Preview',
                style: AppTypography.labelMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColor.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  _messageController.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColor.textSecondary,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _showFullMessageBottomSheet(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    'Read more',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColor.primaryBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showFullMessageBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.75,
          ),
          decoration: BoxDecoration(
            color: isDark ? AppColor.darkSurface : AppColor.lightSurface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : AppColor.lightBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFF25D366,
                          ).withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.chat_bubble_rounded,
                          color: Color(0xFF25D366),
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'WhatsApp Invitation Message',
                        style: AppTypography.titleMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? Colors.white
                              : AppColor.lightTextPrimary,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: Icon(
                          Icons.close_rounded,
                          color: isDark
                              ? Colors.white70
                              : AppColor.lightTextSecondary,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF1E222D)
                            : const Color(0xFFE7FCE8).withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(
                            0xFF25D366,
                          ).withValues(alpha: 0.25),
                          width: 1,
                        ),
                      ),
                      child: SelectableText(
                        _messageController.text,
                        style: AppTypography.bodyMedium.copyWith(
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF1F2937),
                          height: 1.5,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.of(ctx).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.primaryBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text(
                        'Close Preview',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchAndSelectionHeader() {
    return BlocBuilder<ContactInvitationsBloc, ContactInvitationsState>(
      builder: (context, state) {
        final totalCount = state.filteredContacts.length;
        final selectedCount = state.selectedContactIds.length;
        final isAllSelected = state.isAllSelected;

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColor.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Search contacts by name or number...',
                  hintStyle: AppTypography.bodyMedium.copyWith(
                    color: AppColor.textSecondary.withValues(alpha: 0.6),
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColor.textSecondary,
                    size: 20,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColor.lightSurface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColor.lightBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColor.lightBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColor.primary),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  InkWell(
                    onTap: state.filteredContacts.isEmpty
                        ? null
                        : () {
                            context.read<ContactInvitationsBloc>().add(
                              SelectAllContactsEvent(!isAllSelected),
                            );
                          },
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 4,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: Checkbox(
                              value: isAllSelected,
                              activeColor: AppColor.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              onChanged: state.filteredContacts.isEmpty
                                  ? null
                                  : (val) {
                                      context
                                          .read<ContactInvitationsBloc>()
                                          .add(
                                            SelectAllContactsEvent(
                                              val ?? false,
                                            ),
                                          );
                                    },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isAllSelected ? 'Deselect All' : 'Select All',
                            style: AppTypography.labelMedium.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColor.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: selectedCount > 0
                          ? AppColor.primary.withValues(alpha: 0.12)
                          : AppColor.lightSurfaceSubtle,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selectedCount > 0
                            ? AppColor.primary.withValues(alpha: 0.3)
                            : AppColor.lightBorder,
                      ),
                    ),
                    child: Text(
                      selectedCount > 0
                          ? '$selectedCount selected ($totalCount total)'
                          : '$totalCount contacts',
                      style: AppTypography.bodySmall.copyWith(
                        color: selectedCount > 0
                            ? AppColor.primary
                            : AppColor.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContactsList() {
    return BlocBuilder<ContactInvitationsBloc, ContactInvitationsState>(
      builder: (context, state) {
        if (state.isLoadingContacts) {
          return const Center(
            child: CircularProgressIndicator(color: AppColor.primary),
          );
        }

        if (state.isPermissionDenied) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColor.error.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.contacts_outlined,
                      size: 48,
                      color: AppColor.error,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Contacts Permission Required',
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColor.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Please grant contact permission to select and invite your peers to Unity App.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColor.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      context.read<ContactInvitationsBloc>().add(
                        const LoadDeviceContactsEvent(),
                      );
                    },
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: Colors.white,
                    ),
                    label: const Text('Grant & Load Contacts'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final list = state.filteredContacts;
        if (list.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.person_search_rounded,
                  size: 48,
                  color: AppColor.textSecondary.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 12),
                Text(
                  state.contactSearchQuery.isNotEmpty
                      ? 'No contacts found for "${state.contactSearchQuery}"'
                      : 'No contacts found on your device',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColor.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          itemCount: list.length,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          separatorBuilder: (_, _) =>
              const Divider(height: 1, color: AppColor.lightBorder, indent: 64),
          itemBuilder: (context, index) {
            final contact = list[index];
            final isSelected = state.selectedContactIds.contains(contact.id);

            return InkWell(
              onTap: () {
                context.read<ContactInvitationsBloc>().add(
                  ToggleContactSelectionEvent(contact.id),
                );
              },
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: isSelected
                          ? AppColor.primary.withValues(alpha: 0.15)
                          : AppColor.lightSurfaceSubtle,
                      child: Text(
                        contact.displayName.isNotEmpty
                            ? contact.displayName[0].toUpperCase()
                            : '?',
                        style: AppTypography.titleSmall.copyWith(
                          color: isSelected
                              ? AppColor.primary
                              : AppColor.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            contact.displayName,
                            style: AppTypography.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColor.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            contact.phoneNumber,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColor.textSecondary,
                            ),
                          ),
                          if (contact.email != null) ...[
                            const SizedBox(height: 1),
                            Text(
                              contact.email!,
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColor.textSecondary.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Checkbox(
                      value: isSelected,
                      activeColor: AppColor.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      onChanged: (_) {
                        context.read<ContactInvitationsBloc>().add(
                          ToggleContactSelectionEvent(contact.id),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBottomActionBar() {
    return BlocBuilder<ContactInvitationsBloc, ContactInvitationsState>(
      builder: (context, state) {
        final count = state.selectedContactIds.length;
        final isSending = state.sendStatus == ContactSendStatus.loading;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColor.lightSurface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -4),
              ),
            ],
            border: const Border(top: BorderSide(color: AppColor.lightBorder)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: (count > 0 && !isSending) ? _sendInvitations : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.primary,
                  disabledBackgroundColor: AppColor.lightBorder,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: isSending
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/images/whatsapp.png',
                            width: 20,
                            height: 20,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.send_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            count > 0
                                ? 'Send WhatsApp Invites ($count)'
                                : 'Select Contacts to Invite',
                            style: AppTypography.labelLarge.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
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

class _ResultStatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ResultStatChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.titleMedium.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: AppColor.textSecondary,
          ),
        ),
      ],
    );
  }
}
