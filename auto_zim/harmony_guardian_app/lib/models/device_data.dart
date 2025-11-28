class DeviceData {
  final int heartRate;
  final int spo2;
  final int gsr;
  final double motion;
  final int irValue;
  final int redValue;
  final bool sensorDetecting;
  final int peakCount;
  final bool stimmingDetected;
  final bool stressDetected;
  final bool alertActive;
  final int timestamp;

  DeviceData({
    required this.heartRate,
    required this.spo2,
    required this.gsr,
    required this.motion,
    required this.irValue,
    required this.redValue,
    required this.sensorDetecting,
    required this.peakCount,
    required this.stimmingDetected,
    required this.stressDetected,
    required this.alertActive,
    required this.timestamp,
  });

  factory DeviceData.fromJson(Map<String, dynamic> json) {
    return DeviceData(
      heartRate: json['heartRate'] ?? 0,
      spo2: json['spo2'] ?? 0,
      gsr: json['gsr'] ?? 0,
      motion: (json['motion'] ?? 0.0).toDouble(),
      irValue: json['irValue'] ?? 0,
      redValue: json['redValue'] ?? 0,
      sensorDetecting: json['sensorDetecting'] ?? false,
      peakCount: json['peakCount'] ?? 0,
      stimmingDetected: json['stimmingDetected'] ?? false,
      stressDetected: json['stressDetected'] ?? false,
      alertActive: json['alertActive'] ?? false,
      timestamp: json['timestamp'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'heartRate': heartRate,
      'spo2': spo2,
      'gsr': gsr,
      'motion': motion,
      'irValue': irValue,
      'redValue': redValue,
      'sensorDetecting': sensorDetecting,
      'peakCount': peakCount,
      'stimmingDetected': stimmingDetected,
      'stressDetected': stressDetected,
      'alertActive': alertActive,
      'timestamp': timestamp,
    };
  }
}

class DeviceStatus {
  final bool wifiConnected;
  final String ipAddress;
  final int rssi;
  final int uptime;
  final int hrThreshold;
  final int gsrThreshold;
  final double motionThreshold;

  DeviceStatus({
    required this.wifiConnected,
    required this.ipAddress,
    required this.rssi,
    required this.uptime,
    required this.hrThreshold,
    required this.gsrThreshold,
    required this.motionThreshold,
  });

  factory DeviceStatus.fromJson(Map<String, dynamic> json) {
    return DeviceStatus(
      wifiConnected: json['wifiConnected'] ?? false,
      ipAddress: json['ipAddress'] ?? '',
      rssi: json['rssi'] ?? 0,
      uptime: json['uptime'] ?? 0,
      hrThreshold: json['hrThreshold'] ?? 110,
      gsrThreshold: json['gsrThreshold'] ?? 550,
      motionThreshold: (json['motionThreshold'] ?? 15.0).toDouble(),
    );
  }
}

