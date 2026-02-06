import 'package:flutter/material.dart';
import 'theme_manager.dart';
import 'widgets/app_header.dart';
import 'widgets/app_footer.dart';
import 'widgets/profile_drawer.dart';
import 'pages/dashboard_page.dart';
import 'pages/collection_orders.dart';
import 'pages/expenses_page.dart';
import 'pages/excess_km_page.dart';
import 'pages/advance_pay_page.dart';
import 'pages/profile_page.dart';
import 'pages/login_page.dart';
import 'services/auth_service.dart';

final ThemeManager themeManager = ThemeManager();

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    themeManager.addListener(_onThemeChanged);
  }

  @override
  void dispose() {
    themeManager.removeListener(_onThemeChanged);
    super.dispose();
  }

  void _onThemeChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Driver App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.green,
        fontFamily: 'SF Pro Text',
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.green,
        fontFamily: 'SF Pro Text',
        scaffoldBackgroundColor: const Color(0xFF121212),
        cardColor: const Color(0xFF1E1E1E),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E1E1E),
          foregroundColor: Colors.white,
        ),
      ),
      themeMode: themeManager.themeMode,
      home: FutureBuilder<bool>(
        future: AuthService().isLoggedIn(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          return snapshot.data == true ? const MainScreen() : const LoginPage();
        },
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  String _driverName = 'Driver';
  String _driverId = 'N/A';
  String? _profileImageUrl;

  final List<Widget> _pages = [
    const DashboardPage(),
    const OrdersPage(),
    const ExpensesPage(),
    const ExcessKmPage(),
    const AdvancePayPage(),
    const ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    _loadDriverInfo();
  }

  Future<void> _loadDriverInfo() async {
    final info = await AuthService().getDriverInfo();
    final did = info['did']!;
    
    final result = await AuthService().getProfile(did);
    if (result['success'] && result['data'] != null) {
      final responseData = result['data'];
      final p = responseData['data'] ?? responseData;
      setState(() {
        _driverName = info['name']!;
        _driverId = info['id']!;
        _profileImageUrl = p['driver_image'];
      });
    } else {
      setState(() {
        _driverName = info['name']!;
        _driverId = info['id']!;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode
          ? const Color(0xFF121212)
          : const Color(0xFFF5F5F5),
      drawer: ProfileDrawer(
        userName: _driverName,
        driverId: _driverId,
        isActive: true,
        onNavigate: (index) => setState(() => _currentIndex = index),
      ),
      body: Column(
        children: [
          AppHeader(userName: _driverName, driverId: _driverId, profileImageUrl: _profileImageUrl),
          Expanded(child: _pages[_currentIndex]),
        ],
      ),
      bottomNavigationBar: AppFooter(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}
