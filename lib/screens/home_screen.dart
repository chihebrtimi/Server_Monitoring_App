import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:server_monitoring_app/style/app_icons.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome to the Server Room Monitor',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            const Text(
              'This application provides a comprehensive solution for monitoring and managing your server room environment. Use the navigation panel on the left to explore the various features available.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 30),
            _buildFeatureCard(
              context,
              icon: const RealtimeStatusIcon(size: 40),
              title: 'Real-Time Status',
              description:
                  'Monitor the current temperature, humidity, and other critical parameters of your server room in real-time.',
              routeName: '/server-room-status',
            ),
            _buildFeatureCard(
              context,
              icon: const AlertsIcon(size: 40),
              title: 'Live Alerts',
              description:
                  'View a real-time list of current system alerts and their causes.',
              routeName: '/alerts', // New route
            ),
             _buildFeatureCard(
              context,
              icon: const HistogramIcon(size: 40),
              title: 'Alerts Histogram',
              description:
                  'Visualize the frequency and distribution of alerts over time to identify patterns and potential issues.',
              routeName: '/alerts-histogram',
            ),
            _buildFeatureCard(
              context,
              icon: const EnergyAnalyticsIcon(size: 40),
              title: 'Energy Consumption Analytics',
              description:
                  'Analyze historical data to understand long-term trends and proactively address potential problems.',
              routeName: '/energy-consumption-analytics',
            ),
            _buildFeatureCard(
              context,
              icon: const AIForecastsIcon(size: 40),
              title: 'AI-Powered Forecasts',
              description:
                  'Leverage machine learning to predict future conditions and receive early warnings of potential failures.',
              routeName: '/ai-forecasts',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard(
    BuildContext context, {
    required Widget icon,
    required String title,
    required String description,
    required String routeName,
  }) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: ListTile(
        leading: icon,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
        onTap: () => context.go(routeName),
      ),
    );
  }
}
