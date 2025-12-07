import "./lap.dart";
import 'package:study_timer/constants/app_constants.dart';

/// Represent Study Session
class Session {
  final String id;
  final String start; //ISO date String
  final String end; //ISO date String
  final int duration; //Total duration in milliseconds
  final List<Lap> laps;
  final String? notes; //Optional notes
  final String? label; //Optional label/category

  // Session Constructor
  Session({
    required this.id,
    required this.start,
    required this.end,
    required this.duration,
    required this.laps,
    this.notes,
    this.label,
  });

  //Convert Session to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'start': start,
      'end': end,
      'duration': duration,
      'laps': laps.map((lap) => lap.toJson()).toList(),
      'notes': notes,
      'label': label,
    };
  }

  // Creating Session from JSON
  factory Session.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    final startStr = json['start'] as String;
    final endStr = json['end'] as String;
    final storedDuration = json['duration'] as int;

    // Validate: Parse timestamps safely
    final startTime = DateTime.tryParse(startStr);
    final endTime = DateTime.tryParse(endStr);

    // Validate: Check if duration matches timestamps
    if (startTime != null && endTime != null) {
      final calculatedDuration = endTime.difference(startTime).inMilliseconds;
      final difference = (calculatedDuration - storedDuration).abs();

      // Allow 1 second tolerance (1000ms) for timer precision
      if (difference > AppConstants.durationToleranceMs) {
        print(' Warning: Duration mismatch in session $id');
        print('   Stored: ${storedDuration}ms (${storedDuration ~/ 1000}s)');
        print(
          '   Calculated: ${calculatedDuration}ms (${calculatedDuration ~/ 1000}s)',
        );
        print('   Difference: ${difference}ms');
      }
    } else {
      print('Warning: Invalid timestamps in session $id');
    }

    return Session(
      id: id,
      start: startStr,
      end: endStr,
      duration:
          storedDuration, // Use stored duration (it's what timer recorded)
      laps: (json['laps'] as List<dynamic>)
          .map((lap) => Lap.fromJson(lap as Map<String, dynamic>))
          .toList(),
      notes: json['notes'] as String?,
      label: json['label'] as String?,
    );
  }
}
