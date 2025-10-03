import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:server_monitoring_app/style/app_icons.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key, required this.child});

  final Widget child;

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selectedIndex = 0;

  // Mapping of routes to indices and titles
  static const Map<String, (int, String)> _routeInfo = {
    '/': (0, 'Home'),
    '/server-room-status': (1, 'Server Room Status'),
    '/alerts': (2, 'Alerts'),
    '/alerts-histogram': (3, 'Alerts Histogram'),
    '/energy-consumption-analytics': (4, 'Energy Consumption Analytics'),
    '/ai-forecasts': (5, 'AI-Powered Forecasts'),
  };

  void _logout(BuildContext context) {
    // TO DO: clear any stored auth if you use it
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    final (index, title) = _routeInfo[location] ?? (0, 'Home');
    _selectedIndex = index;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        // ✅ Logout icon on the right (only on Home "/")
        actions: [
          if (location == '/')
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                borderRadius: const BorderRadius.all(Radius.circular(20)),
                onTap: () => _logout(context),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: LogoutIcon(
                    size: 24,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // ✅ DrawerHeader with logout on far right, slightly lower
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Server Room Monitor',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontSize: 24,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    bottom: 10, // slightly shifted toward the bottom
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context); // close drawer
                        _logout(context);
                      },
                      child: LogoutIcon(
                        size: 28,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _buildDrawerItem(context, 0, 'Home', const HomeIcon(size: 24), '/'),
            _buildDrawerItem(context, 1, 'Status', const RealtimeStatusIcon(size: 24), '/server-room-status'),
            _buildDrawerItem(context, 2, 'Alerts', const AlertsIcon(size: 24), '/alerts'),
            _buildDrawerItem(context, 3, 'Histogram', const HistogramIcon(size: 24), '/alerts-histogram'),
            _buildDrawerItem(context, 4, 'Analytics', const EnergyAnalyticsIcon(size: 24), '/energy-consumption-analytics'),
            _buildDrawerItem(context, 5, 'Forecasts', const AIForecastsIcon(size: 24), '/ai-forecasts'),
          ],
        ),
      ),
      body: widget.child,
    );
  }

  Widget _buildDrawerItem(BuildContext context, int index, String title, Widget icon, String route) {
    return ListTile(
      leading: icon,
      title: Text(title),
      selected: _selectedIndex == index,
      onTap: () {
        context.go(route);
        Navigator.pop(context); // Close the drawer
      },
    );
  }
}
