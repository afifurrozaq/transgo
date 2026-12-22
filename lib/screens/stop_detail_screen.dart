import 'package:material_ui/material_ui.dart';
import '../models/transit_models.dart';
import '../theme/transgo_theme.dart';
import '../widgets/transit_widgets.dart';

class StopDetailScreen extends StatefulWidget {
  const StopDetailScreen({
    super.key,
    required this.onOpenRouteDetail,
  });

  final VoidCallback onOpenRouteDetail;

  @override
  State<StopDetailScreen> createState() => _StopDetailScreenState();
}

class _StopDetailScreenState extends State<StopDetailScreen> {
  bool _isFavorite = true;
  int _selectedTab = 0; // 0: Kedatangan, 1: Rute, 2: Fasilitas

  @override
  Widget build(BuildContext context) {
    final c = context.tgColors;

    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Column(
              children: [
                // Contextual Header
                Container(
                  padding: const EdgeInsets.fromLTRB(
                    TransGoSpacing.lg,
                    TransGoSpacing.lg,
                    TransGoSpacing.lg,
                    TransGoSpacing.md,
                  ),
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
                            bordered: false,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          const LivePulsePill(label: 'Diperbarui 5 dtk lalu'),
                          CircleIconButton(
                            icon: _isFavorite ? Icons.star : Icons.star_border,
                            tooltip: 'Simpan ke favorit',
                            bordered: false,
                            backgroundColor: c.surfaceContainerLow,
                            iconColor: c.primary,
                            onPressed: () =>
                                setState(() => _isFavorite = !_isFavorite),
                          ),
                        ],
                      ),
                      const SizedBox(height: TransGoSpacing.md),
                      Text(
                        'Stasiun Dukuh Atas BNI',
                        style: TransGoTypography.headlineLg(c.onSurface),
                      ),
                      const SizedBox(height: TransGoSpacing.xs),
                      Text(
                        '350 m dari Anda • 4 mnt jalan kaki',
                        style: TransGoTypography.bodyMd(c.onSurfaceVariant)
                            .copyWith(fontFeatures: TransGoTypography.tabular),
                      ),
                      const SizedBox(height: TransGoSpacing.md),
                      const Wrap(
                        spacing: TransGoSpacing.xs,
                        runSpacing: TransGoSpacing.xs,
                        children: [
                          ModeBadge(mode: TransitMode.mrt, label: 'MRT'),
                          ModeBadge(mode: TransitMode.krl, label: 'KRL'),
                          ModeBadge(mode: TransitMode.lrt, label: 'LRT'),
                          ModeBadge(mode: TransitMode.tj, label: 'TJ'),
                        ],
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(TransGoSpacing.lg),
                    children: [
                      const MiniInterchangeMap(),
                      const SizedBox(height: TransGoSpacing.lg),

                      // Tabs
                      Container(
                        padding: const EdgeInsets.all(TransGoSpacing.xs),
                        decoration: BoxDecoration(
                          color: c.surfaceContainer,
                          borderRadius:
                              BorderRadius.circular(TransGoRadii.md),
                        ),
                        child: Row(
                          children: [
                            _tabButton(c, 0, 'Kedatangan'),
                            _tabButton(c, 1, 'Rute'),
                            _tabButton(c, 2, 'Fasilitas'),
                          ],
                        ),
                      ),
                      const SizedBox(height: TransGoSpacing.md),

                      if (_selectedTab == 0) ..._buildArrivals(c),
                      if (_selectedTab == 1) ..._buildRoutes(c),
                      if (_selectedTab == 2) _buildFacilities(c),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabButton(TransGoColors c, int index, String label) {
    final active = _selectedTab == index;
    return Expanded(
      child: Material(
        color: active ? c.surface : Colors.transparent,
        elevation: active ? 1 : 0,
        borderRadius: BorderRadius.circular(TransGoRadii.sm),
        child: InkWell(
          onTap: () => setState(() => _selectedTab = index),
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

  List<Widget> _buildArrivals(TransGoColors c) {
    return TransGoMockData.stopArrivals.map((item) {
      final statusColor =
          item.status == ServiceStatus.delayed ? c.delayed : c.ontime;
      return Padding(
        padding: const EdgeInsets.only(bottom: TransGoSpacing.sm),
        child: Material(
          color: c.surfaceContainerLow,
          borderRadius: BorderRadius.circular(TransGoRadii.md),
          child: InkWell(
            onTap: widget.onOpenRouteDetail,
            borderRadius: BorderRadius.circular(TransGoRadii.md),
            child: Container(
              padding: const EdgeInsets.all(TransGoSpacing.md),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(TransGoRadii.md),
                border: Border.all(
                  color: c.outlineVariant.withValues(alpha: 0.5),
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
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            ModeBadge(
                              mode: item.mode,
                              label: item.code,
                              filled: true,
                            ),
                            Text(
                              item.direction,
                              style: TransGoTypography.titleLg(c.onSurface),
                            ),
                          ],
                        ),
                        const SizedBox(height: TransGoSpacing.xs),
                        Wrap(
                          spacing: TransGoSpacing.xs,
                          runSpacing: 2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              item.statusText,
                              style: TransGoTypography.labelSm(statusColor),
                            ),
                            if (item.isEstimated)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: c.delayedContainer,
                                  borderRadius: BorderRadius.circular(
                                    TransGoRadii.full,
                                  ),
                                ),
                                child: Text(
                                  'Live Perkiraan',
                                  style: TransGoTypography.labelSm(
                                    c.onDelayedContainer,
                                  ).copyWith(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        item.minutes,
                        style: TransGoTypography.headlineLg(c.onSurface)
                            .copyWith(fontFeatures: TransGoTypography.tabular),
                      ),
                      Text(
                        'mnt',
                        style: TransGoTypography.labelSm(c.onSurfaceVariant),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }).toList();
  }

  List<Widget> _buildRoutes(TransGoColors c) {
    final routes = [
      (TransitMode.mrt, 'MRT', 'MRT Utara–Selatan (Lebak Bulus — Bundaran HI)'),
      (TransitMode.lrt, 'LRT', 'LRT Jabodebek Lin Bekasi & Cibubur'),
      (TransitMode.tj, 'TJ 1', 'TransJakarta Koridor 1 (Blok M — Kota)'),
    ];
    return routes
        .map(
          (r) => Padding(
            padding: const EdgeInsets.only(bottom: TransGoSpacing.sm),
            child: ListTile(
              onTap: widget.onOpenRouteDetail,
              tileColor: c.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(TransGoRadii.md),
                side: BorderSide(
                  color: c.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              leading: ModeBadge(mode: r.$1, label: r.$2, filled: true),
              title: Text(r.$3, style: TransGoTypography.bodyMd(c.onSurface)),
              trailing: Icon(Icons.chevron_right, color: c.onSurfaceVariant),
            ),
          ),
        )
        .toList();
  }

  Widget _buildFacilities(TransGoColors c) {
    final items = [
      (Icons.elevator_outlined, 'Lift Disabilitas'),
      (Icons.wc_outlined, 'Toilet Umum'),
      (Icons.mosque_outlined, 'Musala'),
      (Icons.pedal_bike_outlined, 'Parkir Sepeda'),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: TransGoSpacing.sm,
      crossAxisSpacing: TransGoSpacing.sm,
      childAspectRatio: 2.5,
      children: items
          .map(
            (item) => Container(
              padding: const EdgeInsets.all(TransGoSpacing.md),
              decoration: BoxDecoration(
                color: c.surfaceContainerLow,
                borderRadius: BorderRadius.circular(TransGoRadii.md),
              ),
              child: Row(
                children: [
                  Icon(item.$1, size: 20, color: c.onSurfaceVariant),
                  const SizedBox(width: TransGoSpacing.sm),
                  Expanded(
                    child: Text(
                      item.$2,
                      overflow: TextOverflow.ellipsis,
                      style: TransGoTypography.bodyMd(c.onSurface),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
