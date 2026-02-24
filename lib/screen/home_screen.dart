import 'package:flutter/material.dart';
import 'widgets/tool_card.dart';
import 'widgets/active_project_card.dart';
import 'widgets/activity_item.dart';

/// Home Screen - Main dashboard with STEM Tools, Active Project, and Recent Activity
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () {},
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
                    "Visual Code",
                    Icons.terminal,
                    colorScheme.primaryContainer,
                  ),
                  _buildActionChip(
                    "IoT Monitor",
                    Icons.analytics_outlined,
                    colorScheme.secondaryContainer,
                  ),
                  _buildActionChip(
                    "Data Log",
                    Icons.dataset_outlined,
                    colorScheme.tertiaryContainer,
                  ),
                  _buildActionChip(
                    "WiFi Upload",
                    Icons.cloud_upload_outlined,
                    colorScheme.errorContainer,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // STEM Tools Section
            Text(
              "STEM Tools",
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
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
                    ),
                    ToolCard(
                      title: 'Smart City',
                      subtitle: 'Urban IoT solutions',
                      icon: Icons.location_city_outlined,
                      accentColor: Colors.blue,
                    ),
                    ToolCard(
                      title: 'Smart Warehouse',
                      subtitle: 'Inventory & logistics',
                      icon: Icons.inventory_2_outlined,
                      accentColor: Colors.orange,
                    ),
                    ToolCard(
                      title: 'Smart Home',
                      subtitle: 'Home automation',
                      icon: Icons.home_max_outlined,
                      accentColor: Colors.deepPurple,
                    ),
                    ToolCard(
                      title: 'Aerospace & Drone',
                      subtitle: 'Flight & navigation',
                      icon: Icons.flight,
                      accentColor: Colors.cyan,
                    ),
                    ToolCard(
                      title: 'STEAM Business',
                      subtitle: 'Product innovation',
                      icon: Icons.lightbulb,
                      accentColor: Colors.amber,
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

            const ActiveProjectCard(
              title: 'Smart Green House',
              subtitle: '28°C • 65% Humidity',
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

  // UI helper widgets moved to `lib/screen/widgets/` (ToolCard, ActiveProjectCard, ActivityItem)
}
