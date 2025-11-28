import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/device_data.dart';

class ApiService {
  static const String defaultIp = '192.168.1.100';
  
  String _baseUrl = 'http://$defaultIp';
  
  String get baseUrl => _baseUrl;
  
  void setIpAddress(String ip) {
    _baseUrl = 'http://$ip';
  }

  Future<DeviceData?> fetchDeviceData() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/data'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return DeviceData.fromJson(jsonData);
      }
      return null;
    } catch (e) {
      print('Error fetching device data: $e');
      return null;
    }
  }

  Future<DeviceStatus?> fetchDeviceStatus() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/status'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return DeviceStatus.fromJson(jsonData);
      }
      return null;
    } catch (e) {
      print('Error fetching device status: $e');
      return null;
    }
  }

  Future<bool> updateThresholds({
    int? hrThreshold,
    double? motionThreshold,
    int? gsrThreshold,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (hrThreshold != null) body['hrThreshold'] = hrThreshold;
      if (motionThreshold != null) body['motionThreshold'] = motionThreshold;
      if (gsrThreshold != null) body['gsrThreshold'] = gsrThreshold;

      final response = await http.post(
        Uri.parse('$_baseUrl/api/thresholds'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      ).timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating thresholds: $e');
      return false;
    }
  }
}

