/// Represents a single lap/break during a study session
class Lap {
  final String id;
  final int lapNumber;
  final int lapTime; // Time for this lap in milliseconds
  final int totalTime; // Total time elapsed in milliseconds

  // Lap Constructor
  Lap({
    required this.id,
    required this.lapNumber,
    required this.lapTime,
    required this.totalTime,
  });

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lapNumber': lapNumber,
      'lapTime': lapTime,
      'totalTime': totalTime,
    };
  }

  // Create Lap from JSON
  factory Lap.fromJson(Map<String, dynamic> json) {
    return Lap(
      id: json['id'],
      lapNumber: json['lapNumber'],
      lapTime: json['lapTime'],
      totalTime: json['totalTime'],
    );
  }
}


