import 'package:flutter/material.dart';
import 'widgets/tool_card.dart';
import 'widgets/active_project_card.dart';
import 'widgets/activity_item.dart';

/// Home Screen - Main dashboard with STEM Tools, Active Project, and Recent Activity
class HomeScreen extends StatelessWidget {
  final Function(int)? onNavigateToTab;

  const HomeScreen({super.key, this.onNavigateToTab});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Xploria STEM',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: false,
        actions: [
          IconButton.filledTonal(
            onPressed: () => _showNotifications(context),
            icon: const Icon(Icons.notifications_outlined),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => _showSettings(context),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

            // Quick Action Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildActionChip(
                    context,
                    "Visual Code",
                    Icons.terminal,
                    colorScheme.primaryContainer,
                        () {
                      if (onNavigateToTab != null) {
                        onNavigateToTab!(1);
                      }
                    },
                  ),
                  _buildActionChip(
                    context,
                    "IoT Monitor",
                    Icons.analytics_outlined,
                    colorScheme.secondaryContainer,
                        () {
                      if (onNavigateToTab != null) {
                        onNavigateToTab!(2);
                      }
                    },
                  ),
                  _buildActionChip(
                    context,
                    "Data Log",
                    Icons.dataset_outlined,
                    colorScheme.tertiaryContainer,
                        () {
                      if (onNavigateToTab != null) {
                        onNavigateToTab!(3);
                      }
                    },
                  ),
                  _buildActionChip(
                    context,
                    "WiFi Upload",
                    Icons.cloud_upload_outlined,
                    colorScheme.errorContainer,
                        () => _showWifiUploadDialog(context),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // STEM Tools Section
            Text(
              "STEM Tools",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            LayoutBuilder(
              builder: (context, constraints) {
                final int cols = (constraints.maxWidth ~/ 280).clamp(1, 4);
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: cols,
                  childAspectRatio: cols > 2 ? 3.2 : 2.6,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  children: [
                    ToolCard(
                      title: 'Smart Green House',
                      subtitle: 'Monitor plants',
                      icon: Icons.eco_outlined,
                      accentColor: colorScheme.primary,
                      onTap: () => _showToolDetail(context, 'Smart Green House'),
                    ),
                    ToolCard(
                      title: 'Smart City',
                      subtitle: 'Urban IoT solutions',
                      icon: Icons.location_city_outlined,
                      accentColor: Colors.blue,
                      onTap: () => _showToolDetail(context, 'Smart City'),
                    ),
                    ToolCard(
                      title: 'Smart Warehouse',
                      subtitle: 'Inventory & logistics',
                      icon: Icons.inventory_2_outlined,
                      accentColor: Colors.orange,
                      onTap: () => _showToolDetail(context, 'Smart Warehouse'),
                    ),
                    ToolCard(
                      title: 'Smart Home',
                      subtitle: 'Home automation',
                      icon: Icons.home_max_outlined,
                      accentColor: Colors.deepPurple,
                      onTap: () => _showToolDetail(context, 'Smart Home'),
                    ),
                    ToolCard(
                      title: 'Aerospace & Drone',
                      subtitle: 'Flight & navigation',
                      icon: Icons.flight,
                      accentColor: Colors.cyan,
                      onTap: () => _showToolDetail(context, 'Aerospace & Drone'),
                    ),
                    ToolCard(
                      title: 'STEAM Business',
                      subtitle: 'Product innovation',
                      icon: Icons.lightbulb,
                      accentColor: Colors.amber,
                      onTap: () => _showToolDetail(context, 'STEAM Business'),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 32),

            // Active Project Section
            Text(
              "Active Project",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),

            ActiveProjectCard(
              title: 'Smart Green House',
              subtitle: '28°C • 65% Humidity',
              onPressed: () {
                if (onNavigateToTab != null) {
                  onNavigateToTab!(2);
                }
              },
            ),

            const SizedBox(height: 32),

            // Recent Activity Section
            Text(
              "Recent Activity",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),

            const ActivityItem(
              title: 'Code uploaded to Smart Green House',
              time: '2 min ago',
              icon: Icons.code,
              color: Colors.green,
            ),
            const ActivityItem(
              title: 'Data logged: 150 sensor readings',
              time: '15 min ago',
              icon: Icons.dataset,
              color: Colors.blue,
            ),
            const ActivityItem(
              title: 'Monitoring started for Smart City',
              time: '1 hour ago',
              icon: Icons.sensors,
              color: Colors.teal,
            ),
            const ActivityItem(
              title: 'New device connected: Warehouse Node',
              time: '2 hours ago',
              icon: Icons.devices,
              color: Colors.blue,
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildActionChip(
      BuildContext context,
      String label,
      IconData icon,
      Color color,
      VoidCallback onPressed,
      ) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: ActionChip(
        avatar: Icon(icon, size: 18),
        label: Text(label),
        backgroundColor: color,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: onPressed,
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.notifications_outlined),
            SizedBox(width: 8),
            Expanded(
              child: Text('Notifications', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: CircleAvatar(
                child: Icon(Icons.check_circle, color: Colors.green),
              ),
              title: Text('Project Updated', overflow: TextOverflow.ellipsis),
              subtitle: Text('Smart Green House data synchronized',
                  overflow: TextOverflow.ellipsis),
              trailing: Text('2m ago'),
              contentPadding: EdgeInsets.zero,
            ),
            ListTile(
              leading: CircleAvatar(
                child: Icon(Icons.info, color: Colors.blue),
              ),
              title: Text('New Sensor Data', overflow: TextOverflow.ellipsis),
              subtitle: Text('Temperature: 28°C', overflow: TextOverflow.ellipsis),
              trailing: Text('5m ago'),
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.settings_outlined),
            SizedBox(width: 8),
            Expanded(
              child: Text('Settings', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.wifi),
              title: const Text('WiFi Connection', overflow: TextOverflow.ellipsis),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('WiFi settings opened')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.bluetooth),
              title: const Text('Bluetooth', overflow: TextOverflow.ellipsis),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Bluetooth settings opened')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text('Language', overflow: TextOverflow.ellipsis),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Language settings opened')),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showToolDetail(BuildContext context, String toolName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(toolName, overflow: TextOverflow.ellipsis),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Learn more about $toolName project module.'),
                const SizedBox(height: 16),
                const Text(
                  'Features:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                _buildFeatureRow('Visual programming interface'),
                const SizedBox(height: 4),
                _buildFeatureRow('Real-time sensor monitoring'),
                const SizedBox(height: 4),
                _buildFeatureRow('Data logging & analytics'),
                const SizedBox(height: 4),
                _buildFeatureRow('WiFi connectivity'),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Opening $toolName project...')),
              );
            },
            child: const Text('Start Project'),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('• ', style: TextStyle(height: 1.5)),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(height: 1.5),
          ),
        ),
      ],
    );
  }

  void _showWifiUploadDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.cloud_upload),
            SizedBox(width: 8),
            Expanded(
              child: Text('WiFi Upload', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Scanning for devices...'),
            SizedBox(height: 16),
            ListTile(
              leading: Icon(Icons.wifi),
              title: Text('STEM_Lab_5G', overflow: TextOverflow.ellipsis),
              subtitle: Text('Connected', overflow: TextOverflow.ellipsis),
              trailing: Icon(Icons.check_circle, color: Colors.green),
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Uploading code via WiFi...')),
              );
            },
            child: const Text('Upload'),
          ),
        ],
      ),
    );
  }
}