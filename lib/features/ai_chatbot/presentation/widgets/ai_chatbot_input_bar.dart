import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import 'ai_chatbot_recording_bar.dart';

class AiChatbotInputBar extends StatefulWidget {
  final TextEditingController controller;
  final String placeholder;
  final bool isSending;
  final VoidCallback onSend;
  final ValueChanged<String>? onSendVoice;

  const AiChatbotInputBar({
    super.key,
    required this.controller,
    required this.placeholder,
    required this.isSending,
    required this.onSend,
    this.onSendVoice,
  });

  @override
  State<AiChatbotInputBar> createState() => _AiChatbotInputBarState();
}

class _AiChatbotInputBarState extends State<AiChatbotInputBar> {
  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;
  bool _hasText = false;
  int _recordSeconds = 0;
  Timer? _timer;
  String? _recordingPath;

  @override
  void initState() {
    super.initState();
    _hasText = widget.controller.text.trim().isNotEmpty;
    widget.controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final has = widget.controller.text.trim().isNotEmpty;
    if (has != _hasText && mounted) setState(() => _hasText = has);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _recorder.dispose();
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  Future<void> _startRecording() async {
    try {
      if (!await _recorder.hasPermission()) return;
      final dir = await getApplicationDocumentsDirectory();
      _recordingPath = '${dir.path}/pg_voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: _recordingPath!);
      if (!mounted) return;
      setState(() { _isRecording = true; _recordSeconds = 0; });
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _recordSeconds++);
      });
    } catch (_) {}
  }

  Future<void> _stopRecording({required bool send}) async {
    _timer?.cancel();
    String? path;
    try { path = await _recorder.stop(); } catch (_) {}
    final finalPath = path ?? _recordingPath;
    if (mounted) setState(() { _isRecording = false; _recordSeconds = 0; _recordingPath = null; });
    if (send && finalPath != null && File(finalPath).existsSync() && widget.onSendVoice != null) {
      widget.onSendVoice!(finalPath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final border = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(color: surface, border: Border(top: BorderSide(color: border))),
      child: _isRecording
          ? AiChatbotRecordingBar(
              recordSeconds: _recordSeconds,
              onCancel: () => _stopRecording(send: false),
              onSend: () => _stopRecording(send: true),
            )
          : Row(
              children: [
                Expanded(
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColor.darkBackground : AppColor.lightSurfaceSubtle,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: border),
                    ),
                    child: TextField(
                      controller: widget.controller,
                      enabled: !widget.isSending,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => widget.onSend(),
                      maxLines: 3,
                      minLines: 1,
                      style: AppTypography.bodyLarge.copyWith(color: isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary),
                      decoration: InputDecoration(
                        hintText: widget.placeholder,
                        hintStyle: AppTypography.bodyLarge.copyWith(color: isDark ? AppColor.darkTextDisabled : AppColor.lightTextDisabled),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: widget.isSending ? null : (_hasText ? widget.onSend : _startRecording),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: widget.isSending ? AppColor.primaryBlue.withValues(alpha: 0.5) : AppColor.primaryBlue,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Center(
                      child: Icon(_hasText ? Icons.send_outlined : Icons.mic_none_outlined, size: 20, color: AppColor.white),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
