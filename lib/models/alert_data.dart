import 'package:flutter/foundation.dart';

enum AlertSeverity { warning, critical }
enum AlertType { temperature, humidity, power } // ✅ only the three you use

@immutable
class AlertData {
  final String id;
  final String source;
  final AlertSeverity severity;
  final AlertType alertType;
  final String message;
  final String reason;
  final DateTime timestamp;

  const AlertData({
    required this.id,
    required this.source,
    required this.severity,
    required this.alertType,
    required this.message,
    required this.reason,
    required this.timestamp,
  });

  static AlertSeverity _sev(dynamic v) {
    final s = (v ?? '').toString().toLowerCase();
    if (s == 'critical' || s == 'error' || s.contains('crit')) {
      return AlertSeverity.critical;
    }
    return AlertSeverity.warning;
  }

  static AlertType _type(dynamic v, String msg) {
    final s = (v ?? '').toString().toLowerCase();
    final m = msg.toLowerCase();

    // ✅ temperature / humidity / power only
    if (s.contains('temp') || m.contains('temp') || m.contains('°c')) {
      return AlertType.temperature;
    }
    if (s.contains('humid') || m.contains('humid') || m.contains('%rh')) {
      return AlertType.humidity;
    }
    if (s.contains('power') || m.contains('power') || m.contains('kw') || m.contains('kwh') || m.contains('w')) {
      return AlertType.power;
    }

    // Fallback: treat unknown as power (you can change to temperature if you prefer)
    return AlertType.power;
  }

  static DateTime _ts(dynamic v) =>
      v is String ? DateTime.parse(v) : DateTime.fromMillisecondsSinceEpoch(v as int);

  factory AlertData.fromJson(Map<String, dynamic> j) {
    final msg = (j['message'] ?? j['text'] ?? j['content'] ?? '').toString();
    final src = (j['source'] ?? j['origin'] ?? 'system').toString();
    final sev = _sev(j['severity'] ?? j['level']);
    final typ = _type(j['type'], msg);

    return AlertData(
      id: (j['id'] ?? '').toString(),
      source: src,
      severity: sev,
      alertType: typ,
      message: msg,
      reason: (j['reason'] ?? j['details'] ?? '').toString(),
      timestamp: _ts(j['timestamp']),
    );
  }
}
