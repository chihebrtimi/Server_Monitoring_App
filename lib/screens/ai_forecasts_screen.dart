
import 'package:flutter/material.dart';

class AIForecastsScreen extends StatelessWidget {
  const AIForecastsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.model_training,
              size: 80,
              color: theme.colorScheme.primary.withAlpha(179),
            ),
            const SizedBox(height: 30),
            Text(
              'Feature Coming Soon',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'The AI model for this feature is currently under development. Please check back later for exciting new forecasting capabilities!',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
