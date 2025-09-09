import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// --- Main App Entry Point ---
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IoT Dashboard',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF0D1B2A),
        scaffoldBackgroundColor: const Color(0xFF0D1B2A),
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
        cardColor: const Color(0xFF1B263B),
      ),
      home: const DashboardScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// --- Dashboard Screen Widget ---
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // --- STATE MANAGEMENT ---
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final List<IoTAlert> _alerts = [];
  late Timer _timer;
  final Random _random = Random();

  // Mock data for the static section
  final Map<String, dynamic> _staticData = {
    'systemStatus': 'All Systems Nominal',
    'activeDevices': 147,
    'breakagesReported': 3,
    'energyConsumption': '45.6 kWh',
  };

  @override
  void initState() {
    super.initState();
    _startMockAlerts();
  }

  @override
  void dispose() {
    // Cancel the timer to prevent memory leaks
    _timer.cancel();
    super.dispose();
  }

  /// Starts a timer to generate mock IoT alerts every few seconds.
  void _startMockAlerts() {
    // Initial dummy alerts
    _alerts.addAll([
      IoTAlert(
        icon: Icons.thermostat,
        message: 'Temperature spike in Sector 4B. Current: 98°C',
        timestamp: 'Just now',
        level: AlertLevel.critical,
      ),
      IoTAlert(
        icon: Icons.power_off,
        message: 'Device #1132 went offline unexpectedly.',
        timestamp: '2m ago',
        level: AlertLevel.warning,
      ),
    ]);

    // Timer to add new alerts periodically
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      setState(() {
        _alerts.insert(0, _generateRandomAlert());
        // Keep the list from getting too long
        if (_alerts.length > 10) {
          _alerts.removeLast();
        }
      });
    });
  }

  /// Generates a random IoT alert for demonstration purposes.
  IoTAlert _generateRandomAlert() {
    final messages = [
      'Pressure anomaly in pipeline #7. Reading: 2.5 MPa',
      'Vibration sensor #45 triggered. Possible mechanical stress.',
      'Energy consumption surge on Grid C.',
      'Coolant levels low in Unit 9.',
      'Network packet loss detected for Device #881.',
    ];
    final levels = AlertLevel.values;
    final icons = [
      Icons.speed,
      Icons.vibration,
      Icons.flash_on,
      Icons.opacity,
      Icons.network_check,
    ];

    final index = _random.nextInt(messages.length);
    return IoTAlert(
      icon: icons[index],
      message: messages[index],
      timestamp: 'Just now',
      level: levels[_random.nextInt(levels.length)],
    );
  }

  // --- UI BUILD METHOD ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B263B),
        elevation: 4,
        title: Text(
          'Dashboard Overview',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, size: 26),
            onPressed: () {},
          ),
          const SizedBox(width: 10),
        ],
      ),
      drawer: _buildDrawer(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Use a column layout for smaller screens
          if (constraints.maxWidth < 800) {
            return _buildMobileLayout();
          } else {
            return _buildDesktopLayout();
          }
        },
      ),
    );
  }

  /// Builds the side navigation drawer.
  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF0D1B2A),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF1B263B)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.dashboard_customize,
                  size: 40,
                  color: Colors.white,
                ),
                const SizedBox(height: 10),
                Text(
                  'IoT Control Center',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Monitoring Panel',
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          _buildDrawerItem(
            icon: Icons.dashboard,
            text: 'Dashboard',
            onTap: () {},
          ),
          _buildDrawerItem(icon: Icons.warning, text: 'Alerts', onTap: () {}),
          _buildDrawerItem(
            icon: Icons.alt_route,
            text: 'Breakage Tracking',
            onTap: () {},
          ),
          _buildDrawerItem(icon: Icons.map, text: 'Live Map', onTap: () {}),
          const Divider(color: Color(0xFF1B263B)),
          _buildDrawerItem(
            icon: Icons.settings,
            text: 'Settings',
            onTap: () {},
          ),
        ],
      ),
    );
  }

  ListTile _buildDrawerItem({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(text, style: const TextStyle(color: Colors.white70)),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }

  /// Desktop layout with two columns.
  Widget _buildDesktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Main content area for dynamic data
        Expanded(flex: 3, child: _buildDynamicDataSection()),
        // Side panel for static/mock data
        Expanded(flex: 1, child: _buildStaticDataSection()),
      ],
    );
  }

  /// Mobile layout with a single column.
  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [_buildDynamicDataSection(), _buildStaticDataSection()],
      ),
    );
  }

  /// Section for real-time alerts.
  /// Section for real-time alerts.
  Widget _buildDynamicDataSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        // Add mainAxisSize to ensure the column only takes up needed space
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Real-time IoT Alerts Bot",
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "Live feed from all connected devices. New alerts appear at the top.",
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70),
          ),
          const SizedBox(height: 20),
          // No Expanded widget here. Instead, configure the ListView.
          ListView.builder(
            // Add these two properties
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _alerts.length,
            itemBuilder: (context, index) {
              return AlertCard(alert: _alerts[index]);
            },
          ),
        ],
      ),
    );
  }

  /// Section for static overview data.
  Widget _buildStaticDataSection() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1B263B),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Device Summary",
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          const Divider(color: Colors.white24),
          const SizedBox(height: 20),
          _buildStaticInfoTile(
            icon: Icons.check_circle_outline,
            title: "System Status",
            value: _staticData['systemStatus'],
            color: Colors.greenAccent,
          ),
          _buildStaticInfoTile(
            icon: Icons.devices_other,
            title: "Active Devices",
            value: _staticData['activeDevices'].toString(),
            color: Colors.blueAccent,
          ),
          _buildStaticInfoTile(
            icon: Icons.error_outline,
            title: "Breakages Reported (24h)",
            value: _staticData['breakagesReported'].toString(),
            color: Colors.orangeAccent,
          ),
          _buildStaticInfoTile(
            icon: Icons.power,
            title: "Total Energy Consumption",
            value: _staticData['energyConsumption'],
            color: Colors.purpleAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildStaticInfoTile({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
              ),
              Text(
                value,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --- Alert Data Model & Card Widget ---

/// Defines the severity level of an alert.
enum AlertLevel { info, warning, critical }

/// A simple data class for an IoT alert.
class IoTAlert {
  final IconData icon;
  final String message;
  final String timestamp;
  final AlertLevel level;

  IoTAlert({
    required this.icon,
    required this.message,
    required this.timestamp,
    required this.level,
  });

  Color get color {
    switch (level) {
      case AlertLevel.info:
        return Colors.blue.shade300;
      case AlertLevel.warning:
        return Colors.orange.shade300;
      case AlertLevel.critical:
        return Colors.red.shade400;
    }
  }

  String get levelName {
    return level.toString().split('.').last.toUpperCase();
  }
}

/// A card widget to display a single IoT alert.
class AlertCard extends StatelessWidget {
  final IoTAlert alert;
  const AlertCard({super.key, required this.alert});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1B263B),
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: alert.color, width: 5)),
      ),
      child: Row(
        children: [
          Icon(alert.icon, color: alert.color, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${alert.levelName} • ${alert.timestamp}',
                  style: TextStyle(
                    color: Colors.white.withValues(),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
