import 'package:mqtt_client/mqtt_browser_client.dart';
import 'package:mqtt_client/mqtt_client.dart';

MqttClient createPlatformMqttClient({
  required String host,
  required String clientId,
  required int port,
  required bool useWebSocket,
}) {
  String url = host.trim();
  if (!url.startsWith('ws://') && !url.startsWith('wss://')) {
    url = 'wss://$url:$port/mqtt';
  }
  final client = MqttBrowserClient(url, clientId);
  client.port = port;
  client.websocketProtocols = MqttClientConstants.protocolsSingleDefault;
  return client;
}
