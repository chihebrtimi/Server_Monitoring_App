import 'dart:async';
import 'dart:math';

import '../models/server_health_data.dart';

class MockDataService {
  final Random _random = Random();
  late final Timer _timer;

  final _serverRack1Controller = StreamController<ServerHealthData>.broadcast();
  final _serverRack2Controller = StreamController<ServerHealthData>.broadcast();
  final _serverRoomController = StreamController<ServerHealthData>.broadcast();
  final _coolingSystemController = StreamController<ServerHealthData>.broadcast();

  Stream<ServerHealthData> get serverRack1Stream => _serverRack1Controller.stream;
  Stream<ServerHealthData> get serverRack2Stream => _serverRack2Controller.stream;
  Stream<ServerHealthData> get serverRoomStream => _serverRoomController.stream;
  Stream<ServerHealthData> get coolingSystemStream => _coolingSystemController.stream;

  MockDataService() {
    _timer = Timer.periodic(const Duration(seconds: 2), (_) {
      final now = DateTime.now();

      _serverRack1Controller.add(_randomDataRack('Server Rack 1', now));
      _serverRack2Controller.add(_randomDataRack('Server Rack 2', now));
      _serverRoomController.add(_randomDataRoom('Server Room', now));
      _coolingSystemController.add(_randomDataCooling('Cooling System', now));
    });
  }

  // Racks: warmer, higher power
  ServerHealthData _randomDataRack(String source, DateTime ts) {
    final temperature = 22 + _random.nextDouble() * 6;     // 22–28 °C
    final humidity = 40 + _random.nextDouble() * 15;       // 40–55 %RH
    final powerKw = 1.5 + _random.nextDouble() * 4.0;      // 1.5–5.5 kW
    return ServerHealthData(
      source: source,
      powerConsumption: powerKw,
      temperature: double.parse(temperature.toStringAsFixed(1)),
      humidity: double.parse(humidity.toStringAsFixed(0)),
      timestamp: ts,
    );
  }

  // Room: a bit cooler, moderate humidity, lower power
  ServerHealthData _randomDataRoom(String source, DateTime ts) {
    final temperature = 20 + _random.nextDouble() * 4;     // 20–24 °C
    final humidity = 38 + _random.nextDouble() * 10;       // 38–48 %RH
    final powerKw = 0.6 + _random.nextDouble() * 1.2;      // 0.6–1.8 kW
    return ServerHealthData(
      source: source,
      powerConsumption: powerKw,
      temperature: double.parse(temperature.toStringAsFixed(1)),
      humidity: double.parse(humidity.toStringAsFixed(0)),
      timestamp: ts,
    );
  }

  // Cooling system: higher power, low "temperature" stream value represents supply air
  ServerHealthData _randomDataCooling(String source, DateTime ts) {
    final temperature = 6 + _random.nextDouble() * 3;      // 6–9 °C supply
    final humidity = 30 + _random.nextDouble() * 8;        // 30–38 %RH
    final powerKw = 2.5 + _random.nextDouble() * 6.0;      // 2.5–8.5 kW
    return ServerHealthData(
      source: source,
      powerConsumption: powerKw,
      temperature: double.parse(temperature.toStringAsFixed(1)),
      humidity: double.parse(humidity.toStringAsFixed(0)),
      timestamp: ts,
    );
  }

  /// Simple hourly history for charts
  List<ServerHealthData> getHistoricalData(String source, Duration duration) {
    final now = DateTime.now();
    final List<ServerHealthData> data = [];
    for (int i = 0; i < duration.inHours; i++) {
      final ts = now.subtract(Duration(hours: i));
      // pick a generator based on the source label
      if (source.contains('Cooling')) {
        data.add(_randomDataCooling(source, ts));
      } else if (source.contains('Room')) {
        data.add(_randomDataRoom(source, ts));
      } else {
        data.add(_randomDataRack(source, ts));
      }
    }
    return data.reversed.toList();
  }

  void dispose() {
    _timer.cancel();
    _serverRack1Controller.close();
    _serverRack2Controller.close();
    _serverRoomController.close();
    _coolingSystemController.close();
  }
}
