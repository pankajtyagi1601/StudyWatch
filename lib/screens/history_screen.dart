import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:study_timer/constants/app_constants.dart';
import 'package:study_timer/models/session.dart';
import 'package:study_timer/models/study_goal.dart';
import 'package:study_timer/services/storage_service.dart';
import 'package:study_timer/utils/time_utils.dart';

// lib/screens/history_screen.dart
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => HistoryScreenState();
}

class HistoryScreenState extends State<HistoryScreen> {
  final StorageService _storage = StorageService();
  List<Session> _sessions = [];
  StudyGoal? _dailyGoal;
  bool _isLoading = true;

  final List<int> _goalOptions = [30, 60, 90, 120, 180, 240];
  int _selectedGoal = 60;
  bool _isCustomGoal = false;
  final TextEditingController _customGoalController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    // _refreshTimer?.cancel();
    _customGoalController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    if (!mounted) return; // Check if widget is still mounted

    setState(() => _isLoading = true);
    final sessions = await _storage.loadSession();
    final goal = await _storage.loadGoal();

    if (mounted) {
      setState(() {
        _sessions = sessions;
        _dailyGoal = goal;
        _isLoading = false;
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
                    color: AppConstants.textGray,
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
                                ? AppConstants.primaryGreen.withValues(
                                    alpha: 0.13,
                                  )
                                : AppConstants.backgroundMedium,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selectedGoal == minutes
                                  ? AppConstants.primaryGreen
                                  : AppConstants.backgroundMedium,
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
                          color: AppConstants.backgroundMedium,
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
                      hintStyle: const TextStyle(
                        color: AppConstants.textGrayLight,
                      ),
                      filled: true,
                      fillColor: AppConstants.backgroundMedium,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppConstants.borderDark,
                        ),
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
                          backgroundColor: AppConstants.darkRed,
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
                        backgroundColor: AppConstants.darkRed,
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryGreen,
              ),
              child: const Text(
                'Save',
                style: TextStyle(color: AppConstants.textWhite),
              ),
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
          style: TextStyle(color: AppConstants.textGray),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: TextButton.styleFrom(foregroundColor: AppConstants.darkRed),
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
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Failed to delete session. Please try again.',
                      ),
                      backgroundColor: AppConstants.darkRed,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.darkRed,
            ),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppConstants.textWhite),
            ),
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
          style: TextStyle(color: AppConstants.textGray),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppConstants.darkRed),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await _storage.saveSessions([]);

              if (success) {
                setState(() => _sessions = []);
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              } else {
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Failed to clear history. Please try again.',
                      ),
                      backgroundColor: AppConstants.darkRed,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.darkRed,
            ),
            child: const Text(
              'Clear All',
              style: TextStyle(color: AppConstants.textWhite),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    /// Show loading indicator
    if (_isLoading) {
      return Scaffold(
        body: SafeArea(
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: AppConstants.primaryGreen),
                SizedBox(height: 16),
                Text(
                  'Loading your history...',
                  style: TextStyle(color: AppConstants.textGray, fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final progress = _getProgressPercentage();
    final groupedSessions = groupSessionByDate(_sessions);
    final categories = groupedSessions.keys.toList();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: loadData,
          color: AppConstants.primaryGreen,
          child: Column(
            children: [
              // Goal Section
              Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: _dailyGoal != null
                                    ? 'Daily Goal: '
                                    : 'No goal set',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                ),
                              ),
                              if (_dailyGoal != null)
                                TextSpan(
                                  text: formatMinutes(
                                    _dailyGoal!.dailyGoalMinutes,
                                  ),
                                  style: GoogleFonts.orbitron(
                                    color: Colors.white,
                                    fontSize: 15,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: _showGoalDialog,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppConstants.borderDark,
                            ),
                          ),
                          child: Text(
                            _dailyGoal != null ? 'Change' : 'Set Goal',
                            style: const TextStyle(
                              color: AppConstants.primaryGreen,
                            ),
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
                        width: double.infinity,
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: progress / 100,
                          child: Container(
                            decoration: BoxDecoration(
                              color: progress >= 100
                                  ? AppConstants.gold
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
                            style: GoogleFonts.orbitron(
                              color: AppConstants.textGray,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            '${progress.toStringAsFixed(0)}%',
                            style: GoogleFonts.orbitron(
                              color: progress >= 100
                                  ? AppConstants.gold
                                  : AppConstants.primaryGreen,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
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
                                side: const BorderSide(
                                  color: AppConstants.darkRed,
                                ),
                              ),
                              child: const Text(
                                'Clear All',
                                style: TextStyle(color: AppConstants.darkRed),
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
                                  color: AppConstants.textGrayLight,
                                  fontSize: 16,
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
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
                                          color: AppConstants.textGray,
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
                                        margin: const EdgeInsets.only(
                                          bottom: 12,
                                        ),
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: AppConstants.backgroundDark,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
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
                                                        color: AppConstants
                                                            .primaryGreen,
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    '${sessionDate.hour.toString().padLeft(2, '0')}:${sessionDate.minute.toString().padLeft(2, '0')}',
                                                    style: GoogleFonts.orbitron(
                                                      color:
                                                          AppConstants.textGray,
                                                      fontSize: 13,
                                                      height: 1.2,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    formatTime(
                                                      session.duration,
                                                    ),
                                                    style: GoogleFonts.orbitron(
                                                      color: Colors.white,
                                                      fontSize: 20,
                                                      fontWeight:
                                                          FontWeight.w200,
                                                    ),
                                                  ),
                                                  if (session
                                                      .laps
                                                      .isNotEmpty) ...[
                                                    const SizedBox(height: 8),
                                                    Text.rich(
                                                      TextSpan(
                                                        children: [
                                                          TextSpan(
                                                            text:
                                                                '${session.laps.length} ',
                                                            style: GoogleFonts.orbitron(
                                                              color: AppConstants
                                                                  .textGrayLight,
                                                              fontSize: 12,
                                                            ),
                                                          ),
                                                          TextSpan(
                                                            text:
                                                                'breaks taken',
                                                            style: TextStyle(
                                                              color: AppConstants
                                                                  .textGrayLight,
                                                              fontSize: 12,
                                                            ),
                                                          ),
                                                        ],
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
                                                        color: AppConstants
                                                            .textGrayLighter,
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
                                                color: AppConstants.darkRed,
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
      ),
    );
  }
}
