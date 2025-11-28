import 'dart:async';
import 'dart:convert';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const HarmonyGuardianApp());
}

class HarmonyGuardianApp extends StatelessWidget {
  const HarmonyGuardianApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Harmony Guardian Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6C63FF)),
        useMaterial3: true,
      ),
      home: const DashboardPage(),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final TextEditingController _baseUrlController =
      TextEditingController(text: 'http://192.168.1.100');
  final TextEditingController _hrThresholdController =
      TextEditingController(text: '110');
  final TextEditingController _motionThresholdController =
      TextEditingController(text: '15.0');

  DashboardData? _data;
  StatusData? _status;
  String? _errorMessage;
  Timer? _pollTimer;
  bool _isUpdatingThresholds = false;
  int _sampleIndex = 0;
  final List<FlSpot> _heartRateHistory = [];
  final List<FlSpot> _motionHistory = [];

  @override
  void initState() {
    super.initState();
    _fetchStatus();
    _startPolling();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _baseUrlController.dispose();
    _hrThresholdController.dispose();
    _motionThresholdController.dispose();
    super.dispose();
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _fetchData();
    });
  }

  Uri _buildUri(String path) {
    final base = _baseUrlController.text.trim().replaceAll(RegExp(r'/+$'), '');
    return Uri.parse('$base/$path');
  }

  Future<void> _fetchStatus() async {
    try {
      final response = await http.get(_buildUri('api/status')).timeout(
        const Duration(seconds: 3),
      );
      if (response.statusCode == 200) {
        final parsed = StatusData.fromJson(jsonDecode(response.body));
        setState(() {
          _status = parsed;
          _hrThresholdController.text = parsed.hrThreshold.toString();
          _motionThresholdController.text =
              parsed.motionThreshold.toStringAsFixed(1);
          _errorMessage = null;
        });
      } else {
        setState(() {
          _errorMessage = 'Status request failed (${response.statusCode})';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Unable to reach device: $e';
        _status = null;
      });
    }
  }

  Future<void> _fetchData() async {
    try {
      final response = await http.get(_buildUri('api/data')).timeout(
        const Duration(seconds: 3),
      );
      if (response.statusCode == 200) {
        final dashboardData = DashboardData.fromJson(jsonDecode(response.body));
        setState(() {
          _data = dashboardData;
          _errorMessage = null;
          _appendHistory(dashboardData);
        });
      } else {
        setState(() {
          _errorMessage = 'Data request failed (${response.statusCode})';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Unable to reach device: $e';
        _data = null;
      });
    }
  }

  void _appendHistory(DashboardData data) {
    const maxPoints = 60;
    final hrPoint = FlSpot(_sampleIndex.toDouble(), data.heartRate.toDouble());
    final motionPoint = FlSpot(_sampleIndex.toDouble(), data.motion);
    _sampleIndex++;
    _heartRateHistory.add(hrPoint);
    _motionHistory.add(motionPoint);
    if (_heartRateHistory.length > maxPoints) {
      _heartRateHistory.removeAt(0);
    }
    if (_motionHistory.length > maxPoints) {
      _motionHistory.removeAt(0);
    }
  }

  Future<void> _updateThresholds() async {
    final hr = int.tryParse(_hrThresholdController.text.trim());
    final motion = double.tryParse(_motionThresholdController.text.trim());
    if (hr == null || motion == null) {
      setState(() {
        _errorMessage = 'Enter valid numbers for thresholds.';
      });
      return;
    }

    setState(() {
      _isUpdatingThresholds = true;
    });

    try {
      final response = await http
          .post(
            _buildUri('api/thresholds'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'hrThreshold': hr,
              'motionThreshold': motion,
            }),
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        setState(() {
          _errorMessage = null;
        });
        _fetchStatus();
      } else {
        setState(() {
          _errorMessage =
              'Failed to update thresholds (${response.statusCode})';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Unable to update thresholds: $e';
      });
    } finally {
      setState(() {
        _isUpdatingThresholds = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = _data?.state ?? 'unknown';
    final isEmergency = state.toLowerCase() == 'emergency';
    final isWarning = state.toLowerCase() == 'warning';
    final connectionHealthy = _status != null && _errorMessage == null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Harmony Guardian Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh now',
            onPressed: () {
              _fetchStatus();
              _fetchData();
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ConnectionCard(
                controller: _baseUrlController,
                connectionHealthy: connectionHealthy,
                status: _status,
                onApply: () {
                  _fetchStatus();
                  _startPolling();
                },
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _MetricCard(
                    title: 'Heart Rate',
                    value: _data?.heartRateLabel ?? '--',
                    subtitle: 'BPM',
                    icon: Icons.favorite,
                    color: Colors.pinkAccent,
                  ),
                  _MetricCard(
                    title: 'SpO₂',
                    value: _data?.spo2Label ?? '--',
                    subtitle: '%',
                    icon: Icons.bloodtype,
                    color: Colors.cyanAccent,
                  ),
                  _MetricCard(
                    title: 'Motion',
                    value: _data?.motionLabel ?? '--',
                    subtitle: 'm/s²',
                    icon: Icons.directions_run,
                    color: Colors.amberAccent,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _ConditionBanner(
                state: state,
                isWarning: isWarning,
                isEmergency: isEmergency,
                message: _data?.conditionMessage ??
                    (_errorMessage ?? 'Waiting for sensor data...'),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _ChartCard(
                    title: 'Heart Rate Trend',
                    color: Colors.pinkAccent,
                    spots: _heartRateHistory,
                    minY: 40,
                    maxY: 180,
                  ),
                  _ChartCard(
                    title: 'Motion Activity',
                    color: Colors.lightBlueAccent,
                    spots: _motionHistory,
                    minY: 0,
                    maxY: 40,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _ThresholdCard(
                hrController: _hrThresholdController,
                motionController: _motionThresholdController,
                updating: _isUpdatingThresholds,
                onSave: _updateThresholds,
              ),
              const SizedBox(height: 16),
              if (_errorMessage != null)
                Card(
                  color: Colors.red.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Icon(Icons.error, color: Colors.red.shade700),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(color: Colors.red.shade700),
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
  }
}

class DashboardData {
  DashboardData({
    required this.heartRate,
    required this.spo2,
    required this.motion,
    required this.state,
    required this.stimmingDetected,
    required this.stressDetected,
    required this.alertActive,
    required this.timestamp,
  });

  final int heartRate;
  final int spo2;
  final double motion;
  final String state;
  final bool stimmingDetected;
  final bool stressDetected;
  final bool alertActive;
  final int timestamp;

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    String resolvedState = (json['state'] ?? '').toString();
    if (resolvedState.isEmpty) {
      final alert = json['alertActive'] == true;
      final stress = json['stressDetected'] == true;
      resolvedState = alert
          ? 'emergency'
          : (stress ? 'warning' : 'normal');
    }

    return DashboardData(
      heartRate: (json['heartRate'] ?? 0) as int,
      spo2: (json['spo2'] ?? 0) as int,
      motion: (json['motion'] as num?)?.toDouble() ?? 0,
      state: resolvedState,
      stimmingDetected: json['stimmingDetected'] == true,
      stressDetected: json['stressDetected'] == true,
      alertActive: json['alertActive'] == true,
      timestamp: (json['timestamp'] ?? 0) as int,
    );
  }

  String get heartRateLabel =>
      heartRate > 0 ? heartRate.toString() : '--';
  String get spo2Label =>
      spo2 > 0 ? spo2.toString() : '--';
  String get motionLabel => motion.toStringAsFixed(1);

  String get conditionMessage {
    switch (state.toLowerCase()) {
      case 'emergency':
        return 'Emergency response active';
      case 'warning':
        return 'Warning – monitor wearer closely';
      case 'normal':
        return 'Stable vitals';
      default:
        return 'Awaiting data';
    }
  }
}

class StatusData {
  StatusData({
    required this.wifiConnected,
    required this.ipAddress,
    required this.rssi,
    required this.uptimeSeconds,
    required this.hrThreshold,
    required this.gsrThreshold,
    required this.motionThreshold,
  });

  final bool wifiConnected;
  final String ipAddress;
  final double rssi;
  final int uptimeSeconds;
  final int hrThreshold;
  final int gsrThreshold;
  final double motionThreshold;

  factory StatusData.fromJson(Map<String, dynamic> json) {
    return StatusData(
      wifiConnected: json['wifiConnected'] == true,
      ipAddress: json['ipAddress']?.toString() ?? '0.0.0.0',
      rssi: (json['rssi'] as num?)?.toDouble() ?? 0,
      uptimeSeconds: (json['uptime'] ?? 0) as int,
      hrThreshold: (json['hrThreshold'] ?? 0) as int,
      gsrThreshold: (json['gsrThreshold'] ?? 0) as int,
      motionThreshold: (json['motionThreshold'] as num?)?.toDouble() ?? 0,
    );
  }
}

class _ConnectionCard extends StatelessWidget {
  const _ConnectionCard({
    required this.controller,
    required this.connectionHealthy,
    required this.onApply,
    required this.status,
  });

  final TextEditingController controller;
  final bool connectionHealthy;
  final StatusData? status;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Device Endpoint',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                Chip(
                  backgroundColor:
                      connectionHealthy ? Colors.green.shade100 : Colors.red.shade100,
                  label: Text(connectionHealthy ? 'Connected' : 'Disconnected'),
                  avatar: Icon(
                    connectionHealthy ? Icons.check_circle : Icons.error,
                    color: connectionHealthy ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'ESP8266 Base URL (e.g. http://192.168.1.120)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: onApply,
                  icon: const Icon(Icons.link),
                  label: const Text('Connect'),
                ),
                const SizedBox(width: 16),
                if (status != null)
                  Text(
                    'IP: ${status!.ipAddress} • RSSI: ${status!.rssi.toStringAsFixed(0)}dBm',
                    style: const TextStyle(fontSize: 13),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: Card(
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color.withOpacity(0.2),
                    child: Icon(icon, color: color),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConditionBanner extends StatelessWidget {
  const _ConditionBanner({
    required this.state,
    required this.isWarning,
    required this.isEmergency,
    required this.message,
  });

  final String state;
  final bool isWarning;
  final bool isEmergency;
  final String message;

  @override
  Widget build(BuildContext context) {
    Color bgColor = Colors.green.shade100;
    Color textColor = Colors.green.shade900;
    IconData icon = Icons.check_circle;

    if (isWarning) {
      bgColor = Colors.amber.shade100;
      textColor = Colors.amber.shade900;
      icon = Icons.warning_amber;
    } else if (isEmergency) {
      bgColor = Colors.red.shade100;
      textColor = Colors.red.shade900;
      icon = Icons.dangerous;
    }

    return Card(
      color: bgColor,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, color: textColor),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.toUpperCase(),
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  message,
                  style: TextStyle(color: textColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.color,
    required this.spots,
    required this.minY,
    required this.maxY,
  });

  final String title;
  final Color color;
  final List<FlSpot> spots;
  final double minY;
  final double maxY;

  @override
  Widget build(BuildContext context) {
    final chartSpots = spots.isNotEmpty ? spots : [const FlSpot(0, 0)];

    return SizedBox(
      width: 520,
      height: 260,
      child: Card(
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: LineChart(
                  LineChartData(
                    minY: minY,
                    maxY: maxY,
                    gridData: FlGridData(show: true),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 24,
                          interval: 10,
                          getTitlesWidget: (value, meta) {
                            return Text(
                              value.toInt().toString(),
                              style: const TextStyle(fontSize: 10),
                            );
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: (maxY - minY) / 4,
                          reservedSize: 32,
                          getTitlesWidget: (value, _) => Text(
                            value.toInt().toString(),
                            style: const TextStyle(fontSize: 10),
                          ),
                        ),
                      ),
                      topTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        isCurved: true,
                        color: color,
                        barWidth: 3,
                        dotData: FlDotData(show: false),
                        belowBarData: BarAreaData(
                          show: true,
                          color: color.withOpacity(0.15),
                        ),
                        spots: chartSpots,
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
  }
}

class _ThresholdCard extends StatelessWidget {
  const _ThresholdCard({
    required this.hrController,
    required this.motionController,
    required this.updating,
    required this.onSave,
  });

  final TextEditingController hrController;
  final TextEditingController motionController;
  final bool updating;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Thresholds',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                SizedBox(
                  width: 220,
                  child: TextField(
                    controller: hrController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Heart Rate Threshold (BPM)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(
                  width: 220,
                  child: TextField(
                    controller: motionController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Motion Threshold (m/s²)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: updating ? null : onSave,
                  icon: updating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: const Text('Save Thresholds'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
