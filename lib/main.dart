import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/fitness_provider.dart';
import 'screens/dashboard_screen.dart';
import 'screens/workouts_library_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/ai_coach_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables before running the app
  await dotenv.load(fileName: ".env");

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: FirebaseOptions(
          // Access API keys anywhere in the app using dotenv.env['KEY']
          apiKey: dotenv.env['FIREBASE_API_KEY'] ?? 'dummy_api_key_prototype_bypass',
          appId: '1:1234567890:android:abcdef123456',
          messagingSenderId: '1234567890',
          projectId: 'gym-gains-prototype',
        ),
      );
    }
  } catch (e) {
    debugPrint('Firebase dummy init failed: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FitnessProvider()),
      ],
      child: const DailyGymGainsApp(),
    ),
  );
}

class DailyGymGainsApp extends StatefulWidget {
  const DailyGymGainsApp({Key? key}) : super(key: key);

  @override
  State<DailyGymGainsApp> createState() => _DailyGymGainsAppState();
}

class _DailyGymGainsAppState extends State<DailyGymGainsApp> {
  bool _isAuthenticated = false;
  bool _isLoading = true;
  String _userName = '';

  @override
  void initState() {
    super.initState();
    _checkSavedAuth();
  }

  Future<void> _checkSavedAuth() async {
    final prefs = await SharedPreferences.getInstance();
    final isAuth = prefs.getBool('is_authenticated') ?? false;
    final savedName = prefs.getString('user_name') ?? '';
    
    setState(() {
      _isAuthenticated = isAuth;
      _userName = savedName;
      _isLoading = false;
    });
  }

  void _onLoginSuccess(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_authenticated', true);
    await prefs.setString('user_name', name);
    
    setState(() {
      _isAuthenticated = true;
      _userName = name;
    });
  }

  void _onLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('is_authenticated');
    await prefs.remove('user_name');
    
    setState(() {
      _isAuthenticated = false;
      _userName = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daily Gym Gains',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF09090B),
        primaryColor: const Color(0xFFB3E600),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFB3E600),
          secondary: Color(0xFFB3E600),
          surface: Color(0xFF18181B),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF09090B),
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.0,
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFF09090B),
          selectedItemColor: Color(0xFFB3E600),
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF18181B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFF27272A), width: 1),
          ),
          elevation: 0,
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontWeight: FontWeight.w900, fontSize: 32, color: Colors.white),
          titleLarge: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: Colors.white),
          bodyMedium: TextStyle(color: Color(0xFFA1A1AA)),
        ),
      ),
      home: _isLoading 
          ? const Scaffold(body: Center(child: CircularProgressIndicator(color: Color(0xFFB3E600))))
          : _isAuthenticated 
              ? MainNavigationScreen(userName: _userName, onLogout: _onLogout) 
              : LoginScreen(onLoginSuccess: _onLoginSuccess),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  final String userName;
  final VoidCallback onLogout;
  const MainNavigationScreen({Key? key, required this.userName, required this.onLogout}) : super(key: key);

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  late final List<Widget> _screens = [
    DashboardScreen(userName: widget.userName),
    const WorkoutsLibraryScreen(),
    const ProgressScreen(),
    const AICoachScreen(),
    ProfileScreen(userName: widget.userName, onLogout: widget.onLogout),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFF27272A), width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.format_list_bulleted), label: 'Workouts'),
            BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Progress'),
            BottomNavigationBarItem(icon: Icon(Icons.chat_bubble), label: 'AI Coach'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
