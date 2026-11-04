import 'package:flutter/material.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/core/theme/app_typography.dart';
import 'build_circle_chips_row.dart';
import 'build_circle_picker_sheet.dart';

class BuildCircleMeetingPlanSection extends StatelessWidget {
  final String format;
  final ValueChanged<String> onFormatChanged;
  final String preferredDay;
  final ValueChanged<String> onDayChanged;
  final String preferredWeek;
  final ValueChanged<String> onWeekChanged;
  final String preferredTimeSlot;
  final ValueChanged<String> onTimeSlotChanged;
  final TextEditingController localityController;
  final TextEditingController languageController;
  final int targetDays;
  final ValueChanged<int> onTargetDaysChanged;

  const BuildCircleMeetingPlanSection({
    super.key,
    required this.format,
    required this.onFormatChanged,
    required this.preferredDay,
    required this.onDayChanged,
    required this.preferredWeek,
    required this.onWeekChanged,
    required this.preferredTimeSlot,
    required this.onTimeSlotChanged,
    required this.localityController,
    required this.languageController,
    required this.targetDays,
    required this.onTargetDaysChanged,
  });

  InputDecoration _dec(String lbl, [String? hint]) => InputDecoration(
    labelText: lbl,
    hintText: hint,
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
      borderSide: const BorderSide(color: AppColor.primaryBlue, width: 1.5),
    ),
  );

  static const _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _weeks = ['1', '2', '3', '4'];
  static String _formatTimeOfDay(TimeOfDay tod) {
    final hour = tod.hourOfPeriod == 0 ? 12 : tod.hourOfPeriod;
    final minute = tod.minute.toString().padLeft(2, '0');
    final period = tod.period == DayPeriod.am ? 'AM' : 'PM';
    final hourStr = hour.toString().padLeft(2, '0');
    return '$hourStr:$minute $period';
  }

  static TimeOfDay? _parseTimeOfDay(String? s) {
    if (s == null || s.trim().isEmpty) return null;
    try {
      final trimmed = s.trim().toUpperCase();
      final isPm = trimmed.contains('PM');
      final isAm = trimmed.contains('AM');
      final clean = trimmed.replaceAll(RegExp(r'[^\d:]'), '');
      final parts = clean.split(':');
      if (parts.length >= 2) {
        int hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        if (isPm && hour < 12) hour += 12;
        if (isAm && hour == 12) hour = 0;
        return TimeOfDay(hour: hour, minute: minute);
      }
    } catch (_) {}
    return null;
  }

  static String _addMinutesToTimeOfDay(TimeOfDay start, int minutesToAdd) {
    final totalStartMinutes = start.hour * 60 + start.minute;
    final totalEndMinutes = (totalStartMinutes + minutesToAdd) % (24 * 60);
    final endHour = totalEndMinutes ~/ 60;
    final endMinute = totalEndMinutes % 60;
    return _formatTimeOfDay(TimeOfDay(hour: endHour, minute: endMinute));
  }

  static int _getDurationMinutes(TimeOfDay? start, TimeOfDay? end) {
    if (start == null || end == null) return 120;
    int startM = start.hour * 60 + start.minute;
    int endM = end.hour * 60 + end.minute;
    if (endM < startM) endM += 24 * 60;
    final diff = endM - startM;
    return diff > 0 ? diff : 120;
  }

  @override
  Widget build(BuildContext context) {
    final parts = preferredTimeSlot.split(' - ');
    final startStr = parts.isNotEmpty ? parts[0].trim() : '';
    final endStr = parts.length > 1 ? parts[1].trim() : '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  gradient: AppColor.brandGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '3. Meeting Plan',
                style: AppTypography.titleSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          BuildCircleChipsRow(
            title: 'Format',
            options: const ['hybrid', 'offline', 'online'],
            labels: const ['Hybrid', 'In-Person (Offline)', 'Online'],
            selectedValue: format,
            onChanged: onFormatChanged,
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () async {
              final d = await BuildCirclePickerSheet.show<String>(
                context,
                title: 'Select Preferred Day',
                items: _days,
                selectedItem: preferredDay.isNotEmpty ? preferredDay : null,
                itemLabel: (v) => v,
              );
              if (d != null) onDayChanged(d);
            },
            borderRadius: BorderRadius.circular(10),
            child: InputDecorator(
              decoration: _dec('Preferred Meeting Day *').copyWith(
                suffixIcon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColor.lightTextSecondary,
                ),
              ),
              child: Text(
                preferredDay.isNotEmpty ? preferredDay : 'Select Day',
                style: AppTypography.bodySmall.copyWith(
                  color: preferredDay.isNotEmpty
                      ? AppColor.lightTextPrimary
                      : AppColor.lightTextSecondary,
                ),
              ),
            ),
          ),
          if (preferredDay.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Week of Month *',
              style: AppTypography.labelMedium.copyWith(
                color: AppColor.lightTextSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: _weeks.map((wk) {
                final isSelected = preferredWeek == wk || preferredWeek.startsWith(wk);
                return ChoiceChip(
                  label: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(wk),
                  ),
                  selected: isSelected,
                  showCheckmark: false,
                  onSelected: (_) => onWeekChanged(wk),
                  selectedColor: AppColor.primaryBlue.withValues(alpha: 0.12),
                  backgroundColor: AppColor.lightSurfaceSubtle,
                  side: BorderSide(
                    color: isSelected
                        ? AppColor.primaryBlue
                        : AppColor.lightBorder,
                    width: isSelected ? 1.5 : 1,
                  ),
                  labelStyle: AppTypography.bodySmall.copyWith(
                    color: isSelected
                        ? AppColor.primaryBlue
                        : AppColor.lightTextPrimary,
                    fontWeight: isSelected
                        ? FontWeight.w700
                        : FontWeight.normal,
                    fontSize: 13,
                  ),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            'Meeting Start Time *',
            style: AppTypography.labelMedium.copyWith(
              color: AppColor.lightTextSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: () async {
              final initial = _parseTimeOfDay(startStr) ??
                  const TimeOfDay(hour: 8, minute: 0);
              final picked = await showTimePicker(
                context: context,
                initialTime: initial,
                builder: (ctx, child) => Theme(
                  data: Theme.of(ctx).copyWith(
                    colorScheme: const ColorScheme.light(
                      primary: AppColor.primaryBlue,
                      onPrimary: Colors.white,
                      onSurface: AppColor.lightTextPrimary,
                    ),
                  ),
                  child: child!,
                ),
              );
              if (picked != null) {
                final newStart = _formatTimeOfDay(picked);
                final dur = _getDurationMinutes(
                  _parseTimeOfDay(startStr),
                  _parseTimeOfDay(endStr),
                );
                final newEnd = _addMinutesToTimeOfDay(picked, dur);
                onTimeSlotChanged('$newStart - $newEnd');
              }
            },
            borderRadius: BorderRadius.circular(10),
            child: InputDecorator(
              decoration: _dec('Start Time *').copyWith(
                suffixIcon: const Icon(
                  Icons.access_time_rounded,
                  size: 20,
                  color: AppColor.primaryBlue,
                ),
              ),
              child: Text(
                startStr.isNotEmpty ? startStr : 'Select Start Time',
                style: AppTypography.bodySmall.copyWith(
                  color: startStr.isNotEmpty
                      ? AppColor.lightTextPrimary
                      : AppColor.lightTextSecondary,
                  fontWeight: startStr.isNotEmpty
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Meeting Duration *',
            style: AppTypography.labelMedium.copyWith(
              color: AppColor.lightTextSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              (label: '1 hr', minutes: 60),
              (label: '2 hrs', minutes: 120),
              (label: '3 hrs', minutes: 180),
              (label: '4 hrs', minutes: 240),
            ].map((d) {
              final currentDur = _getDurationMinutes(
                _parseTimeOfDay(startStr),
                _parseTimeOfDay(endStr),
              );
              final isSelected = currentDur == d.minutes;
              return ChoiceChip(
                label: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(d.label),
                ),
                selected: isSelected,
                showCheckmark: false,
                onSelected: (_) {
                  final startTod = _parseTimeOfDay(startStr) ??
                      const TimeOfDay(hour: 8, minute: 0);
                  final newStart = _formatTimeOfDay(startTod);
                  final newEnd = _addMinutesToTimeOfDay(startTod, d.minutes);
                  onTimeSlotChanged('$newStart - $newEnd');
                },
                selectedColor: AppColor.primaryBlue.withValues(alpha: 0.12),
                backgroundColor: AppColor.lightSurfaceSubtle,
                side: BorderSide(
                  color: isSelected
                      ? AppColor.primaryBlue
                      : AppColor.lightBorder,
                  width: isSelected ? 1.5 : 1,
                ),
                labelStyle: AppTypography.bodySmall.copyWith(
                  color: isSelected
                      ? AppColor.primaryBlue
                      : AppColor.lightTextPrimary,
                  fontWeight: isSelected
                      ? FontWeight.w700
                      : FontWeight.normal,
                  fontSize: 12.5,
                ),
              );
            }).toList(),
          ),
          if (preferredTimeSlot.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColor.primaryBlue.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColor.primaryBlue.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 16,
                    color: AppColor.primaryBlue,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Meeting Window: $preferredTimeSlot',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColor.primaryBlue,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextFormField(
            controller: localityController,
            decoration: _dec('Area / Locality *', 'e.g. SG Highway, Bandra'),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Please enter area or locality'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: languageController,
            decoration: _dec('Language *', 'e.g. English, Hindi'),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Please enter language'
                : null,
          ),
          const SizedBox(height: 14),
          Text(
            'Target Date for First Meeting *',
            style: AppTypography.labelMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColor.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [30, 60, 90].map((days) {
              final selected = targetDays == days;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(
                    '$days Days',
                    style: AppTypography.labelSmall.copyWith(
                      color: selected ? Colors.white : AppColor.primaryBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  selected: selected,
                  selectedColor: AppColor.primaryBlue,
                  backgroundColor: AppColor.lightSurface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: selected
                          ? AppColor.primaryBlue
                          : AppColor.lightBorder,
                    ),
                  ),
                  showCheckmark: false,
                  onSelected: (_) => onTargetDaysChanged(days),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
