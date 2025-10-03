import 'package:flutter/foundation.dart';

@immutable
class SensorData {
  final int id;
  final DateTime timestamp;
  final double tCold;
  final double humidityCold;
  final double tHotRack1;
  final double humidityRack1;
  final double tHotRack2;       // average of rack2 & rack3
  final double humidityRack2;   // average of rack2 & rack3
  final double tRoom;
  final double roomHumidity;
  final double pTotalRoom;
  final double pTotalCoolingSystem;
  final double pRack1;
  final double pRack2;

  const SensorData({
    required this.id,
    required this.timestamp,
    required this.tCold,
    required this.humidityCold,
    required this.tHotRack1,
    required this.humidityRack1,
    required this.tHotRack2,
    required this.humidityRack2,
    required this.tRoom,
    required this.roomHumidity,
    required this.pTotalRoom,
    required this.pTotalCoolingSystem,
    required this.pRack1,
    required this.pRack2,
  });

  static double _d(Map<String, dynamic> j, String k, {double def = 0}) {
    final v = j[k];
    if (v == null) return def;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? def;
  }

  static DateTime _ts(dynamic v) =>
      v is String ? DateTime.parse(v) : DateTime.fromMillisecondsSinceEpoch(v as int);

  factory SensorData.fromJson(Map<String, dynamic> json) {
    final t2 = _d(json, 'T_hot_rack2');
    final t3 = json.containsKey('T_hot_rack3') ? _d(json, 'T_hot_rack3') : t2;
    final h2 = _d(json, 'Humidity_rack2');
    final h3 = json.containsKey('Humidity_rack3') ? _d(json, 'Humidity_rack3') : h2;

    return SensorData(
      id: json['id'] as int,
      timestamp: _ts(json['timestamp']),
      tCold: _d(json, 'T_cold'),
      humidityCold: _d(json, 'Humidity_cold'),
      tHotRack1: _d(json, 'T_hot_rack1'),
      humidityRack1: _d(json, 'Humidity_rack1'),
      tHotRack2: (t2 + t3) / 2.0,
      humidityRack2: (h2 + h3) / 2.0,
      tRoom: _d(json, 'T_room'),
      roomHumidity: _d(json, 'Room_Humidity'),
      pTotalRoom: _d(json, 'P_total_room'),
      pTotalCoolingSystem: _d(json, 'P_total_cooling_system'),
      pRack1: _d(json, 'P_rack1'),
      pRack2: _d(json, 'P_rack2'),
    );
  }
}
