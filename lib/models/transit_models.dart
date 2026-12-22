import 'package:material_ui/material_ui.dart';

enum TransitMode {
  tj,
  krl,
  mrt,
  lrt,
  mikrotrans;

  String get shortLabel {
    switch (this) {
      case TransitMode.tj:
        return 'TJ';
      case TransitMode.krl:
        return 'KRL';
      case TransitMode.mrt:
        return 'MRT';
      case TransitMode.lrt:
        return 'LRT';
      case TransitMode.mikrotrans:
        return 'JAK';
    }
  }

  IconData get icon {
    switch (this) {
      case TransitMode.tj:
        return Icons.directions_bus;
      case TransitMode.krl:
        return Icons.train;
      case TransitMode.mrt:
        return Icons.subway;
      case TransitMode.lrt:
        return Icons.tram;
      case TransitMode.mikrotrans:
        return Icons.airport_shuttle;
    }
  }

  /// KRL and LRT data is simulated from official schedules/routes.
  bool get isEstimatedByDefault =>
      this == TransitMode.krl || this == TransitMode.lrt;
}

enum ServiceStatus { ontime, delayed, disrupted }

class LatLonPoint {
  const LatLonPoint(this.lat, this.lon, [this.stationName]);

  final double lat;
  final double lon;
  final String? stationName;
}

class LiveVehicle {
  const LiveVehicle({
    required this.id,
    required this.mode,
    required this.code,
    required this.pillText,
    required this.desktopPillText,
    required this.routeTitle,
    required this.desktopRouteTitle,
    required this.nextStop,
    required this.eta,
    required this.updatedAgo,
    required this.status,
    required this.statusText,
    required this.mobilePos,
    required this.desktopPos,
    this.lat = -6.1975,
    this.lon = 106.8229,
    this.isEstimated = false,
    this.sourceLabel = 'Live API',
  });

  final String id;
  final TransitMode mode;
  final String code;
  final String pillText;
  final String desktopPillText;
  final String routeTitle;
  final String desktopRouteTitle;
  final String nextStop;
  final String eta;
  final String updatedAgo;
  final ServiceStatus status;
  final String statusText;
  final Offset mobilePos;
  final Offset desktopPos;
  final double lat;
  final double lon;
  final bool isEstimated;
  final String sourceLabel;
}

class NearbyStop {
  const NearbyStop({
    required this.id,
    required this.name,
    required this.mode,
    required this.badgeCode,
    required this.subtitle,
    required this.eta,
    required this.status,
    required this.statusLabel,
    required this.distance,
    this.isEstimated = false,
  });

  final String id;
  final String name;
  final TransitMode mode;
  final String badgeCode;
  final String subtitle;
  final String eta;
  final ServiceStatus status;
  final String statusLabel;
  final String distance;
  final bool isEstimated;
}

class ArrivalItem {
  const ArrivalItem({
    required this.mode,
    required this.code,
    required this.direction,
    required this.statusText,
    required this.status,
    required this.minutes,
    this.isEstimated = false,
  });

  final TransitMode mode;
  final String code;
  final String direction;
  final String statusText;
  final ServiceStatus status;
  final String minutes;
  final bool isEstimated;
}

class RouteStopItem {
  const RouteStopItem({
    required this.name,
    this.subtitle,
    this.eta,
    this.isEndpoint = false,
    this.isUserStop = false,
    this.isOntime = false,
  });

  final String name;
  final String? subtitle;
  final String? eta;
  final bool isEndpoint;
  final bool isUserStop;
  final bool isOntime;
}

class EmoneyCardData {
  const EmoneyCardData({
    required this.id,
    required this.tabLabel,
    required this.provider,
    required this.number,
    required this.balance,
    required this.lastChecked,
  });

  final String id;
  final String tabLabel;
  final String provider;
  final String number;
  final String balance;
  final String lastChecked;
}

class EmoneyTransaction {
  const EmoneyTransaction({
    required this.filterKey,
    required this.mode,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isPositiveOrFree,
    this.isTopUp = false,
  });

  final String filterKey;
  final TransitMode? mode;
  final String? badge;
  final String title;
  final String subtitle;
  final String amount;
  final bool isPositiveOrFree;
  final bool isTopUp;
}

class JakartaTransitCorridors {
  // TransJakarta Koridor 1: Blok M — Kota
  static const List<LatLonPoint> tjCorridor1 = [
    LatLonPoint(-6.2442, 106.8012, 'Blok M'),
    LatLonPoint(-6.2386, 106.7988, 'ASEAN'),
    LatLonPoint(-6.2275, 106.8017, 'Bundaran Senayan'),
    LatLonPoint(-6.2225, 106.8087, 'Gelora Bung Karno'),
    LatLonPoint(-6.2089, 106.8213, 'Dukuh Atas 1'),
    LatLonPoint(-6.1972, 106.8229, 'Tosari'),
    LatLonPoint(-6.1930, 106.8230, 'Bundaran HI Astra'),
    LatLonPoint(-6.1830, 106.8231, 'Sarinah'),
    LatLonPoint(-6.1755, 106.8226, 'Monumen Nasional'),
    LatLonPoint(-6.1656, 106.8204, 'Harmoni'),
    LatLonPoint(-6.1376, 106.8146, 'Kota'),
  ];

  // MRT Utara-Selatan: Lebak Bulus — Bundaran HI
  static const List<LatLonPoint> mrtNorthSouth = [
    LatLonPoint(-6.2893, 106.7745, 'Lebak Bulus'),
    LatLonPoint(-6.2669, 106.7972, 'Blok A'),
    LatLonPoint(-6.2444, 106.7982, 'Blok M BCA'),
    LatLonPoint(-6.2266, 106.8027, 'Istora Mandiri'),
    LatLonPoint(-6.2153, 106.8180, 'Bendungan Hilir'),
    LatLonPoint(-6.2007, 106.8228, 'Dukuh Atas BNI'),
    LatLonPoint(-6.1919, 106.8230, 'Bundaran HI'),
  ];

  // KRL Bogor Line (GAPEKA 2026 ref: 168railway.com/gapeka-2026/krl)
  static const List<LatLonPoint> krlBogorLine = [
    LatLonPoint(-6.1376, 106.8146, 'Jakarta Kota'),
    LatLonPoint(-6.1536, 106.8330, 'Juanda'),
    LatLonPoint(-6.1758, 106.8317, 'Gondangdia'),
    LatLonPoint(-6.2099, 106.8502, 'Manggarai'),
    LatLonPoint(-6.2255, 106.8576, 'Tebet'),
    LatLonPoint(-6.2435, 106.8588, 'Cawang'),
    LatLonPoint(-6.2624, 106.8527, 'Duren Kalibata'),
    LatLonPoint(-6.3228, 106.8390, 'UI'),
    LatLonPoint(-6.4024, 106.8216, 'Depok'),
    LatLonPoint(-6.5957, 106.7905, 'Bogor'),
  ];

  // KRL Cikarang Line (GAPEKA 2026 ref: 168railway.com/gapeka-2026/krl)
  static const List<LatLonPoint> krlCikarangLine = [
    LatLonPoint(-6.1319, 106.8279, 'Kampung Bandan'),
    LatLonPoint(-6.1744, 106.8099, 'Duri'),
    LatLonPoint(-6.1856, 106.8109, 'Tanah Abang'),
    LatLonPoint(-6.2023, 106.8232, 'Sudirman'),
    LatLonPoint(-6.2099, 106.8502, 'Manggarai'),
    LatLonPoint(-6.2150, 106.8704, 'Jatinegara'),
    LatLonPoint(-6.2361, 106.9994, 'Bekasi'),
    LatLonPoint(-6.2551, 107.1456, 'Cikarang'),
  ];

  // LRT Jakarta (ref: lrtjakarta.co.id/schedule)
  static const List<LatLonPoint> lrtJakarta = [
    LatLonPoint(-6.1566, 106.9130, 'Pegangsaan Dua'),
    LatLonPoint(-6.1573, 106.9061, 'Boulevard Utara'),
    LatLonPoint(-6.1670, 106.9001, 'Boulevard Selatan'),
    LatLonPoint(-6.1753, 106.8906, 'Pulomas'),
    LatLonPoint(-6.1846, 106.8891, 'Equestrian'),
    LatLonPoint(-6.1924, 106.8906, 'Velodrome'),
  ];

  // LRT Jabodebek Lin Cibubur (ref: tiket.com LRT routes)
  static const List<LatLonPoint> lrtJabodebekCibubur = [
    LatLonPoint(-6.2046, 106.8256, 'Dukuh Atas BNI'),
    LatLonPoint(-6.2089, 106.8300, 'Setiabudi'),
    LatLonPoint(-6.2215, 106.8323, 'Rasuna Said'),
    LatLonPoint(-6.2286, 106.8331, 'Kuningan'),
    LatLonPoint(-6.2422, 106.8384, 'Pancoran'),
    LatLonPoint(-6.2435, 106.8588, 'Cikoko'),
    LatLonPoint(-6.2463, 106.8732, 'Cawang'),
    LatLonPoint(-6.2925, 106.8805, 'TMII'),
    LatLonPoint(-6.3099, 106.8832, 'Kampung Rambutan'),
    LatLonPoint(-6.3228, 106.8861, 'Ciracas'),
    LatLonPoint(-6.3731, 106.8961, 'Harjamukti'),
  ];

  // LRT Jabodebek Lin Bekasi (ref: tiket.com LRT routes)
  static const List<LatLonPoint> lrtJabodebekBekasi = [
    LatLonPoint(-6.2046, 106.8256, 'Dukuh Atas BNI'),
    LatLonPoint(-6.2089, 106.8300, 'Setiabudi'),
    LatLonPoint(-6.2215, 106.8323, 'Rasuna Said'),
    LatLonPoint(-6.2286, 106.8331, 'Kuningan'),
    LatLonPoint(-6.2422, 106.8384, 'Pancoran'),
    LatLonPoint(-6.2435, 106.8588, 'Cikoko'),
    LatLonPoint(-6.2463, 106.8732, 'Cawang'),
    LatLonPoint(-6.2454, 106.8891, 'Halim'),
    LatLonPoint(-6.2564, 106.9242, 'Jatibening Baru'),
    LatLonPoint(-6.2546, 106.9562, 'Cikunir 1'),
    LatLonPoint(-6.2546, 106.9685, 'Cikunir 2'),
    LatLonPoint(-6.2535, 106.9949, 'Bekasi Barat'),
    LatLonPoint(-6.2610, 107.0185, 'Jatimulya'),
  ];
}

class TransGoMockData {
  static const List<LiveVehicle> vehicles = [
    LiveVehicle(
      id: 'tj1',
      mode: TransitMode.tj,
      code: 'TJ 1',
      pillText: '~1',
      desktopPillText: '~1 • 3 mnt',
      routeTitle: 'Arah Kota',
      desktopRouteTitle: 'Blok M — Kota',
      nextStop: 'Halte Bundaran HI',
      eta: '3 mnt',
      updatedAgo: '8 dtk lalu',
      status: ServiceStatus.ontime,
      statusText: 'Tepat waktu',
      mobilePos: Offset(0.42, 0.19),
      desktopPos: Offset(0.28, 0.18),
      lat: -6.1972,
      lon: 106.8229,
      isEstimated: false,
      sourceLabel: 'TransJakarta',
    ),
    LiveVehicle(
      id: 'krl',
      mode: TransitMode.krl,
      code: 'KRL',
      pillText: 'KRL',
      desktopPillText: 'KRL • 7 mnt',
      routeTitle: 'Arah Manggarai',
      desktopRouteTitle: 'Tanah Abang — Cikarang',
      nextStop: 'Stasiun Sudirman',
      eta: '7 mnt',
      updatedAgo: '12 dtk lalu',
      status: ServiceStatus.delayed,
      statusText: 'Live Perkiraan',
      mobilePos: Offset(0.14, 0.39),
      desktopPos: Offset(0.12, 0.49),
      lat: -6.2023,
      lon: 106.8232,
      isEstimated: true,
      sourceLabel: 'Live Perkiraan • GAPEKA 2026',
    ),
    LiveVehicle(
      id: 'mrt',
      mode: TransitMode.mrt,
      code: 'MRT',
      pillText: 'MRT',
      desktopPillText: 'MRT • 4 mnt',
      routeTitle: 'Arah Bundaran HI',
      desktopRouteTitle: 'Lebak Bulus — Bundaran HI',
      nextStop: 'Stasiun Dukuh Atas BNI',
      eta: '4 mnt',
      updatedAgo: '5 dtk lalu',
      status: ServiceStatus.ontime,
      statusText: 'Tepat waktu',
      mobilePos: Offset(0.48, 0.33),
      desktopPos: Offset(0.32, 0.43),
      lat: -6.2007,
      lon: 106.8228,
      isEstimated: false,
      sourceLabel: 'MRT Jakarta',
    ),
    LiveVehicle(
      id: 'lrt',
      mode: TransitMode.lrt,
      code: 'LRT',
      pillText: 'LRT',
      desktopPillText: 'LRT • 5 mnt',
      routeTitle: 'Arah Dukuh Atas',
      desktopRouteTitle: 'Harjamukti — Dukuh Atas',
      nextStop: 'Stasiun Setiabudi',
      eta: '5 mnt',
      updatedAgo: '6 dtk lalu',
      status: ServiceStatus.ontime,
      statusText: 'Live Perkiraan',
      mobilePos: Offset(0.80, 0.32),
      desktopPos: Offset(0.72, 0.31),
      lat: -6.2089,
      lon: 106.8300,
      isEstimated: true,
      sourceLabel: 'Live Perkiraan • LRT Jabodebek',
    ),
    LiveVehicle(
      id: 'mikrotrans',
      mode: TransitMode.mikrotrans,
      code: 'JAK 10',
      pillText: 'JAK 10',
      desktopPillText: 'JAK 10 • 2 mnt',
      routeTitle: 'Tanah Abang — Kota',
      desktopRouteTitle: 'Tanah Abang — Kota',
      nextStop: 'Simpang Kebon Sirih',
      eta: '2 mnt',
      updatedAgo: '4 dtk lalu',
      status: ServiceStatus.ontime,
      statusText: 'Tepat waktu',
      mobilePos: Offset(0.24, 0.24),
      desktopPos: Offset(0.09, 0.20),
      lat: -6.1856,
      lon: 106.8145,
      isEstimated: false,
      sourceLabel: 'TransJakarta JakLingko',
    ),
  ];

  static const List<NearbyStop> nearbyStops = [
    NearbyStop(
      id: 'tosari',
      name: 'Halte Tosari',
      mode: TransitMode.tj,
      badgeCode: 'TJ 1',
      subtitle: '180 m • Arah Kota',
      eta: '2 mnt',
      status: ServiceStatus.ontime,
      statusLabel: 'Tepat waktu',
      distance: '180 m',
    ),
    NearbyStop(
      id: 'dukuh-atas',
      name: 'Stasiun Dukuh Atas BNI',
      mode: TransitMode.mrt,
      badgeCode: 'MRT',
      subtitle: '350 m • Arah Lebak Bulus',
      eta: '4 mnt',
      status: ServiceStatus.ontime,
      statusLabel: 'Tepat waktu',
      distance: '350 m',
    ),
    NearbyStop(
      id: 'sudirman',
      name: 'Stasiun Sudirman',
      mode: TransitMode.krl,
      badgeCode: 'KRL',
      subtitle: '420 m • Arah Cikarang',
      eta: '7 mnt',
      status: ServiceStatus.delayed,
      statusLabel: 'Live Perkiraan',
      distance: '420 m',
      isEstimated: true,
    ),
  ];

  static const List<ArrivalItem> stopArrivals = [
    ArrivalItem(
      mode: TransitMode.mrt,
      code: 'MRT',
      direction: 'Arah Lebak Bulus',
      statusText: 'Tepat waktu • Peron 2',
      status: ServiceStatus.ontime,
      minutes: '4',
    ),
    ArrivalItem(
      mode: TransitMode.mrt,
      code: 'MRT',
      direction: 'Arah Bundaran HI',
      statusText: 'Tepat waktu • Peron 1',
      status: ServiceStatus.ontime,
      minutes: '2',
    ),
    ArrivalItem(
      mode: TransitMode.lrt,
      code: 'LRT BK',
      direction: 'Arah Jati Mulya',
      statusText: 'Live Perkiraan • LRT Jabodebek',
      status: ServiceStatus.delayed,
      minutes: '9',
      isEstimated: true,
    ),
    ArrivalItem(
      mode: TransitMode.krl,
      code: 'KRL CK',
      direction: 'Arah Manggarai / Cikarang',
      statusText: 'Live Perkiraan • GAPEKA 2026',
      status: ServiceStatus.ontime,
      minutes: '7',
      isEstimated: true,
    ),
    ArrivalItem(
      mode: TransitMode.tj,
      code: 'TJ 1',
      direction: 'Arah Blok M',
      statusText: 'Tepat waktu • Halte Dukuh Atas 1',
      status: ServiceStatus.ontime,
      minutes: '6',
    ),
  ];

  static const List<RouteStopItem> corridor1ToKota = [
    RouteStopItem(
      name: 'Blok M',
      subtitle: 'Titik awal • Transit MRT',
      eta: 'Berangkat',
      isEndpoint: true,
    ),
    RouteStopItem(
      name: 'ASEAN',
      subtitle: 'Transit Koridor 13 & MRT',
    ),
    RouteStopItem(
      name: 'Bundaran Senayan',
      eta: '1 mnt',
      isOntime: true,
    ),
    RouteStopItem(
      name: 'Gelora Bung Karno',
      eta: '3 mnt',
    ),
    RouteStopItem(
      name: 'Tosari',
      subtitle: 'Halte terdekat Anda (180 m)',
      eta: '5 mnt',
      isUserStop: true,
      isOntime: true,
    ),
    RouteStopItem(
      name: 'Bundaran HI Astra',
      subtitle: 'Transit MRT',
      eta: '7 mnt',
    ),
    RouteStopItem(
      name: 'Kota',
      subtitle: 'Halte akhir • Transit KRL',
      eta: '28 mnt',
      isEndpoint: true,
    ),
  ];

  static const List<RouteStopItem> corridor1ToBlokM = [
    RouteStopItem(
      name: 'Kota',
      subtitle: 'Titik awal • Transit KRL',
      eta: 'Berangkat',
      isEndpoint: true,
    ),
    RouteStopItem(
      name: 'Harmoni',
      subtitle: 'Transit Koridor 2, 3, 8',
      eta: '8 mnt',
    ),
    RouteStopItem(
      name: 'Bundaran HI Astra',
      subtitle: 'Transit MRT',
      eta: '15 mnt',
      isOntime: true,
    ),
    RouteStopItem(
      name: 'Tosari',
      subtitle: 'Halte terdekat Anda (180 m)',
      eta: '18 mnt',
      isUserStop: true,
      isOntime: true,
    ),
    RouteStopItem(
      name: 'Gelora Bung Karno',
      eta: '22 mnt',
    ),
    RouteStopItem(
      name: 'ASEAN',
      subtitle: 'Transit Koridor 13 & MRT',
      eta: '26 mnt',
    ),
    RouteStopItem(
      name: 'Blok M',
      subtitle: 'Halte akhir • Transit MRT',
      eta: '30 mnt',
      isEndpoint: true,
    ),
  ];

  static const List<EmoneyCardData> emoneyCards = [
    EmoneyCardData(
      id: 'jaklingko',
      tabLabel: 'JakLingko ••4829',
      provider: 'Kartu JakLingko • TransGo',
      number: '6032 •••• •••• 4829',
      balance: 'Rp 84.500',
      lastChecked: 'Cek: Hari ini, 08:15',
    ),
    EmoneyCardData(
      id: 'flazz',
      tabLabel: 'Flazz BCA ••9104',
      provider: 'BCA Flazz Gen 2',
      number: '4556 •••• •••• 9104',
      balance: 'Rp 42.000',
      lastChecked: 'Cek: Kemarin, 19:10',
    ),
    EmoneyCardData(
      id: 'emoney',
      tabLabel: 'Mandiri e-Money ••3317',
      provider: 'Mandiri e-Money',
      number: '6032 •••• •••• 3317',
      balance: 'Rp 128.500',
      lastChecked: 'Cek: 18 Des, 14:22',
    ),
  ];

  static const List<EmoneyTransaction> emoneyTransactions = [
    EmoneyTransaction(
      filterKey: 'tj',
      mode: TransitMode.tj,
      badge: 'TJ 1',
      title: 'Bundaran HI → Kota',
      subtitle: 'Hari ini, 08:14 • Tap Out',
      amount: '-Rp 3.500',
      isPositiveOrFree: false,
    ),
    EmoneyTransaction(
      filterKey: 'mrt',
      mode: TransitMode.mrt,
      badge: 'MRT',
      title: 'Dukuh Atas → Blok M',
      subtitle: 'Kemarin, 18:42 • Tap Out',
      amount: '-Rp 7.000',
      isPositiveOrFree: false,
    ),
    EmoneyTransaction(
      filterKey: 'krl',
      mode: TransitMode.krl,
      badge: 'KRL',
      title: 'Sudirman → Manggarai',
      subtitle: 'Kemarin, 09:05 • Tap Out',
      amount: '-Rp 3.000',
      isPositiveOrFree: false,
    ),
    EmoneyTransaction(
      filterKey: 'tj',
      mode: TransitMode.mikrotrans,
      badge: 'JAK 10',
      title: 'Tanah Abang → Kebon Sirih',
      subtitle: '19 Des, 16:20 • Tarif Rp 0',
      amount: 'Rp 0',
      isPositiveOrFree: true,
    ),
    EmoneyTransaction(
      filterKey: 'topup',
      mode: null,
      badge: null,
      title: 'Isi Saldo via QRIS',
      subtitle: '18 Des, 12:30 • Berhasil',
      amount: '+Rp 100.000',
      isPositiveOrFree: true,
      isTopUp: true,
    ),
  ];
}
