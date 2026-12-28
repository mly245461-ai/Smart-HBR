import 'dart:convert';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

import '../models/reading.dart';

class MqttService {
  MqttServerClient? _client;

  Future<void> connect({
    required String host,
    required String topic,
    required void Function(Reading) onReading,
    required void Function(bool) onStatus,
  }) async {
    final client = MqttServerClient.withPort(
      host,
      'smartbr_${DateTime.now().millisecondsSinceEpoch}',
      1883,
    );

    _client = client;

    client.logging(on: false);
    client.keepAlivePeriod = 30;
    client.autoReconnect = true;

    client.onConnected = () => onStatus(true);
    client.onDisconnected = () => onStatus(false);
    client.onSubscribed = (_) {};

    client.connectionMessage = MqttConnectMessage()
        .withClientIdentifier(
          'smartbr_${DateTime.now().millisecondsSinceEpoch}',
        )
        .startClean()
        .withWillQos(MqttQos.atLeastOnce);

    try {
      await client.connect();

      if (client.connectionStatus?.state !=
          MqttConnectionState.connected) {
        onStatus(false);
        client.disconnect();
        return;
      }

      onStatus(true);

      client.subscribe(topic, MqttQos.atLeastOnce);

      client.updates?.listen((events) {
        for (final event in events) {
          final message = event.payload as MqttPublishMessage;

          final payload =
              MqttPublishPayload.bytesToStringAsString(
            message.payload.message,
          );

          try {
            final decoded = jsonDecode(payload);

            if (decoded is Map<String, dynamic>) {
              onReading(Reading.fromJson(decoded));
            } else if (decoded is List && decoded.length >= 2) {
              onReading(
                Reading(
                  time: DateTime.now(),
                  left: double.tryParse('${decoded[0]}') ?? 0,
                  right: double.tryParse('${decoded[1]}') ?? 0,
                ),
              );
            }
          } catch (_) {
            final values = payload.split(',');

            if (values.length >= 2) {
              final left = double.tryParse(values[0].trim());
              final right = double.tryParse(values[1].trim());

              if (left != null && right != null) {
                onReading(
                  Reading(
                    time: DateTime.now(),
                    left: left,
                    right: right,
                  ),
                );
              }
            }
          }
        }
      });
    } catch (_) {
      onStatus(false);
      client.disconnect();
    }
  }

  void disconnect() {
    _client?.disconnect();
    _client = null;
  }
}
