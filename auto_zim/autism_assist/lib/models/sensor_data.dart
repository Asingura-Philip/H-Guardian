import 'package:hive/hive.dart';

part 'sensor_data.g.dart';

@HiveType(typeId: 0)
class SensorData extends HiveObject {
  @HiveField(0)
  final DateTime timestamp;

  @HiveField(1)
  final double gsrValue;

  @HiveField(2)
  final int heartRate;

  @HiveField(3)
  final double spO2;

  @HiveField(4)
  final double accelerationX;
  
  @HiveField(5)
  final double accelerationY;
  
  @HiveField(6)
  final double accelerationZ;

  @HiveField(7)
  final String status; // 'calm', 'stress', 'movement'

  SensorData({
    required this.timestamp,
    required this.gsrValue,
    required this.heartRate,
    required this.spO2,
    required this.accelerationX,
    required this.accelerationY,
    required this.accelerationZ,
    required this.status,
  });
} 