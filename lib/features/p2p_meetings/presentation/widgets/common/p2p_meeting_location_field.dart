import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';
import 'package:unity_app/core/widgets/location_picker_sheet.dart';

class P2pMeetingLocationField extends StatefulWidget {
  final TextEditingController controller;
  final String initialType;
  final ValueChanged<String>? onTypeChanged;
  final bool isScheduling;

  const P2pMeetingLocationField({
    super.key,
    required this.controller,
    this.initialType = 'In-Person',
    this.onTypeChanged,
    this.isScheduling = false,
  });

  @override
  State<P2pMeetingLocationField> createState() =>
      _P2pMeetingLocationFieldState();
}

class _P2pMeetingLocationFieldState extends State<P2pMeetingLocationField> {
  late String _meetingType;
  String? _selectedPlatform;

  @override
  void initState() {
    super.initState();
    _meetingType = widget.initialType;
    final text = widget.controller.text.trim();
    final lower = text.toLowerCase();
    if (lower.contains('meet') ||
        lower.contains('zoom') ||
        lower.contains('teams') ||
        lower.contains('http') ||
        lower.contains('whatsapp') ||
        lower.contains('speed') ||
        lower.contains('collaboration')) {
      _meetingType = 'Virtual';
    }

    if (_meetingType == 'Virtual') {
      if (lower.contains('speed') || lower.contains('collaboration')) {
        _selectedPlatform = 'Speed Collaboration';
      } else if (lower.contains('zoom')) {
        _selectedPlatform = 'Zoom Meeting';
      } else if (lower.contains('teams')) {
        _selectedPlatform = 'MS Teams';
      } else if (lower.contains('whatsapp')) {
        _selectedPlatform = 'WhatsApp Call';
      } else {
        _selectedPlatform = 'Google Meet';
      }
      if (!widget.isScheduling && widget.controller.text.trim().isEmpty) {
        widget.controller.text = _selectedPlatform!;
      }
    }
  }

  Future<void> _openMapPicker() async {
    final result = await LocationPickerSheet.show(
      context,
      initialAddress: widget.controller.text.trim().isNotEmpty
          ? widget.controller.text.trim()
          : null,
    );

    if (result != null && mounted) {
      setState(() {
        widget.controller.text = result.address;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── 1. Meeting Mode Switcher ──
        Text(
          'Meeting Mode',
          style: AppTypography.labelSmall.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 12.5,
            color: AppColor.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(3.5),
          decoration: BoxDecoration(
            color: AppColor.lightBackground,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColor.lightBorder, width: 0.9),
          ),
          child: Row(
            children: [
              // In-Person Tab
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    if (_meetingType != 'In-Person') {
                      setState(() {
                        _meetingType = 'In-Person';
                        _selectedPlatform = null;
                        widget.controller.clear();
                      });
                      widget.onTypeChanged?.call('In-Person');
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      gradient: _meetingType == 'In-Person'
                          ? AppColor.brandGradient
                          : null,
                      color: _meetingType == 'In-Person'
                          ? null
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 15,
                          color: _meetingType == 'In-Person'
                              ? Colors.white
                              : AppColor.lightTextSecondary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'In-Person',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _meetingType == 'In-Person'
                                ? Colors.white
                                : AppColor.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Virtual Tab
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    if (_meetingType != 'Virtual') {
                      setState(() {
                        _meetingType = 'Virtual';
                        _selectedPlatform ??= 'Google Meet';
                        if (!widget.isScheduling) {
                          widget.controller.text = _selectedPlatform!;
                        } else {
                          if (!widget.controller.text.startsWith('http')) {
                            widget.controller.clear();
                          }
                        }
                      });
                      widget.onTypeChanged?.call('Virtual');
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      gradient: _meetingType == 'Virtual'
                          ? AppColor.brandGradient
                          : null,
                      color: _meetingType == 'Virtual'
                          ? null
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.videocam_outlined,
                          size: 15,
                          color: _meetingType == 'Virtual'
                              ? Colors.white
                              : AppColor.lightTextSecondary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Virtual / Online',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _meetingType == 'Virtual'
                                ? Colors.white
                                : AppColor.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ── 2. Content for Virtual Mode ──
        if (_meetingType == 'Virtual') ...[
          Text(
            widget.isScheduling
                ? 'Virtual Platform & Meeting Link'
                : 'Virtual Platform',
            style: AppTypography.labelSmall.copyWith(
              fontWeight: FontWeight.w500,
              fontSize: 12.5,
              color: AppColor.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // _buildVirtualChip('Speed Collaboration', Icons.handshake_outlined),
                // const SizedBox(width: 8),
                _buildVirtualChip('Google Meet', Icons.video_call_outlined),
                const SizedBox(width: 8),
                _buildVirtualChip('Zoom Meeting', Icons.videocam_outlined),
                const SizedBox(width: 8),
                _buildVirtualChip('MS Teams', Icons.groups_outlined),
                const SizedBox(width: 8),
                _buildVirtualChip('WhatsApp Call', Icons.call_outlined),
              ],
            ),
          ),
          if (widget.isScheduling) ...[
            const SizedBox(height: 10),
            TextFormField(
              controller: widget.controller,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 13,
                color: AppColor.lightTextPrimary,
              ),
              decoration: InputDecoration(
                hintText: _selectedPlatform != null
                    ? 'Enter ${_selectedPlatform!} link (e.g. https://...)'
                    : 'Select platform above or paste meeting link...',
                hintStyle: AppTypography.bodySmall.copyWith(
                  fontSize: 12.5,
                  color: AppColor.lightTextTertiary,
                ),
                prefixIcon: const Icon(
                  Icons.link_rounded,
                  size: 19,
                  color: AppColor.primaryPink,
                ),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.controller.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(
                          Icons.clear,
                          size: 17,
                          color: AppColor.lightTextTertiary,
                        ),
                        onPressed: () {
                          setState(() {
                            widget.controller.clear();
                          });
                        },
                      ),
                    IconButton(
                      icon: const Icon(
                        Icons.content_paste_rounded,
                        size: 17,
                        color: AppColor.primaryPink,
                      ),
                      tooltip: 'Paste link',
                      onPressed: () async {
                        final data =
                            await Clipboard.getData('text/plain');
                        if (data?.text != null &&
                            data!.text!.trim().isNotEmpty) {
                          setState(() {
                            widget.controller.text = data.text!.trim();
                          });
                        }
                      },
                    ),
                  ],
                ),
                filled: true,
                fillColor: AppColor.lightSurface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColor.lightBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColor.lightBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: AppColor.primaryPink,
                    width: 1.2,
                  ),
                ),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  if (_selectedPlatform != null) {
                    return 'Please enter ${_selectedPlatform!} meeting link';
                  }
                  return 'Please enter meeting platform or link';
                }
                return null;
              },
            ),
          ],
        ],

        // ── 3. Content for In-Person Mode ──
        if (_meetingType == 'In-Person') ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Meeting Place / Venue',
                style: AppTypography.labelSmall.copyWith(
                  fontWeight: FontWeight.w500,
                  fontSize: 12.5,
                  color: AppColor.lightTextPrimary,
                ),
              ),
              GestureDetector(
                onTap: _openMapPicker,
                child: Row(
                  children: const [
                    Icon(
                      Icons.map_outlined,
                      size: 14,
                      color: AppColor.primaryPink,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Pick on Map',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: AppColor.primaryPink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: widget.controller,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13,
              color: AppColor.lightTextPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Type cafe/place name or pick on Map...',
              hintStyle: AppTypography.bodySmall.copyWith(
                fontSize: 12.5,
                color: AppColor.lightTextTertiary,
              ),
              prefixIcon: const Icon(
                Icons.location_on_outlined,
                size: 19,
                color: AppColor.primaryPink,
              ),
              suffixIcon: IconButton(
                icon: const Icon(
                  Icons.map_outlined,
                  size: 19,
                  color: AppColor.primaryPink,
                ),
                onPressed: _openMapPicker,
                tooltip: 'Select on Map',
              ),
              filled: true,
              fillColor: AppColor.lightSurface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColor.lightBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColor.lightBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColor.primaryPink,
                  width: 1.2,
                ),
              ),
            ),
            validator: (v) => v == null || v.trim().isEmpty
                ? 'Please enter meeting place'
                : null,
          ),
        ],
      ],
    );
  }

  Widget _buildVirtualChip(String label, IconData icon) {
    final isSelected =
        _selectedPlatform == label ||
        widget.controller.text.trim().toLowerCase() == label.toLowerCase();
    return InkWell(
      onTap: () {
        setState(() {
          _selectedPlatform = label;
          if (!widget.isScheduling) {
            widget.controller.text = label;
          } else {
            final current = widget.controller.text.trim();
            final isUrl =
                current.startsWith('http://') || current.startsWith('https://');
            if (!isUrl && current.isNotEmpty) {
              widget.controller.clear();
            }
          }
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6.5),
        decoration: BoxDecoration(
          gradient: isSelected ? AppColor.brandGradient : null,
          color: isSelected ? null : AppColor.lightSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.transparent : AppColor.lightBorder,
            width: 0.9,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColor.primaryPink.withValues(alpha: 0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? Colors.white : AppColor.primaryPink,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : AppColor.lightTextPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
