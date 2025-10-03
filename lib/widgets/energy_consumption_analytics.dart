import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/server_health_data.dart';
import '../services/mock_data_service.dart';

enum TimeRange { day, week, month }

class EnergyConsumptionAnalytics extends StatefulWidget {
  const EnergyConsumptionAnalytics({super.key});

  @override
  State<EnergyConsumptionAnalytics> createState() => _EnergyConsumptionAnalyticsState();
}

class _EnergyConsumptionAnalyticsState extends State<EnergyConsumptionAnalytics> {
  TimeRange _selectedRange = TimeRange.day;
  final MockDataService _mockDataService = MockDataService();

  late Map<String, List<ServerHealthData>> _historicalData;

  @override
  void initState() {
    super.initState();
    _fetchHistoricalData();
  }

  void _fetchHistoricalData() {
    final sources = ['Server Rack 1', 'Server Rack 2', 'Cooling System', 'Server Room'];
    final duration = _getDurationForRange();
    setState(() {
      _historicalData = {
        for (var source in sources) source: _mockDataService.getHistoricalData(source, duration)
      };
    });
  }

  Duration _getDurationForRange() {
    switch (_selectedRange) {
      case TimeRange.day:
        return const Duration(days: 1);
      case TimeRange.week:
        return const Duration(days: 7);
      case TimeRange.month:
        final now = DateTime.now();
        return Duration(days: DateTime(now.year, now.month + 1, 0).day);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          _buildTimeRangeSelector(),
          const SizedBox(height: 24),
          _buildSummarySection(),
          const SizedBox(height: 24),
          _buildChartSection(),
        ],
      ),
    );
  }

  Widget _buildTimeRangeSelector() {
    return Center(
      child: SegmentedButton<TimeRange>(
        segments: const [
          ButtonSegment<TimeRange>(value: TimeRange.day, label: Text('24 Hours')),
          ButtonSegment<TimeRange>(value: TimeRange.week, label: Text('7 Days')),
          ButtonSegment<TimeRange>(value: TimeRange.month, label: Text('Last Month')),
        ],
        selected: {_selectedRange},
        onSelectionChanged: (newSelection) {
          setState(() {
            _selectedRange = newSelection.first;
            _fetchHistoricalData();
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

  Widget _buildSummarySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Peak Consumption Summary',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 2.5,
          children: [
            _buildSummaryCard('Server Rack 1', Icons.dns_rounded, Theme.of(context).colorScheme.primary),
            _buildSummaryCard('Server Rack 2', Icons.dns_rounded, Theme.of(context).colorScheme.secondary),
            _buildSummaryCard('Cooling System', Icons.ac_unit_rounded, Colors.lightBlue.shade300),
            _buildSummaryCard('Server Room', Icons.business_rounded, Colors.amber.shade700),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String source, IconData icon, Color color) {
    final data = _historicalData[source] ?? [];
    final maxValue = data.isEmpty ? 0.0 : data.map((d) => d.powerConsumption).reduce((a, b) => a > b ? a : b);

    return Card(
      elevation: 6,
      shadowColor: Theme.of(context).shadowColor.withAlpha(100),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(source, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text('${maxValue.toStringAsFixed(0)} W', style: GoogleFonts.lato(fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartSection() {
    return Column(
      children: [
        _buildChartCard('Server Rack 1', _historicalData['Server Rack 1'] ?? [], Theme.of(context).colorScheme.primary, Icons.dns_rounded),
        const SizedBox(height: 24),
        _buildChartCard('Server Rack 2', _historicalData['Server Rack 2'] ?? [], Theme.of(context).colorScheme.secondary, Icons.dns_rounded),
        const SizedBox(height: 24),
        _buildChartCard('Cooling System', _historicalData['Cooling System'] ?? [], Colors.lightBlue.shade300, Icons.ac_unit_rounded),
        const SizedBox(height: 24),
        _buildChartCard('Server Room', _historicalData['Server Room'] ?? [], Colors.amber.shade700, Icons.business_rounded),
      ],
    );
  }

  Widget _buildChartCard(String title, List<ServerHealthData> data, Color color, IconData icon) {
    final isAreaChart = _selectedRange == TimeRange.month;

    return Card(
      elevation: 10,
      shadowColor: Theme.of(context).shadowColor.withAlpha(150),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(width: 10),
                Text(title, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: data.isEmpty ? const Center(child: Text('No data available')) : _buildChart(data, color, isAreaChart),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(List<ServerHealthData> data, Color color, bool isAreaChart) {
    final spots = data.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.powerConsumption);
    }).toList();

    final maxY = data.isEmpty ? 100.0 : data.map((d) => d.powerConsumption).reduce((a, b) => a > b ? a : b) * 1.2;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 4,
          getDrawingHorizontalLine: (value) => FlLine(color: Theme.of(context).dividerColor.withAlpha(15), strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40, interval: maxY / 4, getTitlesWidget: _leftTitleWidgets)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30, interval: data.length / 5, getTitlesWidget: (value, meta) => _bottomTitleWidgets(value, meta, data))),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: color,
            barWidth: isAreaChart ? 2 : 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: isAreaChart,
              color: color.withAlpha(51),
            ),
          ),
        ],
        minX: 0,
        maxX: (data.length - 1).toDouble(),
        minY: 0,
        maxY: maxY,
      ),
    );
  }

  Widget _leftTitleWidgets(double value, TitleMeta meta) {
    return Text('${value.toInt()} W', style: GoogleFonts.lato(fontSize: 10, color: Theme.of(context).textTheme.bodySmall?.color), textAlign: TextAlign.left);
  }

  Widget _bottomTitleWidgets(double value, TitleMeta meta, List<ServerHealthData> data) {
    final index = value.toInt();
    if (index < 0 || index >= data.length) return const SizedBox();

    final timestamp = data[index].timestamp;
    String text;

    switch (_selectedRange) {
      case TimeRange.day:
        text = '${timestamp.hour}:00';
        break;
      case TimeRange.week:
        text = 'Day ${timestamp.day}';
        break;
      case TimeRange.month:
        text = 'Day ${timestamp.day}';
        break;
    }
    return SideTitleWidget(
      axisSide: meta.axisSide,
      space: 8.0,
      child: Text(text, style: GoogleFonts.lato(fontSize: 10, color: Theme.of(context).textTheme.bodySmall?.color)),
    );
  }
}
