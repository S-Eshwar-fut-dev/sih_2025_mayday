import 'package:latlong2/latlong.dart';

enum AlertStatus { neu, acknowledged, inProgress, resolved }

class FaultAlert {
  final String id;
  final String locationName;
  final String lastGoodPole;
  final String firstBadPole;
  final LatLng coordinates;
  final DateTime timestamp;
  AlertStatus status;
  final double voltageReading;
  final String sensorData;

  FaultAlert({
    required this.id,
    required this.locationName,
    required this.lastGoodPole,
    required this.firstBadPole,
    required this.coordinates,
    required this.timestamp,
    this.status = AlertStatus.neu,
    required this.voltageReading,
    required this.sensorData,
  });

  // Factory constructor to create a FaultAlert from a JSON map
  factory FaultAlert.fromJson(Map<String, dynamic> json) {
    return FaultAlert(
      id: json['id'],
      locationName: json['locationName'],
      lastGoodPole: json['lastGoodPole'],
      firstBadPole: json['firstBadPole'],
      coordinates: LatLng(json['lat'], json['lng']),
      timestamp: DateTime.parse(json['timestamp']),
      status: AlertStatus.values.firstWhere(
        (e) => e.toString() == 'AlertStatus.${json['status']}',
        orElse: () => AlertStatus.neu,
      ),
      voltageReading: (json['voltageReading'] as num).toDouble(),
      sensorData: json['sensorData'],
    );
  }
}
