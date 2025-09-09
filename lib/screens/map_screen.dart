//import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:sih_dashboard/models/fault_alert_model.dart';
import 'package:flutter_map_tile_caching/flutter_map_tile_caching.dart';

// Represents the status of an electric pole for map visualization.
enum PoleStatus { good, bad, lastGood }

// A simple class to hold pole information.
class ElectricPole {
  final String id;
  final LatLng coordinates;
  final PoleStatus status;
  final String alertId; // Link pole to its parent alert

  ElectricPole({
    required this.id,
    required this.coordinates,
    required this.status,
    required this.alertId,
  });
}

// Main screen widget
class MapScreen extends StatefulWidget {
  final FaultAlert? initialAlert;
  const MapScreen({super.key, this.initialAlert});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  final Distance _distance = const Distance();
  late final AnimationController _animationController;
  // State variables
  late List<FaultAlert> _staticAlerts;
  List<ElectricPole> _allPoles = [];
  FaultAlert? _focusedAlert;
  ElectricPole? _selectedPole;

  // --- Statewide good poles collection
  List<ElectricPole> _goodPoles = [];

  final _fmtcTileProvider = FMTCTileProvider.allStores(
    allStoresStrategy: BrowseStoreStrategy.readUpdateCreate,
    loadingStrategy: BrowseLoadingStrategy.onlineFirst,
  );

  // Kerala bounding box coordinates
  static const double keralaMinLat = 8.0;
  static const double keralaMaxLat = 12.8;
  static const double keralaMinLng = 74.5;
  static const double keralaMaxLng = 77.5;

  // Major cities in Kerala with their coordinates and density factors
  static const Map<String, Map<String, dynamic>> keralaCities = {
    'Thiruvananthapuram': {'lat': 8.5241, 'lng': 76.9366, 'density': 1.0},
    'Kochi': {'lat': 9.9312, 'lng': 76.2673, 'density': 1.2},
    'Kozhikode': {'lat': 11.2588, 'lng': 75.7804, 'density': 0.9},
    'Thrissur': {'lat': 10.5276, 'lng': 76.2144, 'density': 0.8},
    'Kollam': {'lat': 8.8932, 'lng': 76.6141, 'density': 0.7},
    'Alappuzha': {'lat': 9.4981, 'lng': 76.3388, 'density': 0.7},
    'Palakkad': {'lat': 10.7867, 'lng': 76.6548, 'density': 0.6},
    'Malappuram': {'lat': 11.0732, 'lng': 76.0740, 'density': 0.6},
    'Kannur': {'lat': 11.8745, 'lng': 75.3704, 'density': 0.6},
    'Kottayam': {'lat': 9.5916, 'lng': 76.5222, 'density': 0.5},
  };

  @override
  void initState() {
    super.initState();
    _generateMockData();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 2000), // Total animation time
      vsync: this,
    );

    // Set the initially focused alert
    if (widget.initialAlert != null) {
      _focusedAlert = _staticAlerts.firstWhere(
        (a) => a.id == widget.initialAlert!.id,
        orElse: () => _staticAlerts.first,
      );
    } else if (_staticAlerts.isNotEmpty) {
      _focusedAlert = _staticAlerts.first;
    }

    // Move the map to the focused alert after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _focusedAlert != null) {
        _mapController.move(_focusedAlert!.coordinates, 15.0);
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Function to check if a point is within Kerala boundaries
  bool _isInKerala(LatLng point) {
    // Simple rectangular check for Kerala boundaries
    if (point.latitude < keralaMinLat || point.latitude > keralaMaxLat) {
      return false;
    }
    if (point.longitude < keralaMinLng || point.longitude > keralaMaxLng) {
      return false;
    }

    // More detailed check to exclude sea areas
    // Western coastal line approximation
    if (point.longitude < 75.0 && point.latitude < 9.0) return false;
    if (point.longitude < 75.5 && point.latitude < 8.5) return false;
    if (point.longitude < 76.0 && point.latitude < 8.3) return false;

    return true;
  }

  // --- MOCK DATA GENERATION ---
  void _generateMockData() {
    // Expanded list of static alerts for a more populated map
    _staticAlerts = [
      FaultAlert(
        id: 'FLT-001',
        locationName: 'Edappally Bypass Fault',
        coordinates: const LatLng(10.027, 76.308),
        lastGoodPole: 'EDP-114',
        firstBadPole: 'EDP-115',
        timestamp: DateTime.now(),
        voltageReading: 0,
        sensorData: 'N/A',
      ),
      FaultAlert(
        id: 'FLT-002',
        locationName: 'Kakkanad Power Line Down',
        coordinates: const LatLng(9.998, 76.352),
        lastGoodPole: 'KKD-089',
        firstBadPole: 'KKD-090',
        timestamp: DateTime.now(),
        voltageReading: 0,
        sensorData: 'N/A',
      ),
      FaultAlert(
        id: 'FLT-003',
        locationName: 'Thrissur Town Outage',
        coordinates: const LatLng(10.527, 76.214),
        lastGoodPole: 'TSR-210',
        firstBadPole: 'TSR-211',
        timestamp: DateTime.now(),
        voltageReading: 0,
        sensorData: 'N/A',
      ),
      FaultAlert(
        id: 'FLT-004',
        locationName: 'Kozhikode Beach Rd Short',
        coordinates: const LatLng(11.258, 75.780),
        lastGoodPole: 'KZK-044',
        firstBadPole: 'KZK-045',
        timestamp: DateTime.now(),
        voltageReading: 0,
        sensorData: 'N/A',
      ),
      FaultAlert(
        id: 'FLT-005',
        locationName: 'Alappuzha Canal Zone Fault',
        coordinates: const LatLng(9.498, 76.338),
        lastGoodPole: 'ALP-071',
        firstBadPole: 'ALP-072',
        timestamp: DateTime.now(),
        voltageReading: 0,
        sensorData: 'N/A',
      ),
      FaultAlert(
        id: 'FLT-006',
        locationName: 'Kollam Port Disruption',
        coordinates: const LatLng(8.893, 76.614),
        lastGoodPole: 'KLM-198',
        firstBadPole: 'KLM-199',
        timestamp: DateTime.now(),
        voltageReading: 0,
        sensorData: 'N/A',
      ),
      FaultAlert(
        id: 'FLT-007',
        locationName: 'Munnar Substation Failure',
        coordinates: const LatLng(10.088, 77.059),
        lastGoodPole: 'MNR-032',
        firstBadPole: 'MNR-033',
        timestamp: DateTime.now(),
        voltageReading: 0,
        sensorData: 'N/A',
      ),
      FaultAlert(
        id: 'FLT-008',
        locationName: 'Palakkad Industrial Area',
        coordinates: const LatLng(10.786, 76.654),
        lastGoodPole: 'PLK-067',
        firstBadPole: 'PLK-068',
        timestamp: DateTime.now(),
        voltageReading: 0,
        sensorData: 'N/A',
      ),
      FaultAlert(
        id: 'FLT-009',
        locationName: 'Varkala Cliff Line Snag',
        coordinates: const LatLng(8.737, 76.716),
        lastGoodPole: 'VKL-019',
        firstBadPole: 'VKL-020',
        timestamp: DateTime.now(),
        voltageReading: 0,
        sensorData: 'N/A',
      ),
      FaultAlert(
        id: 'FLT-010',
        locationName: 'Thiruvananthapuram Technopark',
        coordinates: const LatLng(8.558, 76.874),
        lastGoodPole: 'TVM-301',
        firstBadPole: 'TVM-302',
        timestamp: DateTime.now(),
        voltageReading: 0,
        sensorData: 'N/A',
      ),
    ];

    List<ElectricPole> allGeneratedPoles = [];
    final random = Random();
    for (var alert in _staticAlerts) {
      // Create a grid of 15-20 poles for each alert area
      int poleCount = 15 + random.nextInt(6); // Random number between 15 and 20
      int badPoleIndex = 7;
      int lastGoodPoleIndex = 6;

      for (int i = 0; i < poleCount; i++) {
        PoleStatus status = PoleStatus.good;
        if (i == badPoleIndex) status = PoleStatus.bad;
        if (i == lastGoodPoleIndex) status = PoleStatus.lastGood;

        // Distribute poles in a slightly randomized grid
        double latOffset =
            (i % 5 - 2) * 0.0008 + (random.nextDouble() - 0.5) * 0.0003;
        double lngOffset =
            (i ~/ 5) * 0.0008 + (random.nextDouble() - 0.5) * 0.0003;

        allGeneratedPoles.add(
          ElectricPole(
            id: '${alert.lastGoodPole.substring(0, 3)}-${100 + i}',
            coordinates: LatLng(
              alert.coordinates.latitude + latOffset,
              alert.coordinates.longitude + lngOffset,
            ),
            status: status,
            alertId: alert.id,
          ),
        );
      }
    }
    _allPoles = allGeneratedPoles;

    // --- Generate realistic statewide good poles across Kerala ---
    List<ElectricPole> statePoles = [];
    final rand = Random();
    int idx = 0;

    // Generate poles around major cities with higher density
    for (var city in keralaCities.entries) {
      final cityData = city.value;
      final density = (cityData['density'] * 200)
          .round(); // Base number of poles per city

      for (int i = 0; i < density; i++) {
        // Create clustered distribution around city centers
        double latOffset =
            (rand.nextDouble() - 0.5) * 0.2 * cityData['density'];
        double lngOffset =
            (rand.nextDouble() - 0.5) * 0.2 * cityData['density'];

        LatLng poleCoords = LatLng(
          cityData['lat'] + latOffset,
          cityData['lng'] + lngOffset,
        );

        // Only add if within Kerala boundaries
        if (_isInKerala(poleCoords)) {
          statePoles.add(
            ElectricPole(
              id: 'G-${idx++}',
              coordinates: poleCoords,
              status: PoleStatus.good,
              alertId: 'STATE',
            ),
          );
        }
      }
    }

    // Generate additional poles along major roads connecting cities
    final cityEntries = keralaCities.entries.toList();
    for (int i = 0; i < cityEntries.length - 1; i++) {
      for (int j = i + 1; j < cityEntries.length; j++) {
        final city1 = cityEntries[i];
        final city2 = cityEntries[j];

        // Only connect relatively nearby cities
        final distance = _distance.as(
          LengthUnit.Meter,
          LatLng(city1.value['lat'], city1.value['lng']),
          LatLng(city2.value['lat'], city2.value['lng']),
        );

        if (distance < 150000) {
          // Only connect cities less than 150km apart
          final polesAlongRoute = (distance / 5000).round(); // Pole every ~5km

          for (int k = 1; k < polesAlongRoute; k++) {
            final ratio = k / polesAlongRoute;
            double lat =
                city1.value['lat'] +
                (city2.value['lat'] - city1.value['lat']) * ratio;
            double lng =
                city1.value['lng'] +
                (city2.value['lng'] - city1.value['lng']) * ratio;

            // Add some randomness to avoid perfect lines
            lat += (rand.nextDouble() - 0.5) * 0.02;
            lng += (rand.nextDouble() - 0.5) * 0.02;

            LatLng poleCoords = LatLng(lat, lng);

            if (_isInKerala(poleCoords)) {
              statePoles.add(
                ElectricPole(
                  id: 'G-${idx++}',
                  coordinates: poleCoords,
                  status: PoleStatus.good,
                  alertId: 'STATE',
                ),
              );
            }
          }
        }
      }
    }

    // Add random poles in rural areas with lower density
    for (int i = 0; i < 800; i++) {
      double lat =
          keralaMinLat + rand.nextDouble() * (keralaMaxLat - keralaMinLat);
      double lng =
          keralaMinLng + rand.nextDouble() * (keralaMaxLng - keralaMinLng);

      LatLng poleCoords = LatLng(lat, lng);

      // Only add if within Kerala boundaries
      if (_isInKerala(poleCoords)) {
        statePoles.add(
          ElectricPole(
            id: 'G-${idx++}',
            coordinates: poleCoords,
            status: PoleStatus.good,
            alertId: 'STATE',
          ),
        );
      }
    }

    _goodPoles = statePoles;
  }

  void _fluidAnimateToLocation(LatLng targetCoordinates) {
    _animationController.stop();
    // ignore: invalid_use_of_protected_member
    _animationController.clearListeners();

    // Set a longer duration to slow down the animation.
    // The ideal place for this is the AnimationController's constructor,
    // but it can also be set dynamically like this.
    _animationController.duration = const Duration(
      milliseconds: 2500,
    ); // Slower: 2.5 seconds

    // 1. Define the animation's start and end points
    final startZoom = _mapController.camera.zoom;
    final startCenter = _mapController.camera.center;
    // A lower value here means we zoom out more.
    const zoomOutLevel = 3.5; // Increased zoom out from 5.0
    const finalZoomLevel = 15.0;

    // 2. Create Tweens that define the path for zoom and center
    final zoomTween = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: startZoom, end: zoomOutLevel),
        weight: 40.0,
      ),
      TweenSequenceItem(
        tween: Tween(begin: zoomOutLevel, end: finalZoomLevel),
        weight: 60.0,
      ),
    ]).chain(CurveTween(curve: Curves.easeInOut));

    final centerTween = LatLngTween(begin: startCenter, end: targetCoordinates);

    // 3. Create the animation driven by our controller
    final animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.fastOutSlowIn,
    );

    // 4. Add a listener to update the map on every "frame" of the animation
    _animationController.addListener(() {
      _mapController.move(
        centerTween.evaluate(animation),
        zoomTween.evaluate(animation),
      );
    });

    // 5. Start the animation!
    _animationController.forward(from: 0.0);
  }

  // --- UI BUILD METHOD ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      body: Column(
        children: [
          // --- MAP SECTION (Top 60%) ---
          Expanded(
            flex: 6,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: const LatLng(10.8505, 76.2711),
                    initialZoom: 7.5,
                    onTap: (_, _) => setState(() {
                      _focusedAlert = null;
                      _selectedPole = null;
                    }),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          "https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png",
                      subdomains: ['a', 'b', 'c', 'd'],
                      userAgentPackageName: 'com.example.yourapp',
                      tileProvider: _fmtcTileProvider,
                    ),

                    // --- Draw connections between statewide good poles ---
                    _buildGoodPoleLines(),

                    // --- Draw statewide green good pole markers ---
                    _buildGoodPoleMarkers(),

                    _buildPoleLines(),
                    _buildPoleMarkers(),
                  ],
                ),
                _buildZoomControls(),
                _buildMapLegend(),
              ],
            ),
          ),

          // --- BOTTOM PANEL (40%) ---
          Expanded(
            flex: 4,
            child: Container(
              color: const Color(0xFF1B263B),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _selectedPole == null
                    ? _buildAlertsListPanel()
                    : _buildPoleDetailsPanel(_selectedPole!),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- MAP OVERLAY WIDGETS ---
  Widget _buildZoomControls() {
    return Positioned(
      bottom: 20,
      right: 20,
      child: Column(
        children: [
          IconButton(
            onPressed: () => _mapController.move(
              _mapController.camera.center,
              _mapController.camera.zoom + 1,
            ),
            icon: const Icon(Icons.add, color: Colors.white),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFF1B263B),
              shape: const CircleBorder(),
            ),
          ),
          const SizedBox(height: 8),
          IconButton(
            onPressed: () => _mapController.move(
              _mapController.camera.center,
              _mapController.camera.zoom - 1,
            ),
            icon: const Icon(Icons.remove, color: Colors.white),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFF1B263B),
              shape: const CircleBorder(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapLegend() {
    return Positioned(
      bottom: 20,
      left: 20,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF1B263B).withAlpha(204),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Legend",
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            _buildLegendRow(Colors.redAccent, "Faulty Pole"),
            _buildLegendRow(Colors.yellowAccent, "Last Good Pole"),
            _buildLegendRow(Colors.greenAccent, "Good Pole"),
            // Added legend row for statewide good poles (smaller)
            _buildLegendRow(Colors.green.withAlpha(230), "Statewide Good Pole"),
          ],
        ),
      ),
    );
  }

  PolylineLayer _buildGoodPoleLines() {
    if (_goodPoles.isEmpty) {
      return PolylineLayer(polylines: []);
    }

    // Create connections between nearby poles to simulate power lines
    List<Polyline> polylines = [];
    final distance = const Distance();

    for (int i = 0; i < _goodPoles.length; i++) {
      for (int j = i + 1; j < min(i + 10, _goodPoles.length); j++) {
        final pole1 = _goodPoles[i];
        final pole2 = _goodPoles[j];

        final dist = distance.as(
          LengthUnit.Meter,
          pole1.coordinates,
          pole2.coordinates,
        );

        // Only connect poles that are relatively close to each other
        if (dist < 8000) {
          // 8km maximum distance for connection
          polylines.add(
            Polyline(
              points: [pole1.coordinates, pole2.coordinates],
              strokeWidth: 0.8,
              color: Colors.green.withAlpha(70),
            ),
          );
        }
      }
    }

    return PolylineLayer(polylines: polylines);
  }

  MarkerLayer _buildGoodPoleMarkers() {
    return MarkerLayer(
      markers: _goodPoles.map((pole) {
        return Marker(
          width: 6,
          height: 6,
          point: pole.coordinates,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.green.withOpacity(0.95),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 2,
                  spreadRadius: 0.5,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  PolylineLayer _buildPoleLines() {
    Map<String, List<LatLng>> lines = {};
    for (var pole in _allPoles) {
      lines.putIfAbsent(pole.alertId, () => []).add(pole.coordinates);
    }
    return PolylineLayer(
      polylines: lines.values
          .map(
            (points) => Polyline(
              points: points,
              strokeWidth: 1.5,
              color: Colors.white.withAlpha(77),
            ),
          )
          .toList(),
    );
  }

  MarkerLayer _buildPoleMarkers() {
    return MarkerLayer(
      markers: _allPoles.map((pole) {
        Color color;
        double size;
        bool isFocused = _focusedAlert?.id == pole.alertId;
        switch (pole.status) {
          case PoleStatus.good:
            color = Colors.greenAccent;
            size = isFocused ? 12.0 : 8.0;
            break;
          case PoleStatus.lastGood:
            color = Colors.yellowAccent;
            size = isFocused ? 20.0 : 12.0;
            break;
          case PoleStatus.bad:
            color = Colors.redAccent;
            size = isFocused ? 24.0 : 16.0;
            break;
        }
        return Marker(
          width: 40,
          height: 40,
          point: pole.coordinates,
          child: GestureDetector(
            onTap: () {
              if (pole.status == PoleStatus.bad) {
                setState(() {
                  _focusedAlert = _staticAlerts.firstWhere(
                    (a) => a.id == pole.alertId,
                  );
                  _selectedPole = pole;
                  _mapController.move(pole.coordinates, 16.5);
                });
              }
            },
            child: Icon(
              Icons.circle,
              color: color,
              size: size,
              shadows: [
                if (isFocused)
                  BoxShadow(
                    color: color.withAlpha(128),
                    blurRadius: 15.0,
                    spreadRadius: 5.0,
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // --- BOTTOM PANEL BUILDERS ---
  Widget _buildAlertsListPanel() {
    return CustomScrollView(
      key: const ValueKey("AlertsList"),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              "Active Fault Alerts",
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final alert = _staticAlerts[index];
            final isSelected = _focusedAlert?.id == alert.id;
            return GestureDetector(
              onTap: () {
                setState(() => _focusedAlert = alert);
                _fluidAnimateToLocation(alert.coordinates);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF4A90E2)
                      : const Color(0xFF0D1B2A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? Colors.cyanAccent.withAlpha(128)
                        : Colors.white12,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert.locationName,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Between poles: ${alert.lastGoodPole} -> ${alert.firstBadPole}',
                      style: GoogleFonts.poppins(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            );
          }, childCount: _staticAlerts.length),
        ),
      ],
    );
  }

  Widget _buildPoleDetailsPanel(ElectricPole pole) {
    final parentAlert = _staticAlerts.firstWhere((a) => a.id == pole.alertId);
    final lastGoodPole = _allPoles.firstWhere(
      (p) => p.alertId == pole.alertId && p.status == PoleStatus.lastGood,
    );
    final distanceInMeters = _distance.as(
      LengthUnit.Meter,
      lastGoodPole.coordinates,
      pole.coordinates,
    );

    return CustomScrollView(
      key: ValueKey(pole.id),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: () => setState(() => _selectedPole = null),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
                const SizedBox(height: 10),
                // --- Main Info Card ---
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D1B2A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.redAccent.withAlpha(128)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        parentAlert.locationName,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Chip(
                            label: const Text("FAULT DETECTED"),
                            backgroundColor: Colors.redAccent.withAlpha(204),
                            labelStyle: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Chip(
                            label: const Text("RISK: HIGH"),
                            backgroundColor: Colors.deepOrange.withAlpha(204),
                            labelStyle: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white24, height: 40),
                _buildDetailRow(Icons.tag, "Faulty Pole ID", pole.id),
                _buildDetailRow(
                  Icons.social_distance,
                  "Est. Breakage Distance",
                  "${distanceInMeters.toStringAsFixed(1)} meters from ${lastGoodPole.id}",
                ),
                _buildDetailRow(
                  Icons.pin_drop,
                  "Coordinates",
                  "${pole.coordinates.latitude.toStringAsFixed(5)}, ${pole.coordinates.longitude.toStringAsFixed(5)}",
                ),
                const SizedBox(height: 20),
                Center(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.engineering_outlined),
                    label: const Text("Dispatch Crew"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      backgroundColor: Colors.orange.shade700,
                      foregroundColor: Colors.white,
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- HELPER WIDGETS ---
  Widget _buildLegendRow(Color color, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Icon(Icons.circle, color: color, size: 12),
          const SizedBox(width: 8),
          Text(text, style: GoogleFonts.poppins(color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white70, size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16,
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
