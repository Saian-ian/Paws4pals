import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:mqtt_client/mqtt_client.dart' as mqtt;
import 'package:mqtt_client/mqtt_server_client.dart';

import '../models/vest_models.dart';

/// Unified repository to receive data from Firebase, MQTT, or BLE depending on availability.
class VestRepository {
  final _controller = StreamController<VestReading>.broadcast();
  Stream<VestReading> get readingsStream => _controller.stream;

  StreamSubscription? _mqttSub;
  StreamSubscription? _firestoreSub;

  // Configure these from UI/environment in real app
  String mqttHost = 'test.mosquitto.org';
  String mqttTopic = 'smartvest/readings';

  Future<void> start() async {
    // Try Firebase first
    try {
      await _startFirestore();
      return;
    } catch (_) {
      // fallthrough
    }

    // Try MQTT
    try {
      await _startMqtt();
      return;
    } catch (_) {
      // fallthrough
    }

    // Try BLE scan as last resort
    try {
      await _startBle();
      return;
    } catch (_) {
      // give up silently; UI can show disconnected
    }
  }

  Future<void> _startFirestore() async {
    final snapshots = FirebaseFirestore.instance
        .collection('vest_readings')
        .orderBy('ts', descending: true)
        .limit(50)
        .snapshots();
    _firestoreSub = snapshots.listen((query) {
      for (final doc in query.docs) {
        final data = doc.data();
        _controller.add(VestReading.fromJson(data));
      }
    });
  }

  Future<void> _startMqtt() async {
    final client = MqttServerClient.withPort(mqttHost, 'smart_vest_app_${DateTime.now().millisecondsSinceEpoch}', 1883)
      ..logging(on: false)
      ..keepAlivePeriod = 20
      ..onConnected = () {}
      ..onDisconnected = () {};

    await client.connect();
    client.subscribe(mqttTopic, mqtt.MqttQos.atLeastOnce);
    _mqttSub = client.updates!.listen((events) {
      for (final e in events) {
        final msg = e.payload as mqtt.MqttPublishMessage;
        final payload = mqtt.MqttPublishPayload.bytesToStringAsString(msg.payload.message);
        try {
          final map = json.decode(payload) as Map<String, dynamic>;
          _controller.add(VestReading.fromJson(map));
        } catch (_) {
          if (kDebugMode) {
            print('Invalid MQTT payload: $payload');
          }
        }
      }
    });
  }

  Future<void> _startBle() async {
    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));
    // In real app we filter by name/service UUID; here we only simulate
    await Future.delayed(const Duration(seconds: 5));
    await FlutterBluePlus.stopScan();
  }

  void dispose() {
    _mqttSub?.cancel();
    _firestoreSub?.cancel();
    _controller.close();
  }
}
