import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../domain/entities/brand_partner_application_entity.dart';
import '../bloc/brand_partner_bloc.dart';
import '../bloc/brand_partner_event.dart';
import '../bloc/brand_partner_state.dart';
import '../widgets/brand_partner_application_card.dart';
import '../widgets/brand_partner_empty_view.dart';
import 'advertiser_dashboard_screen.dart';
import 'brand_partner_submitted_screen.dart';

class BrandPartnerApplicationsListScreen extends StatefulWidget {
  const BrandPartnerApplicationsListScreen({super.key});

  @override
  State<BrandPartnerApplicationsListScreen> createState() =>
      _BrandPartnerApplicationsListScreenState();
}

class _BrandPartnerApplicationsListScreenState
    extends State<BrandPartnerApplicationsListScreen> {
  @override
  void initState() {
    super.initState();
    _loadApplications();
  }

  Future<void> _loadApplications() async {
    context.read<BrandPartnerBloc>().add(
      const BrandPartnerMyApplicationsFetchRequested(),
    );
    await Future.delayed(const Duration(milliseconds: 600));
  }

  void _openDetails(BrandPartnerApplicationEntity app) {
    if (app.isLive) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AdvertiserDashboardScreen(application: app),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BrandPartnerSubmittedScreen(
          application: app,
          autoOpenPayment: app.isApprovedOnly,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSec = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;

    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppCommonBar(
          title: 'My Brand Applications',
          showBack: true,
          onBackTap: () => Navigator.pop(context),
          actions: [
            TextButton.icon(
              icon: const Icon(
                Icons.add_rounded,
                size: 18,
                color: AppColor.primaryBlue,
              ),
              label: Text(
                'Apply',
                style: AppTypography.labelMedium.copyWith(
                  color: AppColor.primaryBlue,
                  fontWeight: FontWeight.w500,
                ),
              ),
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.becomeBrandPartner),
            ),
          ],
        ),
        body: BlocBuilder<BrandPartnerBloc, BrandPartnerState>(
          builder: (context, state) {
            final list = state.myApplications.isNotEmpty
                ? state.myApplications
                : (state.application != null
                      ? [state.application!]
                      : <BrandPartnerApplicationEntity>[]);

            if (state.status == BrandPartnerStatus.loadingMyApplications &&
                list.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: AppColor.primaryBlue),
              );
            }

            return RefreshIndicator(
              color: AppColor.primaryBlue,
              backgroundColor: isDark
                  ? AppColor.darkSurface
                  : AppColor.lightSurface,
              onRefresh: _loadApplications,
              child: list.isEmpty
                  ? BrandPartnerEmptyView(
                      textSec: textSec,
                      onRefresh: _loadApplications,
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      itemCount: list.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        if (index == list.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 4, bottom: 24),
                            child: OutlinedButton.icon(
                              icon: const Icon(
                                Icons.add_rounded,
                                size: 18,
                                color: AppColor.primaryBlue,
                              ),
                              label: Text(
                                'Apply for Another Brand',
                                style: AppTypography.labelMedium.copyWith(
                                  color: AppColor.primaryBlue,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 44),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                side: BorderSide(
                                  color: isDark
                                      ? AppColor.darkBorder
                                      : AppColor.lightBorder,
                                ),
                              ),
                              onPressed: () => Navigator.pushNamed(
                                context,
                                AppRoutes.becomeBrandPartner,
                              ),
                            ),
                          );
                        }
                        final app = list[index];
                        return BrandPartnerApplicationCard(
                          application: app,
                          onTap: () => _openDetails(app),
                          onActivate: () => _openDetails(app),
                        );
                      },
                    ),
            );
          },
        ),
      ),
    );
  }
}
