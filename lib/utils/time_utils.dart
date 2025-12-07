import 'package:intl/intl.dart';
import 'package:study_timer/models/session.dart';
// import "../models/models.dart";

String formatTime(int milliseconds) {
  final totalSeconds = milliseconds ~/ 1000;
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;

  return '${hours.toString().padLeft(2, '0')}:'
      '${minutes.toString().padLeft(2, '0')}:'
      '${seconds.toString().padLeft(2, '0')}';
}

class TimeComponents {
  final String hours;
  final String minutes;
  final String seconds;
  final String centiseconds;
  final String deciseconds;

  TimeComponents({
    required this.hours,
    required this.minutes,
    required this.seconds,
    required this.centiseconds,
    required this.deciseconds,
  });
}

TimeComponents getTimeComponents(int milliseconds) {
  final totalSeconds = milliseconds ~/ 1000;

  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;
  final centiseconds = (milliseconds % 1000) ~/ 10;
  final deciseconds = (milliseconds % 1000) ~/ 100;

  return TimeComponents(
    hours: hours.toString().padLeft(2, '0'),
    minutes: minutes.toString().padLeft(2, '0'),
    seconds: seconds.toString().padLeft(2, '0'),
    centiseconds: centiseconds.toString().padLeft(2, '0'),
    deciseconds: deciseconds.toString().padLeft(1, '0'),
  );
}

int getTodayStudyTime(List<Session> sessions) {
  final today = DateTime.now();
  final todayStart = DateTime(today.year, today.month, today.day);
  final todayEnd = todayStart.add(const Duration(days: 1));

  return sessions
      .where((session) {
        final sessionDate = DateTime.tryParse(session.start) ?? DateTime.now();
        return sessionDate.isAfter(todayStart) &&
            sessionDate.isBefore(todayEnd);
      })
      .fold(0, (total, session) => total + session.duration);
}

int msToMinutes(int milliseconds) {
  return milliseconds ~/ 60000;
}

/// Format minutes into human-readable format (e.g., "2h 30m")
String formatMinutes(int totalMinutes) {
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;

  if (hours == 0) {
    return '${minutes}m';
  } else if (minutes == 0) {
    return '${hours}h';
  } else {
    return '${hours}h ${minutes}m';
  }
}

Map<String, List<Session>> groupSessionByDate(List<Session> sessions) {
  final today = DateTime.now();
  final todayStart = DateTime(today.year, today.month, today.day);
  final yesterdayStart = todayStart.subtract(const Duration(days: 1));

  final grouped = <String, List<Session>>{};

  for (final session in sessions) {
    final sessionDate = DateTime.tryParse(session.start) ?? DateTime.now();
    final sessionStart = DateTime(
      sessionDate.year,
      sessionDate.month,
      sessionDate.day,
    );

    String category;
    if (sessionStart == todayStart) {
      category = 'Today';
    } else if (sessionStart == yesterdayStart) {
      category = 'Yesterday';
    } else {
      category = DateFormat('MMM dd, yyyy').format(sessionDate);
    }

    grouped.putIfAbsent(category, () => []);
    grouped[category]!.add(session);
  }

  return grouped;
}
