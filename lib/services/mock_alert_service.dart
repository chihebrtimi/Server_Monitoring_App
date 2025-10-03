import 'dart:math';
import 'package:faker/faker.dart';

import '../models/alert_data.dart';

class MockAlertService {
  final Faker _faker = Faker();
  final Random _random = Random();

  /// Generate mock alerts within the given time span (e.g. Duration(hours: 6)).
  /// Only temperature / humidity / power are produced.
  List<AlertData> getMockAlerts(Duration timeSpan) {
    final now = DateTime.now();
    final List<AlertData> alerts = [];

    // Sources you display in the UI
    final sources = ['Server Rack 1', 'Server Rack 2', 'Server Room'];

    // ✅ Only the three types you actually use
    final alertTypes = [AlertType.temperature, AlertType.humidity, AlertType.power];

    for (final source in sources) {
      for (final type in alertTypes) {
        // 1–5 alerts per (source,type)
        final alertCount = _random.nextInt(5) + 1;

        for (int i = 0; i < alertCount; i++) {
          final severity = AlertSeverity.values[_random.nextInt(AlertSeverity.values.length)];

          // message & reason tailored by type
          final message = '${_capitalize(type.name)} threshold exceeded in $source';
          final reason = _buildReason(type);

          alerts.add(
            AlertData(
              id: _faker.guid.guid(),
              source: source,
              severity: severity,
              alertType: type,
              message: message,
              reason: reason,
              timestamp: now.subtract(
                Duration(minutes: _random.nextInt(timeSpan.inMinutes.clamp(1, 60 * 24))),
              ),
            ),
          );
        }
      }
    }

    alerts.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return alerts;
  }

  String _buildReason(AlertType type) {
    switch (type) {
      case AlertType.temperature:
        final v = (18 + _random.nextDouble() * 15); // 18–33 °C
        return 'Current value: ${v.toStringAsFixed(1)} °C. ${_faker.lorem.sentence()}';
      case AlertType.humidity:
        final v = (30 + _random.nextDouble() * 50); // 30–80 %RH
        return 'Current value: ${v.toStringAsFixed(0)} %RH. ${_faker.lorem.sentence()}';
      case AlertType.power:
        final v = (0.8 + _random.nextDouble() * 6.0); // 0.8–6.8 kW
        return 'Current value: ${v.toStringAsFixed(2)} kW. ${_faker.lorem.sentence()}';
    }
  }

  String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
