import 'dart:async';
import 'package:flutter/material.dart';
import 'package:study_timer/models/lap.dart';
import 'package:study_timer/models/session.dart';
import 'package:study_timer/services/storage_service.dart';
import 'package:study_timer/utils/time_utils.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  final StorageService _storage = StorageService();

  bool _isRunning = false;
  bool _isPaused = false;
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
    // show label dialog first
    _showLabelDialog();
  }

  void _startTimerWithLabel() {
    setState(() {
      _isRunning = true;
      _isPaused = false;
      _startTime = DateTime.now();
      _lapStartTime = _milliseconds;
    });

    _timer = Timer.periodic(const Duration(milliseconds: 10), (timer) {
      setState(() {
        _milliseconds += 10;
      });
    });
  }

  void _continueTimer() {
    setState(() {
      _isRunning = true;
      _isPaused = false;
      _lapStartTime = _milliseconds;
    });

    _timer = Timer.periodic(const Duration(milliseconds: 10), (timer) {
      setState(() {
        _milliseconds += 10;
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
    _timer?.cancel();

    if (_milliseconds > 0) {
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
    await _storage.saveSessions(sessions);

    _resetTimerState();
  }

  void _resetTimerState() {
    setState(() {
      _isRunning = false;
      _isPaused = false;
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
        backgroundColor: const Color(0xFF1a1a1a),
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
              style: TextStyle(color: Color(0xFF888888), fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextField(
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              maxLength: 40,
              decoration: InputDecoration(
                hintText: 'e.g., Articles, EXAM Preps, Research...',
                hintStyle: const TextStyle(color: Color(0xFF666666)),
                filled: true,
                fillColor: const Color(0xFF2a2a2a),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF333333)),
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
            child: const Text('skip'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _startTimerWithLabel();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0a7e3e),
            ),
            child: const Text('Start'),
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
        backgroundColor: const Color(0xFF1a1a1a),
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
              style: TextStyle(color: Color(0xFF888888), fontSize: 24),
            ),
            const SizedBox(height: 16),
            TextField(
              autofocus: true,
              maxLines: 4,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'e.g., Completed chapter 5...',
                filled: true,
                fillColor: const Color(0xFF2a2a2a),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF333333)),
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
              backgroundColor: const Color(0xFF0a7e3e),
            ),
            child: const Text('Save'),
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
        child: Column(
          children: [
            // Timer Display
            Expanded(
              child: Stack(
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Session Label
                      if (_sessionLabel.isEmpty)
                        Container(
                          margin: const EdgeInsets.only(bottom: 40),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0xFF0a7e3e),
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _sessionLabel,
                            style: const TextStyle(
                              color: Color(0xFF0a7e3e),
                              fontSize: 16,
                            ),
                          ),
                        ),

                      // Hours
                      Text(
                        timeComp.hours,
                        style: TextStyle(
                          fontSize: screenHeight * 0.15,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          height: 0.8,
                        ),
                      ),

                      // Minutes
                      Text(
                        timeComp.minutes,
                        style: TextStyle(
                          fontSize: screenHeight * 0.15,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          height: 0.8,
                        ),
                      ),

                      // Seconds
                      Text(
                        timeComp.seconds,
                        style: TextStyle(
                          fontSize: screenHeight * 0.15,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          height: 0.8,
                        ),
                      ),

                      // Milliseconds
                      Text(
                        _isRunning
                            ? '.${timeComp.deciseconds}'
                            : '.${timeComp.deciseconds}',
                        style: TextStyle(
                          fontSize: screenHeight * 0.15,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          height: 0.8,
                        ),
                      ),
                    ],
                  ),

                  // Laps Overview
                  if (_laps.isNotEmpty)
                    Positioned(
                      bottom: 20,
                      left: 20,
                      right: 20,
                      child: Container(
                        constraints: BoxConstraints(
                          maxHeight: screenHeight * 0.25,
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: ListView.builder(
                                reverse: false,
                                itemCount: _laps.length,
                                itemBuilder: (context, index) {
                                  final lap = _laps[index];
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 4),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFF1a1a1a,
                                      ).withValues(alpha: 0.9),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: 1,
                                          child: Text(
                                            '#${_laps.length - index}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            formatTime(lap.lapTime),
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 1,
                                          child: Text(
                                            formatTime(lap.totalTime),
                                            textAlign: TextAlign.right,
                                            style: const TextStyle(
                                              color: Color(0xFF888888),
                                              fontSize: 15,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                            Container(
                              margin: const EdgeInsets.only(top: 8),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.07),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                children: [
                                  Expanded(
                                    flex: 1,
                                    child: Text(
                                      'Break',
                                      style: TextStyle(
                                        color: Color(0xFFCCCCCC),
                                        fontSize: 16,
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
                                        color: Color(0xFFCCCCCC),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Text(
                                      'Total',
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        color: Color(0xFFCCCCCC),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (!_isRunning && !_isPaused) ...[
                    const SizedBox(width: 85),
                    _buildControlButton(
                      icon: Icons.refresh,
                      color: const Color(0xFFb9afaf),
                      borderColor: const Color(0xFF333333),
                      onPressed: _startTimer,
                    ),
                    const SizedBox(width: 85),
                  ] else if (_isPaused) ...[
                    _buildControlButton(
                      icon: Icons.play_arrow,
                      color: const Color(0xFFb9afaf),
                      borderColor: const Color(0xFF333333),
                      onPressed: _resetTimer,
                    ),
                    _buildControlButton(
                      icon: Icons.play_arrow,
                      color: const Color(0xFFb9afaf),
                      borderColor: const Color(
                        0xFFFF7518,
                      ).withValues(alpha: 0.36),
                      onPressed: _continueTimer,
                    ),
                    _buildControlButton(
                      icon: Icons.stop,
                      color: const Color(0xFFb9afaf),
                      borderColor: const Color(
                        0xFF0a7e3e,
                      ).withValues(alpha: 0.46),
                      onPressed: _stopTimer,
                    ),
                  ] else ...[
                    _buildControlButton(
                      icon: Icons.local_cafe,
                      color: const Color(0xFFb9afaf),
                      borderColor: const Color(0xFF333333),
                      onPressed: _addLap,
                    ),
                    _buildControlButton(
                      icon: Icons.pause,
                      color: const Color(0xFFb9afaf),
                      borderColor: const Color(0xFF333333),
                      onPressed: _pauseTimer,
                    ),
                    const SizedBox(width: 85),
                  ],
                ],
              ),
            ),
          ],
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
      width: 85,
      height: 85,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor ?? color, width: 1),
      ),
      child: IconButton(
        icon: Icon(icon, size: 40),
        color: color,
        onPressed: onPressed,
      ),
    );
  }
}
