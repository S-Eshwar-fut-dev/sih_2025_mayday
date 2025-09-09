import 'dart:collection';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:sih_dashboard/models/fault_alert_model.dart';

class FaultProvider with ChangeNotifier {
  final List<FaultAlert> _alerts = [];

  // Use an UnmodifiableListView to prevent direct modification of the list from the UI
  UnmodifiableListView<FaultAlert> get alerts => UnmodifiableListView(_alerts);

  // Method to handle incoming JSON data from MQTT
  void addOrUpdateFault(String jsonData) {
    try {
      final Map<String, dynamic> data = jsonDecode(jsonData);
      final newAlert = FaultAlert.fromJson(data);

      // Check if an alert with the same ID already exists
      int index = _alerts.indexWhere((alert) => alert.id == newAlert.id);

      if (index != -1) {
        // Update existing alert
        _alerts[index] = newAlert;
      } else {
        // Add new alert
        _alerts.insert(0, newAlert); // Add to the top of the list
      }

      // Notify all listening widgets that the data has changed
      notifyListeners();
    } catch (e) {
      debugPrint("Error parsing fault data: $e");
    }
  }

  // Method to update the status of an alert (e.g., when a user acknowledges it)
  void updateStatus(String alertId, AlertStatus newStatus) {
    int index = _alerts.indexWhere((alert) => alert.id == alertId);
    if (index != -1) {
      _alerts[index].status = newStatus;
      notifyListeners();
    }
  }
}
