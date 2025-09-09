import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:sih_dashboard/providers/fault_provider.dart';

class MqttService {
  final FaultProvider _faultProvider;
  late MqttServerClient _client;

  MqttService(this._faultProvider) {
    _client = MqttServerClient.withPort(
      dotenv.env['MQTT_HOST']!,
      'flutter_sih_client_${DateTime.now().millisecondsSinceEpoch}',
      int.parse(dotenv.env['MQTT_PORT']!),
    );
    _client.logging(on: false);
    _client.onConnected = _onConnected;
    _client.onDisconnected = _onDisconnected;
    _client.onSubscribed = _onSubscribed;
  }

  Future<void> connect() async {
    try {
      await _client.connect();
    } catch (e) {
      debugPrint('Exception: $e');
      disconnect();
    }
  }

  void disconnect() {
    _client.disconnect();
  }

  void _onConnected() {
    debugPrint('MQTT Client connected');
    _client.subscribe(dotenv.env['MQTT_TOPIC']!, MqttQos.atLeastOnce);

    _client.updates!.listen((List<MqttReceivedMessage<MqttMessage>> c) {
      final MqttPublishMessage recMess = c[0].payload as MqttPublishMessage;
      final String payload = MqttPublishPayload.bytesToStringAsString(
        recMess.payload.message,
      );

      debugPrint('Received message: $payload from topic: ${c[0].topic}');
      _faultProvider.addOrUpdateFault(payload);
    });
  }

  void _onDisconnected() {
    debugPrint('MQTT Client disconnected');
  }

  void _onSubscribed(String topic) {
    debugPrint('Subscribed to topic: $topic');
  }
}
