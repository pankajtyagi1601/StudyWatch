import "./lap.dart";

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
    return Session(
      id: json['id'] as String,
      start: json['start'] as String,
      end: json['end'] as String,
      duration: json['duration'] as int,
      laps: (json['laps'] as List<dynamic>)
          .map((lap) => Lap.fromJson(lap as Map<String, dynamic>))
          .toList(),
      notes: json['notes'] as String,
      label: json['label'] as String,
    );
  }
}
