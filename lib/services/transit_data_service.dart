import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:mqtt_client/mqtt_client.dart';

import '../data/jakarta_route_geometries.dart';
import '../models/transit_models.dart';
import 'tj_mqtt_client_factory.dart';

/// Snapshot emitted by [TransJakartaMqttService] or [TransJakartaTijeApiService].
class TjMqttSnapshot {
  const TjMqttSnapshot({
    required this.vehicles,
    required this.isLiveFromMqtt,
    required this.isConnected,
    required this.timestamp,
    this.statusNote,
  });

  final List<LiveVehicle> vehicles;
  final bool isLiveFromMqtt;
  final bool isConnected;
  final DateTime timestamp;
  final String? statusNote;
}

/// Official TransJakarta Tije REST API client (adapted from jaktransit.zip).
///
/// 1. `POST https://tijeapi.transjakarta.co.id/v1/auth/login/guest`
/// 2. `GET  https://tijeapi.transjakarta.co.id/v1/bus?latitude=...&longitude=...&radius=15`
///
/// All returned vehicles are real-time fleet positions (`isEstimated: false`),
/// NEVER labeled **"Live Perkiraan"**.
class TransJakartaTijeApiService {
  TransJakartaTijeApiService({
    http.Client? client,
    this.deviceId = 'tj-transgo-01',
    this.enableNetwork = true,
  }) : _client = client ?? http.Client();

  static const String baseUrl = 'https://tijeapi.transjakarta.co.id';
  static const double _centerLat = -6.2000;
  static const double _centerLon = 106.8229;
  static const int _maxVisibleBuses = 45;

  final http.Client _client;
  final String deviceId;
  final bool enableNetwork;

  String? _cachedToken;
  int _tokenExpiryEpochSec = 0;

  Map<String, String> get _commonHeaders => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'User-Agent': 'okhttp/4.12.0',
        'X-App-OS': 'android',
        'X-App-Version': '2.10.2',
        'X-Device-ID': deviceId,
      };

  Future<String?> _getOrFetchGuestToken() async {
    final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    if (_cachedToken != null &&
        _cachedToken!.isNotEmpty &&
        _tokenExpiryEpochSec > nowSec + 60) {
      return _cachedToken;
    }

    try {
      final resp = await _client
          .post(
            Uri.parse('$baseUrl/v1/auth/login/guest'),
            headers: _commonHeaders,
            body: jsonEncode({'device_id': deviceId}),
          )
          .timeout(const Duration(seconds: 6));

      if (resp.statusCode != 200) return _cachedToken;
      final body = jsonDecode(resp.body);
      if (body is! Map<String, dynamic>) return _cachedToken;

      final token = body['token']?.toString();
      if (token == null || token.isEmpty) return _cachedToken;

      _cachedToken = token;
      final validUntil = body['token_valid_until'];
      _tokenExpiryEpochSec = validUntil is num
          ? validUntil.toInt()
          : (nowSec + 86400);
      return _cachedToken;
    } catch (_) {
      return _cachedToken;
    }
  }

  /// Fetches live TransJakarta buses across Central, South, and North hubs.
  /// Returns `(vehicles, totalRawCount, errorMessage)`.
  Future<({List<LiveVehicle> vehicles, int totalCount, String? error})>
      fetchLiveBuses() async {
    if (!enableNetwork) {
      return (vehicles: const <LiveVehicle>[], totalCount: 0, error: null);
    }

    final token = await _getOrFetchGuestToken();
    if (token == null || token.isEmpty) {
      return (
        vehicles: const <LiveVehicle>[],
        totalCount: 0,
        error: 'Gagal login guest ke Tije API',
      );
    }

    final headers = {
      ..._commonHeaders,
      'Authorization': 'Bearer $token',
    };

    const hubs = [
      (-6.2088, 106.8456), // Sudirman / Dukuh Atas / Manggarai
      (-6.2435, 106.7990), // Blok M / CSW
      (-6.1670, 106.8202), // Harmoni / Monas / Kota
    ];

    final byId = <String, LiveVehicle>{};
    for (final (lat, lon) in hubs) {
      try {
        final uri = Uri.parse(
          '$baseUrl/v1/bus?latitude=$lat&longitude=$lon&radius=15',
        );
        final resp =
            await _client.get(uri, headers: headers).timeout(const Duration(seconds: 7));
        if (resp.statusCode != 200) continue;

        final parsed = TransJakartaMqttService.parsePayload(
          '/mobile_armada/api',
          resp.body,
        );
        for (final bus in parsed) {
          byId[bus.id] = bus;
        }
      } catch (_) {
        // Continue with other hubs if one times out.
      }
    }

    if (byId.isEmpty) {
      return (
        vehicles: const <LiveVehicle>[],
        totalCount: 0,
        error: 'Data armada TJ sementara kosong',
      );
    }

    final totalCount = byId.length;
    final list = byId.values.toList();
    // Prioritize BRT buses and buses closest to Central Jakarta.
    list.sort((a, b) {
      final da = pow(a.lat - _centerLat, 2) + pow(a.lon - _centerLon, 2);
      final db = pow(b.lat - _centerLat, 2) + pow(b.lon - _centerLon, 2);
      final aBoost = a.mode == TransitMode.tj ? 0.0 : 0.0005;
      final bBoost = b.mode == TransitMode.tj ? 0.0 : 0.0005;
      return (da + aBoost).compareTo(db + bBoost);
    });

    return (
      vehicles: list.take(_maxVisibleBuses).toList(),
      totalCount: totalCount,
      error: null,
    );
  }
}

/// Real-time MQTT subscriber for TransJakarta's live fleet telemetry.
///
/// Defaults to TransJakarta's public anonymous WebSocket MQTT broker:
/// - Broker: `wss://mqtt.tj.co.id:8084/mqtt`
/// - Topic: `/mobile_armada/#`
/// - Topic shape: `/mobile_armada/{corridor_segment}/{route_code}/{trip_id}/{bus_body_no}`
///
/// TransJakarta data is ALWAYS treated as real-time (`isEstimated: false`),
/// never labeled **"Live Perkiraan"**.
class TransJakartaMqttService {
  TransJakartaMqttService({
    String? host,
    int? port,
    String? topic,
    bool? useWebSocket,
    String? username,
    String? password,
  })  : host = host ??
            const String.fromEnvironment(
              'TJ_MQTT_HOST',
              defaultValue: 'wss://mqtt.tj.co.id/mqtt',
            ),
        port = port ??
            const int.fromEnvironment('TJ_MQTT_PORT', defaultValue: 8084),
        topic = topic ??
            const String.fromEnvironment(
              'TJ_MQTT_TOPIC',
              defaultValue: '/mobile_armada/#',
            ),
        useWebSocket = useWebSocket ??
            const bool.fromEnvironment('TJ_MQTT_USE_WS', defaultValue: true),
        username = username ??
            const String.fromEnvironment('TJ_MQTT_USERNAME', defaultValue: ''),
        password = password ??
            const String.fromEnvironment('TJ_MQTT_PASSWORD', defaultValue: '');

  final String host;
  final int port;
  final String topic;
  final bool useWebSocket;
  final String username;
  final String password;

  static const double _centerLat = -6.2000;
  static const double _centerLon = 106.8229;
  static const int _maxVisibleBuses = 45;

  MqttClient? _client;
  StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>? _updatesSub;
  Timer? _flushTimer;
  bool _dirty = false;
  final StreamController<TjMqttSnapshot> _controller =
      StreamController<TjMqttSnapshot>.broadcast();
  final Map<String, LiveVehicle> _busesById = {};
  bool _isConnected = false;

  bool get isConfigured => host.trim().isNotEmpty;
  bool get isConnected => _isConnected;
  int get busCount => _busesById.length;
  Stream<TjMqttSnapshot> get snapshots => _controller.stream;

  /// Parses an incoming `/mobile_armada/#` or `tijeapi.transjakarta.co.id/v1/bus`
  /// JSON payload into [LiveVehicle] objects marked as real-time (`isEstimated: false`).
  static List<LiveVehicle> parsePayload(
    String topic,
    String payload, {
    DateTime? receivedAt,
  }) {
    final decoded = jsonDecode(payload);
    final List<dynamic> rawList;
    if (decoded is List) {
      rawList = decoded;
    } else if (decoded is Map<String, dynamic>) {
      final candidate = decoded['data'] ??
          decoded['vehicles'] ??
          decoded['buses'] ??
          decoded['features'];
      rawList = candidate is List ? candidate : [decoded];
    } else {
      return const [];
    }

    final segments = topic.split('/').where((s) => s.isNotEmpty).toList();
    String? topicRoute;
    String? topicBusId;
    if (segments.length >= 5 && segments.first == 'mobile_armada') {
      topicRoute = segments[2];
      topicBusId = segments[4];
    } else if (segments.isNotEmpty) {
      topicBusId = segments.lastWhere(
        (s) => s != '#' && s != '+',
        orElse: () => 'tj',
      );
    }

    final result = <LiveVehicle>[];
    for (var i = 0; i < rawList.length; i++) {
      final entry = rawList[i];
      if (entry is! Map<String, dynamic>) continue;

      final props = entry['properties'] is Map<String, dynamic>
          ? entry['properties'] as Map<String, dynamic>
          : entry;
      final geom = entry['geometry'] is Map<String, dynamic>
          ? entry['geometry'] as Map<String, dynamic>
          : null;

      double? lat = _toDouble(props['latitude'] ?? props['lat']);
      double? lon = _toDouble(
        props['longitude'] ?? props['lon'] ?? props['lng'],
      );
      if ((lat == null || lon == null) &&
          geom != null &&
          geom['coordinates'] is List) {
        final coords = geom['coordinates'] as List;
        if (coords.length >= 2) {
          lon = _toDouble(coords[0]);
          lat = _toDouble(coords[1]);
        }
      }
      if (lat == null || lon == null) continue;
      if (lat == 0.0 && lon == 0.0) continue;

      final routeCode = (props['route_code'] ??
              props['route'] ??
              props['corridor'] ??
              props['koridor'] ??
              topicRoute ??
              '1')
          .toString()
          .trim();

      final busBodyNo = (props['bus_body_no'] ??
              props['bus_id'] ??
              props['vehicle_id'] ??
              props['id'] ??
              topicBusId ??
              'tj_$i')
          .toString()
          .trim();

      final typeStr = (props['type'] ?? '').toString().toLowerCase();
      final isMikro = typeStr.contains('mikro') ||
          routeCode.toUpperCase().startsWith('JAK');
      final mode = isMikro ? TransitMode.mikrotrans : TransitMode.tj;

      final nextStopsField = props['next_stops']?.toString();
      String nextStop = (props['next_stop'] ??
              props['halte_berikutnya'] ??
              (nextStopsField != null && nextStopsField.contains('-')
                  ? nextStopsField.split('-').last.trim()
                  : nextStopsField) ??
              props['trip_headsign'] ??
              props['route_name'] ??
              props['destination'] ??
              'Koridor $routeCode')
          .toString();

      final estMin = _toDouble(props['estimated_time_next_stops']);
      String etaText = estMin != null
          ? '${estMin.round().clamp(1, 99)} mnt'
          : (props['eta'] ?? 'Live').toString();

      final stops = props['stops'];
      if (stops is List && stops.isNotEmpty) {
        final firstStop = stops.first;
        if (firstStop is Map<String, dynamic>) {
          final stopName =
              (firstStop['name'] ?? firstStop['parent_stop_name'])?.toString();
          if (stopName != null && stopName.isNotEmpty) {
            nextStop = stopName;
          }
          final etaSeconds = _toDouble(firstStop['eta']);
          if (etaSeconds != null && etaSeconds >= 0) {
            if (etaSeconds < 60) {
              etaText = '<1 mnt';
            } else {
              final mins = (etaSeconds / 60).round();
              etaText = '$mins mnt';
            }
          }
        }
      }

      final headsign = (props['trip_headsign'] ??
              props['route_name'] ??
              props['route_long_name'])
          ?.toString()
          .trim();
      final routeTitle = (headsign != null && headsign.isNotEmpty)
          ? headsign
          : nextStop;

      final badgeCode = isMikro
          ? routeCode.toUpperCase()
          : (routeCode.toUpperCase().startsWith('TJ')
              ? routeCode.toUpperCase()
              : 'TJ $routeCode');

      final speed = _toDouble(props['speed'])?.round() ?? 0;
      final passengers = props['passengers_status']?.toString().trim();
      final statusParts = <String>['Live TJ'];
      if (speed > 0) statusParts.add('$speed km/j');
      if (passengers != null && passengers.isNotEmpty) {
        statusParts.add(passengers);
      }

      result.add(
        LiveVehicle(
          id: busBodyNo,
          mode: mode,
          code: badgeCode,
          pillText: routeCode,
          desktopPillText: '$badgeCode • $etaText',
          routeTitle: routeTitle,
          desktopRouteTitle: '$badgeCode — $routeTitle',
          nextStop: nextStop,
          eta: etaText,
          updatedAgo: 'Real-time',
          status: ServiceStatus.ontime,
          statusText: statusParts.join(' • '),
          mobilePos: const Offset(0.45, 0.25),
          desktopPos: const Offset(0.30, 0.25),
          lat: lat,
          lon: lon,
          isEstimated: false,
          sourceLabel: 'Live TJ • Armada $busBodyNo',
        ),
      );
    }
    return result;
  }

  static double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  /// Seed the live map with buses fetched from [TransJakartaTijeApiService].
  void seedVehicles(List<LiveVehicle> vehicles) {
    for (final bus in vehicles) {
      _busesById[bus.id] = bus;
    }
  }

  List<LiveVehicle> _nearestBuses() {
    final list = _busesById.values.toList();
    if (list.length <= _maxVisibleBuses) return list;
    list.sort((a, b) {
      final da = pow(a.lat - _centerLat, 2) + pow(a.lon - _centerLon, 2);
      final db = pow(b.lat - _centerLat, 2) + pow(b.lon - _centerLon, 2);
      final aBoost = a.mode == TransitMode.tj ? 0.0 : 0.0005;
      final bBoost = b.mode == TransitMode.tj ? 0.0 : 0.0005;
      return (da + aBoost).compareTo(db + bBoost);
    });
    return list.take(_maxVisibleBuses).toList();
  }

  /// Connects and subscribes to [topic]. Only call when the map is visible.
  Future<void> connect() async {
    if (!isConfigured) {
      _isConnected = false;
      return;
    }
    if (_isConnected || _client != null) return;

    final clientId =
        'transgo_jkt_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(999)}';
    final client = createPlatformMqttClient(
      host: host,
      clientId: clientId,
      port: port,
      useWebSocket: useWebSocket,
    );
    client.keepAlivePeriod = 30;
    client.logging(on: false);
    client.onConnected = () {
      _isConnected = true;
    };
    client.onDisconnected = () {
      _isConnected = false;
    };

    final connMsg = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .startClean()
        .withWillQos(MqttQos.atMostOnce);
    client.connectionMessage = connMsg;

    _client = client;
    try {
      final status = username.isNotEmpty
          ? await client.connect(username, password)
          : await client.connect();

      if (status?.state != MqttConnectionState.connected) {
        _isConnected = false;
        disconnect();
        return;
      }

      _isConnected = true;
      client.subscribe(topic, MqttQos.atMostOnce);

      _flushTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (!_dirty || _controller.isClosed) return;
        _dirty = false;
        _controller.add(
          TjMqttSnapshot(
            vehicles: _nearestBuses(),
            isLiveFromMqtt: true,
            isConnected: true,
            timestamp: DateTime.now(),
            statusNote: 'Live MQTT • ${_busesById.length} bus',
          ),
        );
      });

      _updatesSub = client.updates?.listen((messages) {
        for (final msg in messages) {
          final rec = msg.payload as MqttPublishMessage;
          final raw = MqttPublishPayload.bytesToStringAsString(
            rec.payload.message,
          );
          try {
            final parsed = parsePayload(msg.topic, raw);
            for (final bus in parsed) {
              _busesById[bus.id] = bus;
              _dirty = true;
            }
          } catch (_) {
            // Skip malformed packet without stopping live updates.
          }
        }
      });
    } catch (_) {
      _isConnected = false;
      disconnect();
    }
  }

  /// Cleanly disconnects from the broker (called whenever the map is hidden).
  void disconnect() {
    _flushTimer?.cancel();
    _flushTimer = null;
    _updatesSub?.cancel();
    _updatesSub = null;
    try {
      _client?.disconnect();
    } catch (_) {
      // Safe cleanup.
    }
    _client = null;
    _isConnected = false;
  }

  void dispose() {
    disconnect();
    _controller.close();
  }
}

/// Schedule-based simulator ONLY for KRL (GAPEKA 2026), LRT Jakarta, and
/// LRT Jabodebek. All generated rail vehicles are explicitly marked with
/// `isEstimated: true` and labeled **"Live Perkiraan"**.
class RailScheduleSimulator {
  static List<LiveVehicle> generateEstimatedVehicles(DateTime now) {
    final wib = now.toUtc().add(const Duration(hours: 7));
    final secondsSinceMidnight = wib.hour * 3600 + wib.minute * 60 + wib.second;

    final isOffPeakLrtj = wib.hour >= 21 || wib.hour < 5;
    final lrtjCycleSeconds = (isOffPeakLrtj ? 15 : 12) * 60;

    final krlBogorPos = _interpolateOnTrack(
      JakartaRouteGeometries.krlBogorLine,
      JakartaTransitCorridors.krlBogorLine,
      (secondsSinceMidnight % 660) / 660.0,
    );
    final krlCikarangPos = _interpolateOnTrack(
      JakartaRouteGeometries.krlCikarangLine,
      JakartaTransitCorridors.krlCikarangLine,
      ((secondsSinceMidnight + 210) % 1020) / 1020.0,
    );
    final lrtjPos = _interpolateOnTrack(
      JakartaRouteGeometries.lrtJakarta,
      JakartaTransitCorridors.lrtJakarta,
      (secondsSinceMidnight % lrtjCycleSeconds) / lrtjCycleSeconds.toDouble(),
    );
    final lrtCibuburPos = _interpolateOnTrack(
      JakartaRouteGeometries.lrtJabodebekCibubur,
      JakartaTransitCorridors.lrtJabodebekCibubur,
      ((secondsSinceMidnight + 140) % 900) / 900.0,
    );
    final lrtBekasiPos = _interpolateOnTrack(
      JakartaRouteGeometries.lrtJabodebekBekasi,
      JakartaTransitCorridors.lrtJabodebekBekasi,
      ((secondsSinceMidnight + 460) % 900) / 900.0,
    );

    return [
      LiveVehicle(
        id: 'krl_bogor',
        mode: TransitMode.krl,
        code: 'KRL BG',
        pillText: 'KRL BG',
        desktopPillText: 'KRL BG • ${krlBogorPos.etaMinutes} mnt',
        routeTitle: 'Bogor — Jakarta Kota',
        desktopRouteTitle: 'Lin Bogor (GAPEKA 2026)',
        nextStop: krlBogorPos.nextStopName,
        eta: '${krlBogorPos.etaMinutes} mnt',
        updatedAgo: 'Live Perkiraan',
        status: ServiceStatus.ontime,
        statusText: 'Live Perkiraan',
        mobilePos: const Offset(0.55, 0.44),
        desktopPos: const Offset(0.45, 0.46),
        lat: krlBogorPos.lat,
        lon: krlBogorPos.lon,
        isEstimated: true,
        sourceLabel: 'Live Perkiraan • GAPEKA 2026',
      ),
      LiveVehicle(
        id: 'krl_cikarang',
        mode: TransitMode.krl,
        code: 'KRL CK',
        pillText: 'KRL CK',
        desktopPillText: 'KRL CK • ${krlCikarangPos.etaMinutes} mnt',
        routeTitle: 'Cikarang — Kampung Bandan',
        desktopRouteTitle: 'Lin Cikarang (GAPEKA 2026)',
        nextStop: krlCikarangPos.nextStopName,
        eta: '${krlCikarangPos.etaMinutes} mnt',
        updatedAgo: 'Live Perkiraan',
        status: ServiceStatus.delayed,
        statusText: 'Live Perkiraan',
        mobilePos: const Offset(0.14, 0.39),
        desktopPos: const Offset(0.12, 0.49),
        lat: krlCikarangPos.lat,
        lon: krlCikarangPos.lon,
        isEstimated: true,
        sourceLabel: 'Live Perkiraan • GAPEKA 2026',
      ),
      LiveVehicle(
        id: 'lrt_jakarta',
        mode: TransitMode.lrt,
        code: 'LRT JKT',
        pillText: 'LRT JKT',
        desktopPillText: 'LRT JKT • ${lrtjPos.etaMinutes} mnt',
        routeTitle: 'Pegangsaan Dua — Velodrome',
        desktopRouteTitle: 'LRT Jakarta',
        nextStop: lrtjPos.nextStopName,
        eta: '${lrtjPos.etaMinutes} mnt',
        updatedAgo: 'Live Perkiraan',
        status: ServiceStatus.ontime,
        statusText: 'Live Perkiraan',
        mobilePos: const Offset(0.84, 0.22),
        desktopPos: const Offset(0.80, 0.22),
        lat: lrtjPos.lat,
        lon: lrtjPos.lon,
        isEstimated: true,
        sourceLabel: 'Live Perkiraan • LRT Jakarta',
      ),
      LiveVehicle(
        id: 'lrt_cibubur',
        mode: TransitMode.lrt,
        code: 'LRT CB',
        pillText: 'LRT CB',
        desktopPillText: 'LRT CB • ${lrtCibuburPos.etaMinutes} mnt',
        routeTitle: 'Dukuh Atas — Harjamukti',
        desktopRouteTitle: 'LRT Jabodebek Lin Cibubur',
        nextStop: lrtCibuburPos.nextStopName,
        eta: '${lrtCibuburPos.etaMinutes} mnt',
        updatedAgo: 'Live Perkiraan',
        status: ServiceStatus.ontime,
        statusText: 'Live Perkiraan',
        mobilePos: const Offset(0.76, 0.36),
        desktopPos: const Offset(0.68, 0.36),
        lat: lrtCibuburPos.lat,
        lon: lrtCibuburPos.lon,
        isEstimated: true,
        sourceLabel: 'Live Perkiraan • LRT Jabodebek',
      ),
      LiveVehicle(
        id: 'lrt_bekasi',
        mode: TransitMode.lrt,
        code: 'LRT BK',
        pillText: 'LRT BK',
        desktopPillText: 'LRT BK • ${lrtBekasiPos.etaMinutes} mnt',
        routeTitle: 'Dukuh Atas — Jatimulya',
        desktopRouteTitle: 'LRT Jabodebek Lin Bekasi',
        nextStop: lrtBekasiPos.nextStopName,
        eta: '${lrtBekasiPos.etaMinutes} mnt',
        updatedAgo: 'Live Perkiraan',
        status: ServiceStatus.ontime,
        statusText: 'Live Perkiraan',
        mobilePos: const Offset(0.80, 0.44),
        desktopPos: const Offset(0.76, 0.46),
        lat: lrtBekasiPos.lat,
        lon: lrtBekasiPos.lon,
        isEstimated: true,
        sourceLabel: 'Live Perkiraan • LRT Jabodebek',
      ),
    ];
  }
}

class _InterpolatedPos {
  const _InterpolatedPos({
    required this.lat,
    required this.lon,
    required this.nextStopName,
    required this.etaMinutes,
  });

  final double lat;
  final double lon;
  final String nextStopName;
  final int etaMinutes;
}

_InterpolatedPos _interpolateOnTrack(
  List<LatLonPoint> trackPoints,
  List<LatLonPoint> stations,
  double t,
) {
  final clamped = t.clamp(0.0, 0.9999);
  final segCount = trackPoints.length - 1;
  final scaled = clamped * segCount;
  final idx = scaled.floor();
  final frac = scaled - idx;

  final a = trackPoints[idx];
  final b = trackPoints[idx + 1];
  final lat = a.lat + (b.lat - a.lat) * frac;
  final lon = a.lon + (b.lon - a.lon) * frac;

  String nearestName = 'Stasiun berikutnya';
  var bestDistSq = double.infinity;
  for (final s in stations) {
    final name = s.stationName;
    if (name == null) continue;
    final dLat = s.lat - lat;
    final dLon = s.lon - lon;
    final dSq = dLat * dLat + dLon * dLon;
    if (dSq < bestDistSq) {
      bestDistSq = dSq;
      nearestName = name;
    }
  }

  final etaMinutes = (1 + (1.0 - frac) * 4).round().clamp(1, 6);

  return _InterpolatedPos(
    lat: lat,
    lon: lon,
    nextStopName: nearestName,
    etaMinutes: etaMinutes,
  );
}

/// Manages visibility-aware updates:
/// 1. Fetches live TransJakarta fleet immediately via [TransJakartaTijeApiService]
///    (`tijeapi.transjakarta.co.id/v1/auth/login/guest` + `v1/bus`), and
///    refreshes periodically **only while the map is visible**.
/// 2. Connects to TransJakarta MQTT (`wss://mqtt.tj.co.id:8084/mqtt`, `/mobile_armada/#`)
///    **only while the map is visible** for real-time position overlays.
/// 3. Updates simulated KRL & LRT ("Live Perkiraan") positions on [pollInterval].
class TransitLiveController extends ChangeNotifier {
  TransitLiveController({
    TransJakartaTijeApiService? tjApiService,
    TransJakartaMqttService? tjMqttService,
    this.pollInterval = const Duration(seconds: 15),
  })  : _tjApi = tjApiService ?? TransJakartaTijeApiService(),
        _tjMqtt = tjMqttService ?? TransJakartaMqttService() {
    _vehicles = _composeVehicles(DateTime.now());
    _mqttSub = _tjMqtt.snapshots.listen((snap) {
      _tjVehicles = snap.vehicles;
      _isTjLive = snap.isLiveFromMqtt;
      _tjStatusNote = snap.statusNote;
      _lastUpdated = snap.timestamp;
      _vehicles = _composeVehicles(snap.timestamp);
      notifyListeners();
    });
  }

  final TransJakartaTijeApiService _tjApi;
  final TransJakartaMqttService _tjMqtt;
  final Duration pollInterval;

  StreamSubscription<TjMqttSnapshot>? _mqttSub;
  Timer? _pollTimer;
  bool _isMapVisible = false;
  bool _isAppResumed = true;
  bool _isFetchingTj = false;
  bool _isTjLive = false;
  int _totalTjBuses = 0;
  String? _tjStatusNote;
  DateTime? _lastUpdated;
  List<LiveVehicle> _tjVehicles = const [];
  late List<LiveVehicle> _vehicles;

  bool get isMapVisible => _isMapVisible;
  bool get isTjLive => _isTjLive;
  bool get isMqttConnected => _tjMqtt.isConnected;
  int get tjBusCount => _totalTjBuses > 0 ? _totalTjBuses : _tjMqtt.busCount;
  String? get tjStatusNote => _tjStatusNote;
  DateTime? get lastUpdated => _lastUpdated;
  List<LiveVehicle> get vehicles => _vehicles;

  String get updatedLabel {
    if (_tjStatusNote != null && _tjStatusNote!.isNotEmpty) {
      return _tjStatusNote!;
    }
    final last = _lastUpdated;
    if (last == null) return 'Memuat armada TJ...';
    final secs = DateTime.now().difference(last).inSeconds;
    if (secs <= 2) return 'Live • baru saja';
    return 'Live • $secs dtk lalu';
  }

  List<LiveVehicle> _composeVehicles(DateTime now) {
    final mrtVehicles =
        TransGoMockData.vehicles.where((v) => v.mode == TransitMode.mrt);
    final railVehicles = RailScheduleSimulator.generateEstimatedVehicles(now);
    return [
      ..._tjVehicles,
      ...mrtVehicles,
      ...railVehicles,
    ];
  }

  void setMapVisible(bool visible) {
    if (_isMapVisible == visible) return;
    _isMapVisible = visible;
    _syncActiveConnection();
  }

  void setAppResumed(bool resumed) {
    if (_isAppResumed == resumed) return;
    _isAppResumed = resumed;
    _syncActiveConnection();
  }

  void _syncActiveConnection() {
    if (_isMapVisible && _isAppResumed) {
      refreshNow();
      _tjMqtt.connect();
      _pollTimer ??= Timer.periodic(pollInterval, (_) => refreshNow());
    } else {
      _pollTimer?.cancel();
      _pollTimer = null;
      _tjMqtt.disconnect();
    }
  }

  Future<void> refreshNow() async {
    if (!_isMapVisible || !_isAppResumed) return;
    final now = DateTime.now();
    _vehicles = _composeVehicles(now);
    _lastUpdated = now;
    notifyListeners();

    if (_isFetchingTj) return;
    _isFetchingTj = true;
    try {
      final res = await _tjApi.fetchLiveBuses();
      if (!_isMapVisible || !_isAppResumed) return;

      if (res.vehicles.isNotEmpty) {
        _tjVehicles = res.vehicles;
        _totalTjBuses = res.totalCount;
        _isTjLive = true;
        _tjMqtt.seedVehicles(res.vehicles);
        _tjStatusNote = 'Live TJ • ${res.totalCount} bus';
        _lastUpdated = DateTime.now();
        _vehicles = _composeVehicles(_lastUpdated!);
        notifyListeners();
      } else if (res.error != null && _tjVehicles.isEmpty) {
        _tjStatusNote = res.error;
        notifyListeners();
      }
    } finally {
      _isFetchingTj = false;
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _mqttSub?.cancel();
    _tjMqtt.dispose();
    super.dispose();
  }
}
