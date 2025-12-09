import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:study_timer/screens/history_screen.dart';
import 'package:study_timer/screens/home_screen.dart';
import 'package:study_timer/screens/timer_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Study Timer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        primaryColor: const Color(0xFF0a7e3e),
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFF0a7e3e),
          secondary: const Color(0xFFFF7518),
        ),
        textTheme: GoogleFonts.exo2TextTheme(Theme.of(context).textTheme),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

/// Main screen with bottom navigation
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final GlobalKey<HomeScreenState> _homeKey = GlobalKey<HomeScreenState>();
  final GlobalKey<HistoryScreenState> _historyKey =
      GlobalKey<HistoryScreenState>();

  void _refreshAllScreens() {
    _homeKey.currentState?.loadData();
    _historyKey.currentState?.loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(key: _homeKey),
          HistoryScreen(key: _historyKey),
          TimerScreen(onSessionComplete: _refreshAllScreens),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          // Refresh data when switching to Home or History tab
          if (index == 0) {
            _homeKey.currentState?.loadData();
          } else if (index == 1) {
            _historyKey.currentState?.loadData();
          }
        },
        backgroundColor: const Color(0xFF1a1a1a),
        selectedItemColor: const Color(0xFF0a7e3e),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_edu),
            label: 'History',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.timer), label: 'Timer'),
        ],
      ),
    );
  }
}
