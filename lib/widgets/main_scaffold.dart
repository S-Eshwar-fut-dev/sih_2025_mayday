// lib/widgets/main_scaffold.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sih_dashboard/screens/dashboard_screen.dart';
import 'package:sih_dashboard/screens/map_screen.dart';
import 'package:sih_dashboard/screens/profile_screen.dart';
import 'package:sih_dashboard/services/mqtt_service.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selectedIndex = 0;

  // This is the list of screens that the bottom navigation bar will switch between.
  static final List<Widget> _widgetOptions = <Widget>[
    const DashboardScreen(),
    const MapScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // This connects to the MQTT broker as soon as the app starts.
    // It's wrapped in addPostFrameCallback to ensure the context is ready.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MqttService>(context, listen: false).connect();
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MAYDAY Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () {
              // You can add logic here to show a list of notifications.
            },
          ),
        ],
      ),
      // IndexedStack keeps the state of each screen alive.
      // So, if you scroll on the dashboard, switch to the map, and come back,
      // your scroll position will be saved.
      body: IndexedStack(index: _selectedIndex, children: _widgetOptions),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_sharp),
            label: 'Map View',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
