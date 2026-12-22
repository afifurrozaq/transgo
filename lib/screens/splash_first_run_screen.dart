import 'package:material_ui/material_ui.dart';
import '../models/transit_models.dart';
import '../theme/transgo_theme.dart';
import '../widgets/transit_widgets.dart';

class SplashFirstRunScreen extends StatelessWidget {
  const SplashFirstRunScreen({
    super.key,
    required this.onToggleTheme,
    required this.onContinue,
  });

  final VoidCallback onToggleTheme;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final c = context.tgColors;

    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Padding(
              padding: const EdgeInsets.all(TransGoSpacing.xl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: TransGoSpacing.md,
                          vertical: TransGoSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: c.surfaceContainer,
                          borderRadius:
                              BorderRadius.circular(TransGoRadii.full),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.bolt,
                                size: 15, color: c.onSurfaceVariant),
                            const SizedBox(width: TransGoSpacing.xs),
                            Text(
                              'Tanpa akun • Gratis',
                              style: TransGoTypography.labelSm(
                                c.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CircleIconButton(
                        icon: context.isDark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        tooltip: 'Ubah mode tampilan',
                        onPressed: onToggleTheme,
                      ),
                    ],
                  ),

                  // Center Brand Hero
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const TransGoLogoMark(size: 80),
                      const SizedBox(height: TransGoSpacing.lg),
                      Text(
                        'TransGo Jakarta',
                        style: TransGoTypography.headlineLg(c.onSurface),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: TransGoSpacing.xs),
                      Text(
                        'Telusuri Jalur, Hubungkan Perjalanan',
                        style: TransGoTypography.titleLg(c.onSurfaceVariant),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: TransGoSpacing.lg),
                      const Wrap(
                        alignment: WrapAlignment.center,
                        spacing: TransGoSpacing.sm,
                        runSpacing: TransGoSpacing.sm,
                        children: [
                          ModeBadge(mode: TransitMode.tj, label: 'TJ', pill: true),
                          ModeBadge(mode: TransitMode.krl, label: 'KRL', pill: true),
                          ModeBadge(mode: TransitMode.mrt, label: 'MRT', pill: true),
                          ModeBadge(mode: TransitMode.lrt, label: 'LRT', pill: true),
                        ],
                      ),
                    ],
                  ),

                  // Bottom Location Permission Prompt Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(TransGoSpacing.lg),
                    decoration: BoxDecoration(
                      color: c.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(TransGoRadii.lg),
                      border: Border.all(
                        color: c.outlineVariant.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: TransGoSpacing.tapMin,
                              height: TransGoSpacing.tapMin,
                              decoration: BoxDecoration(
                                color: c.surface,
                                borderRadius:
                                    BorderRadius.circular(TransGoRadii.md),
                                border: Border.all(
                                  color:
                                      c.outlineVariant.withValues(alpha: 0.6),
                                ),
                              ),
                              child: Icon(
                                Icons.location_on_outlined,
                                color: c.primary,
                              ),
                            ),
                            const SizedBox(width: TransGoSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Lihat halte & stasiun terdekat',
                                    style:
                                        TransGoTypography.titleLg(c.onSurface),
                                  ),
                                  const SizedBox(height: TransGoSpacing.xs),
                                  Text(
                                    'Kami memakai lokasi Anda hanya untuk menampilkan jarak ke halte dan waktu tiba bus atau kereta berikutnya. Tidak disimpan, tanpa perlu daftar.',
                                    style: TransGoTypography.bodyMd(
                                      c.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: TransGoSpacing.lg),
                        FilledButton.icon(
                          onPressed: onContinue,
                          icon: const Icon(Icons.my_location, size: 18),
                          label: const Text('Aktifkan Lokasi'),
                          style: FilledButton.styleFrom(
                            backgroundColor: c.primary,
                            foregroundColor: c.onPrimary,
                            minimumSize: const Size.fromHeight(
                              TransGoSpacing.tapMin,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(TransGoRadii.md),
                            ),
                            textStyle: TransGoTypography.labelMd(c.onPrimary),
                          ),
                        ),
                        const SizedBox(height: TransGoSpacing.sm),
                        TextButton(
                          onPressed: onContinue,
                          style: TextButton.styleFrom(
                            foregroundColor: c.onSurfaceVariant,
                            minimumSize: const Size.fromHeight(
                              TransGoSpacing.tapMin,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(TransGoRadii.md),
                            ),
                            textStyle:
                                TransGoTypography.labelMd(c.onSurfaceVariant),
                          ),
                          child: const Text('Nanti saja, pilih halte manual'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
