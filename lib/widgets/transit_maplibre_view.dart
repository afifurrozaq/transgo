import 'package:maplibre/maplibre.dart';
import 'package:material_ui/material_ui.dart';

import '../data/jakarta_route_geometries.dart';
import '../models/transit_models.dart';
import '../theme/transgo_theme.dart';
import 'transit_widgets.dart';

/// Interactive MapLibre map view displaying real OpenStreetMap geometries for
/// TransJakarta, MRT Jakarta, LRT Jakarta, LRT Jabodebek, and KRL Commuter Line.
class TransitMapLibreView extends StatelessWidget {
  const TransitMapLibreView({
    super.key,
    required this.vehicles,
    required this.selectedVehicleId,
    required this.activeFilter,
    required this.onSelectVehicle,
    this.isDesktop = false,
    this.useFallbackCanvas = false,
  });

  final List<LiveVehicle> vehicles;
  final String selectedVehicleId;
  final TransitMode? activeFilter;
  final ValueChanged<String> onSelectVehicle;
  final bool isDesktop;

  /// Used in headless widget tests where MapLibre native/web view isn't available.
  final bool useFallbackCanvas;

  static const String _lightStyleUrl =
      'https://tiles.openfreemap.org/styles/positron';
  static const String _darkStyleUrl =
      'https://tiles.openfreemap.org/styles/dark';

  double _lineOpacity(TransitMode mode) {
    if (activeFilter == null || activeFilter == mode) return 0.92;
    return 0.16;
  }

  Feature<LineString> _toFeature(List<LatLonPoint> pts) {
    return Feature<LineString>(
      geometry: LineString.from(
        pts.map((p) => Geographic(lon: p.lon, lat: p.lat)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (useFallbackCanvas) {
      return Stack(
        children: [
          Positioned.fill(
            child: JakartaTransitMapCanvas(
              isDesktop: isDesktop,
              activeFilter: activeFilter,
            ),
          ),
          Positioned.fill(
            child: LayoutBuilder(
              builder: (ctx, box) => Stack(
                children: vehicles.map((v) {
                  final pos = isDesktop ? v.desktopPos : v.mobilePos;
                  return Positioned(
                    left: (pos.dx * box.maxWidth - 24).clamp(0, box.maxWidth),
                    top: (pos.dy * box.maxHeight - 20).clamp(0, box.maxHeight),
                    child: VehicleMapMarker(
                      vehicle: v,
                      selected: v.id == selectedVehicleId,
                      isDesktop: isDesktop,
                      onTap: () => onSelectVehicle(v.id),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      );
    }

    final c = context.tgColors;
    final styleUrl = context.isDark ? _darkStyleUrl : _lightStyleUrl;

    return MapLibreMap(
      options: MapOptions(
        style: MapStyle.url(styleUrl),
        initCamera: const CameraUpdate.position(
          center: Geographic(lon: 106.8290, lat: -6.2000),
          zoom: 12.2,
        ),
      ),
      layers: [
        // KRL Commuter Line (Bogor, Cikarang, Rangkasbitung, Tangerang, Tanjung Priuk)
        PolylineLayer(
          id: 'krl-lines',
          polylines: [
            _toFeature(JakartaRouteGeometries.krlBogorLine),
            _toFeature(JakartaRouteGeometries.krlCikarangLine),
            _toFeature(JakartaRouteGeometries.krlRangkasbitungLine),
            _toFeature(JakartaRouteGeometries.krlTangerangLine),
            _toFeature(JakartaRouteGeometries.krlTanjungPriukLine),
          ],
          color: Literal(c.krl),
          opacity: Literal(_lineOpacity(TransitMode.krl)),
          width: const Literal(3.5),
        ),
        // LRT Jakarta & LRT Jabodebek (Lin Cibubur & Lin Bekasi)
        PolylineLayer(
          id: 'lrt-lines',
          polylines: [
            _toFeature(JakartaRouteGeometries.lrtJakarta),
            _toFeature(JakartaRouteGeometries.lrtJabodebekCibubur),
            _toFeature(JakartaRouteGeometries.lrtJabodebekBekasi),
          ],
          color: Literal(c.lrt),
          opacity: Literal(_lineOpacity(TransitMode.lrt)),
          width: const Literal(3.5),
        ),
        // MRT Jakarta Utara–Selatan (M1)
        PolylineLayer(
          id: 'mrt-ns',
          polylines: [_toFeature(JakartaRouteGeometries.mrtNorthSouth)],
          color: Literal(c.mrt),
          opacity: Literal(_lineOpacity(TransitMode.mrt)),
          width: const Literal(4.2),
        ),
        // TransJakarta Koridor 1 (Blok M — Kali Besar / Kota)
        PolylineLayer(
          id: 'tj-corridor-1',
          polylines: [_toFeature(JakartaRouteGeometries.tjCorridor1)],
          color: Literal(c.tj),
          opacity: Literal(_lineOpacity(TransitMode.tj)),
          width: const Literal(4),
        ),
      ],
      children: [
        WidgetLayer(
          allowInteraction: true,
          markers: vehicles
              .map(
                (v) => Marker(
                  point: Geographic(lon: v.lon, lat: v.lat),
                  size: Size(isDesktop ? 132 : 96, isDesktop ? 76 : 70),
                  alignment: Alignment.center,
                  child: VehicleMapMarker(
                    vehicle: v,
                    selected: v.id == selectedVehicleId,
                    isDesktop: isDesktop,
                    onTap: () => onSelectVehicle(v.id),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
