import 'dart:async';

import 'package:flutter/material.dart';
import 'package:study_timer/constants/app_constants.dart';
import 'package:study_timer/models/session.dart';
import 'package:study_timer/models/study_goal.dart';
import 'package:study_timer/services/storage_service.dart';
import 'package:study_timer/utils/time_utils.dart';

// lib/screens/history_screen.dart
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final StorageService _storage = StorageService();
  List<Session> _sessions = [];
  StudyGoal? _dailyGoal;
  // Timer? _refreshTimer;

  final List<int> _goalOptions = [30, 60, 90, 120, 180, 240];
  int _selectedGoal = 60;
  bool _isCustomGoal = false;
  final TextEditingController _customGoalController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
    // _refreshTimer = Timer.periodic(const Duration(seconds: 1), (_) {
    //   _loadData();
    // });
  }

  @override
  void dispose() {
    // _refreshTimer?.cancel();
    _customGoalController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final sessions = await _storage.loadSession();
    final goal = await _storage.loadGoal();

    if (mounted) {
      setState(() {
        _sessions = sessions;
        _dailyGoal = goal;
      });
    }
  }

  int _getTodayStudyTime() {
    return getTodayStudyTime(_sessions);
  }

  double _getProgressPercentage() {
    if (_dailyGoal == null) return 0;
    final todayMinutes = msToMinutes(_getTodayStudyTime());
    final percentage = (todayMinutes / _dailyGoal!.dailyGoalMinutes) * 100;
    return percentage.clamp(0.0, 100.0);
  }

  void _showGoalDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppConstants.backgroundDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Set Daily Goal',
            style: TextStyle(color: Colors.white, fontSize: 24),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _isCustomGoal
                      ? 'Enter your custom goal in minutes'
                      : 'How long do you want to study each day?',
                  style: const TextStyle(
                    color: Color(0xFF888888),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 24),
                if (!_isCustomGoal) ...[
                  ..._goalOptions.map(
                    (minutes) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () {
                          setDialogState(() => _selectedGoal = minutes);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 20,
                          ),
                          decoration: BoxDecoration(
                            color: _selectedGoal == minutes
                                ? const Color(
                                    0xFF0a7e3e,
                                  ).withValues(alpha: 0.13)
                                : const Color(0xFF2a2a2a),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selectedGoal == minutes
                                  ? AppConstants.primaryGreen
                                  : const Color(0xFF2a2a2a),
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              formatMinutes(minutes),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () {
                        setDialogState(() => _isCustomGoal = true);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 20,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2a2a2a),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text(
                            'Custom',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  const Text(
                    'Enter minutes:',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _customGoalController,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'e.g., 45, 150, 200',
                      hintStyle: const TextStyle(color: Color(0xFF666666)),
                      filled: true,
                      fillColor: const Color(0xFF2a2a2a),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF333333)),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                //
                if (_isCustomGoal) {
                  // Just go back to options
                  setDialogState(() {
                    _isCustomGoal = false;
                    _customGoalController.clear();
                  });
                } else {
                  Navigator.pop(dialogContext);
                }
              },
              child: Text(_isCustomGoal ? 'Back' : 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                int goalMinutes = _selectedGoal;

                if (_isCustomGoal) {
                  final custom = int.tryParse(_customGoalController.text);
                  if (custom == null ||
                      custom < AppConstants.minDailyGoalMinutes ||
                      custom > AppConstants.maxDailyGoalMinutes) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please enter a valid number (${AppConstants.minDailyGoalMinutes}-${AppConstants.maxDailyGoalMinutes} minutes)',
                          ),
                          backgroundColor: Color(0xFF8b1a1a),
                        ),
                      );
                    }
                    return;
                  }
                  goalMinutes = custom;
                }

                final newGoal = StudyGoal(
                  dailyGoalMinutes: goalMinutes,
                  createdAt: DateTime.now().toIso8601String(),
                  isCustom: _isCustomGoal,
                );

                final success = await _storage.saveGoal(newGoal);

                if (success) {
                  setState(() {
                    _dailyGoal = newGoal;
                    _isCustomGoal = false;
                    _customGoalController.clear();
                  });

                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                } else {
                  // Show error if save failed
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Failed to save goal. Please try again.'),
                        backgroundColor: Color(0xFF8b1a1a),
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryGreen,
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteSession(String sessionId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppConstants.backgroundDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Session',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to delete this study session?',
          style: TextStyle(color: Color(0xFF888888)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final updated = _sessions
                  .where((s) => s.id != sessionId)
                  .toList();

              final success = await _storage.saveSessions(updated);

              if (success) {
                setState(() => _sessions = updated);
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              } else {
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Failed to delete session. Please try again.',
                      ),
                      backgroundColor: Color(0xFF8b1a1a),
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8b1a1a),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _clearAllHistory() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppConstants.backgroundDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Clear All History',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to delete ALL study sessions? This cannot be undone!',
          style: TextStyle(color: Color(0xFF888888)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await _storage.saveSessions([]);

              if (success) {
                setState(() => _sessions = []);
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              } else {
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Failed to clear history. Please try again.',
                      ),
                      backgroundColor: Color(0xFF8b1a1a),
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8b1a1a),
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = _getProgressPercentage();
    final groupedSessions = groupSessionByDate(_sessions);
    final categories = groupedSessions.keys.toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Goal Section
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _dailyGoal != null
                            ? 'Daily Goal: ${formatMinutes(_dailyGoal!.dailyGoalMinutes)}'
                            : 'No goal set',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                      OutlinedButton(
                        onPressed: _showGoalDialog,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF333333)),
                        ),
                        child: Text(
                          _dailyGoal != null ? 'Change' : 'Set Goal',
                          style: const TextStyle(color: Color(0xFF0a7e3e)),
                        ),
                      ),
                    ],
                  ),
                  if (_dailyGoal != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppConstants.backgroundDark,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: progress / 100,
                        child: Container(
                          decoration: BoxDecoration(
                            color: progress >= 100
                                ? const Color(0xFFFFD700)
                                : AppConstants.primaryGreen,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${formatMinutes(msToMinutes(_getTodayStudyTime()))} / ${formatMinutes(_dailyGoal!.dailyGoalMinutes)}',
                          style: const TextStyle(
                            color: Color(0xFF888888),
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '${progress.toStringAsFixed(0)}%',
                          style: TextStyle(
                            color: progress >= 100
                                ? const Color(0xFFFFD700)
                                : AppConstants.primaryGreen,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // History List
            Expanded(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Study History',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_sessions.isNotEmpty)
                          OutlinedButton(
                            onPressed: _clearAllHistory,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFF8b1a1a)),
                            ),
                            child: const Text(
                              'Clear All',
                              style: TextStyle(color: Color(0xFF8b1a1a)),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _sessions.isEmpty
                        ? const Center(
                            child: Text(
                              'No study sessions yet. Start studying!',
                              style: TextStyle(
                                color: Color(0xFF666666),
                                fontSize: 16,
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: categories.length,
                            itemBuilder: (context, index) {
                              final category = categories[index];
                              final sessions = groupedSessions[category]!;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 8,
                                      bottom: 12,
                                    ),
                                    child: Text(
                                      category,
                                      style: const TextStyle(
                                        color: Color(0xFF888888),
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  ...sessions.map((session) {
                                    final sessionDate =
                                        DateTime.tryParse(session.start) ??
                                        DateTime.now();
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: AppConstants.backgroundDark,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: Colors.white.withValues(
                                            alpha: 0.44,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                if (session.label != null &&
                                                    session.label!.isNotEmpty)
                                                  Text(
                                                    session.label!,
                                                    style: const TextStyle(
                                                      color: Color(0xFF0a7e3e),
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  '${sessionDate.hour.toString().padLeft(2, '0')}:${sessionDate.minute.toString().padLeft(2, '0')}',
                                                  style: const TextStyle(
                                                    color: Color(0xFF888888),
                                                    fontSize: 13,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  formatTime(session.duration),
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                if (session
                                                    .laps
                                                    .isNotEmpty) ...[
                                                  const SizedBox(height: 8),
                                                  Text(
                                                    '${session.laps.length} breaks taken',
                                                    style: const TextStyle(
                                                      color: Color(0xFF666666),
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                                if (session.notes != null &&
                                                    session
                                                        .notes!
                                                        .isNotEmpty) ...[
                                                  const SizedBox(height: 8),
                                                  Text(
                                                    session.notes!,
                                                    style: const TextStyle(
                                                      color: Color(0xFFCCCCCC),
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              color: Color(0xFF8b1a1a),
                                            ),
                                            onPressed: () =>
                                                _deleteSession(session.id),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
