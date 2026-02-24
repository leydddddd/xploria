// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

// This file provides `DataLoggerScreen` for inclusion in the app.

class DataLoggerScreen extends StatelessWidget {
  const DataLoggerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 900;

        Widget centerContent = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Action Bar (Export & Filter) - centered above center column
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.file_download_outlined),
                  label: const Text("Export CSV"),
                ),
                const SizedBox(width: 12),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                  label: const Text('Clear'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Table / Records
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  // Header row (only visible on wide)
                  if (isWide)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Row(
                        children: const [
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Timestamp',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              'Sensor',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Value',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              'Unit',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          SizedBox(
                            width: 80,
                            child: Text(
                              'Status',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),

                  _buildLogRecordRow(
                    '09:41:23',
                    'Temperature',
                    '28.5',
                    '°C',
                    'normal',
                    Colors.green,
                    isWide,
                  ),
                  _buildLogRecordRow(
                    '09:41:22',
                    'Humidity',
                    '65.2',
                    '%',
                    'normal',
                    Colors.green,
                    isWide,
                  ),
                  _buildLogRecordRow(
                    '09:41:21',
                    'Light',
                    '850',
                    'lux',
                    'normal',
                    Colors.green,
                    isWide,
                  ),
                  _buildLogRecordRow(
                    '09:41:20',
                    'Soil Moisture',
                    '42.1',
                    '%',
                    'warning',
                    Colors.orange,
                    isWide,
                  ),
                  _buildLogRecordRow(
                    '09:41:19',
                    'CO2',
                    '420',
                    'ppm',
                    'normal',
                    Colors.green,
                    isWide,
                  ),
                ],
              ),
            ),
          ],
        );

        if (!isWide) {
          // Narrow: keep original vertical layout
          return Scaffold(
            appBar: AppBar(
              title: const Text(
                'Data Logger',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              actions: [
                IconButton.filledTonal(
                  onPressed: () {},
                  icon: const Icon(Icons.notifications_outlined),
                ),
              ],
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Statistics',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildStatChip(
                          'Avg Temp',
                          '27.8°C',
                          colorScheme.primaryContainer,
                        ),
                        _buildStatChip(
                          'Avg Hum',
                          '64.5%',
                          colorScheme.secondaryContainer,
                        ),
                        _buildStatChip(
                          'Total',
                          '12,450',
                          colorScheme.tertiaryContainer,
                        ),
                        _buildStatChip(
                          'Storage',
                          '2.4 MB',
                          colorScheme.surfaceContainerHighest,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Log Files',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      TextButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.add),
                        label: const Text('New'),
                      ),
                    ],
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFileCard(
                          'Smart Green House',
                          '1245 rec • 245 KB',
                          true,
                          colorScheme,
                        ),
                        _buildFileCard(
                          'Smart City',
                          '892 rec • 178 KB',
                          false,
                          colorScheme,
                        ),
                        _buildFileCard(
                          'Warehouse',
                          '2100 rec • 420 KB',
                          false,
                          colorScheme,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  centerContent,
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        }

        // Wide: three-column layout
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Data Logger',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            actions: [
              IconButton.filledTonal(
                onPressed: () {},
                icon: const Icon(Icons.notifications_outlined),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left: Log files
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 220,
                    maxWidth: 320,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Log Files',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          TextButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.add),
                            label: const Text('New'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView(
                          children: [
                            _buildFileListItem(
                              'Smart Green House',
                              '1245 rec • 245 KB',
                              true,
                              colorScheme,
                            ),
                            _buildFileListItem(
                              'Smart City',
                              '892 rec • 178 KB',
                              false,
                              colorScheme,
                            ),
                            _buildFileListItem(
                              'Warehouse',
                              '2100 rec • 420 KB',
                              false,
                              colorScheme,
                            ),
                            _buildFileListItem(
                              'Smart Home',
                              '430 rec • 120 KB',
                              false,
                              colorScheme,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 20),

                // Center: records / table
                Expanded(child: centerContent),

                const SizedBox(width: 20),

                // Right: statistics
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 220,
                    maxWidth: 320,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Statistics',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      _buildStatPanel('Avg Temperature', '27.8°C', colorScheme),
                      const SizedBox(height: 12),
                      _buildStatPanel('Avg Humidity', '64.5%', colorScheme),
                      const SizedBox(height: 12),
                      _buildStatPanel('Total Records', '12,450', colorScheme),
                      const SizedBox(height: 12),
                      _buildStatPanel('Storage Used', '2.4 MB', colorScheme),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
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
                  color: isSelected ? Colors.white70 : Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFileListItem(
    String title,
    String info,
    bool isSelected,
    ColorScheme colorScheme,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: isSelected ? 4 : 0,
        color: isSelected
            ? colorScheme.primary
            : colorScheme.surfaceContainerHighest.withAlpha(77),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: isSelected
              ? BorderSide.none
              : BorderSide(color: colorScheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(
                Icons.description_outlined,
                color: isSelected ? Colors.white : colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      info,
                      style: TextStyle(
                        fontSize: 11,
                        color: isSelected ? Colors.white70 : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatPanel(String title, String value, ColorScheme colorScheme) {
    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogRecordRow(
    String time,
    String sensor,
    String value,
    String unit,
    String status,
    Color statusColor,
    bool wide,
  ) {
    if (wide) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          children: [
            Expanded(flex: 2, child: Text(time)),
            Expanded(flex: 3, child: Text(sensor)),
            Expanded(
              flex: 2,
              child: Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(flex: 1, child: Text(unit)),
            SizedBox(
              width: 80,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: statusColor, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return _buildLogRecord(time, sensor, value, unit, status, statusColor);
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
                  color: statusColor.withOpacity(0.1),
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
