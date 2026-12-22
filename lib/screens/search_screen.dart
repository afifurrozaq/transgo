import 'package:material_ui/material_ui.dart';
import '../models/transit_models.dart';
import '../theme/transgo_theme.dart';
import '../widgets/transit_widgets.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.onSelectStop,
    required this.onSelectRoute,
    required this.onSelectPlace,
  });

  final VoidCallback onSelectStop;
  final VoidCallback onSelectRoute;
  final VoidCallback onSelectPlace;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController(text: 'Dukuh');
  final List<String> _recent = ['Bundaran HI', 'Stasiun Manggarai'];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tgColors;
    final query = _controller.text.trim().toLowerCase();

    bool matches(String text) =>
        query.isEmpty || text.toLowerCase().contains(query);

    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Column(
              children: [
                // Top Search Header
                Container(
                  padding: const EdgeInsets.all(TransGoSpacing.lg),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: c.outlineVariant.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleIconButton(
                        icon: Icons.arrow_back,
                        tooltip: 'Kembali ke peta',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: TransGoSpacing.sm),
                      Expanded(
                        child: Container(
                          constraints: const BoxConstraints(
                            minHeight: TransGoSpacing.tapMin,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: TransGoSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            color: c.surfaceContainerLow,
                            borderRadius:
                                BorderRadius.circular(TransGoRadii.md),
                            border: Border.all(color: c.outlineVariant),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.search,
                                  size: 20, color: c.onSurfaceVariant),
                              const SizedBox(width: TransGoSpacing.sm),
                              Expanded(
                                child: TextField(
                                  controller: _controller,
                                  onChanged: (_) => setState(() {}),
                                  style: TransGoTypography.bodyMd(c.onSurface),
                                  decoration: InputDecoration(
                                    hintText: 'Cari halte, stasiun, atau rute...',
                                    hintStyle: TransGoTypography.bodyMd(
                                      c.onSurfaceVariant,
                                    ),
                                    border: InputBorder.none,
                                    isDense: true,
                                  ),
                                ),
                              ),
                              if (_controller.text.isNotEmpty)
                                IconButton(
                                  onPressed: () =>
                                      setState(() => _controller.clear()),
                                  icon: const Icon(Icons.close, size: 18),
                                  color: c.onSurfaceVariant,
                                  visualDensity: VisualDensity.compact,
                                  tooltip: 'Hapus pencarian',
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Content
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(TransGoSpacing.lg),
                    children: [
                      if (_recent.isNotEmpty) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Terakhir dicari',
                              style: TransGoTypography.labelMd(
                                c.onSurfaceVariant,
                              ),
                            ),
                            TextButton(
                              onPressed: () => setState(() => _recent.clear()),
                              child: Text(
                                'Hapus',
                                style: TransGoTypography.labelSm(
                                  c.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: TransGoSpacing.sm),
                        Wrap(
                          spacing: TransGoSpacing.sm,
                          runSpacing: TransGoSpacing.sm,
                          children: _recent
                              .map(
                                (item) => ActionChip(
                                  avatar: Icon(Icons.history,
                                      size: 16, color: c.onSurfaceVariant),
                                  label: Text(
                                    item,
                                    style:
                                        TransGoTypography.labelSm(c.onSurface),
                                  ),
                                  backgroundColor: c.surfaceContainerLow,
                                  side: BorderSide(
                                    color:
                                        c.outlineVariant.withValues(alpha: 0.5),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      TransGoRadii.full,
                                    ),
                                  ),
                                  onPressed: () =>
                                      setState(() => _controller.text = item),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: TransGoSpacing.xl),
                      ],

                      // Halte & Stasiun
                      Text(
                        'Halte & Stasiun',
                        style: TransGoTypography.labelMd(c.onSurfaceVariant),
                      ),
                      const SizedBox(height: TransGoSpacing.sm),
                      _GroupedCard(
                        children: [
                          if (matches('Stasiun Dukuh Atas BNI'))
                            ListTile(
                              onTap: widget.onSelectStop,
                              contentPadding: const EdgeInsets.all(
                                TransGoSpacing.md,
                              ),
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: c.mrtContainer,
                                  borderRadius:
                                      BorderRadius.circular(TransGoRadii.md),
                                ),
                                child: Icon(Icons.subway,
                                    color: c.onMrtContainer, size: 20),
                              ),
                              title: Text(
                                'Stasiun Dukuh Atas BNI',
                                style: TransGoTypography.titleLg(c.onSurface),
                              ),
                              subtitle: const Padding(
                                padding: EdgeInsets.only(top: 4),
                                child: Wrap(
                                  spacing: 4,
                                  runSpacing: 4,
                                  children: [
                                    ModeBadge(
                                      mode: TransitMode.mrt,
                                      label: 'MRT',
                                      showIcon: false,
                                    ),
                                    ModeBadge(
                                      mode: TransitMode.krl,
                                      label: 'KRL',
                                      showIcon: false,
                                    ),
                                    ModeBadge(
                                      mode: TransitMode.lrt,
                                      label: 'LRT',
                                      showIcon: false,
                                    ),
                                  ],
                                ),
                              ),
                              trailing: Text(
                                '350 m',
                                style: TransGoTypography.labelSm(
                                  c.onSurfaceVariant,
                                ).copyWith(
                                    fontFeatures: TransGoTypography.tabular),
                              ),
                            ),
                          if (matches('Halte Dukuh Atas 1'))
                            ListTile(
                              onTap: widget.onSelectStop,
                              contentPadding: const EdgeInsets.all(
                                TransGoSpacing.md,
                              ),
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: c.tjContainer,
                                  borderRadius:
                                      BorderRadius.circular(TransGoRadii.md),
                                ),
                                child: Icon(Icons.directions_bus,
                                    color: c.onTjContainer, size: 20),
                              ),
                              title: Text(
                                'Halte Dukuh Atas 1',
                                style: TransGoTypography.titleLg(c.onSurface),
                              ),
                              subtitle: Text(
                                'TransJakarta • Koridor 1, 4, 6',
                                style: TransGoTypography.bodyMd(
                                  c.onSurfaceVariant,
                                ),
                              ),
                              trailing: Text(
                                '380 m',
                                style: TransGoTypography.labelSm(
                                  c.onSurfaceVariant,
                                ).copyWith(
                                    fontFeatures: TransGoTypography.tabular),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: TransGoSpacing.xl),

                      // Rute & Koridor
                      Text(
                        'Rute & Koridor',
                        style: TransGoTypography.labelMd(c.onSurfaceVariant),
                      ),
                      const SizedBox(height: TransGoSpacing.sm),
                      _GroupedCard(
                        children: [
                          ListTile(
                            onTap: widget.onSelectRoute,
                            leading: const ModeBadge(
                              mode: TransitMode.tj,
                              label: 'TJ 4',
                              filled: true,
                            ),
                            title: Text(
                              'Pulo Gadung — Dukuh Atas 2',
                              style: TransGoTypography.bodyMd(c.onSurface),
                            ),
                            trailing: Icon(Icons.chevron_right,
                                color: c.onSurfaceVariant),
                          ),
                          ListTile(
                            onTap: widget.onSelectRoute,
                            leading: const ModeBadge(
                              mode: TransitMode.lrt,
                              label: 'LRT BK',
                              filled: true,
                            ),
                            title: Text(
                              'Dukuh Atas — Jati Mulya',
                              style: TransGoTypography.bodyMd(c.onSurface),
                            ),
                            trailing: Icon(Icons.chevron_right,
                                color: c.onSurfaceVariant),
                          ),
                        ],
                      ),
                      const SizedBox(height: TransGoSpacing.xl),

                      // Tempat & Kawasan
                      Text(
                        'Tempat & Kawasan',
                        style: TransGoTypography.labelMd(c.onSurfaceVariant),
                      ),
                      const SizedBox(height: TransGoSpacing.sm),
                      _GroupedCard(
                        children: [
                          ListTile(
                            onTap: widget.onSelectPlace,
                            contentPadding: const EdgeInsets.all(
                              TransGoSpacing.md,
                            ),
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: c.surfaceContainer,
                                borderRadius:
                                    BorderRadius.circular(TransGoRadii.md),
                              ),
                              child: Icon(Icons.location_on_outlined,
                                  color: c.onSurfaceVariant, size: 20),
                            ),
                            title: Text(
                              'Kawasan TOD Dukuh Atas',
                              style: TransGoTypography.titleLg(c.onSurface),
                            ),
                            subtitle: Text(
                              'Menteng, Jakarta Pusat',
                              style: TransGoTypography.bodyMd(
                                c.onSurfaceVariant,
                              ),
                            ),
                            trailing: Icon(Icons.directions,
                                color: c.onSurfaceVariant),
                          ),
                        ],
                      ),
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
}

class _GroupedCard extends StatelessWidget {
  const _GroupedCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.tgColors;
    final visible = children;
    if (visible.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(TransGoSpacing.lg),
        decoration: BoxDecoration(
          color: c.surfaceContainerLow,
          borderRadius: BorderRadius.circular(TransGoRadii.lg),
          border: Border.all(color: c.outlineVariant.withValues(alpha: 0.5)),
        ),
        child: Text(
          'Tidak ada hasil yang cocok.',
          style: TransGoTypography.bodyMd(c.onSurfaceVariant),
        ),
      );
    }

    return Material(
      color: c.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TransGoRadii.lg),
        side: BorderSide(color: c.outlineVariant.withValues(alpha: 0.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < visible.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                color: c.outlineVariant.withValues(alpha: 0.4),
              ),
            visible[i],
          ],
        ],
      ),
    );
  }
}
