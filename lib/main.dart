import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screen/login_screen.dart';
import 'screen/home_screen.dart';
import 'screen/coding_screen.dart';
import 'screen/monitoring_screen.dart';
import 'screen/datalog.dart';
import 'screen/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Force app to run in landscape modes only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(const XploriaStemApp());
}

class XploriaStemApp extends StatelessWidget {
  final bool disableWebView;

  const XploriaStemApp({super.key, this.disableWebView = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Xploria STEM Class',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00A86B),
          brightness: Brightness.light,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/main': (context) => MainNavigationScreen(disableWebView: disableWebView),
      },
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  final bool disableWebView;

  const MainNavigationScreen({super.key, this.disableWebView = false});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomeScreen(onNavigateToTab: _navigateToTab), // ← Pass callback function
      CodingScreen(enableWebView: !widget.disableWebView),
      const MonitoringScreen(),
      const DataLoggerScreen(),
      const ProfileScreen(),
    ];
  }

  // Method untuk navigasi yang dipanggil dari HomeScreen
  void _navigateToTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.code_rounded),
            label: 'Coding',
          ),
          NavigationDestination(
            icon: Icon(Icons.sensors_rounded),
            label: 'Monitor',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_open_rounded),
            label: 'Data',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}