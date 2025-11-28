import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/sensor_provider.dart';
import '../widgets/sensor_card.dart';
import '../widgets/status_indicator.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Autism Assist'),
        actions: [
          Consumer<SensorProvider>(
            builder: (context, provider, child) {
              return IconButton(
                icon: Icon(provider.isConnected ? Icons.stop : Icons.play_arrow),
                onPressed: () {
                  if (provider.isConnected) {
                    provider.stopMockData();
                  } else {
                    provider.startMockData();
                  }
                },
              );
            },
          ),
        ],
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE3E7F1), Color(0xFFF6F8FC)],
          ),
        ),
        child: Consumer<SensorProvider>(
          builder: (context, provider, child) {
            final currentData = provider.currentData;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 32.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusIndicator(
                        status: currentData?.status ?? 'disconnected',
                        connectionStatus: provider.connectionStatus,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: SensorCard(
                              title: 'Heart Rate',
                              value: currentData?.heartRate.toString() ?? '--',
                              unit: 'BPM',
                              icon: Icons.favorite,
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: SensorCard(
                              title: 'SpO2',
                              value: currentData?.spO2.toString() ?? '--',
                              unit: '%',
                              icon: Icons.bloodtype,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: SensorCard(
                              title: 'GSR',
                              value: currentData?.gsrValue.toString() ?? '--',
                              unit: 'μS',
                              icon: Icons.electric_bolt,
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: SensorCard(
                              title: 'Movement',
                              value: currentData != null
                                  ? '${((currentData!.accelerationX.abs() + 
                                      currentData!.accelerationY.abs() + 
                                      currentData!.accelerationZ.abs()) / 3).toStringAsFixed(2)}'
                                  : '--',
                              unit: 'g',
                              icon: Icons.directions_walk,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Card(
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Historical Data',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 220,
                                child: LineChart(
                                  LineChartData(
                                    gridData: const FlGridData(show: false),
                                    titlesData: const FlTitlesData(show: false),
                                    borderData: FlBorderData(show: false),
                                    lineBarsData: [
                                      LineChartBarData(
                                        spots: provider.historicalData
                                            .asMap()
                                            .entries
                                            .map((e) => FlSpot(
                                                  e.key.toDouble(),
                                                  e.value.heartRate.toDouble(),
                                                ))
                                            .toList(),
                                        isCurved: true,
                                        color: Theme.of(context).colorScheme.primary,
                                        barWidth: 3,
                                        belowBarData: BarAreaData(
                                          show: true,
                                          color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                                        ),
                                        dotData: const FlDotData(show: false),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
} 