import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:sih_dashboard/models/fault_alert_model.dart';
import 'package:sih_dashboard/screens/map_screen.dart';
import 'package:sih_dashboard/screens/profile_screen.dart'; // Import the profile screen
import 'package:flutter/widgets.dart';
import 'package:flutter_map_tile_caching/flutter_map_tile_caching.dart';

// --- Main App Entry Point ---
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // initialise backend (ObjectBox backend is the default example)
  await FMTCObjectBoxBackend().initialise();

  // create a store to hold tiles
  await FMTCStore('mapStore').manage.create();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KSEB Fault Dashboard',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF0D1B2A),
        scaffoldBackgroundColor: const Color(0xFF0D1B2A),
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
        cardColor: const Color(0xFF1B263B),
      ),
      // The home is now the MainScreen which manages the bottom navigation
      home: const MainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// --- NEW: Main Screen with Bottom Navigation ---
// This widget now acts as the main container for the app, managing the different pages.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0; // Tracks the currently selected tab
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // List of the main pages in the app
  static const List<Widget> _pages = <Widget>[
    DashboardPage(), // The original dashboard content
    MapScreen(), // The map screen
    ProfileScreen(), // The new profile screen
  ];

  // List of titles for the AppBar
  static const List<String> _pageTitles = <String>[
    'KSEB Dashboard',
    'Live Fault Map',
    'User Profile',
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B263B),
        elevation: 4,
        title: Text(
          _pageTitles[_selectedIndex],
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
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
      // Use an IndexedStack to keep the state of each page alive when switching tabs
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            activeIcon: Icon(Icons.map),
            label: 'Map',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        backgroundColor: const Color(0xFF1B263B),
        selectedItemColor: Colors.cyanAccent,
        unselectedItemColor: Colors.white70,
        type: BottomNavigationBarType.fixed,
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
                  Icons.flash_on,
                  size: 40,
                  color: Colors.yellowAccent,
                ),
                const SizedBox(height: 10),
                Text(
                  'KSEB Fault Center',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Line Breakage Monitoring',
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
            onTap: () => _onItemTapped(0),
          ),
          _buildDrawerItem(
            icon: Icons.map,
            text: 'Live Map',
            onTap: () => _onItemTapped(1),
          ),
          _buildDrawerItem(
            icon: Icons.person,
            text: 'Profile',
            onTap: () => _onItemTapped(2),
          ),
          _buildDrawerItem(
            icon: Icons.history,
            text: 'Alert History',
            onTap: () {},
          ),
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
}

// --- NEW: DashboardPage Widget ---
// This now holds the content that was previously in DashboardScreen's body.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final List<FaultAlert> _faultAlerts = [];
  final Map<String, dynamic> _staticData = {
    'systemStatus': 'Operational',
    'activeDevices': 250,
    'breakagesReported': 10,
    'energyConsumption': '78.2 kWh',
  };

  @override
  void initState() {
    super.initState();
    _loadStaticAlerts();
  }

  void _loadStaticAlerts() {
    // This data should be consistent with the data in map_screen.dart
    _faultAlerts.addAll([
      FaultAlert(
        id: 'FLT-001',
        locationName: 'Edappally Bypass Fault',
        coordinates: const LatLng(10.027, 76.308),
        lastGoodPole: 'EDP-114',
        firstBadPole: 'EDP-115',
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        voltageReading: 0,
        sensorData: 'N/A',
        status: AlertStatus.neu,
      ),
      FaultAlert(
        id: 'FLT-002',
        locationName: 'Kakkanad Power Line Down',
        coordinates: const LatLng(9.998, 76.352),
        lastGoodPole: 'KKD-089',
        firstBadPole: 'KKD-090',
        timestamp: DateTime.now().subtract(const Duration(minutes: 12)),
        voltageReading: 0,
        sensorData: 'N/A',
        status: AlertStatus.neu,
      ),
      FaultAlert(
        id: 'FLT-003',
        locationName: 'Thrissur Town Outage',
        coordinates: const LatLng(10.527, 76.214),
        lastGoodPole: 'TSR-210',
        firstBadPole: 'TSR-211',
        timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
        voltageReading: 0,
        sensorData: 'N/A',
        status: AlertStatus.inProgress,
      ),
      FaultAlert(
        id: 'FLT-004',
        locationName: 'Kozhikode Beach Rd Short',
        coordinates: const LatLng(11.258, 75.780),
        lastGoodPole: 'KZK-044',
        firstBadPole: 'KZK-045',
        timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
        voltageReading: 0,
        sensorData: 'N/A',
        status: AlertStatus.neu,
      ),
      FaultAlert(
        id: 'FLT-005',
        locationName: 'Alappuzha Canal Zone Fault',
        coordinates: const LatLng(9.498, 76.338),
        lastGoodPole: 'ALP-071',
        firstBadPole: 'ALP-072',
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        voltageReading: 0,
        sensorData: 'N/A',
        status: AlertStatus.acknowledged,
      ),
      FaultAlert(
        id: 'FLT-006',
        locationName: 'Kollam Port Disruption',
        coordinates: const LatLng(8.893, 76.614),
        lastGoodPole: 'KLM-198',
        firstBadPole: 'KLM-199',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        voltageReading: 0,
        sensorData: 'N/A',
        status: AlertStatus.neu,
      ),
      FaultAlert(
        id: 'FLT-007',
        locationName: 'Munnar Substation Failure',
        coordinates: const LatLng(10.088, 77.059),
        lastGoodPole: 'MNR-032',
        firstBadPole: 'MNR-033',
        timestamp: DateTime.now().subtract(const Duration(hours: 3)),
        voltageReading: 0,
        sensorData: 'N/A',
        status: AlertStatus.neu,
      ),
      FaultAlert(
        id: 'FLT-008',
        locationName: 'Palakkad Industrial Area',
        coordinates: const LatLng(10.786, 76.654),
        lastGoodPole: 'PLK-067',
        firstBadPole: 'PLK-068',
        timestamp: DateTime.now().subtract(const Duration(hours: 4)),
        voltageReading: 0,
        sensorData: 'N/A',
        status: AlertStatus.inProgress,
      ),
      FaultAlert(
        id: 'FLT-009',
        locationName: 'Varkala Cliff Line Snag',
        coordinates: const LatLng(8.737, 76.716),
        lastGoodPole: 'VKL-019',
        firstBadPole: 'VKL-020',
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        voltageReading: 0,
        sensorData: 'N/A',
        status: AlertStatus.neu,
      ),
      FaultAlert(
        id: 'FLT-010',
        locationName: 'Thiruvananthapuram Technopark',
        coordinates: const LatLng(8.558, 76.874),
        lastGoodPole: 'TVM-301',
        firstBadPole: 'TVM-302',
        timestamp: DateTime.now().subtract(const Duration(hours: 6)),
        voltageReading: 0,
        sensorData: 'N/A',
        status: AlertStatus.acknowledged,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return constraints.maxWidth < 800
            ? _buildMobileLayout()
            : _buildDesktopLayout();
      },
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: _buildAlertsListSection(isDesktop: true)),
        Expanded(flex: 1, child: _buildStaticDataSection()),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildAlertsListSection(isDesktop: false),
          _buildStaticDataSection(),
        ],
      ),
    );
  }

  Widget _buildAlertsListSection({required bool isDesktop}) {
    // This is the widget that will contain the list.
    // Its configuration changes based on the platform.
    Widget listViewWidget;

    if (isDesktop) {
      // For desktop, wrap the ListView in Expanded to make it scrollable
      // within the available fixed space.
      listViewWidget = Expanded(
        child: ListView.builder(
          itemCount: _faultAlerts.length,
          itemBuilder: (context, index) {
            final alert = _faultAlerts[index];
            return FaultAlertCard(
              alert: alert,
              onTap: () {
                Navigator.of(context).push(
                  CupertinoPageRoute(
                    builder: (context) => MapScreen(initialAlert: alert),
                  ),
                );
              },
            );
          },
        ),
      );
    } else {
      // For mobile, use shrinkWrap so the list's height is based on its content,
      // allowing the SingleChildScrollView to manage the scrolling for the whole page.
      listViewWidget = ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _faultAlerts.length,
        itemBuilder: (context, index) {
          final alert = _faultAlerts[index];
          return FaultAlertCard(
            alert: alert,
            onTap: () {
              Navigator.of(context).push(
                CupertinoPageRoute(
                  builder: (context) => MapScreen(initialAlert: alert),
                ),
              );
            },
          );
        },
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Active Fault Reports",
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "Click a report to view its location and details on the map.",
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70),
          ),
          const SizedBox(height: 20),
          // Add the correctly configured widget here.
          listViewWidget,
        ],
      ),
    );
  }

  Widget _buildStaticDataSection() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1B263B),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(64),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      // FIX: Wrap the Column with a SingleChildScrollView to prevent overflow.
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "System Summary",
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
              title: "Monitored Pole Sections",
              value: _staticData['activeDevices'].toString(),
              color: Colors.blueAccent,
            ),
            _buildStaticInfoTile(
              icon: Icons.error_outline,
              title: "Active Faults",
              value: _staticData['breakagesReported'].toString(),
              color: Colors.orangeAccent,
            ),
            _buildStaticInfoTile(
              icon: Icons.power,
              title: "Grid Energy Load",
              value: _staticData['energyConsumption'],
              color: Colors.purpleAccent,
            ),
          ],
        ),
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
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
          ),
        ],
      ),
    );
  }
}

// --- FaultAlertCard Widget ---
class FaultAlertCard extends StatelessWidget {
  final FaultAlert alert;
  final VoidCallback onTap;

  const FaultAlertCard({super.key, required this.alert, required this.onTap});

  Color _getStatusColor(AlertStatus status) {
    switch (status) {
      case AlertStatus.neu:
        return Colors.red.shade400;
      case AlertStatus.acknowledged:
        return Colors.blue.shade300;
      case AlertStatus.inProgress:
        return Colors.orange.shade300;
      case AlertStatus.resolved:
        return Colors.green.shade300;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1B263B),
          borderRadius: BorderRadius.circular(12),
          border: Border(
            left: BorderSide(color: _getStatusColor(alert.status), width: 5),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: _getStatusColor(alert.status),
              size: 32,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    alert.locationName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'STATUS: ${alert.status.name.toUpperCase()}',
                    style: TextStyle(
                      color: Colors.white.withAlpha(178),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white24),
          ],
        ),
      ),
    );
  }
}
