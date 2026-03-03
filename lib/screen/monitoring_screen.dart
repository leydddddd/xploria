import 'package:flutter/material.dart';

/// Monitoring Screen - IoT device monitoring with real-time data and alerts
class MonitoringScreen extends StatefulWidget {
  const MonitoringScreen({super.key});

  @override
  State<MonitoringScreen> createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends State<MonitoringScreen> {
  String _selectedModule = 'Smart Green House';
  bool _isMonitoring = true;

  final List<Map<String, dynamic>> _devices = [
    {
      'name': 'Smart Green House',
      'icon': Icons.eco,
      'status': 'online',
      'module': 'greenhouse',
    },
    {
      'name': 'Smart City Hub',
      'icon': Icons.hub,
      'status': 'online',
      'module': 'city',
    },
    {
      'name': 'Warehouse Node',
      'icon': Icons.warehouse,
      'status': 'offline',
      'module': 'warehouse',
    },
  ];

  final List<Map<String, dynamic>> _alerts = [
    {
      'message': 'High temperature detected',
      'time': '2m ago',
      'icon': Icons.warning_amber_rounded,
      'color': Colors.red,
    },
    {
      'message': 'Sensor offline',
      'time': '15m ago',
      'icon': Icons.link_off,
      'color': Colors.grey,
    },
    {
      'message': 'Data synced',
      'time': '30m ago',
      'icon': Icons.sync,
      'color': Colors.green,
    },
    {
      'message': 'Code uploaded successfully',
      'time': '1h ago',
      'icon': Icons.cloud_done,
      'color': Colors.blue,
    },
  ];

  final List<Map<String, dynamic>> _sensorData = [
    {
      'label': 'Temperature',
      'value': '28°C',
      'icon': Icons.thermostat,
      'color': Colors.orange,
    },
    {
      'label': 'Humidity',
      'value': '65%',
      'icon': Icons.water_drop,
      'color': Colors.blue,
    },
    {
      'label': 'Light',
      'value': '850 lux',
      'icon': Icons.light_mode,
      'color': Colors.amber,
    },
    {
      'label': 'Power',
      'value': '12.5W',
      'icon': Icons.bolt,
      'color': Colors.purple,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final isNarrow = MediaQuery.of(context).size.width < 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Monitoring',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: false,
        actions: [
          IconButton.filledTonal(
            onPressed: () {
              _showNotifications(context);
            },
            icon: const Icon(Icons.notifications_outlined),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () {
              _showSettings(context);
            },
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Center(
              child: Text(
                _isMonitoring ? 'Running' : 'Paused',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
        ],
      ),
      drawer: isNarrow
          ? Drawer(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Devices',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              ..._devices.map((device) {
                final isSelected = _selectedModule == device['module'];
                return ListTile(
                  dense: true,
                  selected: isSelected,
                  leading: Icon(
                    device['icon'] as IconData,
                    size: 20,
                    color: isSelected ? colorScheme.primary : null,
                  ),
                  title: Text(
                    device['name'] as String,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  trailing: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: device['status'] == 'online'
                          ? Colors.green
                          : Colors.grey,
                      shape: BoxShape.circle,
                    ),
                  ),
                  onTap: () {
                    setState(() {
                      _selectedModule = device['module'] as String;
                    });
                    Navigator.of(context).maybePop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Switched to ${device['name']}'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                );
              }).toList(),
              const Divider(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Alerts',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              ..._alerts.map((alert) {
                return ListTile(
                  dense: true,
                  leading: Icon(
                    alert['icon'] as IconData,
                    color: alert['color'] as Color,
                    size: 20,
                  ),
                  title: Text(
                    alert['message'] as String,
                    style: const TextStyle(fontSize: 12),
                  ),
                  subtitle: Text(
                    alert['time'] as String,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                  ),
                  onTap: () {
                    _showAlertDetail(context, alert);
                  },
                );
              }).toList(),
            ],
          ),
        ),
      )
          : null,
      body: LayoutBuilder(
        builder: (context, outer) {
          if (isNarrow) {
            return _buildCenterContent(colorScheme);
          }

          // Wide layout: side panels + center
          return Row(
            children: [
              // Left: Devices List (constrained)
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 160, maxWidth: 300),
                child: Container(
                  color: colorScheme.surfaceContainerHighest,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Devices',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.builder(
                          itemCount: _devices.length,
                          itemBuilder: (context, index) {
                            final device = _devices[index];
                            final isSelected =
                                _selectedModule == device['module'];
                            return ListTile(
                              dense: true,
                              selected: isSelected,
                              leading: Icon(
                                device['icon'] as IconData,
                                size: 20,
                                color: isSelected ? colorScheme.primary : null,
                              ),
                              title: Text(
                                device['name'] as String,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                              trailing: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: device['status'] == 'online'
                                      ? Colors.green
                                      : Colors.grey,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              onTap: () {
                                setState(() {
                                  _selectedModule = device['module'] as String;
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Switched to ${device['name']}'),
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Center
              Expanded(child: _buildCenterContent(colorScheme)),

              // Right: Alerts (constrained)
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 160, maxWidth: 340),
                child: Container(
                  color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Alerts',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.builder(
                          itemCount: _alerts.length,
                          itemBuilder: (context, index) {
                            final alert = _alerts[index];
                            return Card(
                              elevation: 0,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              child: ListTile(
                                dense: true,
                                leading: Icon(
                                  alert['icon'] as IconData,
                                  color: alert['color'] as Color,
                                  size: 20,
                                ),
                                title: Text(
                                  alert['message'] as String,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                subtitle: Text(
                                  alert['time'] as String,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                onTap: () {
                                  _showAlertDetail(context, alert);
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCenterContent(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final int gridCount = (constraints.maxWidth ~/ 280).clamp(1, 4);
          final double graphHeight = constraints.maxHeight > 600 ? 200 : 140;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Real-time Data',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // Sensor Cards Grid (responsive columns)
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: gridCount,
                  childAspectRatio: gridCount > 2 ? 3.2 : 2.6,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  children: _sensorData.map((sensor) {
                    return _buildSensorCard(
                      sensor['label'] as String,
                      sensor['value'] as String,
                      sensor['icon'] as IconData,
                      sensor['color'] as Color,
                    );
                  }).toList(),
                ),

                const SizedBox(height: 24),

                // Graph Section
                Text(
                  'Data Graph',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Container(
                  height: graphHeight,
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(15, (index) {
                      final heights = [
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
                      ];
                      final height = heights[index].toDouble();
                      return Container(
                        width: 16,
                        height: height,
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 24),

                // Control Buttons
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          setState(() {
                            _isMonitoring = true;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Monitoring started'),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                        icon: const Icon(Icons.play_arrow),
                        label: const Text("Run"),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: () {
                          setState(() {
                            _isMonitoring = false;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Monitoring paused'),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                        icon: const Icon(Icons.pause),
                        label: const Text("Pause"),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: () {
                        setState(() {
                          _isMonitoring = false;
                        });
                        _showStopConfirmation(context);
                      },
                      icon: const Icon(Icons.stop),
                      style: IconButton.styleFrom(
                        backgroundColor: colorScheme.error,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSensorCard(
      String label,
      String value,
      IconData icon,
      Color color,
      ) {
    return InkWell(
      onTap: () {
        _showSensorDetail(context, label, value, icon, color);
      },
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: double.infinity,
        child: Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Colors.black12),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        value,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper functions
  void _showNotifications(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.notifications_outlined),
            SizedBox(width: 8),
            Text('Monitoring Alerts'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _alerts.map((alert) {
            return ListTile(
              leading: Icon(
                alert['icon'] as IconData,
                color: alert['color'] as Color,
              ),
              title: Text(alert['message'] as String),
              subtitle: Text(alert['time'] as String),
              onTap: () {
                Navigator.pop(context);
                _showAlertDetail(context, alert);
              },
            );
          }).toList(),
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
          children: [Icon(Icons.settings_outlined), SizedBox(width: 8), Text('Monitor Settings')],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('Refresh Rate'),
              trailing: const Text('1s'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Refresh rate settings')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.device_hub),
              title: const Text('Device Management'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Device management opened')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications_active),
              title: const Text('Alert Preferences'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Alert preferences opened')),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showSensorDetail(BuildContext context, String label, String value, IconData icon, Color color) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 8),
            Text(label),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Current Value',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            const ListTile(
              dense: true,
              title: Text('Min Value'),
              trailing: Text('22°C', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const ListTile(
              dense: true,
              title: Text('Max Value'),
              trailing: Text('35°C', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const ListTile(
              dense: true,
              title: Text('Average'),
              trailing: Text('27.5°C', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showAlertDetail(BuildContext context, Map<String, dynamic> alert) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(alert['icon'] as IconData, color: alert['color'] as Color),
            const SizedBox(width: 8),
            const Text('Alert Detail'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              alert['message'] as String,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Time: ${alert['time']}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            const Text('Details:'),
            const SizedBox(height: 8),
            Text(
              'This alert was triggered by sensor readings exceeding normal thresholds. Check device status for more information.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Dismiss')),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Alert acknowledged')),
              );
            },
            child: const Text('Acknowledge'),
          ),
        ],
      ),
    );
  }

  void _showStopConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Stop Monitoring'),
        content: const Text('Are you sure you want to stop monitoring all devices?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Monitoring stopped')),
              );
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Stop'),
          ),
        ],
      ),
    );
  }
}