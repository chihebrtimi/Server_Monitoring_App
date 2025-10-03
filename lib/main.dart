import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'main_scaffold.dart';
import 'screens/ai_forecasts_screen.dart';
import 'screens/alerts_histogram_screen.dart';
import 'screens/alerts_list_screen.dart';
import 'screens/details_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart'; // Import the login screen
import 'screens/server_room_status_screen.dart';
import 'screens/energy_consumption_analytics_screen.dart';
import 'theme_provider.dart';

// 🔑 Backend base URL
const String backendUrl = "http://127.0.0.1:8000/api"; 

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter _router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/login', // Start at the login screen
  routes: <RouteBase>[
    // Add the login screen as a top-level route
    GoRoute(
      path: '/login',
      builder: (BuildContext context, GoRouterState state) {
        return const LoginScreen();
      },
    ),
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (BuildContext context, GoRouterState state, Widget child) {
        return MainScaffold(child: child);
      },
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (BuildContext context, GoRouterState state) {
            return const HomeScreen();
          },
          routes: <RouteBase>[
            GoRoute(
              path: 'details/:id',
              builder: (BuildContext context, GoRouterState state) {
                final String id = state.pathParameters['id']!;
                return DetailsScreen(id: id);
              },
            ),
          ],
        ),
        GoRoute(
          path: '/server-room-status',
          builder: (BuildContext context, GoRouterState state) {
            return const ServerRoomStatusScreen();
          },
        ),
        GoRoute(
          path: '/alerts',
          builder: (BuildContext context, GoRouterState state) {
            return const AlertsListScreen();
          },
        ),
        GoRoute(
          path: '/alerts-histogram',
          builder: (BuildContext context, GoRouterState state) {
            return const AlertsHistogramScreen();
          },
        ),
        GoRoute(
          path: '/energy-consumption-analytics',
          builder: (BuildContext context, GoRouterState state) {
            return const EnergyConsumptionAnalyticsScreen();
          },
        ),
        GoRoute(
          path: '/ai-forecasts',
          builder: (BuildContext context, GoRouterState state) {
            return const AIForecastsScreen();
          },
        ),
      ],
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primarySeedColor = Color(0xFFC90C0F);

    final TextTheme appTextTheme = TextTheme(
      displayLarge: GoogleFonts.poppins(
        fontSize: 57,
        fontWeight: FontWeight.bold,
      ),
      titleLarge: GoogleFonts.poppins(
        fontSize: 22,
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: GoogleFonts.poppins(fontSize: 14),
      headlineSmall: GoogleFonts.poppins(
        fontSize: 24,
        fontWeight: FontWeight.w500,
      ),
    );

    final ColorScheme lightColorScheme = ColorScheme.fromSeed(
      seedColor: primarySeedColor,
      brightness: Brightness.light,
      primary: primarySeedColor,
      secondaryContainer: const Color(0xFFF5F5F5), // Off-white for sidebar
    );

    final ColorScheme darkColorScheme = ColorScheme.fromSeed(
      seedColor: primarySeedColor,
      brightness: Brightness.dark,
      primary: primarySeedColor,
    );

    final ThemeData lightTheme = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.white, // White background for content
      colorScheme: lightColorScheme,
      textTheme: appTextTheme,
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: lightColorScheme.primary,
        foregroundColor: lightColorScheme.onPrimary,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          foregroundColor: lightColorScheme.onPrimary,
          backgroundColor: lightColorScheme.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
          elevation: 5,
          shadowColor: lightColorScheme.primary.withAlpha(100),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: lightColorScheme.secondaryContainer, // Use off-white
        selectedIconTheme: IconThemeData(color: lightColorScheme.primary),
        unselectedIconTheme: IconThemeData(color: Colors.grey.shade500),
        selectedLabelTextStyle: TextStyle(
          color: lightColorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
        unselectedLabelTextStyle: TextStyle(color: Colors.grey.shade500),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
      ),
    );

    final ThemeData darkTheme = ThemeData(
      useMaterial3: true,
      colorScheme: darkColorScheme,
      textTheme: appTextTheme,
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: darkColorScheme.surface,
        foregroundColor: darkColorScheme.onSurface,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          foregroundColor: darkColorScheme.onPrimary,
          backgroundColor: darkColorScheme.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
          elevation: 5,
          shadowColor: darkColorScheme.primary.withAlpha(100),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: darkColorScheme.surface,
        selectedIconTheme: IconThemeData(color: darkColorScheme.primary),
        unselectedIconTheme: const IconThemeData(color: Colors.white70),
        selectedLabelTextStyle: TextStyle(
          color: darkColorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
        unselectedLabelTextStyle: const TextStyle(color: Colors.white70),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: darkColorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: darkColorScheme.outline, width: 1),
        ),
      ),
    );

    return MaterialApp.router(
      title: 'Server Room Monitor',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.light, // Force light theme
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
