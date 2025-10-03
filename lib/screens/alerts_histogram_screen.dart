import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/alert_data.dart';
import '../services/mock_alert_service.dart';

enum TimeRange { day, week, month }

class AlertsHistogramScreen extends StatefulWidget {
  const AlertsHistogramScreen({super.key});

  @override
  State<AlertsHistogramScreen> createState() => _AlertsHistogramScreenState();
}

class _AlertsHistogramScreenState extends State<AlertsHistogramScreen> {
  TimeRange _selectedRange = TimeRange.day;
  late List<AlertData> _alerts;
  final MockAlertService _mockAlertService = MockAlertService();

  final Map<String, Color> _sourceColors = {
    'Server Rack 1': Colors.blue.shade400,
    'Server Rack 2': Colors.green.shade400,
    'Server Room': Colors.orange.shade400,
  };

  @override
  void initState() {
    super.initState();
    _fetchAlerts();
  }

  void _fetchAlerts() {
    final now = DateTime.now();
    Duration duration;
    switch (_selectedRange) {
      case TimeRange.day:
        duration = const Duration(days: 1);
        break;
      case TimeRange.week:
        duration = const Duration(days: 7);
        break;
      case TimeRange.month:
        duration = Duration(days: DateTime(now.year, now.month + 1, 0).day);
        break;
    }
    setState(() {
      _alerts = _mockAlertService.getMockAlerts(duration);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildTimeRangeSelector(),
            const SizedBox(height: 24),
            _buildChartCard(
                'Temperature Alerts', AlertType.temperature, Theme.of(context).colorScheme.primary.withAlpha(25)),
            const SizedBox(height: 24),
            _buildChartCard(
                'Humidity Alerts', AlertType.humidity, Theme.of(context).colorScheme.secondary.withAlpha(25)),
            const SizedBox(height: 24),
            _buildSummaryCards(),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeRangeSelector() {
    return Center(
      child: SegmentedButton<TimeRange>(
        segments: const <ButtonSegment<TimeRange>>[
          ButtonSegment<TimeRange>(value: TimeRange.day, label: Text('24 Hours')),
          ButtonSegment<TimeRange>(value: TimeRange.week, label: Text('7 Days')),
          ButtonSegment<TimeRange>(value: TimeRange.month, label: Text('Last Month')),
        ],
        selected: {_selectedRange},
        onSelectionChanged: (newSelection) {
          setState(() {
            _selectedRange = newSelection.first;
            _fetchAlerts();
          });
        },
        style: SegmentedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
          foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
          selectedForegroundColor: Theme.of(context).colorScheme.onPrimary,
          selectedBackgroundColor: Theme.of(context).colorScheme.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildChartCard(String title, AlertType type, Color gradientColor) {
    return Card(
      elevation: 10,
      shadowColor: Theme.of(context).shadowColor.withAlpha(150),
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 24),
            SizedBox(
              height: 250,
              child: BarChart(_buildBarChartData(type)),
            ),
          ],
        ),
      ),
    );
  }

  BarChartData _buildBarChartData(AlertType type) {
    return BarChartData(
      barGroups: _buildBarGroups(type),
      titlesData: _buildTitlesData(),
      gridData: _buildGridData(),
      borderData: FlBorderData(
        show: true,
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor.withAlpha(50), width: 1),
          left: BorderSide(color: Theme.of(context).dividerColor.withAlpha(50), width: 1),
        ),
      ),
      barTouchData: _buildBarTouchData(),
      alignment: BarChartAlignment.spaceAround,
    );
  }

  List<BarChartGroupData> _buildBarGroups(AlertType type) {
    final now = DateTime.now();
    final sources = _sourceColors.keys.toList();
    final Map<double, Map<String, int>> aggregatedData = {};

    for (var alert in _alerts.where((a) => a.alertType == type)) {
      double timeKey;
      switch (_selectedRange) {
        case TimeRange.day:
          timeKey = now.difference(alert.timestamp).inHours.toDouble();
          break;
        case TimeRange.week:
          timeKey = (now.difference(alert.timestamp).inHours / 12).floorToDouble();
          break;
        case TimeRange.month:
          timeKey = now.difference(alert.timestamp).inDays.toDouble();
          break;
      }
      
      final invertedTimeKey = _getMaxX() - timeKey - 1;

      if (invertedTimeKey >= 0) {
        if (!aggregatedData.containsKey(invertedTimeKey)) {
          aggregatedData[invertedTimeKey] = {};
        }
        aggregatedData[invertedTimeKey]![alert.source] = (aggregatedData[invertedTimeKey]![alert.source] ?? 0) + 1;
      }
    }

    List<BarChartGroupData> groups = [];
    for (double i = 0; i < _getMaxX(); i++) {
      final dataForTime = aggregatedData[i] ?? {};
      groups.add(
        BarChartGroupData(
          x: i.toInt(),
          barsSpace: 4,
          barRods: sources.asMap().entries.map((entry) {
            final source = entry.value;
            final count = dataForTime[source] ?? 0;
            return BarChartRodData(
              toY: count.toDouble(),
              color: _sourceColors[source],
              width: 6,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
            );
          }).toList(),
        ),
      );
    }
    return groups;
  }

  double _getMaxX() {
    switch (_selectedRange) {
      case TimeRange.day:
        return 24;
      case TimeRange.week:
        return 7; // 7 days
      case TimeRange.month:
        final now = DateTime.now();
        return DateTime(now.year, now.month + 1, 0).day.toDouble();
    }
  }

  FlTitlesData _buildTitlesData() {
    return FlTitlesData(
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 30,
          interval: _getBottomTitleInterval(),
          getTitlesWidget: (value, meta) {
            String text;
            switch (_selectedRange) {
              case TimeRange.day:
                if (value.toInt() % 6 != 0) return const SizedBox();
                text = '${value.toInt()}h';
                break;
              case TimeRange.week:
                text = 'Day ${value.toInt()}';
                break;
              case TimeRange.month:
                if (value.toInt() % 5 != 0) return const SizedBox();
                text = 'Day ${value.toInt()}';
                break;
            }
            return Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(text, style: GoogleFonts.lato(fontSize: 10, color: Theme.of(context).textTheme.bodySmall?.color)),
            );
          },
        ),
      ),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 40,
          interval: 1,
          getTitlesWidget: (value, meta) {
            if (value == 0) return const SizedBox();
            if (value != value.toInt()) return const SizedBox();
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Text(value.toInt().toString(), style: GoogleFonts.lato(fontSize: 10, color: Theme.of(context).textTheme.bodySmall?.color), textAlign: TextAlign.right),
            );
          },
        ),
      ),
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
    );
  }

  double _getBottomTitleInterval() {
    return 1;
  }

  FlGridData _buildGridData() {
    return FlGridData(
      show: true,
      drawVerticalLine: false,
      horizontalInterval: 1,
      getDrawingHorizontalLine: (value) => FlLine(
        color: Theme.of(context).dividerColor.withAlpha(13),
        strokeWidth: 1,
      ),
    );
  }
  
  BarTouchData _buildBarTouchData() {
    return BarTouchData(
      touchTooltipData: BarTouchTooltipData(
        getTooltipItem: (group, groupIndex, rod, rodIndex) {
          final source = _sourceColors.keys.toList()[rodIndex];
          return BarTooltipItem(
            '$source\n',
            GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
            children: [
              TextSpan(
                text: '${rod.toY.toInt()} Alerts',
                style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 12),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryCards() {
    if (_alerts.isEmpty) {
      return Card(
        color: Theme.of(context).colorScheme.surfaceContainer,
        child: const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('No alerts in this time period.', textAlign: TextAlign.center),
        ),
      );
    }

    final tempAlertsCount = _alerts.where((a) => a.alertType == AlertType.temperature).length;
    final humidityAlertsCount = _alerts.where((a) => a.alertType == AlertType.humidity).length;

    final sourceCounts = _alerts.fold<Map<String, int>>({}, (map, alert) {
      map[alert.source] = (map[alert.source] ?? 0) + 1;
      return map;
    });
    final topSource = sourceCounts.entries.isEmpty ? MapEntry('N/A', 0) : sourceCounts.entries.reduce((a, b) => a.value > b.value ? a : b);

    return Column(
      children: [
        _buildSummaryItem(
          title: 'Top Alert Source',
          value: topSource.key,
          icon: Icons.dns_rounded,
          iconColor: Theme.of(context).colorScheme.error,
          isTopSource: true,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildSummaryItem(
                title: 'Temp Alerts',
                value: tempAlertsCount.toString(),
                icon: Icons.thermostat_outlined,
                iconColor: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildSummaryItem(
                title: 'Humidity Alerts',
                value: humidityAlertsCount.toString(),
                icon: Icons.water_drop_outlined,
                iconColor: Theme.of(context).colorScheme.secondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryItem({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
    bool isTopSource = false,
  }) {
    return Card(
      elevation: 10,
      shadowColor: Theme.of(context).shadowColor.withAlpha(150),
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if(isTopSource)
                  Icon(icon, size: 28, color: iconColor),
                if(!isTopSource)
                  Text(
                    value,
                    style: GoogleFonts.lato(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                  ),
                if(isTopSource)
                   Text(
                    value,
                    style: GoogleFonts.lato(
                      fontSize: 22, 
                      fontWeight: FontWeight.bold, 
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                  ),
                if(!isTopSource)
                  Icon(icon, size: 32, color: iconColor),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
