/// Represents daily study goal settings
class StudyGoal {
  final int dailyGoalMinutes; //Target study time in minutes
  final String createdAt; // When the goal was set
  final bool isCustom; //Whether this is a custom goal

  // Constructor for StudyGoal
  StudyGoal({
    required this.dailyGoalMinutes,
    required this.createdAt,
    this.isCustom = false,
  });

  // Convert StudyGoal to JSON
  Map<String, dynamic> toJson() {
    return {
      'dailyGoalMinutes': dailyGoalMinutes,
      'createdAt': createdAt,
      'isCustom': isCustom,
    };
  }

  // Creating StudyGoal from JSON
  factory StudyGoal.fromJson(Map<String, dynamic> json) {
    return StudyGoal(
      dailyGoalMinutes: json['dailyGoalMinutes'] as int,
      createdAt: json['createdAt'] as String,
      isCustom: json['isCustom'] as bool? ?? false,
    );
  }
}
