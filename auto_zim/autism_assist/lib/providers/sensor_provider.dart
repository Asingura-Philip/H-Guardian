import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/sensor_data.dart';

class SensorProvider with ChangeNotifier {
  Timer? _mockDataTimer;
  final Box<SensorData> _sensorDataBox = Hive.box<SensorData>('sensorData');
  
  SensorData? _currentData;
  bool _isConnected = false;
  String _connectionStatus = 'Disconnected';

  SensorData? get currentData => _currentData;
  bool get isConnected => _isConnected;
  String get connectionStatus => _connectionStatus;
  List<SensorData> get historicalData => _sensorDataBox.values.toList();

  void startMockData() {
    _mockDataTimer?.cancel();
    _mockDataTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _generateMockData();
    });
    _isConnected = true;
    _connectionStatus = 'Connected (Mock)';
    notifyListeners();
  }

  void stopMockData() {
    _mockDataTimer?.cancel();
    _isConnected = false;
    _connectionStatus = 'Disconnected';
    notifyListeners();
  }

  void _generateMockData() {
    final random = DateTime.now().millisecondsSinceEpoch % 100;
    
    _currentData = SensorData(
      timestamp: DateTime.now(),
      gsrValue: 200 + random * 2, // Mock GSR value
      heartRate: 60 + (random % 40), // Mock heart rate
      spO2: 95 + (random % 5), // Mock SpO2
      accelerationX: (random - 50) / 10, // Mock acceleration
      accelerationY: (random - 50) / 10,
      accelerationZ: (random - 50) / 10,
      status: _determineStatus(random),
    );

    _sensorDataBox.add(_currentData!);
    notifyListeners();
  }

  String _determineStatus(int random) {
    if (random < 30) return 'calm';
    if (random < 70) return 'stress';
    return 'movement';
  }

  void clearHistoricalData() {
    _sensorDataBox.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _mockDataTimer?.cancel();
    super.dispose();
  }
} 