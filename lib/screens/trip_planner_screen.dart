import 'package:material_ui/material_ui.dart';
import '../models/transit_models.dart';
import '../theme/transgo_theme.dart';
import '../widgets/transit_widgets.dart';

class TripPlannerScreen extends StatefulWidget {
  const TripPlannerScreen({super.key});

  @override
  State<TripPlannerScreen> createState() => _TripPlannerScreenState();
}

class _TripPlannerScreenState extends State<TripPlannerScreen> {
  final TextEditingController _originController =
      TextEditingController(text: 'Lokasi saya (Tosari)');
  final TextEditingController _destController =
      TextEditingController(text: 'Stasiun Manggarai');
  int _timeMode = 0; // 0: Berangkat sekarang, 1: Berangkat pada, 2: Tiba sebelum
  int _expandedOption = 0;

  @override
  void dispose() {
    _originController.dispose();
    _destController.dispose();
    super.dispose();
  }

  void _swapPoints() {
    setState(() {
      final tmp = _originController.text;
      _originController.text = _destController.text;
      _destController.text = tmp;
    });
  }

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
                // Top Planner Form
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
                        children: [
                          CircleIconButton(
                            icon: Icons.arrow_back,
                            tooltip: 'Kembali',
                            bordered: false,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: TransGoSpacing.sm),
                          Text(
                            'Rencanakan Perjalanan',
                            style: TransGoTypography.headlineMd(c.onSurface),
                          ),
                        ],
                      ),
                      const SizedBox(height: TransGoSpacing.md),

                      // Origin & Destination + Swap
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                _locationField(
                                  c,
                                  controller: _originController,
                                  leading: Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: c.tj,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: TransGoSpacing.sm),
                                _locationField(
                                  c,
                                  controller: _destController,
                                  leading: Icon(
                                    Icons.location_on,
                                    size: 16,
                                    color: c.krl,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: TransGoSpacing.sm),
                          CircleIconButton(
                            icon: Icons.swap_vert,
                            tooltip: 'Tukar asal dan tujuan',
                            backgroundColor: c.surfaceContainer,
                            onPressed: _swapPoints,
                          ),
                        ],
                      ),
                      const SizedBox(height: TransGoSpacing.md),

                      // Time Selector Pills
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _timePill(c, 0, 'Berangkat sekarang'),
                            const SizedBox(width: TransGoSpacing.xs),
                            _timePill(c, 1, 'Berangkat pada'),
                            const SizedBox(width: TransGoSpacing.xs),
                            _timePill(c, 2, 'Tiba sebelum'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Route Options
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(TransGoSpacing.lg),
                    children: [
                      _buildOption1Card(c),
                      const SizedBox(height: TransGoSpacing.lg),
                      _buildOption2Card(c),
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

  Widget _locationField(
    TransGoColors c, {
    required TextEditingController controller,
    required Widget leading,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: TransGoSpacing.tapMin),
      padding: const EdgeInsets.symmetric(horizontal: TransGoSpacing.md),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(TransGoRadii.md),
        border: Border.all(color: c.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          leading,
          const SizedBox(width: TransGoSpacing.sm),
          Expanded(
            child: TextField(
              controller: controller,
              style: TransGoTypography.bodyMd(c.onSurface),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _timePill(TransGoColors c, int index, String label) {
    final active = _timeMode == index;
    return Material(
      color: active ? c.primary : c.surfaceContainerLow,
      borderRadius: BorderRadius.circular(TransGoRadii.full),
      child: InkWell(
        onTap: () => setState(() => _timeMode = index),
        borderRadius: BorderRadius.circular(TransGoRadii.full),
        child: Container(
          constraints: const BoxConstraints(minHeight: TransGoSpacing.tapMin),
          padding: const EdgeInsets.symmetric(horizontal: TransGoSpacing.md),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(TransGoRadii.full),
            border: active
                ? null
                : Border.all(color: c.outlineVariant.withValues(alpha: 0.5)),
          ),
          child: Text(
            label,
            style: TransGoTypography.labelSm(
              active ? c.onPrimary : c.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOption1Card(TransGoColors c) {
    final expanded = _expandedOption == 0;
    return Material(
      color: c.surfaceContainerLow,
      borderRadius: BorderRadius.circular(TransGoRadii.lg),
      child: InkWell(
        onTap: () => setState(() => _expandedOption = 0),
        borderRadius: BorderRadius.circular(TransGoRadii.lg),
        child: Container(
          padding: const EdgeInsets.all(TransGoSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(TransGoRadii.lg),
            border: Border.all(
              color: expanded
                  ? c.primary
                  : c.outlineVariant.withValues(alpha: 0.6),
              width: expanded ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: TransGoSpacing.sm,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: TransGoSpacing.sm,
                                vertical: TransGoSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: c.ontimeContainer,
                                borderRadius:
                                    BorderRadius.circular(TransGoRadii.sm),
                              ),
                              child: Text(
                                'Tercepat',
                                style: TransGoTypography.labelSm(
                                  c.onOntimeContainer,
                                ),
                              ),
                            ),
                            Text(
                              '1 kali transit • Rp6.500',
                              style: TransGoTypography.labelSm(
                                c.onSurfaceVariant,
                              ).copyWith(
                                  fontFeatures: TransGoTypography.tabular),
                            ),
                          ],
                        ),
                        const SizedBox(height: TransGoSpacing.xs),
                        Text(
                          '10.12 – 10.36 WIB',
                          style: TransGoTypography.bodyMd(c.onSurfaceVariant)
                              .copyWith(
                                  fontFeatures: TransGoTypography.tabular),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '24 mnt',
                    style: TransGoTypography.headlineLg(c.onSurface)
                        .copyWith(fontFeatures: TransGoTypography.tabular),
                  ),
                ],
              ),
              const SizedBox(height: TransGoSpacing.md),

              // Mode Segment Bar
              Wrap(
                spacing: TransGoSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: TransGoSpacing.sm,
                      vertical: TransGoSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: c.surfaceContainer,
                      borderRadius: BorderRadius.circular(TransGoRadii.sm),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.directions_walk,
                            size: 14, color: c.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text(
                          '4 mnt',
                          style: TransGoTypography.labelSm(c.onSurfaceVariant)
                              .copyWith(
                                  fontFeatures: TransGoTypography.tabular),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right,
                      size: 14, color: c.onSurfaceVariant),
                  const ModeBadge(
                      mode: TransitMode.tj, label: 'TJ 1', filled: true),
                  Icon(Icons.chevron_right,
                      size: 14, color: c.onSurfaceVariant),
                  const ModeBadge(
                      mode: TransitMode.krl, label: 'KRL', filled: true),
                ],
              ),

              if (expanded) ...[
                const SizedBox(height: TransGoSpacing.md),
                Divider(color: c.outlineVariant.withValues(alpha: 0.5)),
                const SizedBox(height: TransGoSpacing.sm),
                _stepRow(
                  c,
                  icon: Icons.directions_walk,
                  title: 'Jalan kaki ke Halte Tosari',
                  subtitle: '180 m • 3 mnt',
                  lineColor: c.outlineVariant,
                ),
                _stepRow(
                  c,
                  dotColor: c.tj,
                  title: 'Naik TJ Koridor 1 (Arah Blok M)',
                  subtitle: '1 halte • Turun di Dukuh Atas 1',
                  trailing: '2 mnt lagi',
                  lineColor: c.tj,
                ),
                _stepRow(
                  c,
                  icon: Icons.transfer_within_a_station,
                  title: 'Transit ke Stasiun Sudirman',
                  subtitle: 'JPO Dukuh Atas • 4 mnt jalan kaki',
                  lineColor: c.outlineVariant,
                ),
                _stepRow(
                  c,
                  dotColor: c.krl,
                  title: 'Naik KRL Lin Cikarang',
                  subtitle: '1 stasiun • 8 mnt perjalanan',
                  trailing: 'Peron 2',
                  lineColor: c.krl,
                ),
                _stepRow(
                  c,
                  icon: Icons.flag_outlined,
                  iconColor: c.primary,
                  title: 'Tiba di Stasiun Manggarai',
                  subtitle: 'Perkiraan tiba 10.36 WIB',
                  isLast: true,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOption2Card(TransGoColors c) {
    final expanded = _expandedOption == 1;
    return Material(
      color: c.surfaceContainerLow,
      borderRadius: BorderRadius.circular(TransGoRadii.lg),
      child: InkWell(
        onTap: () => setState(() => _expandedOption = 1),
        borderRadius: BorderRadius.circular(TransGoRadii.lg),
        child: Container(
          padding: const EdgeInsets.all(TransGoSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(TransGoRadii.lg),
            border: Border.all(
              color: expanded
                  ? c.primary
                  : c.outlineVariant.withValues(alpha: 0.6),
              width: expanded ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const ModeBadge(
                          mode: TransitMode.mrt, label: 'MRT', filled: true),
                      const SizedBox(width: 4),
                      Icon(Icons.chevron_right,
                          size: 14, color: c.onSurfaceVariant),
                      const SizedBox(width: 4),
                      const ModeBadge(
                          mode: TransitMode.krl, label: 'KRL', filled: true),
                    ],
                  ),
                  Text(
                    '28 mnt',
                    style: TransGoTypography.headlineMd(c.onSurface)
                        .copyWith(fontFeatures: TransGoTypography.tabular),
                  ),
                ],
              ),
              const SizedBox(height: TransGoSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '1 kali transit • Rp8.000',
                    style: TransGoTypography.labelSm(c.onSurfaceVariant)
                        .copyWith(fontFeatures: TransGoTypography.tabular),
                  ),
                  Text(
                    '10.14 – 10.42 WIB',
                    style: TransGoTypography.labelSm(c.onSurfaceVariant)
                        .copyWith(fontFeatures: TransGoTypography.tabular),
                  ),
                ],
              ),
              if (expanded) ...[
                const SizedBox(height: TransGoSpacing.md),
                Divider(color: c.outlineVariant.withValues(alpha: 0.5)),
                const SizedBox(height: TransGoSpacing.sm),
                _stepRow(
                  c,
                  dotColor: c.mrt,
                  title: 'Naik MRT dari Bundaran HI',
                  subtitle: '1 stasiun • Turun di Dukuh Atas BNI',
                  lineColor: c.mrt,
                ),
                _stepRow(
                  c,
                  dotColor: c.krl,
                  title: 'Naik KRL dari Stasiun Sudirman',
                  subtitle: '1 stasiun • Tiba di Manggarai',
                  lineColor: c.krl,
                  isLast: true,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepRow(
    TransGoColors c, {
    IconData? icon,
    Color? iconColor,
    Color? dotColor,
    Color? lineColor,
    required String title,
    required String subtitle,
    String? trailing,
    bool isLast = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                if (dotColor != null)
                  Container(
                    width: 12,
                    height: 12,
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  )
                else
                  Icon(icon, size: 18, color: iconColor ?? c.onSurfaceVariant),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2.5,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: lineColor ?? c.outlineVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: TransGoSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : TransGoSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TransGoTypography.labelMd(c.onSurface),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TransGoTypography.labelSm(c.onSurfaceVariant)
                              .copyWith(
                                  fontFeatures: TransGoTypography.tabular),
                        ),
                      ],
                    ),
                  ),
                  if (trailing != null)
                    Text(
                      trailing,
                      style: TransGoTypography.labelSm(c.ontime).copyWith(
                        fontWeight: FontWeight.w600,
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
