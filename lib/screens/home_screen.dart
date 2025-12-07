import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:study_timer/constants/app_constants.dart';
import 'package:study_timer/models/session.dart';
import 'package:study_timer/models/study_goal.dart';
import 'package:study_timer/services/storage_service.dart';
import 'package:study_timer/utils/time_utils.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storage = StorageService();
  List<Session> _sessions = [];
  StudyGoal? _dailyGoal;
  int _todayTotal = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // This is called when the screen becomes visible
    // It's cheaper than polling every second
    _loadData();
  }

  Future<void> _loadData() async {
    final sessions = await _storage.loadSession();
    final goal = await _storage.loadGoal();

    if (mounted) {
      setState(() {
        _sessions = sessions;
        _dailyGoal = goal;
        _todayTotal = getTodayStudyTime(sessions);
      });
    }
  }

  double _getProgressPercentage() {
    if (_dailyGoal == null) return 0;
    final todayMinutes = msToMinutes(_todayTotal);
    final percentage = (todayMinutes / _dailyGoal!.dailyGoalMinutes) * 100;
    return percentage.clamp(0.0, 100.0);
  }

  List<Session> _getTodaySessions() {
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    final todayEnd = todayStart.add(const Duration(days: 1));
    return _sessions.where((session) {
      final sessionDate = DateTime.tryParse(session.start) ?? DateTime.now();
      return sessionDate.isAfter(todayStart) && sessionDate.isBefore(todayEnd);
    }).toList();
  }

  int _getWeekTotal() {
    final oneWeekAgo = DateTime.now().subtract(const Duration(days: 7));
    return _sessions
        .where((session) {
          final date = DateTime.tryParse(session.start);
          return date != null && date.isAfter(oneWeekAgo);
        })
        .fold(0, (total, session) => total + session.duration);
  }

  @override
  Widget build(BuildContext context) {
    final todaySessions = _getTodaySessions();
    final weekTotal = _getWeekTotal();
    final allTimeTotal = _sessions.fold(0, (sum, s) => sum + s.duration);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              Text(
                "Study Overview",
                style: GoogleFonts.exo2(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),

              // Today's progress
              _buildStatCard(
                label: "Today's Study Time",
                value: formatTime(_todayTotal),
                child: _dailyGoal != null
                    ? Column(
                        children: [
                          const SizedBox(height: 12),
                          // Progress Bar
                          Container(
                            height: 8,
                            decoration: BoxDecoration(
                              color: AppConstants.backgroundDark,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: _getProgressPercentage() / 100, //100
                              child: Container(
                                decoration: BoxDecoration(
                                  color: _getProgressPercentage() >= 100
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
                                'Goal: ${formatMinutes(_dailyGoal!.dailyGoalMinutes)}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF888888),
                                ),
                              ),
                              Text(
                                '${_getProgressPercentage().toStringAsFixed(0)}%',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: _getProgressPercentage() >= 100
                                      ? const Color(0xFFFFD700)
                                      : AppConstants.primaryGreen,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      )
                    : null,
              ),

              // Weekly Stats
              _buildStatCard(
                label: 'This Week',
                value: formatTime(weekTotal),
                subText: '${_sessions.length} total sessions',
              ),

              // Today's Sessions
              _buildStatCard(
                label: "Today's Sessions",
                value: todaySessions.length.toString(),
                subText: todaySessions.isNotEmpty
                    ? 'Average: ${formatTime(_todayTotal ~/ todaySessions.length)}'
                    : null,
              ),

              // Quick Stats
              Row(
                children: [
                  Expanded(
                    child: _buildQuickStatBox(
                      value: _sessions.length.toString(),
                      label: 'Total Sessions',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildQuickStatBox(
                      value: formatMinutes(msToMinutes(allTimeTotal)),
                      label: 'All Time',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    String? subText,
    Widget? child,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppConstants.backgroundDark,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: Color(0xFF888888)),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 36,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (subText != null) ...[
            const SizedBox(height: 8),
            Text(
              subText,
              style: const TextStyle(fontSize: 14, color: Color(0xFF666666)),
            ),
          ],
          if (child != null) child,
        ],
      ),
    );
  }

  Widget _buildQuickStatBox({required String value, required String label}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppConstants.backgroundDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              color: Color(0xFF0a7e3e),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF888888)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
