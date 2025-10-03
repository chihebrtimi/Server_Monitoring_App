import 'dart:convert';
import 'package:http/http.dart' as http;

// Use the base URL you defined in main.dart, e.g. const String backendUrl = "http://127.0.0.1:8000/api";
import '../main.dart'; // adjust path if needed

import 'package:server_monitoring_app/models/api_user.dart';
import 'package:server_monitoring_app/models/sensor_data.dart';
import 'package:server_monitoring_app/models/alert_data.dart';

class ApiService {
  final String baseUrl;          // e.g. http://192.168.1.10:8000/api
  final http.Client _client;

  ApiService({String? baseUrl, http.Client? client})
      : baseUrl = baseUrl ?? backendUrl,
        _client = client ?? http.Client();

  Uri _u(String path) => Uri.parse('$baseUrl$path');

  // /submit/ lives OUTSIDE /api/
  String get _rootBase {
    final withoutApi = baseUrl.replaceFirst(RegExp(r'/api/?$'), '');
    return withoutApi.endsWith('/')
        ? withoutApi.substring(0, withoutApi.length - 1)
        : withoutApi;
  }
  Uri _root(String path) => Uri.parse('$_rootBase$path');

  Map<String, String> get _jsonHeaders => const {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
      };

  // ---------- AUTH ----------
  Future<ApiUser?> login(String email, String password) async {
    final res = await _client.post(
      _u('/login/'),
      headers: _jsonHeaders,
      body: jsonEncode({'email': email, 'password': password}),
    ).timeout(const Duration(seconds: 12));

    if (res.statusCode == 200) {
      return ApiUser.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    }
    // optional: surface backend error
    try {
      final j = jsonDecode(res.body);
      throw Exception(j is Map && j['error'] != null
          ? j['error'].toString()
          : 'Login failed (${res.statusCode})');
    } catch (_) {
      throw Exception('Login failed (${res.statusCode})');
    }
  }

  // ---------- SENSOR DATA ----------
  Future<List<SensorData>> getSensorData() async {
    final res = await _client
        .get(_u('/sensordata/'), headers: _jsonHeaders)
        .timeout(const Duration(seconds: 12));

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as List<dynamic>;
      return data
          .map((j) => SensorData.fromJson(j as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to load sensor data (${res.statusCode})');
  }

  Future<SensorData?> getLatestSensorData() async {
    final list = await getSensorData(); // queryset is ordered('-timestamp')
    return list.isNotEmpty ? list.first : null;
  }

  /// POST /submit/  (outside /api/)
  Future<Map<String, dynamic>> submitSensorData(
      Map<String, dynamic> payload) async {
    final res = await _client
        .post(_root('/submit/'),
            headers: _jsonHeaders, body: jsonEncode(payload))
        .timeout(const Duration(seconds: 12));

    if (res.statusCode == 201 || res.statusCode == 200) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw Exception('Submit failed (${res.statusCode}) ${res.body}');
  }

  // ---------- MESSAGES / ALERTS ----------
  Future<List<AlertData>> getMessages() async {
    final res = await _client
        .get(_u('/messages/'), headers: _jsonHeaders)
        .timeout(const Duration(seconds: 12));

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      if (data is List) {
        return data
            .map((j) => AlertData.fromJson(j as Map<String, dynamic>))
            .toList();
      }
      throw Exception('Unexpected messages payload');
    }
    throw Exception('Failed to load messages (${res.statusCode})');
  }

  void dispose() => _client.close();
}
