import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:study_timer/constants/app_constants.dart';
import 'package:study_timer/models/lap.dart';
import 'package:study_timer/models/session.dart';
import 'package:study_timer/services/storage_service.dart';
import 'package:study_timer/utils/time_utils.dart';

class TimerScreen extends StatefulWidget {
  final VoidCallback? onSessionComplete; // NEW: Add callback

  const TimerScreen({super.key, this.onSessionComplete});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  final StorageService _storage = StorageService();

  bool _isRunning = false;
  bool _isPaused = false;
  bool _isSaving = false;
  int _milliseconds = 0;
  DateTime? _startTime;
  List<Lap> _laps = [];
  int _lapStartTime = 0;

  Timer? _timer;
  String _sessionLabel = '';
  String _sessionNotes = '';

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    if (_isPaused && _milliseconds > 0) {
      _showWarningDialog(); // Warn user about data loss
      return;
    }

    _showLabelDialog();
  }

  void _startTimerWithLabel() {
    setState(() {
      _isRunning = true;
      _isPaused = false;
      _startTime = DateTime.now();
      _lapStartTime = _milliseconds;
    });

    _timer = Timer.periodic(AppConstants.timerInterval, (timer) {
      setState(() {
        final now = DateTime.now();
        final elapsed = now.difference(_startTime!).inMilliseconds;
        _milliseconds = elapsed;
      });
    });
  }

  void _continueTimer() {
    setState(() {
      _isRunning = true;
      _isPaused = false;
      _startTime = DateTime.now();
      _lapStartTime = _milliseconds;
    });

    final previouslyElapsed = _milliseconds;
    _startTime = DateTime.now();

    _timer = Timer.periodic(const Duration(milliseconds: 10), (timer) {
      setState(() {
        final now = DateTime.now();
        final elapsed = now.difference(_startTime!).inMilliseconds;
        _milliseconds = previouslyElapsed + elapsed;
      });
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isPaused = true;
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _milliseconds = 0;
      _laps = [];
      _lapStartTime = 0;
      _isRunning = false;
      _isPaused = true;
    });
  }

  void _addLap() {
    if (!_isRunning) return;

    final lapTime = _milliseconds - _lapStartTime;
    final newLap = Lap(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      lapNumber: _laps.length + 1,
      lapTime: lapTime,
      totalTime: _milliseconds,
    );

    setState(() {
      _laps.insert(0, newLap);
      _lapStartTime = _milliseconds;
    });
  }

  void _stopTimer() {
    if (_isSaving) return;

    _timer?.cancel();

    if (_milliseconds > 0) {
      setState(() => _isSaving = true);
      _showNotesDialog();
    } else {
      _resetTimerState();
    }
  }

  Future<void> _saveSession({String? notes}) async {
    final session = Session(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      start: (_startTime ?? DateTime.now()).toIso8601String(),
      end: DateTime.now().toIso8601String(),
      duration: _milliseconds,
      laps: _laps,
      label: _sessionLabel,
      notes: notes,
    );

    final sessions = await _storage.loadSession();
    sessions.insert(0, session);
    final success = await _storage.saveSessions(sessions);

    if (success) {
      print('Session saved: ${formatTime(_milliseconds)}');
      widget.onSessionComplete?.call();
    } else {
      print('Failed to save session');
      // Show error to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to save session. Please try again.'),
            backgroundColor: AppConstants.darkRed,
          ),
        );
      }
    }

    _resetTimerState();
  }

  void _resetTimerState() {
    setState(() {
      _isRunning = false;
      _isPaused = false;
      _isSaving = false;
      _milliseconds = 0;
      _startTime = null;
      _laps = [];
      _lapStartTime = 0;
      _sessionLabel = '';
      _sessionNotes = '';
    });
  }

  void _showLabelDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppConstants.backgroundDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'What are you studying?',
          style: TextStyle(color: Colors.white, fontSize: 24),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Add a label to track your focus',
              style: TextStyle(color: AppConstants.textGray, fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextField(
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              maxLength: 40,
              decoration: InputDecoration(
                hintText: 'e.g., Articles, EXAM Preps, Research...',
                hintStyle: const TextStyle(color: AppConstants.textGrayLight),
                filled: true,
                fillColor: AppConstants.backgroundMedium,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppConstants.borderDark),
                ),
              ),
              onChanged: (value) => _sessionLabel = value,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              _sessionLabel = '';
              Navigator.pop(context);
              _startTimerWithLabel();
            },
            child: const Text('Skip'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _startTimerWithLabel();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryGreen,
            ),
            child: const Text('Start', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showNotesDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppConstants.backgroundDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Session Complete!',
          style: TextStyle(color: Colors.white, fontSize: 24),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'What did you learn or accomplish?',
              style: TextStyle(color: AppConstants.textGray, fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextField(
              autofocus: true,
              maxLines: 4,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'e.g., Completed chapter 5, learned about...',
                hintStyle: const TextStyle(color: AppConstants.textGrayLight),
                filled: true,
                fillColor: AppConstants.backgroundMedium,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppConstants.borderDark),
                ),
              ),
              onChanged: (value) => _sessionNotes = value,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _saveSession();
            },
            child: const Text('Skip'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _saveSession(notes: _sessionNotes);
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
    );
  }

  void _showWarningDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppConstants.backgroundDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Existing Session',
          style: TextStyle(color: AppConstants.secondaryOrange, fontSize: 24),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'You have a paused session with ${formatTime(_milliseconds)} on the timer.',
              style: const TextStyle(
                color: AppConstants.textGray,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Starting a new session will discard this time. What would you like to do?',
              style: TextStyle(color: AppConstants.textGray, fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _continueTimer();
            },
            style: TextButton.styleFrom(
              foregroundColor: AppConstants.primaryGreen,
            ),
            child: const Text('Continue Existing'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _resetTimer();
              _startTimer();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.secondaryOrange,
            ),
            child: const Text('Start Fresh'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final timeComp = getTimeComponents(_milliseconds);
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Timer Display (Fixed position, large size)
              SizedBox(
                height: screenHeight * 0.715, // Takes most of screen
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Session Label - FIXED: isNotEmpty
                    Visibility(
                      visible: _sessionLabel.isNotEmpty,
                      maintainSize: true,
                      maintainAnimation: true,
                      maintainState: true,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppConstants.primaryGreen,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _sessionLabel,
                          style: const TextStyle(
                            color: AppConstants.primaryGreen,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 40),

                    SizedBox(
                      height: screenHeight * 0.55,
                      child: (Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Hours
                          Text(
                            timeComp.hours,
                            style: GoogleFonts.orbitron(
                              fontSize: screenHeight * 0.17,
                              color: Colors.white,
                              fontWeight: FontWeight.w300,
                              height: 0.8,
                            ),
                          ),

                          // Minutes
                          Text(
                            timeComp.minutes,
                            style: GoogleFonts.orbitron(
                              fontSize: screenHeight * 0.17,
                              color: Colors.white,
                              fontWeight: FontWeight.w300,
                              height: 0.8,
                            ),
                          ),

                          // Seconds
                          Text(
                            timeComp.seconds,
                            style: GoogleFonts.orbitron(
                              fontSize: screenHeight * 0.17,
                              color: Colors.white,
                              fontWeight: FontWeight.w300,
                              height: 0.8,
                            ),
                          ),

                          SizedBox(height: 20),
                          // Milliseconds - FIXED: Different for running vs paused
                          Text(
                            _isRunning
                                ? '.${timeComp.deciseconds}'
                                : '.${timeComp.centiseconds}',
                            style: GoogleFonts.orbitron(
                              fontSize: screenHeight * 0.05,
                              color: AppConstants.textGray,
                              fontWeight: FontWeight.w200,
                              height: 0.8,
                            ),
                          ),
                        ],
                      )),
                    ),
                  ],
                ),
              ),

              // Control Buttons (Fixed position)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 30,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (!_isRunning && !_isPaused) ...[
                      const SizedBox(width: 85),
                      _buildControlButton(
                        icon: Icons.play_arrow_rounded,
                        color: AppConstants.primaryGreen,
                        borderColor: AppConstants.primaryGreen.withValues(
                          alpha: 0.5,
                        ),
                        onPressed: _startTimer,
                      ),
                      const SizedBox(width: 85),
                    ] else if (_isPaused) ...[
                      _buildControlButton(
                        icon: Icons.refresh_rounded,
                        color: AppConstants.textBeige,
                        borderColor: AppConstants.borderDark,
                        onPressed: _resetTimer,
                      ),
                      _buildControlButton(
                        icon: Icons.play_arrow_rounded,
                        color: AppConstants.secondaryOrange,
                        borderColor: AppConstants.secondaryOrange.withValues(
                          alpha: 0.36,
                        ),
                        onPressed: _continueTimer,
                      ),
                      _buildControlButton(
                        icon: Icons.stop_rounded,
                        color: AppConstants.primaryGreen,
                        borderColor: AppConstants.primaryGreen.withValues(
                          alpha: 0.46,
                        ),
                        onPressed: _stopTimer,
                      ),
                    ] else ...[
                      _buildControlButton(
                        icon: Icons.local_cafe,
                        color: AppConstants.textBeige,
                        borderColor: AppConstants.borderDark,
                        onPressed: _addLap,
                      ),
                      _buildControlButton(
                        icon: Icons.pause,
                        color: AppConstants.secondaryOrange,
                        borderColor: AppConstants.secondaryOrange.withValues(
                          alpha: 0.36,
                        ),
                        onPressed: _pauseTimer,
                      ),
                      const SizedBox(width: 85),
                    ],
                  ],
                ),
              ),

              // Laps Section - BELOW buttons, visible when scrolling down
              if (_laps.isNotEmpty) ...[
                const SizedBox(height: 20),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppConstants.backgroundDark,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      const Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: Text(
                              'Total',
                              style: TextStyle(
                                color: AppConstants.textGray,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Break Time',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppConstants.textGray,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              'Break',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: AppConstants.textGray,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(color: AppConstants.borderDark, height: 20),

                      // Laps List
                      ..._laps.asMap().entries.map((entry) {
                        final index = entry.key;
                        final lap = entry.value;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 1,
                                child: Text(
                                  '#${_laps.length - index}',
                                  style: GoogleFonts.orbitron(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  formatTime(lap.lapTime),
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.orbitron(
                                    color: AppConstants.primaryGreen,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  formatTime(lap.totalTime),
                                  textAlign: TextAlign.right,
                                  style: GoogleFonts.orbitron(
                                    color: AppConstants.textGray,
                                    fontSize: 14,
                                    height: 0.05,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 40), // Extra space at bottom
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required Color color,
    Color? borderColor,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: AppConstants.controlButtonSize,
      height: AppConstants.controlButtonSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor ?? color, width: 1),
      ),
      child: IconButton(
        icon: Icon(icon, size: 50),
        color: color,
        onPressed: onPressed,
      ),
    );
  }
}
