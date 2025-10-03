import 'package:flutter/material.dart';

import '../widgets/energy_consumption_analytics.dart';

class EnergyConsumptionAnalyticsScreen extends StatelessWidget {
  const EnergyConsumptionAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // The Scaffold is provided by MainScaffold, so we only need the content.
    return const SingleChildScrollView(
      child: EnergyConsumptionAnalytics(),
    );
  }
}
