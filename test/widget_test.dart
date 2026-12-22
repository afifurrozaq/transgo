import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:transgo_jakarta/main.dart';
import 'package:transgo_jakarta/models/transit_models.dart';
import 'package:transgo_jakarta/services/transit_data_service.dart';

void main() {
  test(
      'TransJakartaMqttService.parsePayload parses Tije REST & MQTT BusMessage as real-time',
      () {
    final tije = TransJakartaMqttService.parsePayload(
      '/mobile_armada/api',
      '{"code":200,"data":[{"bus_body_no":"LSG-220009","route_code":"JAK.86","route_name":"Term. Rawamangun","latitude":-6.209363,"longitude":106.845522,"speed":0,"type":"Mikrotrans","stops":[{"name":"Sbr. RSIA Tambak","eta":125}]}]}',
    );
    expect(tije.length, 1);
    expect(tije.first.id, 'LSG-220009');
    expect(tije.first.mode, TransitMode.mikrotrans);
    expect(tije.first.code, 'JAK.86');
    expect(tije.first.nextStop, 'Sbr. RSIA Tambak');
    expect(tije.first.eta, '2 mnt');
    expect(tije.first.isEstimated, isFalse);
    expect(tije.first.sourceLabel, isNot(contains('Live Perkiraan')));
    expect(tije.first.sourceLabel, contains('Live TJ'));

    final mqtt = TransJakartaMqttService.parsePayload(
      '/mobile_armada/1/1/trip_001/TJ-0148',
      '{"bus_body_no":"TJ-0148","route_code":"1","trip_headsign":"Blok M - Kota","latitude":-6.1930,"longitude":106.8230,"speed":28,"passengers_status":"Nyaman","stops":[{"name":"Bundaran HI Astra","eta":45}]}',
    );
    expect(mqtt.length, 1);
    expect(mqtt.first.mode, TransitMode.tj);
    expect(mqtt.first.code, 'TJ 1');
    expect(mqtt.first.eta, '<1 mnt');
    expect(mqtt.first.isEstimated, isFalse);
    expect(mqtt.first.statusText, contains('28 km/j'));
  });

  test('RailScheduleSimulator marks all KRL and LRT vehicles as Live Perkiraan',
      () {
    final vehicles = RailScheduleSimulator.generateEstimatedVehicles(
      DateTime.utc(2026, 12, 22, 6, 0, 0),
    );
    expect(vehicles.length, 5);
    expect(vehicles.where((v) => v.mode == TransitMode.krl).length, 2);
    expect(vehicles.where((v) => v.mode == TransitMode.lrt).length, 3);
    for (final v in vehicles) {
      expect(v.isEstimated, isTrue);
      expect(v.sourceLabel, contains('Live Perkiraan'));
    }
  });

  testWidgets(
      'TransGo Jakarta pauses fetching when leaving map & shows Live Perkiraan for rail',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = TransitLiveController(
      tjApiService: TransJakartaTijeApiService(enableNetwork: false),
      tjMqttService: TransJakartaMqttService(host: ''),
      pollInterval: const Duration(hours: 1),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      TransGoApp(useFallbackMap: true, liveController: controller),
    );
    expect(find.text('TransGo Jakarta'), findsOneWidget);
    expect(controller.isMapVisible, isFalse);

    await tester.tap(find.text('Aktifkan Lokasi'));
    await tester.pumpAndSettle();
    expect(controller.isMapVisible, isTrue);
    expect(find.text('Halte & Stasiun Terdekat'), findsOneWidget);
    expect(find.text('Live Perkiraan'), findsWidgets);

    await tester.tap(find.text('Cek E-Money'));
    await tester.pumpAndSettle();
    expect(controller.isMapVisible, isFalse);
    expect(find.text('Menu & E-Money'), findsOneWidget);
    expect(find.text('Rp 84.500'), findsOneWidget);

    await tester.tap(find.text('Flazz BCA ••9104'));
    await tester.pumpAndSettle();
    expect(find.text('Rp 42.000'), findsOneWidget);
  });

  testWidgets('Home Live Map adapts to Desktop layout at 1280x900',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = TransitLiveController(
      tjApiService: TransJakartaTijeApiService(enableNetwork: false),
      tjMqttService: TransJakartaMqttService(host: ''),
      pollInterval: const Duration(hours: 1),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      TransGoApp(useFallbackMap: true, liveController: controller),
    );
    await tester.tap(find.text('Aktifkan Lokasi'));
    await tester.pumpAndSettle();

    expect(find.text('Legenda Jalur:'), findsOneWidget);
    expect(find.text('Kepadatan Koridor 1 TJ'), findsOneWidget);
    expect(find.text('Stasiun Sudirman'), findsOneWidget);
  });
}
