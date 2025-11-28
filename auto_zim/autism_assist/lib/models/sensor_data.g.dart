// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sensor_data.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SensorDataAdapter extends TypeAdapter<SensorData> {
  @override
  final int typeId = 0;

  @override
  SensorData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SensorData(
      timestamp: fields[0] as DateTime,
      gsrValue: fields[1] as double,
      heartRate: fields[2] as int,
      spO2: fields[3] as double,
      accelerationX: fields[4] as double,
      accelerationY: fields[5] as double,
      accelerationZ: fields[6] as double,
      status: fields[7] as String,
    );
  }

  @override
  void write(BinaryWriter writer, SensorData obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.timestamp)
      ..writeByte(1)
      ..write(obj.gsrValue)
      ..writeByte(2)
      ..write(obj.heartRate)
      ..writeByte(3)
      ..write(obj.spO2)
      ..writeByte(4)
      ..write(obj.accelerationX)
      ..writeByte(5)
      ..write(obj.accelerationY)
      ..writeByte(6)
      ..write(obj.accelerationZ)
      ..writeByte(7)
      ..write(obj.status);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SensorDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
