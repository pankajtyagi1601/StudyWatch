import "dart:convert";
import "package:shared_preferences/shared_preferences.dart";
import "package:study_timer/models/session.dart";
import "package:study_timer/models/study_goal.dart";

/// Service to handle data persistence using SharedPreferences
/// This is Flutter's equivalent to React Native's AsyncStorage
class StorageService {
  static const String _sessionKey = "study_sessions";
  static const String _goalKey = "daily_goal";

  /// Save sessions to local storage
  Future<bool> saveSessions(List<Session> sessions) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = sessions.map((s) => s.toJson()).toList();
      await prefs.setString(_sessionKey, jsonEncode(jsonList));
      return true; // Success indicator
    } catch (e) {
      print('Error saving sessions: $e');
      return false; // Failure indicator
    }
  }

  /// Load sessions from local storage
  Future<List<Session>> loadSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_sessionKey);
      if (jsonString == null || jsonString.isEmpty) return [];

      final jsonList = jsonDecode(jsonString) as List<dynamic>;
      return jsonList
          .map((json) => Session.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error loading sessions: $e');
      return [];
    }
  }

  /// Save daily goal to local storage
  Future<bool> saveGoal(StudyGoal goal) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_goalKey, jsonEncode(goal.toJson()));
      return true; // Success indicator
    } catch (e) {
      print('Error saving goal: $e');
      return false; // Failure indicator
    }
  }

  /// Load daily goal from local storage
  Future<StudyGoal?> loadGoal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_goalKey);

      if (jsonString == null || jsonString.isEmpty) return null;

      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return StudyGoal.fromJson(json);
    } catch (e) {
      print('Error loading goal: $e');
      return null;
    }
  }

  /// Clear all data (useful for testing)
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    await prefs.remove(_goalKey);
  }
}
