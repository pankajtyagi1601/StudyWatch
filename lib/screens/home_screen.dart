import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:study_timer/constants/app_constants.dart';
import 'package:study_timer/models/session.dart';
import 'package:study_timer/models/study_goal.dart';
import 'package:study_timer/services/storage_service.dart';
import 'package:study_timer/utils/time_utils.dart';
import 'package:share_plus/share_plus.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  final StorageService _storage = StorageService();
  List<Session> _sessions = [];
  StudyGoal? _dailyGoal;
  int _todayTotal = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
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
    loadData();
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
        _todayTotal = getTodayStudyTime(sessions);
        _isLoading = false;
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

  Future<void> _exportData() async {
    final sessions = await _storage.loadSession();
    final goal = await _storage.loadGoal();

    final data = {
      'sessions': sessions.map((s) => s.toJson()).toList(),
      'goal': goal?.toJson(),
      'exported_at': DateTime.now().toIso8601String(),
    };

    final jsonString = const JsonEncoder.withIndent('  ').convert(data);

    // Convert to file
    final tempDir = await getTemporaryDirectory();
    final filePath = '${tempDir.path}/study_timer_export.json';
    final file = File(filePath);

    await file.writeAsString(jsonString);

    // Share the file (correct modern API)
    await Share.shareXFiles(
      [XFile(filePath)],
      text: 'Study Timer Data Export',
      subject: 'Study Timer Export',
    );
  }

  @override
  Widget build(BuildContext context) {
    /// Show loading indicator while data is being fetched
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppConstants.primaryGreen),
              SizedBox(height: 16),
              Text(
                'Loading your study data...',
                style: TextStyle(color: AppConstants.textGray, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    final todaySessions = _getTodaySessions();
    final weekTotal = _getWeekTotal();
    final allTimeTotal = _sessions.fold(0, (sum, s) => sum + s.duration);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: loadData,
          color: AppConstants.primaryGreen,
          child: SingleChildScrollView(
            physics:
                const AlwaysScrollableScrollPhysics(), 
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                                color: AppConstants.textGrayLight2,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              width: double.infinity,
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor:
                                    _getProgressPercentage() / 100, //100
                                child: Container(
                                  alignment: Alignment.centerLeft,
                                  decoration: BoxDecoration(
                                    color: _getProgressPercentage() >= 100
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
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: _dailyGoal != null
                                            ? 'Daily Goal: '
                                            : 'No goal set',
                                        style: const TextStyle(
                                          color: AppConstants.textGray,
                                          fontSize: 16,
                                        ),
                                      ),
                                      if (_dailyGoal != null)
                                        TextSpan(
                                          text: formatMinutes(
                                            _dailyGoal!.dailyGoalMinutes,
                                          ),
                                          style: GoogleFonts.orbitron(
                                            color: AppConstants.textGray,
                                            fontSize: 13,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${_getProgressPercentage().toStringAsFixed(0)}%',
                                  style: GoogleFonts.orbitron(
                                    fontSize: 14,
                                    color: _getProgressPercentage() >= 100
                                        ? AppConstants.gold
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

                _buildExportBox(),
              ],
            ),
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
    TextSpan buildStyledSubText(String text) {
      final RegExp regex = RegExp(r'(\d+|\D+)');
      final matches = regex.allMatches(text);

      return TextSpan(
        children: matches.map((match) {
          final String part = match.group(0)!;
          final bool isNumber = RegExp(r'^\d+').hasMatch(part);

          return TextSpan(
            text: part,
            style: isNumber
                ? GoogleFonts.orbitron(
                    fontSize: 14,
                    color: AppConstants.textGrayLight,
                  )
                : GoogleFonts.exo2(
                    fontSize: 14,
                    color: AppConstants.textGrayLight,
                  ),
          );
        }).toList(),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppConstants.backgroundDark,
        borderRadius: BorderRadius.circular(16),
      ),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: AppConstants.textGray),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.orbitron(
              fontSize: 36,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (subText != null) ...[
            const SizedBox(height: 8),
            RichText(text: buildStyledSubText(subText)),
          ],
          if (child != null) child,
        ],
      ),
    );
  }

  Widget _buildQuickStatBox({required String value, required String label}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppConstants.backgroundDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.orbitron(
              fontSize: 24,
              color: AppConstants.primaryGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppConstants.textGray),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildExportBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppConstants.backgroundDark,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            spreadRadius: 2,
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ElevatedButton.icon(
            onPressed: _exportData,
            icon: const Icon(
              Icons.file_download_outlined,
              size: 28,
              color: Colors.white,
            ),
            label: Text(
              'Export Data',
              style: const TextStyle(fontSize: 20, color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryGreen,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              minimumSize: Size(double.infinity, 50),
            ),
          ),
        ],
      ),
    );
  }
}
