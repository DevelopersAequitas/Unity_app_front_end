import 'package:flutter/material.dart';
import '../../../../../core/theme/app_color.dart';
import '../../../../../core/theme/app_typography.dart';

class PeerProfileNotesCard extends StatelessWidget {
  static const Color noteBg = Color(0xFFFFF7D3);
  static const Color noteBorder = Color(0xFFEDE0A6);
  static const Color noteFocusBorder = Color(0xFFD9C676);
  static const Color noteIconColor = Color(0xFF6B5416);
  static const Color noteTextColor = Color(0xFF3A2D0B);

  final String peerName;
  final String note;
  final bool isSaving;
  final ValueChanged<String> onSaveNote;

  const PeerProfileNotesCard({
    super.key,
    required this.peerName,
    required this.note,
    this.isSaving = false,
    required this.onSaveNote,
  });

  Future<void> _openEditor(BuildContext context) async {
    final result = await PeerProfileNoteEditorSheet.show(
      context,
      peerName: peerName,
      initialNote: note,
    );
    if (result != null && result.trim() != note.trim()) {
      onSaveNote(result.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final trimmedNote = note.trim();
    final hasNote = trimmedNote.isNotEmpty;
    final hintColor = noteIconColor.withValues(alpha: 0.7);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: noteBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: noteBorder),
      ),
      child: Material(
        color: AppColor.transparent,
        child: InkWell(
          onTap: isSaving ? null : () => _openEditor(context),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.sticky_note_2_outlined,
                      size: 16,
                      color: noteIconColor,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Private Note',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: noteTextColor,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Only visible to you',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w400,
                          color: hintColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (isSaving)
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.8,
                          color: noteIconColor,
                        ),
                      )
                    else
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            hasNote ? Icons.edit_outlined : Icons.add_rounded,
                            size: 14,
                            color: noteIconColor,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            hasNote ? 'Edit' : 'Add Note',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: noteIconColor,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  hasNote
                      ? trimmedNote
                      : 'Add a private note about $peerName...',
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.38,
                    fontWeight: FontWeight.w400,
                    color: hasNote ? noteTextColor : hintColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PeerProfileNoteEditorSheet extends StatefulWidget {
  final String peerName;
  final String initialNote;

  const PeerProfileNoteEditorSheet({
    super.key,
    required this.peerName,
    required this.initialNote,
  });

  static Future<String?> show(
    BuildContext context, {
    required String peerName,
    String initialNote = '',
  }) =>
      showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColor.transparent,
        builder: (_) => PeerProfileNoteEditorSheet(
          peerName: peerName,
          initialNote: initialNote,
        ),
      );

  @override
  State<PeerProfileNoteEditorSheet> createState() =>
      _PeerProfileNoteEditorSheetState();
}

class _PeerProfileNoteEditorSheetState
    extends State<PeerProfileNoteEditorSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialNote,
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
    final noteHint = PeerProfileNotesCard.noteIconColor.withValues(alpha: 0.65);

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
                            'Private Note • ${widget.peerName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleMedium.copyWith(
                              fontWeight: FontWeight.w500,
                              color: textPrimary,
                            ),
                          ),
                        ),
                        if (widget.initialNote.trim().isNotEmpty)
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(''),
                            child: const Text(
                              'Clear',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColor.error,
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
                      maxLines: 5,
                      minLines: 3,
                      autofocus: true,
                      style: AppTypography.bodyLarge.copyWith(
                        fontWeight: FontWeight.w400,
                        color: PeerProfileNotesCard.noteTextColor,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: PeerProfileNotesCard.noteBg,
                        hintText:
                            'Write private context, follow-ups, or reminders...',
                        hintStyle: AppTypography.bodyLarge.copyWith(
                          color: noteHint,
                        ),
                        border: _border(PeerProfileNotesCard.noteBorder),
                        enabledBorder: _border(PeerProfileNotesCard.noteBorder),
                        focusedBorder: _border(
                          PeerProfileNotesCard.noteFocusBorder,
                          1.5,
                        ),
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
                        label: const Text(
                          'Save Note',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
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
