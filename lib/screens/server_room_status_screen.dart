import 'package:flutter/material.dart';

import '../models/server_health_data.dart';
import '../services/mock_data_service.dart';
import '../widgets/environment_data_card.dart';

class ServerRoomStatusScreen extends StatefulWidget {
  const ServerRoomStatusScreen({super.key});

  @override
  State<ServerRoomStatusScreen> createState() => _ServerRoomStatusScreenState();
}

class _ServerRoomStatusScreenState extends State<ServerRoomStatusScreen> {
  final MockDataService _mockDataService = MockDataService();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive grid count
        final crossAxisCount = (constraints.maxWidth / 350).floor().clamp(1, 4);
        return GridView.count(
          padding: const EdgeInsets.all(24.0),
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 13,
          mainAxisSpacing: 16,
          childAspectRatio: 3 / 2, // Made cards wider for a more rectangular look
          children: [
            _buildStreamCard(
              'Server Rack 1',
              _mockDataService.serverRack1Stream,
              Icons.dns, // Icon for server rack
            ),
            _buildStreamCard(
              'Server Rack 2',
              _mockDataService.serverRack2Stream,
              Icons.dns, // Icon for server rack
            ),
            _buildStreamCard(
              'Server Room',
              _mockDataService.serverRoomStream,
              Icons.business, // Icon for the whole room
            ),
            _buildStreamCard(
              'Cooling System',
              _mockDataService.coolingSystemStream,
              Icons.ac_unit, // Icon for cooling system
            ),
          ],
        );
      },
    );
  }

  Widget _buildStreamCard(String title, Stream<ServerHealthData> stream, IconData cardIcon) {
    return StreamBuilder<ServerHealthData>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return EnvironmentDataCard(
            title: title,
            data: snapshot.data!,
            cardIcon: cardIcon, // Pass the icon to the card
          );
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }

  @override
  void dispose() {
    _mockDataService.dispose();
    super.dispose();
  }
}
