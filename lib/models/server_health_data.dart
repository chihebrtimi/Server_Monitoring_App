import 'package:flutter/foundation.dart';
import 'sensor_data.dart';

@immutable
class ServerHealthData {
  final String source;
  final double powerConsumption; // kW 
  final double temperature;      // °C
  final double humidity;         // %RH
  final DateTime timestamp;

  const ServerHealthData({
    required this.source,
    required this.powerConsumption,
    required this.temperature,
    required this.humidity,
    required this.timestamp,
  });

  /// Build a compact "status" from your latest SensorData.
  factory ServerHealthData.fromSensorData(SensorData s) => ServerHealthData(
        source: 'room',
        powerConsumption: s.pTotalRoom,
        temperature: s.tRoom,
        humidity: s.roomHumidity,
        timestamp: s.timestamp,
      );
}
