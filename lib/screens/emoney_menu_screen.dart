import 'package:material_ui/material_ui.dart';
import '../models/transit_models.dart';
import '../theme/transgo_theme.dart';
import '../widgets/transit_widgets.dart';

class EmoneyMenuScreen extends StatefulWidget {
  const EmoneyMenuScreen({
    super.key,
    required this.onToggleTheme,
  });

  final VoidCallback onToggleTheme;

  @override
  State<EmoneyMenuScreen> createState() => _EmoneyMenuScreenState();
}

class _EmoneyMenuScreenState extends State<EmoneyMenuScreen> {
  String _selectedCardId = 'jaklingko';
  String _historyFilter = 'all';
  bool _scanning = false;
  String _nfcStatus = 'NFC Siap';
  String? _overrideLastChecked;

  EmoneyCardData get _selectedCard => TransGoMockData.emoneyCards.firstWhere(
        (card) => card.id == _selectedCardId,
        orElse: () => TransGoMockData.emoneyCards.first,
      );

  List<EmoneyTransaction> get _filteredTransactions {
    if (_historyFilter == 'all') return TransGoMockData.emoneyTransactions;
    return TransGoMockData.emoneyTransactions
        .where((t) => t.filterKey == _historyFilter)
        .toList();
  }

  Future<void> _scanNfc() async {
    if (_scanning) return;
    setState(() {
      _scanning = true;
      _nfcStatus = 'Membaca kartu';
    });
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      _scanning = false;
      _nfcStatus = 'Terbaca';
      _overrideLastChecked = 'Cek: Baru saja';
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tgColors;
    final card = _selectedCard;

    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Column(
              children: [
                // Top Header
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
                        tooltip: 'Kembali',
                        bordered: false,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: TransGoSpacing.sm),
                      Expanded(
                        child: Text(
                          'Menu & E-Money',
                          overflow: TextOverflow.ellipsis,
                          style: TransGoTypography.headlineMd(c.onSurface),
                        ),
                      ),
                      const SizedBox(width: TransGoSpacing.sm),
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
                ),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(TransGoSpacing.lg),
                    children: [
                      // SECTION 1: Cek Kartu E-Money
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Kartu Uang Elektronik',
                              overflow: TextOverflow.ellipsis,
                              style: TransGoTypography.titleLg(c.onSurface),
                            ),
                          ),
                          const SizedBox(width: TransGoSpacing.sm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: TransGoSpacing.sm,
                              vertical: TransGoSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: c.ontimeContainer,
                              borderRadius:
                                  BorderRadius.circular(TransGoRadii.full),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: c.ontime,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _nfcStatus,
                                  style: TransGoTypography.labelSm(
                                    c.onOntimeContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: TransGoSpacing.md),

                      // Saved Cards Selector
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: TransGoMockData.emoneyCards.map((item) {
                            final active = item.id == _selectedCardId;
                            return Padding(
                              padding: const EdgeInsets.only(
                                right: TransGoSpacing.sm,
                              ),
                              child: Material(
                                color: active
                                    ? c.primary
                                    : c.surfaceContainerLow,
                                borderRadius:
                                    BorderRadius.circular(TransGoRadii.full),
                                child: InkWell(
                                  onTap: () => setState(() {
                                    _selectedCardId = item.id;
                                    _overrideLastChecked = null;
                                  }),
                                  borderRadius:
                                      BorderRadius.circular(TransGoRadii.full),
                                  child: Container(
                                    constraints: const BoxConstraints(
                                      minHeight: TransGoSpacing.tapMin,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: TransGoSpacing.md,
                                    ),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                        TransGoRadii.full,
                                      ),
                                      border: active
                                          ? null
                                          : Border.all(
                                              color: c.outlineVariant
                                                  .withValues(alpha: 0.6),
                                            ),
                                    ),
                                    child: Text(
                                      item.tabLabel,
                                      style: TransGoTypography.labelSm(
                                        active
                                            ? c.onPrimary
                                            : c.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: TransGoSpacing.md),

                      // Visual E-Money Card
                      Container(
                        padding: const EdgeInsets.all(TransGoSpacing.lg),
                        decoration: BoxDecoration(
                          color: context.isDark
                              ? c.surfaceContainer
                              : c.primary,
                          borderRadius: BorderRadius.circular(TransGoRadii.xl),
                          border: Border.all(
                            color: c.outlineVariant.withValues(alpha: 0.25),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.16),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        card.provider,
                                        overflow: TextOverflow.ellipsis,
                                        style: TransGoTypography.labelSm(
                                          (context.isDark
                                                  ? c.onSurface
                                                  : c.onPrimary)
                                              .withValues(alpha: 0.8),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        card.number,
                                        overflow: TextOverflow.ellipsis,
                                        style: TransGoTypography.monoSm(
                                          context.isDark
                                              ? c.onSurface
                                              : c.onPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: TransGoSpacing.sm),
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.14),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.contactless,
                                    color: context.isDark
                                        ? c.onSurface
                                        : c.onPrimary,
                                    size: 22,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: TransGoSpacing.lg),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Saldo Tersedia',
                                      style: TransGoTypography.labelSm(
                                        (context.isDark
                                                ? c.onSurface
                                                : c.onPrimary)
                                            .withValues(alpha: 0.75),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      card.balance,
                                      style: TransGoTypography.headlineLg(
                                        context.isDark
                                            ? c.onSurface
                                            : c.onPrimary,
                                      ).copyWith(
                                        fontFeatures: TransGoTypography.tabular,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: TransGoSpacing.sm),
                                Flexible(
                                  child: Text(
                                    _overrideLastChecked ?? card.lastChecked,
                                    textAlign: TextAlign.end,
                                    overflow: TextOverflow.ellipsis,
                                    style: TransGoTypography.labelSm(
                                      (context.isDark
                                              ? c.onSurface
                                              : c.onPrimary)
                                          .withValues(alpha: 0.8),
                                    ).copyWith(
                                      fontFeatures: TransGoTypography.tabular,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: TransGoSpacing.md),

                      // NFC Check & Add buttons
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _scanNfc,
                              icon: const Icon(Icons.nfc, size: 18),
                              label: Text(
                                _scanning
                                    ? 'Memindai NFC...'
                                    : 'Tempel Kartu NFC',
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: c.tj,
                                foregroundColor: c.onTj,
                                minimumSize: const Size.fromHeight(
                                  TransGoSpacing.tapMin,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(TransGoRadii.md),
                                ),
                                textStyle: TransGoTypography.labelMd(c.onTj),
                              ),
                            ),
                          ),
                          const SizedBox(width: TransGoSpacing.sm),
                          OutlinedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Tempel kartu e-Money baru ke belakang ponsel.',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.add_card, size: 18),
                            label: const Text('Tambah'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: c.onSurface,
                              backgroundColor: c.surfaceContainerLow,
                              side: BorderSide(
                                color:
                                    c.outlineVariant.withValues(alpha: 0.6),
                              ),
                              minimumSize: const Size(0, TransGoSpacing.tapMin),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(TransGoRadii.md),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: TransGoSpacing.xl),

                      // SECTION 2: Riwayat Penggunaan E-Money
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Riwayat Penggunaan',
                              overflow: TextOverflow.ellipsis,
                              style: TransGoTypography.titleLg(c.onSurface),
                            ),
                          ),
                          const SizedBox(width: TransGoSpacing.sm),
                          Text(
                            '5 transaksi terakhir',
                            style: TransGoTypography.labelSm(c.onSurfaceVariant)
                                .copyWith(
                                    fontFeatures: TransGoTypography.tabular),
                          ),
                        ],
                      ),
                      const SizedBox(height: TransGoSpacing.md),

                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _historyChip(c, 'all', 'Semua', null, c.primary),
                            _historyChip(c, 'tj', 'TJ', Icons.directions_bus, c.tj),
                            _historyChip(c, 'mrt', 'MRT', Icons.subway, c.mrt),
                            _historyChip(c, 'krl', 'KRL', Icons.train, c.krl),
                          ],
                        ),
                      ),
                      const SizedBox(height: TransGoSpacing.md),

                      ..._filteredTransactions.map(
                        (tx) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: TransGoSpacing.sm,
                          ),
                          child: _buildTxCard(c, tx),
                        ),
                      ),
                      const SizedBox(height: TransGoSpacing.lg),

                      // SECTION 3: Menu Lainnya
                      Text(
                        'Menu Lainnya',
                        style: TransGoTypography.titleLg(c.onSurface),
                      ),
                      const SizedBox(height: TransGoSpacing.sm),
                      Material(
                        color: c.surfaceContainerLow,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(TransGoRadii.lg),
                          side: BorderSide(
                            color: c.outlineVariant.withValues(alpha: 0.5),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            _menuTile(
                              c,
                              icon: Icons.star_outline,
                              title: 'Halte & Stasiun Favorit',
                              trailingText: '2 tersimpan',
                            ),
                            Divider(
                              height: 1,
                              color: c.outlineVariant.withValues(alpha: 0.4),
                            ),
                            _menuTile(
                              c,
                              icon: Icons.warning_amber_rounded,
                              iconColor: c.delayed,
                              title: 'Info Gangguan & Rekayasa Rute',
                              badgeText: '1 aktif',
                            ),
                            Divider(
                              height: 1,
                              color: c.outlineVariant.withValues(alpha: 0.4),
                            ),
                            _menuTile(
                              c,
                              icon: Icons.payments_outlined,
                              title: 'Panduan Tarif & Integrasi JakLingko',
                            ),
                            Divider(
                              height: 1,
                              color: c.outlineVariant.withValues(alpha: 0.4),
                            ),
                            _menuTile(
                              c,
                              icon: Icons.tune,
                              title: 'Pengaturan Peta & Notifikasi',
                            ),
                          ],
                        ),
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

  Widget _historyChip(
    TransGoColors c,
    String key,
    String label,
    IconData? icon,
    Color accent,
  ) {
    final active = _historyFilter == key;
    return Padding(
      padding: const EdgeInsets.only(right: TransGoSpacing.xs),
      child: Material(
        color: active ? c.primary : c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(TransGoRadii.full),
        child: InkWell(
          onTap: () => setState(() => _historyFilter = key),
          borderRadius: BorderRadius.circular(TransGoRadii.full),
          child: Container(
            constraints: const BoxConstraints(minHeight: TransGoSpacing.tapMin),
            padding: const EdgeInsets.symmetric(horizontal: TransGoSpacing.md),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(TransGoRadii.full),
              border: active
                  ? null
                  : Border.all(
                      color: c.outlineVariant.withValues(alpha: 0.6),
                    ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 15, color: active ? c.onPrimary : accent),
                  const SizedBox(width: 4),
                ],
                Text(
                  label,
                  style: TransGoTypography.labelSm(
                    active ? c.onPrimary : accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTxCard(TransGoColors c, EmoneyTransaction tx) {
    final bg = tx.isTopUp
        ? c.ontimeContainer
        : modeContainerColor(c, tx.mode!);
    final fg = tx.isTopUp
        ? c.onOntimeContainer
        : modeOnContainerColor(c, tx.mode!);
    final icon = tx.isTopUp ? Icons.account_balance_wallet : tx.mode!.icon;

    return Container(
      padding: const EdgeInsets.all(TransGoSpacing.md),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(TransGoRadii.md),
        border: Border.all(color: c.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(TransGoRadii.md),
            ),
            child: Icon(icon, size: 20, color: fg),
          ),
          const SizedBox(width: TransGoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (tx.badge != null && tx.mode != null) ...[
                      Text(
                        tx.badge!,
                        style: TransGoTypography.labelSm(
                          modeColor(c, tx.mode!),
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(width: TransGoSpacing.xs),
                    ],
                    Expanded(
                      child: Text(
                        tx.title,
                        overflow: TextOverflow.ellipsis,
                        style: TransGoTypography.labelMd(c.onSurface),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  tx.subtitle,
                  style: TransGoTypography.labelSm(c.onSurfaceVariant)
                      .copyWith(fontFeatures: TransGoTypography.tabular),
                ),
              ],
            ),
          ),
          const SizedBox(width: TransGoSpacing.sm),
          Text(
            tx.amount,
            style: TransGoTypography.labelMd(
              tx.isPositiveOrFree ? c.ontime : c.onSurface,
            ).copyWith(fontFeatures: TransGoTypography.tabular),
          ),
        ],
      ),
    );
  }

  Widget _menuTile(
    TransGoColors c, {
    required IconData icon,
    Color? iconColor,
    required String title,
    String? trailingText,
    String? badgeText,
  }) {
    return ListTile(
      onTap: () {},
      leading: Icon(icon, color: iconColor ?? c.onSurfaceVariant),
      title: Text(title, style: TransGoTypography.bodyMd(c.onSurface)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            Text(
              trailingText,
              style: TransGoTypography.labelSm(c.onSurfaceVariant)
                  .copyWith(fontFeatures: TransGoTypography.tabular),
            ),
          if (badgeText != null)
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
                badgeText,
                style: TransGoTypography.labelSm(c.onDelayedContainer),
              ),
            ),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right, color: c.onSurfaceVariant),
        ],
      ),
    );
  }
}
