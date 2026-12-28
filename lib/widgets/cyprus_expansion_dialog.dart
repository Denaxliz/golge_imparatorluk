import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../data/cyprus_expansion_data.dart';
import 'tactile_card.dart';

/// Türkiye haritasındaki "Kıbrıs" pinine tıklandığında açılan
/// 4 şehir sekmeli (Girne, Lefkoşa, Gazimağusa, İskele) modüler genişletme modalı.
class CyprusExpansionDialog extends StatefulWidget {
  final Map<String, int> facilityLevels;
  final double currentNetwork;
  final double Function() getBalance;
  final Future<bool> Function(CyprusFacilityModel facility) onBuyOrUpgrade;

  const CyprusExpansionDialog({
    super.key,
    required this.facilityLevels,
    this.currentNetwork = 0.0,
    required this.getBalance,
    required this.onBuyOrUpgrade,
  });

  static Future<void> show(
    BuildContext context, {
    required Map<String, int> facilityLevels,
    required double currentNetwork,
    required double Function() getBalance,
    required Future<bool> Function(CyprusFacilityModel facility) onBuyOrUpgrade,
  }) {
    AppHaptics.light();
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => CyprusExpansionDialog(
        facilityLevels: facilityLevels,
        currentNetwork: currentNetwork,
        getBalance: getBalance,
        onBuyOrUpgrade: onBuyOrUpgrade,
      ),
    );
  }

  @override
  State<CyprusExpansionDialog> createState() => _CyprusExpansionDialogState();
}

class _CyprusExpansionDialogState extends State<CyprusExpansionDialog>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late Map<String, int> _levels;
  bool _isProcessingAction = false;

  @override
  void initState() {
    super.initState();
    _levels = Map<String, int>.from(widget.facilityLevels);
    _tabController =
        TabController(length: CyprusCity.values.length, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.88;
    final balance = widget.getBalance();
    final isLocked =
        widget.currentNetwork < CyprusExpansionCatalog.requiredNetwork;
    final netPct = (widget.currentNetwork * 100).round();
    final ownedCount = _levels.values.where((lvl) => lvl > 0).length;
    final totalIncome = CyprusExpansionCatalog.calculateTotalWeeklyIncome(_levels);
    final totalUpkeep = CyprusExpansionCatalog.calculateTotalWeeklyUpkeep(_levels);
    final netWeekly = totalIncome - totalUpkeep;
    final activeCity = CyprusCity.values[_tabController.index];

    return Dialog(
      backgroundColor: const Color(0xFF0E121B),
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFD4AF37), width: 1.4),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 480, maxHeight: maxH),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Üst Başlık
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 10, 10),
              decoration: const BoxDecoration(
                color: Color(0xFF131826),
                borderRadius: BorderRadius.vertical(top: Radius.circular(17)),
                border: Border(
                  bottom: BorderSide(color: Color(0xFF283044)),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2DD4BF).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFF2DD4BF).withValues(alpha: 0.6),
                      ),
                    ),
                    child: const Icon(
                      Icons.public_rounded,
                      size: 19,
                      color: Color(0xFF2DD4BF),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'KIBRIS GENİŞLETMESİ',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFD4AF37),
                          ),
                        ),
                        Text(
                          'Tesis: $ownedCount/8 • Net: ${netWeekly >= 0 ? "+" : "-"}${MoneyFormatter.formatTl(netWeekly.abs())}/hf',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 9.8,
                            color: netWeekly >= 0
                                ? const Color(0xFF4ADE80)
                                : const Color(0xFFFF6B6B),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    tooltip: 'Kapat',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            // 4 Şehir Sekmesi (Girne, Lefkoşa, Gazimağusa, İskele — TabBar ile otomatik kaydırma)
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFF10141F),
                border: Border(
                  bottom: BorderSide(color: Color(0xFF232B3B)),
                ),
              ),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicatorColor: activeCity.accentColor,
                indicatorWeight: 2.5,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white54,
                labelPadding: const EdgeInsets.symmetric(horizontal: 14),
                onTap: (_) => AppHaptics.selection(),
                tabs: CyprusCity.values.map((city) {
                  final isSelected = city == activeCity;
                  final accent = city.accentColor;
                  final cityOwned = CyprusExpansionCatalog.facilitiesForCity(city)
                      .where((f) => (_levels[f.id] ?? 0) > 0)
                      .length;
                  return Tab(
                    height: 44,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          city.icon,
                          size: 14,
                          color: isSelected ? accent : Colors.white54,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          city.label,
                          style: TextStyle(
                            fontSize: 11.4,
                            fontWeight:
                                isSelected ? FontWeight.w900 : FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5.5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: cityOwned == 2
                                ? const Color(0xFF4ADE80)
                                    .withValues(alpha: 0.22)
                                : const Color(0xFF0C1018),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '$cityOwned/2',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 9.2,
                              fontWeight: FontWeight.w900,
                              color: cityOwned == 2
                                  ? const Color(0xFF4ADE80)
                                  : (isSelected ? accent : Colors.white54),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),

            if (isLocked)
              Container(
                margin: const EdgeInsets.fromLTRB(13, 10, 13, 0),
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF2B1216),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFFFF4D4F).withValues(alpha: 0.78),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.lock_rounded,
                      size: 16,
                      color: Color(0xFFFF6B6B),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'AĞ %70 GEREKLİ • Kıbrıs operasyonları için Gölge Ağı\'nı yükselt (Mevcut: %$netPct).',
                        style: const TextStyle(
                          fontSize: 10.6,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFFFA8A8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Sağa-Sola Parmakla Kaydırılabilir Şehir Sayfaları (TabBarView)
            Expanded(
              child: TabBarView(
                controller: _tabController,
                physics: const BouncingScrollPhysics(),
                children: CyprusCity.values.map((city) {
                  final cityFacilities =
                      CyprusExpansionCatalog.facilitiesForCity(city);
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(13, 13, 13, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (int i = 0; i < cityFacilities.length; i++) ...[
                          _buildFacilityCard(
                            cityFacilities[i],
                            balance,
                            isLocked: isLocked,
                          ),
                          if (i < cityFacilities.length - 1)
                            const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFacilityCard(
    CyprusFacilityModel facility,
    double balance, {
    required bool isLocked,
  }) {
    final level = (_levels[facility.id] ?? 0).clamp(0, CyprusFacilityModel.maxLevel);
    final isOwned = level > 0;
    final isMax = level >= CyprusFacilityModel.maxLevel;
    final accent = facility.city.accentColor;
    final cost = isOwned
        ? facility.upgradeCostFromLevel(level)
        : facility.buyPrice;
    final canAfford = !isLocked && !isMax && balance >= cost;
    final displayIncome = isOwned
        ? facility.incomeAtLevel(level)
        : facility.baseWeeklyIncome;
    final displayUpkeep = isOwned
        ? facility.upkeepAtLevel(level)
        : facility.baseWeeklyUpkeep;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF131824),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isOwned
              ? accent.withValues(alpha: 0.78)
              : const Color(0xFF283044),
          width: isOwned ? 1.35 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Üst Noir Görsel Banner
          SizedBox(
            height: 128,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  facility.imagePath,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  errorBuilder: (_, _, _) => Container(
                    color: const Color(0xFF181F2E),
                    alignment: Alignment.center,
                    child: Icon(
                      facility.fallbackIcon,
                      size: 38,
                      color: accent.withValues(alpha: 0.7),
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x440A0E16),
                        Color(0x660A0E16),
                        Color(0xF0131824),
                      ],
                      stops: [0.0, 0.48, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 9,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xCC0A0F18),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: (facility.isHighRisk
                                ? const Color(0xFFFF6B6B)
                                : accent)
                            .withValues(alpha: 0.7),
                        width: 0.85,
                      ),
                    ),
                    child: Text(
                      facility.city.fullLabel.toUpperCase(),
                      style: TextStyle(
                        fontSize: 8.6,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                        color: facility.isHighRisk
                            ? const Color(0xFFFF8585)
                            : accent,
                      ),
                    ),
                  ),
                ),
                if (isOwned)
                  Positioned(
                    top: 8,
                    right: 9,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xDD11281B),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: const Color(0xFF4ADE80),
                          width: 0.9,
                        ),
                      ),
                      child: Text(
                        'SV.$level/${CyprusFacilityModel.maxLevel}',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 8.8,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF4ADE80),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: 11,
                  right: 11,
                  bottom: 8,
                  child: Text(
                    facility.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      shadows: [
                        Shadow(color: Colors.black, blurRadius: 8),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Alt Bilgi & Satın Alma / Yükseltme Butonu
          Padding(
            padding: const EdgeInsets.fromLTRB(11, 8, 11, 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  facility.description,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.35,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 7),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _pill(
                      'Gelir: +${MoneyFormatter.formatTl(displayIncome)}/hf',
                      const Color(0xFF4ADE80),
                    ),
                    _pill(
                      'Bakım: -${MoneyFormatter.formatTl(displayUpkeep)}/hf',
                      const Color(0xFFFF6B6B),
                    ),
                    _pill(facility.bonusBadge, accent),
                  ],
                ),
                const SizedBox(height: 9),
                SizedBox(
                  height: 36,
                  child: isMax
                      ? OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF4ADE80),
                            side: const BorderSide(color: Color(0xFF4ADE80)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                          onPressed: null,
                          icon: const Icon(Icons.verified_rounded, size: 15),
                          label: const Text(
                            'MAKSİMUM SEVİYE',
                            style: TextStyle(
                              fontSize: 10.8,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        )
                      : ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                canAfford ? accent : const Color(0xFF232A38),
                            foregroundColor:
                                canAfford ? Colors.black : Colors.white38,
                            disabledBackgroundColor: const Color(0xFF232A38),
                            disabledForegroundColor: Colors.white38,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                          onPressed: canAfford && !_isProcessingAction
                              ? () async {
                                  _isProcessingAction = true;
                                  AppHaptics.medium();
                                  try {
                                    final ok =
                                        await widget.onBuyOrUpgrade(facility);
                                    if (ok && mounted) {
                                      setState(() {
                                        _levels[facility.id] =
                                            ((_levels[facility.id] ?? 0) + 1)
                                                .clamp(
                                                  1,
                                                  CyprusFacilityModel.maxLevel,
                                                );
                                      });
                                    }
                                  } finally {
                                    _isProcessingAction = false;
                                    if (mounted) setState(() {});
                                  }
                                }
                              : null,
                          icon: Icon(
                            isLocked
                                ? Icons.lock_rounded
                                : (isOwned
                                    ? Icons.upgrade_rounded
                                    : Icons.shopping_bag_outlined),
                            size: 15,
                          ),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              isLocked
                                  ? 'AĞ %70 GEREKLİ'
                                  : (isOwned
                                      ? 'Sv.${level + 1} Yükselt • ${MoneyFormatter.formatTl(cost)}'
                                      : 'Satın Al • ${MoneyFormatter.formatTl(cost)}'),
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
        ],
      ),
    );
  }

  Widget _pill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.45), width: 0.8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9.2,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}
