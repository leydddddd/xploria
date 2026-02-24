import 'package:flutter/material.dart';

// The main function is the entry point of the Flutter application.
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IoT Monitoring App',
      theme: ThemeData(
        colorSchemeSeed: Colors.deepPurple, // A nice color scheme for the app
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system, // Use system theme preference
      home: const MonitorScreen(),
      debugShowCheckedModeBanner: false, // Hide the debug banner
    );
  }
}

class MonitorScreen extends StatelessWidget {
  const MonitorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'IoT Monitoring',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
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
            Text(
              "Devices",
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Devices Horizontal List
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildDeviceChip(
                    "Smart Green House",
                    Icons.eco,
                    true,
                    colorScheme.primaryContainer,
                  ),
                  _buildDeviceChip(
                    "Smart City Hub",
                    Icons.hub,
                    true,
                    colorScheme.secondaryContainer,
                  ),
                  _buildDeviceChip(
                    "Warehouse Node",
                    Icons.warehouse,
                    false,
                    colorScheme.surfaceContainerHighest,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Sensor Overview Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.4,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                _buildSensorCard(
                  "Temperature",
                  "28°C",
                  Icons.thermostat,
                  Colors.orange,
                ),
                _buildSensorCard(
                  "Humidity",
                  "65%",
                  Icons.water_drop,
                  Colors.blue,
                ),
                _buildSensorCard(
                  "Light",
                  "850 lux",
                  Icons.light_mode,
                  Colors.amber,
                ),
                _buildSensorCard("Power", "12.5W", Icons.bolt, Colors.purple),
              ],
            ),

            const SizedBox(height: 24),

            // Real-time Data Chart Section
            Text(
              "Real-time Data",
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 0,
              // ignore: deprecated_member_use
              color: colorScheme.surfaceContainerHighest.withAlpha(77),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Container(
                height: 200,
                padding: const EdgeInsets.all(20),
                width: double.infinity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(15, (index) {
                    // Mock bar chart
                    double height = [
                      40,
                      60,
                      45,
                      80,
                      50,
                      90,
                      70,
                      85,
                      60,
                      95,
                      55,
                      75,
                      65,
                      85,
                      40,
                    ][index].toDouble();
                    return Container(
                      width: 12,
                      height: height,
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Control Buttons
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.play_arrow),
                    label: const Text("Run All"),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () {},
                    icon: const Icon(Icons.pause),
                    label: const Text("Pause"),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () {},
                  icon: const Icon(Icons.stop),
                  style: IconButton.styleFrom(
                    backgroundColor: colorScheme.error,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),
            Text(
              "Alerts",
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Alerts List
            _buildAlertItem(
              "High temperature detected",
              "2m ago",
              Icons.warning_amber_rounded,
              colorScheme.error,
            ),
            _buildAlertItem(
              "Sensor offline",
              "15m ago",
              Icons.link_off,
              Colors.grey,
            ),
            _buildAlertItem(
              "Data synced",
              "30m ago",
              Icons.sync,
              colorScheme.primary,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceChip(
    String name,
    IconData icon,
    bool isOnline,
    Color bgColor,
  ) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: FilterChip(
        avatar: Icon(icon, size: 18),
        label: Text(name),
        onSelected: (val) {},
        selected: isOnline,
        showCheckmark: false,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _buildSensorCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Colors.black12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertItem(String msg, String time, IconData icon, Color color) {
    return Card(
      elevation: 0,
      color: Colors.transparent,
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(msg, style: const TextStyle(fontSize: 14)),
        subtitle: Text(time, style: const TextStyle(fontSize: 12)),
        contentPadding: EdgeInsets.zero,
      ),
    );
  }
}
