import 'package:flutter/material.dart';

/// Logging Screen - Data logging with log files, timestamps, and statistics
class LoggingScreen extends StatelessWidget {
  const LoggingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Data Log',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: false,
        actions: [
          IconButton.filledTonal(
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined),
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

            // Statistics Section
            Text("Statistics", style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildStatChip(
                    "Avg Temp",
                    "27.8°C",
                    colorScheme.primaryContainer,
                  ),
                  _buildStatChip(
                    "Avg Hum",
                    "64.5%",
                    colorScheme.secondaryContainer,
                  ),
                  _buildStatChip(
                    "Total",
                    "12,450",
                    colorScheme.tertiaryContainer,
                  ),
                  _buildStatChip(
                    "Storage",
                    "2.4 MB",
                    colorScheme.surfaceContainerHighest,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Log Files Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Log Files",
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add),
                  label: const Text("New"),
                ),
              ],
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFileCard(
                    "Smart Green House",
                    "1245 rec • 245 KB",
                    true,
                    colorScheme,
                  ),
                  _buildFileCard(
                    "Smart City",
                    "892 rec • 178 KB",
                    false,
                    colorScheme,
                  ),
                  _buildFileCard(
                    "Warehouse",
                    "2100 rec • 420 KB",
                    false,
                    colorScheme,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Action Bar
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.file_download_outlined),
                    label: const Text("Export CSV"),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Data Records List
            Text(
              "Recent Records",
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            _buildLogRecord(
              "09:41:23",
              "Temperature",
              "28.5",
              "°C",
              "normal",
              Colors.green,
            ),
            _buildLogRecord(
              "09:41:22",
              "Humidity",
              "65.2",
              "%",
              "normal",
              Colors.green,
            ),
            _buildLogRecord(
              "09:41:21",
              "Light",
              "850",
              "lux",
              "normal",
              Colors.green,
            ),
            _buildLogRecord(
              "09:41:20",
              "Soil Moisture",
              "42.1",
              "%",
              "warning",
              Colors.orange,
            ),
            _buildLogRecord(
              "09:41:19",
              "CO2",
              "420",
              "ppm",
              "normal",
              Colors.green,
            ),
            _buildLogRecord(
              "09:41:18",
              "Power",
              "12.3",
              "W",
              "normal",
              Colors.green,
            ),
            _buildLogRecord(
              "09:41:17",
              "Motion",
              "Detected",
              "",
              "normal",
              Colors.blue,
            ),
            _buildLogRecord(
              "09:41:16",
              "Door",
              "Closed",
              "",
              "normal",
              Colors.green,
            ),
            _buildLogRecord(
              "09:41:15",
              "Air Quality",
              "Good",
              "",
              "normal",
              Colors.green,
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip(String label, String value, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildFileCard(
    String title,
    String info,
    bool isSelected,
    ColorScheme colorScheme,
  ) {
    return Container(
      width: 180,
      margin: const EdgeInsets.only(right: 12),
      child: Card(
        elevation: isSelected ? 4 : 0,
        color: isSelected
            ? colorScheme.primary
            : colorScheme.surfaceContainerHighest.withAlpha(77),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: isSelected
              ? BorderSide.none
              : BorderSide(color: colorScheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.description_outlined,
                color: isSelected ? Colors.white : colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : null,
                ),
              ),
              Text(
                info,
                style: TextStyle(
                  fontSize: 11,
                  color: isSelected
                      ? Colors.white.withAlpha(179)
                      : Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogRecord(
    String time,
    String sensor,
    String value,
    String unit,
    String status,
    Color statusColor,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                time,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(sensor, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "$value $unit",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(26),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
