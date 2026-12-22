import 'package:material_ui/material_ui.dart';
import '../models/transit_models.dart';
import '../theme/transgo_theme.dart';
import '../widgets/transit_widgets.dart';

class RouteDetailScreen extends StatefulWidget {
  const RouteDetailScreen({
    super.key,
    required this.onShowOnMap,
  });

  final VoidCallback onShowOnMap;

  @override
  State<RouteDetailScreen> createState() => _RouteDetailScreenState();
}

class _RouteDetailScreenState extends State<RouteDetailScreen> {
  bool _toKota = true;

  @override
  Widget build(BuildContext context) {
    final c = context.tgColors;
    final stops = _toKota
        ? TransGoMockData.corridor1ToKota
        : TransGoMockData.corridor1ToBlokM;

    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(TransGoSpacing.lg),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: c.outlineVariant.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CircleIconButton(
                            icon: Icons.arrow_back,
                            tooltip: 'Kembali',
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          const ModeBadge(
                            mode: TransitMode.tj,
                            label: 'Koridor 1 • TransJakarta',
                            filled: true,
                            pill: true,
                          ),
                          Material(
                            color: c.surfaceContainer,
                            borderRadius:
                                BorderRadius.circular(TransGoRadii.full),
                            child: InkWell(
                              onTap: widget.onShowOnMap,
                              borderRadius:
                                  BorderRadius.circular(TransGoRadii.full),
                              child: Container(
                                constraints: const BoxConstraints(
                                  minHeight: TransGoSpacing.tapMin,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: TransGoSpacing.md,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.map_outlined,
                                        size: 16, color: c.onSurface),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Peta',
                                      style: TransGoTypography.labelSm(
                                        c.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: TransGoSpacing.md),
                      Text(
                        'Blok M — Kota',
                        style: TransGoTypography.headlineLg(c.onSurface),
                      ),
                      const SizedBox(height: TransGoSpacing.xs),
                      Wrap(
                        spacing: TransGoSpacing.md,
                        runSpacing: TransGoSpacing.xs,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.schedule,
                                  size: 15, color: c.onSurfaceVariant),
                              const SizedBox(width: 4),
                              Text(
                                '05.00 – 22.00 WIB',
                                style: TransGoTypography.bodyMd(
                                  c.onSurfaceVariant,
                                ).copyWith(
                                    fontFeatures: TransGoTypography.tabular),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.timelapse,
                                  size: 15, color: c.onSurfaceVariant),
                              const SizedBox(width: 4),
                              Text(
                                'Setiap 5–8 mnt',
                                style: TransGoTypography.bodyMd(
                                  c.onSurfaceVariant,
                                ).copyWith(
                                    fontFeatures: TransGoTypography.tabular),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: TransGoSpacing.md),

                      // Direction Toggle
                      Container(
                        padding: const EdgeInsets.all(TransGoSpacing.xs),
                        decoration: BoxDecoration(
                          color: c.surfaceContainer,
                          borderRadius:
                              BorderRadius.circular(TransGoRadii.md),
                        ),
                        child: Row(
                          children: [
                            _dirButton(c, 'Arah Kota', _toKota,
                                () => setState(() => _toKota = true)),
                            _dirButton(c, 'Arah Blok M', !_toKota,
                                () => setState(() => _toKota = false)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Vertical Timeline
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(TransGoSpacing.lg),
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Daftar Halte (19 Halte)',
                            style: TransGoTypography.titleLg(c.onSurface),
                          ),
                          Text(
                            '4 bus aktif di jalur',
                            style: TransGoTypography.labelSm(c.tj).copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: TransGoSpacing.md),
                      for (var i = 0; i < stops.length; i++) ...[
                        _buildStopRow(c, stops[i], i == stops.length - 1),
                        if (i == 1 && _toKota) _buildLiveBusRow(c),
                      ],
                    ],
                  ),
                ),

                // Sticky Bottom Action
                Container(
                  padding: const EdgeInsets.all(TransGoSpacing.lg),
                  decoration: BoxDecoration(
                    color: c.surface,
                    border: Border(
                      top: BorderSide(
                        color: c.outlineVariant.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  child: FilledButton.icon(
                    onPressed: widget.onShowOnMap,
                    icon: const Icon(Icons.map_outlined, size: 18),
                    label: const Text('Tampilkan Jalur di Peta'),
                    style: FilledButton.styleFrom(
                      backgroundColor: c.primary,
                      foregroundColor: c.onPrimary,
                      minimumSize:
                          const Size.fromHeight(TransGoSpacing.tapMin),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(TransGoRadii.md),
                      ),
                      textStyle: TransGoTypography.labelMd(c.onPrimary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dirButton(
    TransGoColors c,
    String label,
    bool active,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: Material(
        color: active ? c.surface : Colors.transparent,
        elevation: active ? 1 : 0,
        borderRadius: BorderRadius.circular(TransGoRadii.sm),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(TransGoRadii.sm),
          child: Container(
            constraints: const BoxConstraints(minHeight: TransGoSpacing.tapMin),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TransGoTypography.labelMd(
                active ? c.onSurface : c.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStopRow(TransGoColors c, RouteStopItem stop, bool isLast) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                const SizedBox(height: 4),
                Container(
                  width: stop.isUserStop
                      ? 16
                      : stop.isEndpoint
                          ? 14
                          : 12,
                  height: stop.isUserStop
                      ? 16
                      : stop.isEndpoint
                          ? 14
                          : 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: stop.isUserStop
                        ? c.primary
                        : stop.isEndpoint
                            ? c.tj
                            : c.surface,
                    border: stop.isEndpoint || stop.isUserStop
                        ? Border.all(
                            color: stop.isUserStop
                                ? c.primaryContainer
                                : c.tjContainer,
                            width: 3,
                          )
                        : Border.all(color: c.tj, width: 2),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 3.5,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      decoration: BoxDecoration(
                        color: c.tj,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: TransGoSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : TransGoSpacing.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stop.name,
                          style: (stop.isEndpoint || stop.isUserStop)
                              ? TransGoTypography.titleLg(c.onSurface)
                              : TransGoTypography.bodyMd(c.onSurface),
                        ),
                        if (stop.subtitle != null)
                          Text(
                            stop.subtitle!,
                            style: TransGoTypography.labelSm(c.onSurfaceVariant),
                          ),
                      ],
                    ),
                  ),
                  if (stop.eta != null)
                    Text(
                      stop.eta!,
                      style: TransGoTypography.labelSm(
                        stop.isOntime ? c.ontime : c.onSurfaceVariant,
                      ).copyWith(
                        fontWeight: stop.isUserStop
                            ? FontWeight.w700
                            : FontWeight.w500,
                        fontFeatures: TransGoTypography.tabular,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveBusRow(TransGoColors c) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: c.tj,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: c.tj.withValues(alpha: 0.35),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Icon(Icons.directions_bus, size: 15, color: c.onTj),
                ),
                Expanded(
                  child: Container(
                    width: 3.5,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    decoration: BoxDecoration(
                      color: c.tj,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: TransGoSpacing.md),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: TransGoSpacing.md),
              padding: const EdgeInsets.symmetric(
                horizontal: TransGoSpacing.md,
                vertical: TransGoSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: c.tjContainer,
                borderRadius: BorderRadius.circular(TransGoRadii.md),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Bus TJ-0148 menuju Bundaran Senayan',
                      style: TransGoTypography.labelMd(c.onTjContainer),
                    ),
                  ),
                  const SizedBox(width: TransGoSpacing.sm),
                  Text(
                    '1 mnt',
                    style: TransGoTypography.labelSm(c.onTjContainer).copyWith(
                      fontFeatures: TransGoTypography.tabular,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
