import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class SettingsProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  String _deviceIp = ApiService.defaultIp;
  int _hrThreshold = 110;
  double _motionThreshold = 15.0;
  int _gsrThreshold = 550;

  String get deviceIp => _deviceIp;
  int get hrThreshold => _hrThreshold;
  double get motionThreshold => _motionThreshold;
  int get gsrThreshold => _gsrThreshold;

  SettingsProvider() {
    loadSettings();
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _deviceIp = prefs.getString('device_ip') ?? ApiService.defaultIp;
    _hrThreshold = prefs.getInt('hr_threshold') ?? 110;
    _motionThreshold = prefs.getDouble('motion_threshold') ?? 15.0;
    _gsrThreshold = prefs.getInt('gsr_threshold') ?? 550;
    
    _apiService.setIpAddress(_deviceIp);
    notifyListeners();
  }

  Future<void> setDeviceIp(String ip) async {
    _deviceIp = ip;
    _apiService.setIpAddress(ip);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('device_ip', ip);
    notifyListeners();
  }

  Future<void> setHrThreshold(int threshold) async {
    _hrThreshold = threshold;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('hr_threshold', threshold);
    notifyListeners();
  }

  Future<void> setMotionThreshold(double threshold) async {
    _motionThreshold = threshold;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('motion_threshold', threshold);
    notifyListeners();
  }

  Future<void> setGsrThreshold(int threshold) async {
    _gsrThreshold = threshold;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('gsr_threshold', threshold);
    notifyListeners();
  }

  Future<bool> saveThresholdsToDevice() async {
    return await _apiService.updateThresholds(
      hrThreshold: _hrThreshold,
      motionThreshold: _motionThreshold,
      gsrThreshold: _gsrThreshold,
    );
  }
}

