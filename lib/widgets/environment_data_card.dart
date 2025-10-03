import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/server_health_data.dart';

class EnvironmentDataCard extends StatelessWidget {
  final String title;
  final ServerHealthData data;
  final IconData cardIcon;

  const EnvironmentDataCard({
    super.key,
    required this.title,
    required this.data,
    required this.cardIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 10,
      shadowColor: Theme.of(context).shadowColor.withAlpha(150), // Increased alpha for a more prominent shadow
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Theme.of(context).cardColor,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(cardIcon, size: 24, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Metrics
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildMetricRow(
                    context,
                    icon: Icons.thermostat,
                    label: 'Temperature',
                    value: '${data.temperature.toStringAsFixed(1)} °C',
                    color: _getColorForTemperature(data.temperature),
                  ),
                  _buildMetricRow(
                    context,
                    icon: Icons.water_drop_outlined,
                    label: 'Humidity',
                    value: '${data.humidity.toStringAsFixed(1)} %',
                    color: _getColorForHumidity(data.humidity),
                  ),
                  _buildMetricRow(
                    context,
                    icon: Icons.power,
                    label: 'Power',
                    value: '${data.powerConsumption.toStringAsFixed(0)} W',
                    color: Colors.grey.shade600,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(BuildContext context, {required IconData icon, required String label, required String value, required Color color}) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(label, style: GoogleFonts.poppins(fontSize: 13, color: Theme.of(context).textTheme.bodySmall?.color)),
        const Spacer(),
        Text(
          value,
          style: GoogleFonts.lato(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Color _getColorForTemperature(double temp) {
    if (temp > 26) return const Color(0xFFD32F2F); // Critical
    if (temp > 23) return const Color(0xFFFFA000); // Warning
    return const Color(0xFF388E3C); // Normal
  }

  Color _getColorForHumidity(double humidity) {
    if (humidity > 55) return const Color(0xFFD32F2F); // Critical
    if (humidity > 50) return const Color(0xFFFFA000); // Warning
    return const Color(0xFF388E3C); // Normal
  }
}
