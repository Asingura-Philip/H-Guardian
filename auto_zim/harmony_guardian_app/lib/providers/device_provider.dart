import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/device_data.dart';
import '../services/api_service.dart';

class DeviceProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  DeviceData? _currentData;
  bool _isConnected = false;
  String _connectionStatus = 'Disconnected';
  String _deviceIp = ApiService.defaultIp;
  List<DeviceData> _history = [];
  static const int maxHistorySize = 100;

  DeviceData? get currentData => _currentData;
  bool get isConnected => _isConnected;
  String get connectionStatus => _connectionStatus;
  String get deviceIp => _deviceIp;
  List<DeviceData> get history => _history;

  Timer? _updateTimer;

  DeviceProvider() {
    loadSavedIp();
    startPolling();
  }

  void setDeviceIp(String ip) {
    _deviceIp = ip;
    _apiService.setIpAddress(ip);
    notifyListeners();
  }

  Future<void> loadSavedIp() async {
    // Load from SharedPreferences if needed
    // For now, use default
  }

  void startPolling() {
    _updateTimer?.cancel();
    _updateTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      fetchData();
    });
  }

  void stopPolling() {
    _updateTimer?.cancel();
    _updateTimer = null;
  }

  Future<void> fetchData() async {
    try {
      final data = await _apiService.fetchDeviceData();
      if (data != null) {
        _currentData = data;
        _isConnected = true;
        _connectionStatus = 'Connected';
        
        // Add to history
        _history.add(data);
        if (_history.length > maxHistorySize) {
          _history.removeAt(0);
        }
      } else {
        _isConnected = false;
        _connectionStatus = 'Disconnected';
      }
      notifyListeners();
    } catch (e) {
      _isConnected = false;
      _connectionStatus = 'Error: $e';
      notifyListeners();
    }
  }

  Future<void> fetchStatus() async {
    try {
      final status = await _apiService.fetchDeviceStatus();
      if (status != null) {
        _isConnected = true;
        _connectionStatus = 'Connected';
        notifyListeners();
      }
    } catch (e) {
      _isConnected = false;
      _connectionStatus = 'Error: $e';
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }
}

