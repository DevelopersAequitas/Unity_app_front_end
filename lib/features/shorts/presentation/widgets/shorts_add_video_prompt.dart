import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/router/app_router.dart';

class ShortsAddVideoPrompt extends StatelessWidget {
  final bool hasMyVideo;
  final VoidCallback onDismiss;

  const ShortsAddVideoPrompt({
    super.key,
    this.hasMyVideo = false,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final title = hasMyVideo
        ? 'Update your shorts from here'
        : 'Upload your shorts from here';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Small bubble arrow pointing up towards the plus button
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: CustomPaint(
            size: const Size(12, 6),
            painter: _BubbleTrianglePainter(
              color: const Color(0xFF1E222D).withValues(alpha: 0.96),
            ),
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, AppRoutes.editMediaPortfolio),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFF1E222D).withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white24, width: 0.8),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    gradient: AppColor.brandGradient,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    hasMyVideo ? Icons.edit_rounded : Icons.videocam_rounded,
                    color: Colors.white,
                    size: 13,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onDismiss,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    child: const Icon(
                      Icons.close_rounded,
                      color: Colors.white70,
                      size: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BubbleTrianglePainter extends CustomPainter {
  final Color color;

  const _BubbleTrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
