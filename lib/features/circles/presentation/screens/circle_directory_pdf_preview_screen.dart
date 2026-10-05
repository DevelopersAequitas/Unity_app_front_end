import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/app_common_bar.dart';
import '../../../../core/widgets/app_gradient_background.dart';
import '../../domain/entities/circle_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_circle_members_usecase.dart';
import '../../domain/usecases/get_circle_leaders_usecase.dart';
import '../../domain/usecases/get_regional_leaders_usecase.dart';
import '../../domain/entities/circle_member_entity.dart';
import '../../domain/entities/circle_leader_entity.dart';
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
  String? _errorMessage;
  bool _isLoading = true;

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

      final results = await Future.wait([
        membersUseCase(widget.circle.id),
        circleLeadersUseCase(widget.circle.id),
        regionalLeadersUseCase(widget.circle.id),
      ]);

      final peers = results[0] as List<CircleMemberEntity>;
      final circleLeaders = results[1] as List<CircleLeaderEntity>;
      final regionalLeaders = results[2] as List<CircleLeaderEntity>;

      final updatedCircle = CircleEntity(
        id: widget.circle.id,
        name: widget.circle.name,
        slug: widget.circle.slug,
        circleKey: widget.circle.circleKey,
        category: widget.circle.category,
        city: widget.circle.city,
        state: widget.circle.state,
        country: widget.circle.country,
        description: widget.circle.description,
        membershipStatus: widget.circle.membershipStatus,
        membersCount: widget.circle.membersCount,
        peersCount: widget.circle.peersCount,
        meetingFrequency: widget.circle.meetingFrequency,
        meetingMode: widget.circle.meetingMode,
        nextMeeting: widget.circle.nextMeeting,
        rank: widget.circle.rank,
        stage: widget.circle.stage,
        logoUrl: widget.circle.logoUrl,
        coverImageUrl: widget.circle.coverImageUrl,
        memberAvatars: widget.circle.memberAvatars,
        circleLeaders: circleLeaders,
        regionalLeaders: regionalLeaders,
        leadership: widget.circle.leadership,
        focusAreas: widget.circle.focusAreas,
        type: widget.circle.type,
      );

      final bytes = await CircleDirectoryPdfGenerator.generateDirectoryPdfBytes(
        updatedCircle,
        peers,
      );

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
            icon: const Icon(Icons.share_rounded, size: 20),
            tooltip: 'Share/Download PDF',
            onPressed: () async {
              try {
                final membersUseCase = context.read<GetCircleMembersUseCase>();
                final circleLeadersUseCase = context
                    .read<GetCircleLeadersUseCase>();
                final regionalLeadersUseCase = context
                    .read<GetRegionalLeadersUseCase>();

                final results = await Future.wait([
                  membersUseCase(widget.circle.id),
                  circleLeadersUseCase(widget.circle.id),
                  regionalLeadersUseCase(widget.circle.id),
                ]);

                final peers = results[0] as List<CircleMemberEntity>;
                final circleLeaders = results[1] as List<CircleLeaderEntity>;
                final regionalLeaders = results[2] as List<CircleLeaderEntity>;

                final updatedCircle = CircleEntity(
                  id: widget.circle.id,
                  name: widget.circle.name,
                  slug: widget.circle.slug,
                  circleKey: widget.circle.circleKey,
                  category: widget.circle.category,
                  city: widget.circle.city,
                  state: widget.circle.state,
                  country: widget.circle.country,
                  description: widget.circle.description,
                  membershipStatus: widget.circle.membershipStatus,
                  membersCount: widget.circle.membersCount,
                  peersCount: widget.circle.peersCount,
                  meetingFrequency: widget.circle.meetingFrequency,
                  meetingMode: widget.circle.meetingMode,
                  nextMeeting: widget.circle.nextMeeting,
                  rank: widget.circle.rank,
                  stage: widget.circle.stage,
                  logoUrl: widget.circle.logoUrl,
                  coverImageUrl: widget.circle.coverImageUrl,
                  memberAvatars: widget.circle.memberAvatars,
                  circleLeaders: circleLeaders,
                  regionalLeaders: regionalLeaders,
                  leadership: widget.circle.leadership,
                  focusAreas: widget.circle.focusAreas,
                  type: widget.circle.type,
                );

                final bytes =
                    await CircleDirectoryPdfGenerator.generateDirectoryPdfBytes(
                      updatedCircle,
                      peers,
                    );
                await Printing.sharePdf(
                  bytes: bytes,
                  filename:
                      'Directory_${widget.circle.name.replaceAll(' ', '_')}.pdf',
                );
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to share directory: $e')),
                  );
                }
              }
            },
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
