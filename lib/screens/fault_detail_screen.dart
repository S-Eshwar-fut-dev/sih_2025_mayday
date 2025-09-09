// lib/screens/fault_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
//import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:sih_dashboard/models/fault_alert_model.dart';
import 'package:sih_dashboard/providers/fault_provider.dart';

class FaultDetailScreen extends StatelessWidget {
  final FaultAlert alert;

  const FaultDetailScreen({super.key, required this.alert});

  @override
  Widget build(BuildContext context) {
    final faultProvider = Provider.of<FaultProvider>(context, listen: false);

    return Scaffold(
      // Use the same background color as the dashboard
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        // Styled AppBar to match the dashboard
        backgroundColor: const Color(0xFF1B263B),
        elevation: 4,
        title: Text(
          'Fault ID: ${alert.id}',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- HEADER SECTION ---
              Text(
                alert.locationName,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 28,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              // --- STATUS CHIP ---
              Consumer<FaultProvider>(
                builder: (context, provider, child) {
                  // Find the latest version of the alert to show real-time status updates
                  final latestAlert = provider.alerts.firstWhere(
                    (a) => a.id == alert.id,
                    orElse: () => alert,
                  );
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Chip(
                      label: Text(
                        latestAlert.status.name.toUpperCase(),
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      backgroundColor: _getStatusColor(latestAlert.status),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // --- DETAILS CARD ---
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B263B),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _buildDetailRow(
                      context,
                      Icons.pin_drop,
                      'Last Good Pole',
                      alert.lastGoodPole,
                    ),
                    _buildDetailRow(
                      context,
                      Icons.pin_drop_outlined,
                      'First Bad Pole',
                      alert.firstBadPole,
                    ),
                    _buildDetailRow(
                      context,
                      Icons.timer,
                      'Timestamp',
                      DateFormat.yMd().add_jm().format(alert.timestamp),
                    ),
                    _buildDetailRow(
                      context,
                      Icons.flash_on,
                      'Last Voltage',
                      '${alert.voltageReading} V',
                    ),
                    _buildDetailRow(
                      context,
                      Icons.sensors,
                      'Sensor Data',
                      alert.sensorData,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // --- MAP SECTION ---
              Text(
                "Fault Location",
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 250,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: alert.coordinates,
                      initialZoom: 15,
                    ),
                    children: [
                      // Using a dark map theme to match our UI
                      TileLayer(
                        urlTemplate:
                            "https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png",
                        subdomains: const ['a', 'b', 'c', 'd'],
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: alert.coordinates,
                            width: 80,
                            height: 80,
                            child: const Icon(
                              Icons.location_pin,
                              color: Colors.redAccent,
                              size: 50,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
      // --- ACTION BUTTONS ---
      bottomNavigationBar: _buildActionButtons(context, faultProvider),
    );
  }

  /// Builds a styled row for displaying a piece of detail information.
  Widget _buildDetailRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        children: [
          Icon(icon, size: 22, color: Colors.white70),
          const SizedBox(width: 16),
          Text(
            '$label:',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: Colors.white70,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

  /// Determines the color for the status chip.
  Color _getStatusColor(AlertStatus status) {
    switch (status) {
      case AlertStatus.neu:
        return Colors.red.shade700;
      case AlertStatus.acknowledged:
        return Colors.orange.shade700;
      case AlertStatus.inProgress:
        return Colors.blue.shade700;
      case AlertStatus.resolved:
        return Colors.green.shade700;
    }
  }

  /// Builds the bottom navigation bar with action buttons.
  Widget _buildActionButtons(
    BuildContext context,
    FaultProvider faultProvider,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: const BoxDecoration(
        color: Color(0xFF1B263B),
        border: Border(top: BorderSide(color: Colors.black26, width: 1.0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                faultProvider.updateStatus(alert.id, AlertStatus.acknowledged);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Fault Acknowledged!')),
                );
              },
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Acknowledge'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                faultProvider.updateStatus(alert.id, AlertStatus.inProgress);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Crew has been notified!')),
                );
              },
              icon: const Icon(Icons.engineering_outlined),
              label: const Text('Assign Crew'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
