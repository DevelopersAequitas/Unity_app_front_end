import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:printing/printing.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../domain/entities/circle_entity.dart';
import '../../domain/entities/circle_leader_entity.dart';
import '../../domain/entities/circle_member_entity.dart';
import '../../domain/usecases/get_circle_detail_usecase.dart';
import '../../domain/usecases/get_circle_leaders_usecase.dart';
import '../../domain/usecases/get_circle_members_usecase.dart';
import '../../domain/usecases/get_regional_leaders_usecase.dart';
import '../../utils/circle_directory_pdf_generator.dart';

class CircleDirectoryPdfPreviewScreen extends StatefulWidget {
  final CircleEntity circle;

  const CircleDirectoryPdfPreviewScreen({super.key, required this.circle});

  @override
  State<CircleDirectoryPdfPreviewScreen> createState() =>
      _CircleDirectoryPdfPreviewScreenState();
}

class _CircleDirectoryPdfPreviewScreenState
    extends State<CircleDirectoryPdfPreviewScreen> {
  List<Uint8List>? _pdfPages;
  Uint8List? _cachedPdfBytes;
  String? _errorMessage;
  bool _isLoading = true;
  bool _isSharing = false;

  @override
  void initState() {
    super.initState();
    _loadPdfAsImages();
  }

  Future<void> _loadPdfAsImages() async {
    try {
      final membersUseCase = context.read<GetCircleMembersUseCase>();
      final circleLeadersUseCase = context.read<GetCircleLeadersUseCase>();
      final regionalLeadersUseCase = context.read<GetRegionalLeadersUseCase>();
      final detailUseCase = context.read<GetCircleDetailUseCase>();

      final results = await Future.wait<dynamic>(<Future<dynamic>>[
        membersUseCase(widget.circle.id),
        circleLeadersUseCase(widget.circle.id),
        regionalLeadersUseCase(widget.circle.id),
        detailUseCase(widget.circle.id).catchError((_) => widget.circle),
      ]);

      final peers =
          (results[0] as List<CircleMemberEntity>?) ?? <CircleMemberEntity>[];
      final circleLeaders =
          (results[1] as List<CircleLeaderEntity>?) ?? <CircleLeaderEntity>[];
      final regionalLeaders =
          (results[2] as List<CircleLeaderEntity>?) ?? <CircleLeaderEntity>[];
      final detailedCircle = (results[3] as CircleEntity?) ?? widget.circle;

      final updatedCircle = CircleEntity(
        id: detailedCircle.id.isNotEmpty ? detailedCircle.id : widget.circle.id,
        name: detailedCircle.name.isNotEmpty
            ? detailedCircle.name
            : widget.circle.name,
        slug: detailedCircle.slug ?? widget.circle.slug,
        circleKey: detailedCircle.circleKey ?? widget.circle.circleKey,
        category: detailedCircle.category ?? widget.circle.category,
        city: detailedCircle.city ?? widget.circle.city,
        state: detailedCircle.state ?? widget.circle.state,
        country: detailedCircle.country ?? widget.circle.country,
        description: (detailedCircle.description != null &&
                detailedCircle.description!.isNotEmpty)
            ? detailedCircle.description
            : widget.circle.description,
        membershipStatus: detailedCircle.membershipStatus,
        membersCount:
            max(detailedCircle.membersCount, widget.circle.membersCount),
        peersCount: max(detailedCircle.peersCount, widget.circle.peersCount),
        meetingFrequency: detailedCircle.meetingFrequency.isNotEmpty
            ? detailedCircle.meetingFrequency
            : widget.circle.meetingFrequency,
        meetingMode: detailedCircle.meetingMode.isNotEmpty
            ? detailedCircle.meetingMode
            : widget.circle.meetingMode,
        nextMeeting: detailedCircle.nextMeeting ?? widget.circle.nextMeeting,
        rank: detailedCircle.rank ?? widget.circle.rank,
        stage: detailedCircle.stage ?? widget.circle.stage,
        logoUrl: detailedCircle.logoUrl ?? widget.circle.logoUrl,
        coverImageUrl:
            detailedCircle.coverImageUrl ?? widget.circle.coverImageUrl,
        memberAvatars: detailedCircle.memberAvatars.isNotEmpty
            ? detailedCircle.memberAvatars
            : widget.circle.memberAvatars,
        circleLeaders: circleLeaders.isNotEmpty
            ? circleLeaders
            : detailedCircle.circleLeaders,
        regionalLeaders: regionalLeaders.isNotEmpty
            ? regionalLeaders
            : detailedCircle.regionalLeaders,
        leadership: detailedCircle.leadership,
        focusAreas: detailedCircle.focusAreas.isNotEmpty
            ? detailedCircle.focusAreas
            : widget.circle.focusAreas,
        type: detailedCircle.type ?? widget.circle.type,
        p2pMeetingsCount:
            max(detailedCircle.p2pMeetingsCount, widget.circle.p2pMeetingsCount),
        businessDealsGiven: max(
            detailedCircle.businessDealsGiven, widget.circle.businessDealsGiven),
        testimonialsGiven: max(
            detailedCircle.testimonialsGiven, widget.circle.testimonialsGiven),
        collaborationsCount: max(detailedCircle.collaborationsCount,
            widget.circle.collaborationsCount),
        getHelpCount:
            max(detailedCircle.getHelpCount, widget.circle.getHelpCount),
        referralsAsksCount: max(
            detailedCircle.referralsAsksCount, widget.circle.referralsAsksCount),
        referralsGivenCount: max(detailedCircle.referralsGivenCount,
            widget.circle.referralsGivenCount),
        badgesCount:
            max(detailedCircle.badgesCount, widget.circle.badgesCount),
        lifeImpactedCount:
            max(detailedCircle.lifeImpactedCount, widget.circle.lifeImpactedCount),
      );

      final bytes = await CircleDirectoryPdfGenerator.generateDirectoryPdfBytes(
        updatedCircle,
        peers,
      );

      _cachedPdfBytes = bytes;

      final pages = <Uint8List>[];

      // Rasterize each page of the PDF into an image
      await for (final page in Printing.raster(bytes, dpi: 200)) {
        final pngBytes = await page.toPng();
        pages.add(pngBytes);
      }

      if (mounted) {
        setState(() {
          _pdfPages = pages;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleShare() async {
    if (_isSharing) return;

    setState(() => _isSharing = true);

    // Show lightweight loading dialog for immediate user feedback
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black26,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return PopScope(
          canPop: false,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
              margin: const EdgeInsets.symmetric(horizontal: 40),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColor.primaryBlue),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Flexible(
                    child: Text(
                      'Preparing PDF...',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    try {
      Uint8List? bytes = _cachedPdfBytes;
      if (bytes == null) {
        final membersUseCase = context.read<GetCircleMembersUseCase>();
        final circleLeadersUseCase = context.read<GetCircleLeadersUseCase>();
        final regionalLeadersUseCase = context.read<GetRegionalLeadersUseCase>();
        final detailUseCase = context.read<GetCircleDetailUseCase>();

        final results = await Future.wait<dynamic>(<Future<dynamic>>[
          membersUseCase(widget.circle.id),
          circleLeadersUseCase(widget.circle.id),
          regionalLeadersUseCase(widget.circle.id),
          detailUseCase(widget.circle.id).catchError((_) => widget.circle),
        ]);

        final peers =
            (results[0] as List<CircleMemberEntity>?) ?? <CircleMemberEntity>[];
        final circleLeaders =
            (results[1] as List<CircleLeaderEntity>?) ?? <CircleLeaderEntity>[];
        final regionalLeaders =
            (results[2] as List<CircleLeaderEntity>?) ?? <CircleLeaderEntity>[];
        final detailedCircle = (results[3] as CircleEntity?) ?? widget.circle;

        final updatedCircle = CircleEntity(
          id: detailedCircle.id.isNotEmpty
              ? detailedCircle.id
              : widget.circle.id,
          name: detailedCircle.name.isNotEmpty
              ? detailedCircle.name
              : widget.circle.name,
          slug: detailedCircle.slug ?? widget.circle.slug,
          circleKey:
              detailedCircle.circleKey ?? widget.circle.circleKey,
          category: detailedCircle.category ?? widget.circle.category,
          city: detailedCircle.city ?? widget.circle.city,
          state: detailedCircle.state ?? widget.circle.state,
          country: detailedCircle.country ?? widget.circle.country,
          description: (detailedCircle.description != null &&
                  detailedCircle.description!.isNotEmpty)
              ? detailedCircle.description
              : widget.circle.description,
          membershipStatus: detailedCircle.membershipStatus,
          membersCount:
              max(detailedCircle.membersCount, widget.circle.membersCount),
          peersCount:
              max(detailedCircle.peersCount, widget.circle.peersCount),
          meetingFrequency: detailedCircle.meetingFrequency.isNotEmpty
              ? detailedCircle.meetingFrequency
              : widget.circle.meetingFrequency,
          meetingMode: detailedCircle.meetingMode.isNotEmpty
              ? detailedCircle.meetingMode
              : widget.circle.meetingMode,
          nextMeeting:
              detailedCircle.nextMeeting ?? widget.circle.nextMeeting,
          rank: detailedCircle.rank ?? widget.circle.rank,
          stage: detailedCircle.stage ?? widget.circle.stage,
          logoUrl: detailedCircle.logoUrl ?? widget.circle.logoUrl,
          coverImageUrl:
              detailedCircle.coverImageUrl ?? widget.circle.coverImageUrl,
          memberAvatars: detailedCircle.memberAvatars.isNotEmpty
              ? detailedCircle.memberAvatars
              : widget.circle.memberAvatars,
          circleLeaders: circleLeaders.isNotEmpty
              ? circleLeaders
              : detailedCircle.circleLeaders,
          regionalLeaders: regionalLeaders.isNotEmpty
              ? regionalLeaders
              : detailedCircle.regionalLeaders,
          leadership: detailedCircle.leadership,
          focusAreas: detailedCircle.focusAreas.isNotEmpty
              ? detailedCircle.focusAreas
              : widget.circle.focusAreas,
          type: detailedCircle.type ?? widget.circle.type,
          p2pMeetingsCount: max(detailedCircle.p2pMeetingsCount,
              widget.circle.p2pMeetingsCount),
          businessDealsGiven: max(detailedCircle.businessDealsGiven,
              widget.circle.businessDealsGiven),
          testimonialsGiven: max(detailedCircle.testimonialsGiven,
              widget.circle.testimonialsGiven),
          collaborationsCount: max(detailedCircle.collaborationsCount,
              widget.circle.collaborationsCount),
          getHelpCount: max(
              detailedCircle.getHelpCount, widget.circle.getHelpCount),
          referralsAsksCount: max(detailedCircle.referralsAsksCount,
              widget.circle.referralsAsksCount),
          referralsGivenCount: max(detailedCircle.referralsGivenCount,
              widget.circle.referralsGivenCount),
          badgesCount: max(
              detailedCircle.badgesCount, widget.circle.badgesCount),
          lifeImpactedCount: max(detailedCircle.lifeImpactedCount,
              widget.circle.lifeImpactedCount),
        );

        bytes = await CircleDirectoryPdfGenerator.generateDirectoryPdfBytes(
          updatedCircle,
          peers,
        );
        _cachedPdfBytes = bytes;
      }

      // Close the loading feedback dialog
      if (mounted && Navigator.of(context, rootNavigator: true).canPop()) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      await Printing.sharePdf(
        bytes: bytes,
        filename: 'Directory_${widget.circle.name.replaceAll(' ', '_')}.pdf',
      );
    } catch (e) {
      if (mounted && Navigator.of(context, rootNavigator: true).canPop()) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to share directory: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppCommonBar(
        title: 'Directory Preview',
        showBack: true,
        showSearch: false,
        showNotifications: false,
        showProfile: false,
        onBackTap: () => Navigator.of(context).pop(),
        actions: [
          IconButton(
            icon: _isSharing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColor.primaryBlue),
                    ),
                  )
                : const Icon(Icons.share_rounded, size: 20),
            tooltip: 'Share/Download PDF',
            onPressed: _isSharing ? null : _handleShare,
          ),
        ],
      ),
      body: AppGradientBackground(
        child: Container(
          color: Colors.grey.withValues(alpha: 0.2), // Darker backdrop
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColor.primaryBlue),
            SizedBox(height: 16),
            Text(
              'Generating PDF Preview...',
              style: TextStyle(
                color: AppColor.primaryBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            'Failed to load preview:\n$_errorMessage',
            style: const TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (_pdfPages == null || _pdfPages!.isEmpty) {
      return const Center(child: Text('No pages generated.'));
    }

    // Using InteractiveViewer for zoom in/out support over the whole ListView
    return InteractiveViewer(
      minScale: 0.5,
      maxScale: 4.0,
      boundaryMargin: const EdgeInsets.all(
        40,
      ), // allows panning past the edges slightly when zoomed
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        itemCount: _pdfPages!.length,
        separatorBuilder: (context, index) => const SizedBox(height: 24),
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Image.memory(
              _pdfPages![index],
              fit: BoxFit.contain,
              width: double.infinity,
            ),
          );
        },
      ),
    );
  }
}
