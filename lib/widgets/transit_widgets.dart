import 'package:material_ui/material_ui.dart';
import '../models/transit_models.dart';
import '../theme/transgo_theme.dart';

Color modeColor(TransGoColors c, TransitMode mode) {
  switch (mode) {
    case TransitMode.tj:
      return c.tj;
    case TransitMode.krl:
      return c.krl;
    case TransitMode.mrt:
      return c.mrt;
    case TransitMode.lrt:
      return c.lrt;
    case TransitMode.mikrotrans:
      return c.mikrotrans;
  }
}

Color modeOnColor(TransGoColors c, TransitMode mode) {
  switch (mode) {
    case TransitMode.tj:
      return c.onTj;
    case TransitMode.krl:
      return c.onKrl;
    case TransitMode.mrt:
      return c.onMrt;
    case TransitMode.lrt:
      return c.onLrt;
    case TransitMode.mikrotrans:
      return Colors.white;
  }
}

Color modeContainerColor(TransGoColors c, TransitMode mode) {
  switch (mode) {
    case TransitMode.tj:
      return c.tjContainer;
    case TransitMode.krl:
      return c.krlContainer;
    case TransitMode.mrt:
      return c.mrtContainer;
    case TransitMode.lrt:
      return c.lrtContainer;
    case TransitMode.mikrotrans:
      return c.tjContainer;
  }
}

Color modeOnContainerColor(TransGoColors c, TransitMode mode) {
  switch (mode) {
    case TransitMode.tj:
      return c.onTjContainer;
    case TransitMode.krl:
      return c.onKrlContainer;
    case TransitMode.mrt:
      return c.onMrtContainer;
    case TransitMode.lrt:
      return c.onLrtContainer;
    case TransitMode.mikrotrans:
      return c.mikrotrans;
  }
}

class ModeBadge extends StatelessWidget {
  const ModeBadge({
    super.key,
    required this.mode,
    required this.label,
    this.filled = false,
    this.pill = false,
    this.showIcon = true,
  });

  final TransitMode mode;
  final String label;
  final bool filled;
  final bool pill;
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    final c = context.tgColors;
    final bg = filled ? modeColor(c, mode) : modeContainerColor(c, mode);
    final fg = filled ? modeOnColor(c, mode) : modeOnContainerColor(c, mode);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: pill ? TransGoSpacing.md : TransGoSpacing.sm,
        vertical: TransGoSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(
          pill ? TransGoRadii.full : TransGoRadii.sm,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(mode.icon, size: 14, color: fg),
            const SizedBox(width: TransGoSpacing.xs),
          ],
          Text(
            label,
            style: TransGoTypography.labelSm(fg).copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: TransGoTypography.tabular,
            ),
          ),
        ],
      ),
    );
  }
}

class LivePulsePill extends StatelessWidget {
  const LivePulsePill({
    super.key,
    this.label = 'Diperbarui 8 dtk lalu',
    this.elevated = false,
  });

  final String label;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final c = context.tgColors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: TransGoSpacing.md,
        vertical: TransGoSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: elevated ? c.surface.withValues(alpha: 0.95) : Colors.transparent,
        borderRadius: BorderRadius.circular(TransGoRadii.full),
        border: elevated
            ? Border.all(color: c.outlineVariant.withValues(alpha: 0.5))
            : null,
        boxShadow: elevated
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: c.ontime,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: TransGoSpacing.xs),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TransGoTypography.labelSm(c.onSurfaceVariant).copyWith(
                fontFeatures: TransGoTypography.tabular,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.iconColor,
    this.backgroundColor,
    this.bordered = true,
    this.elevated = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? iconColor;
  final Color? backgroundColor;
  final bool bordered;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final c = context.tgColors;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: backgroundColor ?? c.surface,
        shape: CircleBorder(
          side: bordered
              ? BorderSide(color: c.outlineVariant.withValues(alpha: 0.6))
              : BorderSide.none,
        ),
        elevation: elevated ? 4 : 0,
        shadowColor: Colors.black.withValues(alpha: 0.14),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: TransGoSpacing.tapMin,
            height: TransGoSpacing.tapMin,
            child: Icon(icon, size: 20, color: iconColor ?? c.onSurface),
          ),
        ),
      ),
    );
  }
}

class TransGoLogoMark extends StatelessWidget {
  const TransGoLogoMark({super.key, this.size = 80});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.tgColors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.primary,
        borderRadius: BorderRadius.circular(TransGoRadii.xl),
        boxShadow: [
          BoxShadow(
            color: c.primary.withValues(alpha: 0.2),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _LogoMarkPainter(color: c.onPrimary),
      ),
    );
  }
}

class _LogoMarkPainter extends CustomPainter {
  const _LogoMarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 44;
    final sy = size.height / 44;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3 * sx
      ..strokeCap = StrokeCap.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(14 * sx, 14 * sy), 4.5 * sx, stroke);
    canvas.drawCircle(Offset(30 * sx, 30 * sy), 4.5 * sx, fill);

    final path1 = Path()
      ..moveTo(14 * sx, 18.5 * sy)
      ..lineTo(14 * sx, 24 * sy)
      ..quadraticBezierTo(14 * sx, 30 * sy, 20 * sx, 30 * sy)
      ..lineTo(25.5 * sx, 30 * sy);
    canvas.drawPath(path1, stroke);

    final path2 = Path()
      ..moveTo(22 * sx, 14 * sy)
      ..lineTo(28 * sx, 14 * sy)
      ..quadraticBezierTo(32 * sx, 14 * sy, 32 * sx, 18 * sy)
      ..lineTo(32 * sx, 22 * sy);
    canvas.drawPath(path2, stroke);
  }

  @override
  bool shouldRepaint(covariant _LogoMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

class VehicleMapMarker extends StatelessWidget {
  const VehicleMapMarker({
    super.key,
    required this.vehicle,
    required this.selected,
    required this.onTap,
    this.isDesktop = false,
  });

  final LiveVehicle vehicle;
  final bool selected;
  final VoidCallback onTap;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final c = context.tgColors;
    final accent = modeColor(c, vehicle.mode);
    final label = isDesktop ? vehicle.desktopPillText : vehicle.pillText;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 160),
        scale: selected ? 1.08 : 1.0,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: TransGoSpacing.sm,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(TransGoRadii.full),
                border: Border.all(
                  color: accent,
                  width: selected ? 2 : 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: selected
                        ? accent.withValues(alpha: 0.28)
                        : Colors.black.withValues(alpha: 0.12),
                    blurRadius: selected ? 10 : 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TransGoTypography.labelSm(accent).copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: TransGoTypography.tabular,
                    ),
                  ),
                  if (vehicle.isEstimated)
                    Text(
                      'Live Perkiraan',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w600,
                        color: c.delayed,
                        height: 1.1,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 3),
            Container(
              width: isDesktop ? 40 : 36,
              height: isDesktop ? 40 : 36,
              decoration: BoxDecoration(
                color: selected ? accent : c.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? c.surface : accent,
                  width: 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                vehicle.mode.icon,
                size: isDesktop ? 20 : 18,
                color: selected ? modeOnColor(c, vehicle.mode) : accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SelectedVehicleCard extends StatelessWidget {
  const SelectedVehicleCard({
    super.key,
    required this.vehicle,
    this.isDesktop = false,
    this.onTap,
  });

  final LiveVehicle vehicle;
  final bool isDesktop;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tgColors;
    final etaColor =
        vehicle.status == ServiceStatus.delayed ? c.delayed : c.ontime;

    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(TransGoRadii.lg),
      elevation: 6,
      shadowColor: Colors.black.withValues(alpha: 0.14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(TransGoRadii.lg),
        child: Container(
          padding: EdgeInsets.all(
            isDesktop ? TransGoSpacing.lg : TransGoSpacing.md,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(TransGoRadii.lg),
            border: Border.all(color: c.outlineVariant.withValues(alpha: 0.6)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ModeBadge(
                          mode: vehicle.mode,
                          label: vehicle.code,
                          filled: true,
                        ),
                        const SizedBox(width: TransGoSpacing.sm),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isDesktop
                                    ? vehicle.desktopRouteTitle
                                    : vehicle.routeTitle,
                                overflow: TextOverflow.ellipsis,
                                style: TransGoTypography.titleLg(c.onSurface),
                              ),
                              if (isDesktop)
                                Text(
                                  'Berikutnya: ${vehicle.nextStop}',
                                  overflow: TextOverflow.ellipsis,
                                  style: TransGoTypography.bodyMd(
                                    c.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: TransGoSpacing.sm),
                  Text(
                    vehicle.eta,
                    style: TransGoTypography.headlineMd(etaColor).copyWith(
                      fontFeatures: TransGoTypography.tabular,
                    ),
                  ),
                ],
              ),
              SizedBox(height: isDesktop ? TransGoSpacing.sm : TransGoSpacing.xs),
              if (vehicle.isEstimated) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: TransGoSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: c.delayedContainer,
                    borderRadius: BorderRadius.circular(TransGoRadii.full),
                  ),
                  child: Text(
                    vehicle.sourceLabel,
                    overflow: TextOverflow.ellipsis,
                    style: TransGoTypography.labelSm(c.onDelayedContainer)
                        .copyWith(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: TransGoSpacing.xs),
              ],
              if (!isDesktop)
                Text(
                  'Berikutnya: ${vehicle.nextStop} • ${vehicle.updatedAgo}',
                  overflow: TextOverflow.ellipsis,
                  style: TransGoTypography.bodyMd(c.onSurfaceVariant),
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        vehicle.isEstimated
                            ? 'Jadwal simulasi'
                            : 'Diperbarui ${vehicle.updatedAgo}',
                        overflow: TextOverflow.ellipsis,
                        style: TransGoTypography.labelSm(c.onSurfaceVariant),
                      ),
                    ),
                    const SizedBox(width: TransGoSpacing.sm),
                    Text(
                      vehicle.statusText,
                      style: TransGoTypography.labelSm(etaColor).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class JakartaTransitMapCanvas extends StatelessWidget {
  const JakartaTransitMapCanvas({
    super.key,
    required this.isDesktop,
    required this.activeFilter,
  });

  final bool isDesktop;
  final TransitMode? activeFilter;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _JakartaMapPainter(
        colors: context.tgColors,
        isDesktop: isDesktop,
        activeFilter: activeFilter,
      ),
      size: Size.infinite,
    );
  }
}

class _JakartaMapPainter extends CustomPainter {
  const _JakartaMapPainter({
    required this.colors,
    required this.isDesktop,
    required this.activeFilter,
  });

  final TransGoColors colors;
  final bool isDesktop;
  final TransitMode? activeFilter;

  double _lineAlpha(TransitMode m) {
    if (activeFilter == null || activeFilter == m) return 0.9;
    return 0.16;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = colors.mapBase;
    final block = Paint()..color = colors.mapBlock;
    final park = Paint()..color = colors.mapPark;
    final road = Paint()
      ..color = colors.mapRoad
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawRect(Offset.zero & size, bg);

    if (isDesktop) {
      final sx = size.width / 1280;
      final sy = size.height / 900;
      RRect rr(double x, double y, double w, double h, double r) =>
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x * sx, y * sy, w * sx, h * sy),
            Radius.circular(r),
          );

      // City blocks
      canvas.drawRRect(rr(460, 60, 210, 150, 12), block);
      canvas.drawRRect(rr(700, 60, 240, 150, 12), block);
      canvas.drawRRect(rr(970, 60, 260, 180, 12), block);
      canvas.drawRRect(rr(460, 240, 210, 190, 12), block);
      canvas.drawRRect(rr(700, 240, 240, 190, 12), block);
      canvas.drawRRect(rr(970, 270, 260, 160, 12), block);
      canvas.drawRRect(rr(460, 480, 210, 220, 12), block);
      canvas.drawRRect(rr(700, 480, 240, 220, 12), block);
      canvas.drawRRect(rr(970, 480, 260, 220, 12), block);

      // Parks
      canvas.drawCircle(Offset(685 * sx, 225 * sy), 34 * sx, park);
      canvas.drawRRect(rr(716, 76, 140, 80, 14), park);
      canvas.drawRRect(rr(476, 256, 90, 110, 14), park);

      // Roads
      canvas.drawLine(
        Offset(685 * sx, 0),
        Offset(685 * sx, size.height),
        road..strokeWidth = 26 * sx,
      );
      canvas.drawLine(
        Offset(0, 455 * sy),
        Offset(size.width, 455 * sy),
        road..strokeWidth = 22 * sx,
      );
      canvas.drawLine(
        Offset(0, 225 * sy),
        Offset(size.width, 225 * sy),
        road..strokeWidth = 14 * sx,
      );

      // Transit lines
      canvas.drawLine(
        Offset(678 * sx, 20 * sy),
        Offset(678 * sx, 880 * sy),
        Paint()
          ..color = colors.tj.withValues(alpha: _lineAlpha(TransitMode.tj))
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        Offset(694 * sx, 40 * sy),
        Offset(694 * sx, 880 * sy),
        Paint()
          ..color = colors.mrt.withValues(alpha: _lineAlpha(TransitMode.mrt))
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
      final krlPath = Path()
        ..moveTo(400 * sx, 448 * sy)
        ..lineTo(685 * sx, 455 * sy)
        ..lineTo(1240 * sx, 455 * sy);
      canvas.drawPath(
        krlPath,
        Paint()
          ..color = colors.krl.withValues(alpha: _lineAlpha(TransitMode.krl))
          ..strokeWidth = 3.5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
      final lrtPath = Path()
        ..moveTo(685 * sx, 455 * sy)
        ..lineTo(960 * sx, 455 * sy)
        ..lineTo(1120 * sx, 180 * sy);
      canvas.drawPath(
        lrtPath,
        Paint()
          ..color = colors.lrt.withValues(alpha: _lineAlpha(TransitMode.lrt))
          ..strokeWidth = 3.5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );

      // Stop nodes
      _drawStopPin(canvas, Offset(685 * sx, 225 * sy), 7, colors.tj);
      _drawStopPin(canvas, Offset(685 * sx, 455 * sy), 8, colors.tj);

      // Labels
      _drawLabel(canvas, 'Bundaran HI', Offset(720 * sx, 218 * sy), 12);
      _drawLabel(canvas, 'Jl. Kebon Sirih', Offset(740 * sx, 447 * sy), 11);

      // User location
      final userPos = Offset(610 * sx, 340 * sy);
      canvas.drawCircle(userPos, 18, Paint()..color = colors.tj.withValues(alpha: 0.2));
      canvas.drawCircle(userPos, 7, Paint()..color = colors.tj);
      canvas.drawCircle(
        userPos,
        7,
        Paint()
          ..color = colors.surface
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    } else {
      final sx = size.width / 390;
      final sy = size.height / 844;
      RRect rr(double x, double y, double w, double h, double r) =>
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x * sx, y * sy, w * sx, h * sy),
            Radius.circular(r),
          );

      // City blocks
      canvas.drawRRect(rr(20, 90, 94, 110, 8), block);
      canvas.drawRRect(rr(135, 70, 115, 90, 8), block);
      canvas.drawRRect(rr(272, 90, 98, 130, 8), block);
      canvas.drawRRect(rr(20, 222, 104, 130, 8), block);
      canvas.drawRRect(rr(145, 185, 105, 125, 8), block);
      canvas.drawRRect(rr(272, 242, 98, 106, 8), block);
      canvas.drawRRect(rr(20, 388, 124, 110, 8), block);
      canvas.drawRRect(rr(232, 382, 138, 120, 8), block);

      // Parks
      canvas.drawCircle(Offset(195 * sx, 245 * sy), 24 * sx, park);
      canvas.drawRRect(rr(26, 128, 48, 58, 12), park);
      canvas.drawRRect(rr(282, 96, 80, 44, 10), park);

      // Roads
      canvas.drawLine(
        Offset(195 * sx, 0),
        Offset(195 * sx, size.height),
        road..strokeWidth = 22 * sx,
      );
      canvas.drawLine(
        Offset(0, 175 * sy),
        Offset(size.width, 175 * sy),
        road..strokeWidth = 14 * sx,
      );
      canvas.drawLine(
        Offset(0, 365 * sy),
        Offset(size.width, 365 * sy),
        road..strokeWidth = 20 * sx,
      );
      canvas.drawLine(
        Offset(128 * sx, 0),
        Offset(128 * sx, 560 * sy),
        road..strokeWidth = 10 * sx,
      );

      // Transit lines
      final krlPath = Path()
        ..moveTo(0, 359 * sy)
        ..lineTo(130 * sx, 359 * sy)
        ..lineTo(195 * sx, 365 * sy)
        ..lineTo(size.width, 365 * sy);
      canvas.drawPath(
        krlPath,
        Paint()
          ..color = colors.krl.withValues(alpha: _lineAlpha(TransitMode.krl))
          ..strokeWidth = 3.2
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        Offset(190 * sx, 40 * sy),
        Offset(190 * sx, 560 * sy),
        Paint()
          ..color = colors.tj.withValues(alpha: _lineAlpha(TransitMode.tj))
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        Offset(201 * sx, 80 * sy),
        Offset(201 * sx, 560 * sy),
        Paint()
          ..color = colors.mrt.withValues(alpha: _lineAlpha(TransitMode.mrt))
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round,
      );
      final lrtPath = Path()
        ..moveTo(201 * sx, 365 * sy)
        ..lineTo(330 * sx, 365 * sy)
        ..lineTo(370 * sx, 210 * sy);
      canvas.drawPath(
        lrtPath,
        Paint()
          ..color = colors.lrt.withValues(alpha: _lineAlpha(TransitMode.lrt))
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );

      // Stop pins
      _drawStopPin(canvas, Offset(195 * sx, 245 * sy), 5.5, colors.tj);
      _drawStopPin(canvas, Offset(195 * sx, 365 * sy), 6, colors.tj);
      _drawStopPin(canvas, Offset(195 * sx, 175 * sy), 5, colors.tj);
      _drawStopPin(canvas, Offset(95 * sx, 359 * sy), 5, colors.krl);

      // Labels
      _drawLabel(canvas, 'Bundaran HI', Offset(208 * sx, 237 * sy), 11);
      _drawLabel(canvas, 'Jl. Kebon Sirih', Offset(228 * sx, 359 * sy), 9.5);

      // User location
      final userPos = Offset(148 * sx, 296 * sy);
      canvas.drawCircle(userPos, 14, Paint()..color = colors.tj.withValues(alpha: 0.2));
      canvas.drawCircle(userPos, 5.5, Paint()..color = colors.tj);
      canvas.drawCircle(
        userPos,
        5.5,
        Paint()
          ..color = colors.surface
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
  }

  void _drawStopPin(Canvas canvas, Offset center, double r, Color stroke) {
    canvas.drawCircle(center, r, Paint()..color = colors.surface);
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  void _drawLabel(Canvas canvas, String text, Offset pos, double fontSize) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: colors.mapLabel,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(covariant _JakartaMapPainter oldDelegate) =>
      oldDelegate.colors != colors ||
      oldDelegate.isDesktop != isDesktop ||
      oldDelegate.activeFilter != activeFilter;
}

class MiniInterchangeMap extends StatelessWidget {
  const MiniInterchangeMap({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.tgColors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(TransGoRadii.lg),
      child: Container(
        height: 128,
        decoration: BoxDecoration(
          color: c.surfaceContainerLow,
          borderRadius: BorderRadius.circular(TransGoRadii.lg),
          border: Border.all(color: c.outlineVariant.withValues(alpha: 0.6)),
        ),
        child: Stack(
          children: [
            CustomPaint(
              painter: _MiniMapPainter(colors: c),
              size: Size.infinite,
            ),
            Positioned(
              left: TransGoSpacing.sm,
              right: TransGoSpacing.sm,
              bottom: TransGoSpacing.sm,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: TransGoSpacing.sm,
                    vertical: TransGoSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: c.surface.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(TransGoRadii.sm),
                    border: Border.all(
                      color: c.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(
                    'Terhubung ke Stasiun Sudirman & Halte Dukuh Atas 1',
                    style: TransGoTypography.labelSm(c.onSurface),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniMapPainter extends CustomPainter {
  const _MiniMapPainter({required this.colors});

  final TransGoColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final road = Paint()
      ..color = colors.outlineVariant.withValues(alpha: 0.55)
      ..strokeWidth = 10;
    final cx = size.width / 2;
    final cy = size.height / 2;

    canvas.drawLine(Offset(cx, 0), Offset(cx, size.height), road);
    canvas.drawLine(Offset(0, cy), Offset(size.width, cy), road);

    canvas.drawLine(
      Offset(cx - 6, 0),
      Offset(cx - 6, size.height),
      Paint()
        ..color = colors.mrt
        ..strokeWidth = 4,
    );
    canvas.drawLine(
      Offset(0, cy - 4),
      Offset(size.width, cy - 4),
      Paint()
        ..color = colors.krl
        ..strokeWidth = 3.5,
    );
    canvas.drawLine(
      Offset(cx, cy),
      Offset(size.width - 36, cy),
      Paint()
        ..color = colors.lrt
        ..strokeWidth = 3.5,
    );

    canvas.drawCircle(Offset(cx, cy), 8, Paint()..color = colors.surface);
    canvas.drawCircle(
      Offset(cx, cy),
      8,
      Paint()
        ..color = colors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniMapPainter oldDelegate) =>
      oldDelegate.colors != colors;
}
