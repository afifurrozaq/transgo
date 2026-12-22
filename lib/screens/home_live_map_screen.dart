import 'package:material_ui/material_ui.dart';
import '../main.dart';
import '../models/transit_models.dart';
import '../services/transit_data_service.dart';
import '../theme/transgo_theme.dart';
import '../widgets/transit_maplibre_view.dart';
import '../widgets/transit_widgets.dart';

class HomeLiveMapScreen extends StatefulWidget {
  const HomeLiveMapScreen({
    super.key,
    required this.onToggleTheme,
    required this.onOpenSearch,
    required this.onOpenStopDetail,
    required this.onOpenRouteDetail,
    required this.onOpenTripPlanner,
    required this.onOpenEmoneyMenu,
    this.useFallbackMap = false,
    this.liveController,
  });

  final VoidCallback onToggleTheme;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenStopDetail;
  final VoidCallback onOpenRouteDetail;
  final VoidCallback onOpenTripPlanner;
  final VoidCallback onOpenEmoneyMenu;
  final bool useFallbackMap;
  final TransitLiveController? liveController;

  @override
  State<HomeLiveMapScreen> createState() => _HomeLiveMapScreenState();
}

class _HomeLiveMapScreenState extends State<HomeLiveMapScreen>
    with WidgetsBindingObserver, RouteAware {
  TransitMode? _activeFilter;
  String _selectedVehicleId = 'tj1';
  late final TransitLiveController _liveController;
  late final bool _ownsController;
  PageRoute<dynamic>? _subscribedRoute;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ownsController = widget.liveController == null;
    _liveController = widget.liveController ?? TransitLiveController();
    _liveController.addListener(_onLiveDataUpdated);
    // Start fetching only after the map route is mounted & visible.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _liveController.setMapVisible(true);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic> && route != _subscribedRoute) {
      if (_subscribedRoute != null) {
        appRouteObserver.unsubscribe(this);
      }
      _subscribedRoute = route;
      appRouteObserver.subscribe(this, route);
    }
  }

  @override
  void didPushNext() {
    // Another screen covered the map: pause fetching.
    _liveController.setMapVisible(false);
  }

  @override
  void didPopNext() {
    // Returned to the map screen: resume fetching immediately.
    _liveController.setMapVisible(true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _liveController.setAppResumed(state == AppLifecycleState.resumed);
  }

  void _onLiveDataUpdated() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    appRouteObserver.unsubscribe(this);
    _liveController.removeListener(_onLiveDataUpdated);
    if (_ownsController) {
      _liveController.dispose();
    }
    super.dispose();
  }

  List<LiveVehicle> get _visibleVehicles {
    final source = _liveController.vehicles;
    if (_activeFilter == null) return source;
    return source
        .where((v) =>
            v.mode == _activeFilter ||
            (_activeFilter == TransitMode.tj &&
                v.mode == TransitMode.mikrotrans))
        .toList();
  }

  List<NearbyStop> get _visibleStops {
    if (_activeFilter == null) return TransGoMockData.nearbyStops;
    return TransGoMockData.nearbyStops
        .where((s) => s.mode == _activeFilter)
        .toList();
  }

  LiveVehicle get _selectedVehicle {
    final list = _visibleVehicles;
    if (list.isEmpty) return TransGoMockData.vehicles.first;
    return list.firstWhere(
      (v) => v.id == _selectedVehicleId,
      orElse: () => list.first,
    );
  }

  void _selectFilter(TransitMode? mode) {
    setState(() {
      _activeFilter = mode;
      final list = _visibleVehicles;
      if (list.isNotEmpty && !list.any((v) => v.id == _selectedVehicleId)) {
        _selectedVehicleId = list.first.id;
      }
    });
  }

  void _showLayersSheet() {
    final c = context.tgColors;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(TransGoRadii.xl),
        ),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(TransGoSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Legenda Jalur Jakarta',
                style: TransGoTypography.headlineMd(c.onSurface)),
            const SizedBox(height: TransGoSpacing.md),
            const Wrap(
              spacing: TransGoSpacing.sm,
              runSpacing: TransGoSpacing.sm,
              children: [
                ModeBadge(mode: TransitMode.tj, label: 'TransJakarta', pill: true),
                ModeBadge(mode: TransitMode.krl, label: 'KRL Commuter', pill: true),
                ModeBadge(mode: TransitMode.mrt, label: 'MRT Jakarta', pill: true),
                ModeBadge(mode: TransitMode.lrt, label: 'LRT Jabodebek', pill: true),
              ],
            ),
            const SizedBox(height: TransGoSpacing.lg),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 900) {
          return _buildDesktopLayout(context);
        }
        return _buildMobileLayout(context);
      },
    );
  }

  Widget _buildModeFilterChips({required bool compact}) {
    final c = context.tgColors;
    final items = <(TransitMode?, String, IconData?)>[
      (null, 'Semua', null),
      (TransitMode.tj, 'TJ', Icons.directions_bus),
      (TransitMode.krl, 'KRL', Icons.train),
      (TransitMode.mrt, 'MRT', Icons.subway),
      (TransitMode.lrt, 'LRT', Icons.tram),
    ];

    return Wrap(
      spacing: compact ? TransGoSpacing.xs : TransGoSpacing.sm,
      runSpacing: TransGoSpacing.xs,
      children: items.map((item) {
        final mode = item.$1;
        final label = item.$2;
        final icon = item.$3;
        final selected = _activeFilter == mode;
        final accent = mode == null ? c.primary : modeColor(c, mode);

        return Material(
          color: selected ? c.primary : c.surface,
          borderRadius: BorderRadius.circular(TransGoRadii.full),
          elevation: compact ? 0 : 2,
          shadowColor: Colors.black.withValues(alpha: 0.1),
          child: InkWell(
            onTap: () => _selectFilter(mode),
            borderRadius: BorderRadius.circular(TransGoRadii.full),
            child: Container(
              constraints: const BoxConstraints(minHeight: TransGoSpacing.tapMin),
              padding: EdgeInsets.symmetric(
                horizontal: compact ? TransGoSpacing.md : TransGoSpacing.lg,
                vertical: TransGoSpacing.xs,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(TransGoRadii.full),
                border: selected
                    ? null
                    : Border.all(
                        color: c.outlineVariant.withValues(alpha: 0.6),
                      ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      size: compact ? 16 : 18,
                      color: selected ? c.onPrimary : accent,
                    ),
                    const SizedBox(width: TransGoSpacing.xs),
                  ],
                  Text(
                    label,
                    style: (compact
                            ? TransGoTypography.labelSm(
                                selected ? c.onPrimary : accent,
                              )
                            : TransGoTypography.labelMd(
                                selected ? c.onPrimary : accent,
                              ))
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildNearbyStopTile(BuildContext context, NearbyStop stop,
      {bool compact = false}) {
    final c = context.tgColors;
    final etaColor = stop.status == ServiceStatus.delayed ? c.delayed : c.ontime;

    return Material(
      color: c.surfaceContainerLow,
      borderRadius: BorderRadius.circular(TransGoRadii.md),
      child: InkWell(
        onTap: widget.onOpenStopDetail,
        borderRadius: BorderRadius.circular(TransGoRadii.md),
        child: Container(
          padding: const EdgeInsets.all(TransGoSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(TransGoRadii.md),
            border: Border.all(
              color: c.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: TransGoSpacing.sm,
                      runSpacing: TransGoSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          stop.name,
                          style: TransGoTypography.titleLg(c.onSurface),
                        ),
                        ModeBadge(mode: stop.mode, label: stop.badgeCode),
                      ],
                    ),
                    const SizedBox(height: TransGoSpacing.xs),
                    Text(
                      stop.subtitle,
                      style: TransGoTypography.bodyMd(c.onSurfaceVariant)
                          .copyWith(fontFeatures: TransGoTypography.tabular),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: TransGoSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    stop.eta,
                    style: TransGoTypography.headlineMd(etaColor).copyWith(
                      fontFeatures: TransGoTypography.tabular,
                    ),
                  ),
                  if (!compact)
                    Text(
                      stop.statusLabel,
                      style: TransGoTypography.labelSm(etaColor),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    final c = context.tgColors;
    final stops = _visibleStops.take(2).toList();

    return Scaffold(
      backgroundColor: c.surfaceContainerLow,
      body: Stack(
        children: [
          // Full-screen MapLibre transit map with live & estimated vehicles
          Positioned.fill(
            child: TransitMapLibreView(
              vehicles: _visibleVehicles,
              selectedVehicleId: _selectedVehicleId,
              activeFilter: _activeFilter,
              useFallbackCanvas: widget.useFallbackMap,
              onSelectVehicle: (id) => setState(() => _selectedVehicleId = id),
            ),
          ),

          // Top Floating Controls
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    TransGoSpacing.lg,
                    TransGoSpacing.lg,
                    TransGoSpacing.lg,
                    TransGoSpacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Search Bar
                      Material(
                        color: c.surface,
                        elevation: 6,
                        shadowColor: Colors.black.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(TransGoRadii.lg),
                        child: Container(
                          constraints: const BoxConstraints(
                            minHeight: TransGoSpacing.tapMin + 4,
                          ),
                          padding: const EdgeInsets.all(TransGoSpacing.xs),
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(TransGoRadii.lg),
                            border: Border.all(
                              color: c.outlineVariant.withValues(alpha: 0.6),
                            ),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                onPressed: widget.onOpenEmoneyMenu,
                                icon: const Icon(Icons.menu),
                                tooltip: 'Buka Menu dan Kartu E-Money',
                                color: c.onSurface,
                              ),
                              Expanded(
                                child: InkWell(
                                  onTap: widget.onOpenSearch,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: TransGoSpacing.sm,
                                    ),
                                    child: Text(
                                      'Mau ke mana?',
                                      style: TransGoTypography.bodyMd(
                                        c.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Material(
                                color: c.surfaceContainer,
                                borderRadius:
                                    BorderRadius.circular(TransGoRadii.md),
                                child: InkWell(
                                  onTap: widget.onOpenTripPlanner,
                                  borderRadius:
                                      BorderRadius.circular(TransGoRadii.md),
                                  child: SizedBox(
                                    width: TransGoSpacing.tapMin,
                                    height: TransGoSpacing.tapMin,
                                    child: Icon(
                                      Icons.directions,
                                      color: c.onSurface,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: TransGoSpacing.sm),

                      // Horizontal Mode Filter Chips
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: _buildModeFilterChips(compact: false),
                      ),
                      const SizedBox(height: TransGoSpacing.sm),

                      // Live pulse & Cek E-Money pill
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: LivePulsePill(
                              label: _liveController.updatedLabel,
                              elevated: true,
                            ),
                          ),
                          const SizedBox(width: TransGoSpacing.sm),
                          Material(
                            color: c.surface,
                            elevation: 3,
                            shadowColor: Colors.black.withValues(alpha: 0.1),
                            borderRadius:
                                BorderRadius.circular(TransGoRadii.full),
                            child: InkWell(
                              onTap: widget.onOpenEmoneyMenu,
                              borderRadius:
                                  BorderRadius.circular(TransGoRadii.full),
                              child: Container(
                                constraints: const BoxConstraints(
                                  minHeight: 36,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: TransGoSpacing.md,
                                  vertical: TransGoSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius:
                                      BorderRadius.circular(TransGoRadii.full),
                                  border: Border.all(
                                    color: c.tj.withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.contactless,
                                        size: 16, color: c.tj),
                                    const SizedBox(width: TransGoSpacing.xs),
                                    Text(
                                      'Cek E-Money',
                                      style: TransGoTypography.labelSm(c.tj)
                                          .copyWith(fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Selected Vehicle Card + Floating Map Controls
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: TransGoSpacing.lg,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: SelectedVehicleCard(
                          vehicle: _selectedVehicle,
                          onTap: widget.onOpenRouteDetail,
                        ),
                      ),
                      const SizedBox(width: TransGoSpacing.sm),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleIconButton(
                            icon: Icons.layers_outlined,
                            tooltip: 'Lapisan dan legenda peta',
                            elevated: true,
                            onPressed: _showLayersSheet,
                          ),
                          const SizedBox(height: TransGoSpacing.sm),
                          CircleIconButton(
                            icon: Icons.my_location,
                            iconColor: c.tj,
                            tooltip: 'Lokasi saya',
                            elevated: true,
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content:
                                      Text('Peta dipusatkan ke lokasi Anda.'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: TransGoSpacing.md),

                // Bottom Sheet
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(
                    TransGoSpacing.lg,
                    TransGoSpacing.sm,
                    TransGoSpacing.lg,
                    TransGoSpacing.lg,
                  ),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(TransGoRadii.xl),
                    ),
                    border: Border(
                      top: BorderSide(
                        color: c.outlineVariant.withValues(alpha: 0.6),
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 20,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.symmetric(
                            vertical: TransGoSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: c.outlineVariant,
                            borderRadius:
                                BorderRadius.circular(TransGoRadii.full),
                          ),
                        ),
                      ),
                      const SizedBox(height: TransGoSpacing.xs),
                      Row(
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: TransGoSpacing.sm,
                              runSpacing: TransGoSpacing.xs,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: TransGoSpacing.md,
                                    vertical: TransGoSpacing.xs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: c.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(
                                      TransGoRadii.full,
                                    ),
                                    border: Border.all(
                                      color: c.outlineVariant
                                          .withValues(alpha: 0.5),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.star,
                                          size: 15, color: c.onSurface),
                                      const SizedBox(width: TransGoSpacing.xs),
                                      Text(
                                        'Favorit (2)',
                                        style: TransGoTypography.labelSm(
                                          c.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: TransGoSpacing.md,
                                    vertical: TransGoSpacing.xs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: c.delayedContainer,
                                    borderRadius: BorderRadius.circular(
                                      TransGoRadii.full,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.warning_amber_rounded,
                                        size: 15,
                                        color: c.onDelayedContainer,
                                      ),
                                      const SizedBox(width: TransGoSpacing.xs),
                                      Text(
                                        '1 Info Jalur',
                                        style: TransGoTypography.labelSm(
                                          c.onDelayedContainer,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: widget.onToggleTheme,
                            icon: Icon(
                              context.isDark
                                  ? Icons.light_mode_outlined
                                  : Icons.dark_mode_outlined,
                            ),
                            tooltip: 'Mode gelap',
                            color: c.onSurfaceVariant,
                          ),
                        ],
                      ),
                      const SizedBox(height: TransGoSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Halte & Stasiun Terdekat',
                              overflow: TextOverflow.ellipsis,
                              style: TransGoTypography.titleLg(c.onSurface),
                            ),
                          ),
                          const SizedBox(width: TransGoSpacing.sm),
                          InkWell(
                            onTap: widget.onOpenSearch,
                            child: Text(
                              'Lihat semua',
                              style: TransGoTypography.labelSm(
                                c.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: TransGoSpacing.sm),
                      ...stops.map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: TransGoSpacing.sm,
                          ),
                          child: _buildNearbyStopTile(context, s),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    final c = context.tgColors;

    return Scaffold(
      backgroundColor: c.surfaceContainerLow,
      body: Stack(
        children: [
          // Full-bleed desktop MapLibre map canvas
          Positioned.fill(
            child: TransitMapLibreView(
              vehicles: _visibleVehicles,
              selectedVehicleId: _selectedVehicleId,
              activeFilter: _activeFilter,
              isDesktop: true,
              useFallbackCanvas: widget.useFallbackMap,
              onSelectVehicle: (id) => setState(() => _selectedVehicleId = id),
            ),
          ),

          SafeArea(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left floating sidebar panel (400px)
                Container(
                  width: 400,
                  margin: const EdgeInsets.all(TransGoSpacing.lg),
                  padding: const EdgeInsets.all(TransGoSpacing.lg),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(TransGoRadii.xl),
                    border: Border.all(
                      color: c.outlineVariant.withValues(alpha: 0.6),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.14),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Brand + Cek E-Money + Dark Mode
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: c.primary,
                                borderRadius:
                                    BorderRadius.circular(TransGoRadii.md),
                              ),
                              child: Icon(
                                Icons.directions_transit,
                                color: c.onPrimary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: TransGoSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'TransGo Jakarta',
                                    style:
                                        TransGoTypography.titleLg(c.onSurface),
                                  ),
                                  LivePulsePill(
                                    label: _liveController.updatedLabel,
                                  ),
                                ],
                              ),
                            ),
                            Material(
                              color: c.tjContainer,
                              borderRadius:
                                  BorderRadius.circular(TransGoRadii.full),
                              child: InkWell(
                                onTap: widget.onOpenEmoneyMenu,
                                borderRadius:
                                    BorderRadius.circular(TransGoRadii.full),
                                child: Container(
                                  constraints:
                                      const BoxConstraints(minHeight: 40),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: TransGoSpacing.md,
                                    vertical: TransGoSpacing.xs,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.contactless,
                                          size: 16, color: c.onTjContainer),
                                      const SizedBox(width: 4),
                                      Text(
                                        'E-Money',
                                        style: TransGoTypography.labelSm(
                                          c.onTjContainer,
                                        ).copyWith(fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: TransGoSpacing.xs),
                            CircleIconButton(
                              icon: context.isDark
                                  ? Icons.light_mode_outlined
                                  : Icons.dark_mode_outlined,
                              tooltip: 'Ubah mode tampilan',
                              backgroundColor: c.surfaceContainerLow,
                              onPressed: widget.onToggleTheme,
                            ),
                          ],
                        ),
                        const SizedBox(height: TransGoSpacing.md),

                        // Search bar
                        InkWell(
                          onTap: widget.onOpenSearch,
                          borderRadius: BorderRadius.circular(TransGoRadii.lg),
                          child: Container(
                            constraints: const BoxConstraints(
                              minHeight: TransGoSpacing.tapMin,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: TransGoSpacing.md,
                              vertical: TransGoSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: c.surface,
                              borderRadius:
                                  BorderRadius.circular(TransGoRadii.lg),
                              border: Border.all(
                                color: c.outlineVariant.withValues(alpha: 0.6),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.search,
                                    color: c.onSurfaceVariant, size: 20),
                                const SizedBox(width: TransGoSpacing.sm),
                                Expanded(
                                  child: Text(
                                    'Mau ke mana?',
                                    style: TransGoTypography.bodyMd(
                                      c.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: widget.onOpenTripPlanner,
                                  icon: const Icon(Icons.directions, size: 20),
                                  tooltip: 'Rencanakan perjalanan',
                                  color: c.onSurface,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: TransGoSpacing.md),

                        // Mode Filter Chips
                        _buildModeFilterChips(compact: true),
                        const SizedBox(height: TransGoSpacing.lg),

                        // Service Alert Banner
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(TransGoSpacing.md),
                          decoration: BoxDecoration(
                            color: c.delayedContainer,
                            borderRadius:
                                BorderRadius.circular(TransGoRadii.md),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.warning_amber_rounded,
                                  size: 20, color: c.onDelayedContainer),
                              const SizedBox(width: TransGoSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Kepadatan Koridor 1 TJ',
                                      style: TransGoTypography.labelMd(
                                        c.onDelayedContainer,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Antrean 5–8 mnt di sekitar Sarinah akibat rekayasa lalu lintas.',
                                      style: TransGoTypography.labelSm(
                                        c.onDelayedContainer,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: TransGoSpacing.lg),

                        // Nearby Stops List
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Halte & Stasiun Terdekat',
                                overflow: TextOverflow.ellipsis,
                                style: TransGoTypography.titleLg(c.onSurface),
                              ),
                            ),
                            const SizedBox(width: TransGoSpacing.sm),
                            Text(
                              'Favorit',
                              style: TransGoTypography.labelSm(
                                c.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: TransGoSpacing.sm),
                        ..._visibleStops.map(
                          (s) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: TransGoSpacing.sm,
                            ),
                            child: _buildNearbyStopTile(
                              context,
                              s,
                              compact: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Right map area
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(TransGoSpacing.lg),
                    child: Column(
                      children: [
                        // Top-right Legend Pill
                        Align(
                          alignment: Alignment.topRight,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: TransGoSpacing.md,
                              vertical: TransGoSpacing.sm,
                            ),
                            decoration: BoxDecoration(
                              color: c.surface.withValues(alpha: 0.95),
                              borderRadius:
                                  BorderRadius.circular(TransGoRadii.lg),
                              border: Border.all(
                                color: c.outlineVariant.withValues(alpha: 0.6),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Legenda Jalur:',
                                  style: TransGoTypography.labelSm(
                                    c.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: TransGoSpacing.sm),
                                _legendItem(c, TransitMode.tj, 'TJ'),
                                const SizedBox(width: TransGoSpacing.sm),
                                _legendItem(c, TransitMode.krl, 'KRL'),
                                const SizedBox(width: TransGoSpacing.sm),
                                _legendItem(c, TransitMode.mrt, 'MRT'),
                                const SizedBox(width: TransGoSpacing.sm),
                                _legendItem(c, TransitMode.lrt, 'LRT'),
                              ],
                            ),
                          ),
                        ),

                        // Vehicle markers are rendered directly on MapLibre above.
                        const Spacer(),

                        // Bottom-right Vehicle Card & Map Controls
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 384),
                              child: SelectedVehicleCard(
                                vehicle: _selectedVehicle,
                                isDesktop: true,
                                onTap: widget.onOpenRouteDetail,
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleIconButton(
                                  icon: Icons.layers_outlined,
                                  tooltip: 'Lapisan peta',
                                  elevated: true,
                                  onPressed: _showLayersSheet,
                                ),
                                const SizedBox(height: TransGoSpacing.sm),
                                CircleIconButton(
                                  icon: Icons.my_location,
                                  iconColor: c.tj,
                                  tooltip: 'Lokasi saya',
                                  elevated: true,
                                  onPressed: () {},
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendItem(TransGoColors c, TransitMode mode, String label) {
    final color = modeColor(c, mode);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(mode.icon, size: 15, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TransGoTypography.labelSm(color).copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
