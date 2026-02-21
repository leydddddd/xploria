import 'package:flutter/material.dart';
import 'config.dart';
import 'pxt_editor_screen.dart';

void main() {
  runApp(const XploriaStemApp());
}

class XploriaStemApp extends StatelessWidget {
  const XploriaStemApp({super.key});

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
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  // Daftar halaman navigasi
  // Index 1 diarahkan langsung ke PxtEditorScreen sesuai permintaan Anda
  final List<Widget> _pages = [
    const DashboardPage(),         // Index 0
    const PxtEditorScreen(),       // Index 1: Langsung ke Editor Xploria
    const Center(child: Text("IoT Monitor Screen")),
    const Center(child: Text("Data Log Screen")),
    const Center(child: Text("Profile Screen")),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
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
            label: 'Home'
          ),
          NavigationDestination(
            icon: Icon(Icons.code_rounded), 
            label: 'Coding' // Tombol ini akan membuka PxtEditorScreen
          ),
          NavigationDestination(
            icon: Icon(Icons.sensors_rounded), 
            label: 'Monitor'
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_open_rounded), 
            label: 'Data'
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline), 
            label: 'Profile'
          ),
        ],
      ),
    );
  }
}

// --- HALAMAN DASHBOARD ---
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Xploria STEM', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: false,
        actions: [
          IconButton.filledTonal(onPressed: () {}, icon: const Icon(Icons.notifications_outlined)),
          const SizedBox(width: 8),
          IconButton(onPressed: () {}, icon: const Icon(Icons.settings_outlined)),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildActionChip("Visual Code", Icons.terminal, colorScheme.primaryContainer),
                  _buildActionChip("IoT Monitor", Icons.analytics_outlined, colorScheme.secondaryContainer),
                  _buildActionChip("Data Log", Icons.dataset_outlined, colorScheme.tertiaryContainer),
                  _buildActionChip("WiFi Upload", Icons.cloud_upload_outlined, colorScheme.errorContainer),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            Text("STEM Tools", style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.1,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              children: [
                _buildM3ToolCard("Smart Green House", "Monitor plants", Icons.eco_outlined, colorScheme.primary),
                _buildM3ToolCard("Smart City", "Urban IoT solutions", Icons.location_city_outlined, Colors.blue),
                _buildM3ToolCard("Smart Warehouse", "Inventory & logistics", Icons.inventory_2_outlined, Colors.orange),
                _buildM3ToolCard("Home Automation", "Smart home devices", Icons.home_max_outlined, Colors.deepPurple),
              ],
            ),

            const SizedBox(height: 32),
            Text("Active Project", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            
            Card(
              elevation: 0,
              color: colorScheme.surfaceVariant.withOpacity(0.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Padding(padding: const EdgeInsets.all(16), child: Row(
                  children: [
                    CircleAvatar(backgroundColor: colorScheme.primary, child: const Icon(Icons.eco, color: Colors.white)),
                    const SizedBox(width: 16),
                    const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text("Smart Green House", style: TextStyle(fontWeight: FontWeight.bold)),
                          Text("28°C • 65% Humidity", style: TextStyle(fontSize: 12)),
                    ])),
                    FilledButton.tonal(onPressed: () {}, child: const Text("View")),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildActionChip(String label, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: ActionChip(
        avatar: Icon(icon, size: 18),
        label: Text(label),
        backgroundColor: color,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () {},
      ),
    );
  }

  Widget _buildM3ToolCard(String title, String subtitle, IconData icon, Color accentColor) {
    return Card(
      elevation: 2,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: accentColor, size: 32),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.black54)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}