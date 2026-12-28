import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../data/models/asset_model.dart';
import 'dialog_cover_banner.dart';

/// Karanlık Operasyon türleri.
enum SabotageOpType {
  rivalSabotage,
  marketManipulation,
}

/// Oyuncunun seçtiği Karanlık Operasyon sonucu.
class SabotageActionResult {
  final SabotageOpType type;
  final AssetModel? targetAsset;

  const SabotageActionResult({
    required this.type,
    this.targetAsset,
  });
}

/// Ağ ve Kriz ekranlarından açılan "KARANLIK OPERASYONLAR" penceresi:
/// 1) Kuzgun Ailesi Sabotajı (AP + sıcak/temiz para -> 3 hafta rakip baskısını azaltır)
/// 2) Piyasa Manipülasyonu (Yüksek Ağ >= %30 + AP -> seçilen emtiayı 1 hafta %25 düşürür)
class SabotageDialog extends StatefulWidget {
  final double cleanBalance;
  final double dirtyCash;
  final double currentNetwork;
  final int actionPoints;
  final List<AssetModel> assets;
  final int suppressedWeeksRemaining;
  final bool manipulationUsedThisWeek;

  const SabotageDialog({
    super.key,
    required this.cleanBalance,
    required this.dirtyCash,
    required this.currentNetwork,
    required this.actionPoints,
    required this.assets,
    this.suppressedWeeksRemaining = 0,
    this.manipulationUsedThisWeek = false,
  });

  static const double rivalSabotageCost = 1800.0;
  static const double manipulationCost = 1500.0;
  static const double manipulationMinNetwork = 0.30; // %30 Ağ

  static Future<SabotageActionResult?> show(
    BuildContext context, {
    required double cleanBalance,
    required double dirtyCash,
    required double currentNetwork,
    required int actionPoints,
    required List<AssetModel> assets,
    int suppressedWeeksRemaining = 0,
    bool manipulationUsedThisWeek = false,
  }) {
    return showDialog<SabotageActionResult>(
      context: context,
      barrierDismissible: true,
      builder: (_) => SabotageDialog(
        cleanBalance: cleanBalance,
        dirtyCash: dirtyCash,
        currentNetwork: currentNetwork,
        actionPoints: actionPoints,
        assets: assets,
        suppressedWeeksRemaining: suppressedWeeksRemaining,
        manipulationUsedThisWeek: manipulationUsedThisWeek,
      ),
    );
  }

  @override
  State<SabotageDialog> createState() => _SabotageDialogState();
}

class _SabotageDialogState extends State<SabotageDialog> {
  late String _selectedAssetId;

  @override
  void initState() {
    super.initState();
    _selectedAssetId =
        widget.assets.isNotEmpty ? widget.assets.first.id : 'gold_kg';
  }

  AssetModel? get _selectedAsset {
    for (final a in widget.assets) {
      if (a.id == _selectedAssetId) return a;
    }
    return widget.assets.isNotEmpty ? widget.assets.first : null;
  }

  @override
  Widget build(BuildContext context) {
    final totalSpendable = widget.cleanBalance + widget.dirtyCash;
    final hasAp = widget.actionPoints > 0;
    final canSabotage =
        hasAp && totalSpendable >= SabotageDialog.rivalSabotageCost;
    final hasNetworkForManip =
        widget.currentNetwork >= SabotageDialog.manipulationMinNetwork;
    final canManipulate = hasAp &&
        hasNetworkForManip &&
        !widget.manipulationUsedThisWeek &&
        totalSpendable >= SabotageDialog.manipulationCost &&
        _selectedAsset != null;

    return Dialog(
      backgroundColor: const Color(0xFF10121B),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: const Color(0xFFFF4D4F).withValues(alpha: 0.72),
          width: 1.4,
        ),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 440,
          maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DialogCoverBanner(
              imagePath: FeatureCoverAssets.sabotage,
              badgeText: 'KARANLIK OPERASYONLAR',
              rightBadgeText: 'AP: ${widget.actionPoints}',
              title: 'Aktif Sabotaj & Manipülasyon',
              subtitle:
                  'Önce İzli Para (${MoneyFormatter.formatTl(widget.dirtyCash)}) kullanılır',
              accentColor: const Color(0xFFFF4D4F),
              fallbackIcon: Icons.local_fire_department_rounded,
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. KUZGUN AİLESİ SABOTAJI
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF181523),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFC084FC).withValues(alpha: 0.6),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Kuzgun Ailesi Sabotajı',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              if (widget.suppressedWeeksRemaining > 0)
                                Text(
                                  'Bastırıldı (${widget.suppressedWeeksRemaining} hf)',
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF4ADE80),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Rakip ailenin lojistik depolarına gece baskını düzenler; Kuzgun Ailesi baskısını 3 hafta bastırır, Radar +%7 artar.',
                            style: TextStyle(
                              fontSize: 10.8,
                              color: Colors.white70,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 9),
                          SizedBox(
                            height: 34,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: canSabotage
                                    ? const Color(0xFFC084FC)
                                    : const Color(0xFF252C3A),
                                foregroundColor:
                                    canSabotage ? Colors.black : Colors.white38,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: canSabotage
                                  ? () => Navigator.of(context).pop(
                                        const SabotageActionResult(
                                          type: SabotageOpType.rivalSabotage,
                                        ),
                                      )
                                  : null,
                              icon:
                                  const Icon(Icons.flash_on_rounded, size: 15),
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Sabotaj Başlat • 1 AP + ${MoneyFormatter.formatTl(SabotageDialog.rivalSabotageCost)}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 2. PİYASA MANİPÜLASYONU
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF141B24),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF38BDF8).withValues(alpha: 0.6),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Piyasa Manipülasyonu',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                hasNetworkForManip
                                    ? 'Ağ Yeterli ✓'
                                    : 'Gerekli: %30 Ağ',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                  color: hasNetworkForManip
                                      ? const Color(0xFF4ADE80)
                                      : const Color(0xFFFF6B6B),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Seçtiğin emtia hakkında sahte kriz haberi yayar: fiyatı 1 haftalığına %25 düşürür (ucuza topla!), gelecek hafta geri toparlar. Radar +%8.',
                            style: TextStyle(
                              fontSize: 10.8,
                              color: Colors.white70,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight:
                                  MediaQuery.sizeOf(context).height * 0.24,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0B0E15),
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(
                                  color: const Color(0xFF232C3D),
                                ),
                              ),
                              child: SingleChildScrollView(
                                physics: const BouncingScrollPhysics(),
                                child: Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: widget.assets.map((asset) {
                                    final selected =
                                        asset.id == _selectedAssetId;
                                    return ChoiceChip(
                                      selected: selected,
                                      showCheckmark: false,
                                      label: Text(
                                        asset.name,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: selected
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                          color: selected
                                              ? Colors.black
                                              : Colors.white70,
                                        ),
                                      ),
                                      selectedColor: const Color(0xFF38BDF8),
                                      backgroundColor: const Color(0xFF10131C),
                                      side: BorderSide(
                                        color: selected
                                            ? const Color(0xFF38BDF8)
                                            : const Color(0xFF2B3447),
                                      ),
                                      visualDensity: VisualDensity.compact,
                                      onSelected: (_) => setState(
                                        () => _selectedAssetId = asset.id,
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // SABİT ALT AKSİYON ALANI (her zaman görünür)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: const BoxDecoration(
                color: Color(0xFF0D111A),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(17),
                ),
                border: Border(
                  top: BorderSide(color: Color(0xFF232B3C)),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 36,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canManipulate
                            ? const Color(0xFF38BDF8)
                            : const Color(0xFF252C3A),
                        foregroundColor:
                            canManipulate ? Colors.black : Colors.white38,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: canManipulate
                          ? () => Navigator.of(context).pop(
                                SabotageActionResult(
                                  type: SabotageOpType.marketManipulation,
                                  targetAsset: _selectedAsset,
                                ),
                              )
                          : null,
                      icon: const Icon(
                        Icons.trending_down_rounded,
                        size: 15,
                      ),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.manipulationUsedThisWeek
                              ? 'Bu Hafta Manipülasyon Yapıldı'
                              : 'Fiyatı %25 Düşür • 1 AP + ${MoneyFormatter.formatTl(SabotageDialog.manipulationCost)}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(color: Color(0xFF31394D)),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(null),
                    child: const Text('Kapat'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
