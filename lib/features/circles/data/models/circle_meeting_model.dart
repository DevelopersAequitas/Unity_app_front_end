import '../../../../core/utils/app_date_formatter.dart';
import '../../domain/entities/circle_meeting_entity.dart';

class CircleMeetingModel extends CircleMeetingEntity {
  const CircleMeetingModel({
    super.date,
    super.time,
    super.formattedDateTime,
    super.mode = 'Offline',
    super.location,
    super.venue,
    super.frequency,
    super.meetingDay,
  });

  factory CircleMeetingModel.fromJson(Map<String, dynamic> json) {
    final rawDate =
        json['date']?.toString() ?? json['meeting_date']?.toString();
    final rawTime = json['time']?.toString() ??
        json['meeting_time']?.toString() ??
        json['default_meet_time']?.toString();
    final rawFormatted = json['formatted_date_time']?.toString() ??
        json['next_meeting_text']?.toString() ??
        json['formatted_date']?.toString();
    final freq = json['frequency']?.toString() ??
        json['meeting_frequency']?.toString();
    final day = json['meeting_day']?.toString() ??
        json['day_of_week']?.toString() ??
        json['day_time']?.toString();
    final week = json['week_of_month'] ??
        json['occurrence'] ??
        json['week_number'];

    final formatted = AppDateFormatter.formatCircleMeetingSchedule(
      rawDate: rawDate,
      rawTime: rawTime,
      frequency: freq,
      dayOfWeek: day,
      weekOfMonth: week,
      rawFormattedText: rawFormatted,
    );

    return CircleMeetingModel(
      date: rawDate,
      time: rawTime,
      formattedDateTime: formatted,
      mode: json['mode']?.toString() ??
          json['meeting_mode']?.toString() ??
          'Offline',
      location: json['location']?.toString() ??
          json['city']?.toString() ??
          json['venue_city']?.toString(),
      venue: json['venue']?.toString() ??
          json['address']?.toString() ??
          json['meeting_link']?.toString(),
      frequency: freq,
      meetingDay: day,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'time': time,
      'formatted_date_time': formattedDateTime,
      'mode': mode,
      'location': location,
      'venue': venue,
      'frequency': frequency,
      'meeting_day': meetingDay,
    };
  }
}
