import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

MqttClient createPlatformMqttClient({
  required String host,
  required String clientId,
  required int port,
  required bool useWebSocket,
}) {
  String server = host.trim();
  if (useWebSocket && !server.startsWith('ws://') && !server.startsWith('wss://')) {
    server = 'wss://$server/mqtt';
  }
  final client = MqttServerClient.withPort(server, clientId, port);
  if (useWebSocket) {
    client.useWebSocket = true;
    client.websocketProtocols = MqttClientConstants.protocolsSingleDefault;
  } else if (port == 8883) {
    client.secure = true;
  }
  return client;
}
