import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../../core/theme/app_typography.dart';

class SpeedNetworkingMeetingNotesSheet extends StatefulWidget {
  final String peerName;
  final String initialNotes;
  const SpeedNetworkingMeetingNotesSheet({
    super.key,
    required this.peerName,
    required this.initialNotes,
  });

  static Future<String?> show(
    BuildContext context, {
    required String peerName,
    String initialNotes = '',
  }) => showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColor.transparent,
    builder: (_) => SpeedNetworkingMeetingNotesSheet(
      peerName: peerName,
      initialNotes: initialNotes,
    ),
  );

  @override
  State<SpeedNetworkingMeetingNotesSheet> createState() =>
      _SpeedNetworkingMeetingNotesSheetState();
}

class _SpeedNetworkingMeetingNotesSheetState
    extends State<SpeedNetworkingMeetingNotesSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialNotes,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColor.darkSurface : AppColor.white;
    final textPrimary = isDark
        ? AppColor.darkTextPrimary
        : AppColor.lightTextPrimary;
    final textSecondary = isDark
        ? AppColor.darkTextSecondary
        : AppColor.lightTextSecondary;
    const noteBg = Color(0xFFFFF7D3);
    const noteBorder = Color(0xFFEDE0A6);
    const noteFocusBorder = Color(0xFFD9C676);
    const noteText = Color(0xFF3A2D0B);
    final noteHint = const Color(0xFF6B5416).withValues(alpha: 0.65);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Material(
            color: surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Meeting Notes • ${widget.peerName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleMedium.copyWith(
                              fontWeight: FontWeight.w500,
                              color: textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: Icon(
                            Icons.close_outlined,
                            size: 20,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _controller,
                      maxLines: 4,
                      minLines: 3,
                      style: AppTypography.bodyLarge.copyWith(
                        fontWeight: FontWeight.w400,
                        color: noteText,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: noteBg,
                        hintText:
                            'Write discussion points or follow-up items...',
                        hintStyle: AppTypography.bodyLarge.copyWith(
                          color: noteHint,
                        ),
                        border: _border(noteBorder),
                        enabledBorder: _border(noteBorder),
                        focusedBorder: _border(noteFocusBorder, 1.5),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            Navigator.of(context).pop(_controller.text.trim()),
                        icon: const Icon(Icons.check_outlined, size: 20),
                        label: const Text('Save Notes'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.primaryBlue,
                          foregroundColor: AppColor.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
