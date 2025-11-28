import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/device_provider.dart';
import '../widgets/sensor_card.dart';
import '../widgets/heart_rate_chart.dart';
import '../widgets/motion_chart.dart';
import '../widgets/status_indicator.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Harmony Guardian',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
        elevation: 0,
      ),
      body: Consumer<DeviceProvider>(
        builder: (context, provider, child) {
          final data = provider.currentData;
          final isConnected = provider.isConnected;

          return RefreshIndicator(
            onRefresh: () => provider.fetchData(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Indicator
                  StatusIndicator(
                    isConnected: isConnected,
                    connectionStatus: provider.connectionStatus,
                    deviceIp: provider.deviceIp,
                  ),
                  const SizedBox(height: 24),

                  // Sensor Cards Grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.1,
                    children: [
                      SensorCard(
                        title: 'Heart Rate',
                        value: data?.heartRate.toString() ?? '--',
                        unit: 'BPM',
                        icon: Icons.favorite,
                        color: const Color(0xFFff6b6b),
                        alert: data?.stressDetected ?? false,
                        subtitle: data != null && data.sensorDetecting
                            ? 'IR: ${(data.irValue / 1000).toStringAsFixed(1)}k'
                            : 'Place finger',
                      ),
                      SensorCard(
                        title: 'SpO2',
                        value: data?.spo2.toString() ?? '--',
                        unit: '%',
                        icon: Icons.bloodtype,
                        color: const Color(0xFF4ecdc4),
                      ),
                      SensorCard(
                        title: 'Motion',
                        value: data != null
                            ? data.motion.toStringAsFixed(1)
                            : '--',
                        unit: 'm/s²',
                        icon: Icons.directions_walk,
                        color: const Color(0xFFa8edea),
                        alert: data?.stimmingDetected ?? false,
                      ),
                      SensorCard(
                        title: 'GSR',
                        value: data?.gsr.toString() ?? '--',
                        unit: 'ADC',
                        icon: Icons.electric_bolt,
                        color: const Color(0xFFffecd2),
                        subtitle: 'Not connected',
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Charts
                  if (data != null && data.heartRate > 0)
                    HeartRateChart(history: provider.history),
                  const SizedBox(height: 16),
                  MotionChart(history: provider.history),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

