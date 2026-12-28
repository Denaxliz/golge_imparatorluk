import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../core/utils/money_formatter.dart';
import '../data/models/region_model.dart';
import 'tactile_card.dart';

/// Türkiye'nin 7 bölgesindeki mülkleri **İl (`TabBar`) + `PageView` (sağa-sola
/// parmakla kaydırılabilir) + İlçe/Hazne başlıkları** şeklinde gösteren modüler
/// koyu noir Bottom Sheet.
class RegionPropertiesSheet extends StatefulWidget {
  final RegionModel region;
  final double currentNetwork;
  final double upgradeCostMultiplier;
  final FutureOr<void> Function(RegionModel region, PropertyModel property)
      onBuyProperty;
  final FutureOr<void> Function(RegionModel region, PropertyModel property)
      onUpgradeProperty;
  final FutureOr<void> Function(RegionModel region, PropertyModel property)
      onTogglePropertySilent;

  const RegionPropertiesSheet({
    super.key,
    required this.region,
    required this.currentNetwork,
    required this.upgradeCostMultiplier,
    required this.onBuyProperty,
    required this.onUpgradeProperty,
    required this.onTogglePropertySilent,
  });

  static Future<void> show(
    BuildContext context, {
    required RegionModel region,
    required double currentNetwork,
    required double upgradeCostMultiplier,
    required FutureOr<void> Function(
      RegionModel region,
      PropertyModel property,
    ) onBuyProperty,
    required FutureOr<void> Function(
      RegionModel region,
      PropertyModel property,
    ) onUpgradeProperty,
    required FutureOr<void> Function(
      RegionModel region,
      PropertyModel property,
    ) onTogglePropertySilent,
  }) {
    AppHaptics.light();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RegionPropertiesSheet(
        region: region,
        currentNetwork: currentNetwork,
        upgradeCostMultiplier: upgradeCostMultiplier,
        onBuyProperty: onBuyProperty,
        onUpgradeProperty: onUpgradeProperty,
        onTogglePropertySilent: onTogglePropertySilent,
      ),
    );
  }

  @override
  State<RegionPropertiesSheet> createState() => _RegionPropertiesSheetState();
}

class _RegionPropertiesSheetState extends State<RegionPropertiesSheet>
    with SingleTickerProviderStateMixin {
  late final List<String> _cities;
  late final TabController _tabController;
  late final PageController _pageController;
  bool _isProcessingAction = false;

  Future<void> _handleBuy(PropertyModel prop) async {
    if (_isProcessingAction || prop.isOwned) return;
    _isProcessingAction = true;
    AppHaptics.medium();
    try {
      await widget.onBuyProperty(widget.region, prop);
    } finally {
      _isProcessingAction = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _handleUpgrade(PropertyModel prop) async {
    if (_isProcessingAction || !prop.isOwned || !prop.canUpgrade) return;
    _isProcessingAction = true;
    AppHaptics.medium();
    try {
      await widget.onUpgradeProperty(widget.region, prop);
    } finally {
      _isProcessingAction = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _handleToggleSilent(PropertyModel prop) async {
    if (_isProcessingAction || !prop.isOwned) return;
    _isProcessingAction = true;
    AppHaptics.light();
    try {
      await widget.onTogglePropertySilent(widget.region, prop);
    } finally {
      _isProcessingAction = false;
      if (mounted) setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    final seen = <String>{};
    _cities = <String>[];
    for (final p in widget.region.properties) {
      final city = p.city.trim().isEmpty ? 'Merkez' : p.city.trim();
      if (seen.add(city)) _cities.add(city);
    }
    if (_cities.isEmpty) _cities.add('Merkez');

    _tabController = TabController(length: _cities.length, vsync: this);
    _pageController = PageController();
    _tabController.addListener(() {
      if (_tabController.indexIsChanging && _pageController.hasClients) {
        _pageController.animateToPage(
          _tabController.index,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  List<PropertyModel> _propertiesForCity(String city) {
    return widget.region.properties.where((p) {
      final pCity = p.city.trim().isEmpty ? 'Merkez' : p.city.trim();
      return pCity == city;
    }).toList();
  }

  Map<String, List<PropertyModel>> _groupByDistrict(List<PropertyModel> props) {
    final map = <String, List<PropertyModel>>{};
    for (final p in props) {
      final d = p.district.trim().isEmpty ? 'Merkez' : p.district.trim();
      map.putIfAbsent(d, () => <PropertyModel>[]).add(p);
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.86;
    final region = widget.region;
    final isLocked = widget.currentNetwork < region.requiredNetwork;
    final controlPct = (region.controlProgress * 100).round();

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: maxH, maxWidth: 540),
        decoration: BoxDecoration(
          color: const Color(0xFF0E121B),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border(
            top: BorderSide(
              color: const Color(0xFFD4AF37).withValues(alpha: 0.8),
              width: 1.4,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tutamaç
            Center(
              child: Container(
                width: 42,
                height: 4,
                margin: const EdgeInsets.only(top: 10, bottom: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),

            // Üst Başlık
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 10, 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFFD4AF37).withValues(alpha: 0.6),
                      ),
                    ),
                    child: const Icon(
                      Icons.map_rounded,
                      size: 18,
                      color: Color(0xFFD4AF37),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${region.name.toUpperCase()} MÜLKLERİ',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            letterSpacing: 1.0,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFD4AF37),
                          ),
                        ),
                        Text(
                          isLocked
                              ? 'Kilitli • Gereken Gölge Ağı: %${(region.requiredNetwork * 100).round()}'
                              : 'Bölge Kontrolü: %$controlPct • İller arası kaydırabilirsin',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.2,
                            fontWeight: FontWeight.bold,
                            color: isLocked
                                ? const Color(0xFFFF6B6B)
                                : Colors.white60,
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

            // Yatay Kaydırılabilir İl Sekmeleri (TabBar)
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFF121723),
                border: Border(
                  top: BorderSide(color: Color(0xFF232B3C)),
                  bottom: BorderSide(color: Color(0xFF232B3C)),
                ),
              ),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicatorColor: const Color(0xFFD4AF37),
                indicatorWeight: 2.5,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white54,
                labelPadding: const EdgeInsets.symmetric(horizontal: 14),
                tabs: _cities.map((city) {
                  final props = _propertiesForCity(city);
                  final owned = props.where((p) => p.isOwned).length;
                  return Tab(
                    height: 44,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          city,
                          style: const TextStyle(
                            fontSize: 11.6,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5.5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: owned == props.length && props.isNotEmpty
                                ? const Color(0xFF4ADE80)
                                    .withValues(alpha: 0.22)
                                : const Color(0xFF0C1018),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '$owned/${props.length}',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 9.2,
                              fontWeight: FontWeight.w900,
                              color: owned == props.length && props.isNotEmpty
                                  ? const Color(0xFF4ADE80)
                                  : const Color(0xFFD4AF37),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),

            // Sağa-Sola Kaydırılabilir İl Sayfaları (PageView)
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _cities.length,
                onPageChanged: (index) {
                  if (_tabController.index != index) {
                    _tabController.animateTo(index);
                  }
                },
                itemBuilder: (context, index) {
                  final city = _cities[index];
                  final cityProps = _propertiesForCity(city);
                  final grouped = _groupByDistrict(cityProps);

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(13, 12, 13, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final entry in grouped.entries) ...[
                          // İlçe / Hazne Başlığı
                          Padding(
                            padding: const EdgeInsets.only(bottom: 7, top: 2),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.location_on_rounded,
                                  size: 13.5,
                                  color: Color(0xFF2DD4BF),
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    entry.key.toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 10.2,
                                      letterSpacing: 0.9,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF5EEAD4),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          for (final prop in entry.value) ...[
                            _buildPropertyCard(prop, isLocked),
                            const SizedBox(height: 10),
                          ],
                          const SizedBox(height: 4),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyCard(PropertyModel prop, bool isRegionLocked) {
    final accent = prop.isOwned
        ? (prop.isSilent ? const Color(0xFF38BDF8) : const Color(0xFF4ADE80))
        : const Color(0xFFD4AF37);
    final upgradeCost = prop.upgradeCost * widget.upgradeCostMultiplier;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF131824),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: prop.isOwned
              ? accent.withValues(alpha: 0.72)
              : const Color(0xFF283044),
          width: prop.isOwned ? 1.3 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Üst Görsel Banner
          SizedBox(
            height: 118,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (prop.imagePath.isNotEmpty)
                  Image.asset(
                    prop.imagePath,
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    errorBuilder: (_, _, _) => Container(
                      color: const Color(0xFF181F2E),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.business_rounded,
                        size: 36,
                        color: accent.withValues(alpha: 0.7),
                      ),
                    ),
                  )
                else
                  Container(
                    color: const Color(0xFF181F2E),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.business_rounded,
                      size: 36,
                      color: accent.withValues(alpha: 0.7),
                    ),
                  ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x330A0E16),
                        Color(0x660A0E16),
                        Color(0xEE131824),
                      ],
                      stops: [0.0, 0.5, 1.0],
                    ),
                  ),
                ),
                if (prop.isOwned)
                  Positioned(
                    top: 8,
                    right: 9,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xDD10241A),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: accent, width: 0.9),
                      ),
                      child: Text(
                        prop.isSilent
                            ? 'PARAVAN • SV.${prop.level}'
                            : 'SV.${prop.level}/${PropertyModel.maxLevel}',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 8.6,
                          fontWeight: FontWeight.w900,
                          color: accent,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: 11,
                  right: 11,
                  bottom: 8,
                  child: Text(
                    prop.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.6,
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

          // Alt Bilgi & Aksiyonlar
          Padding(
            padding: const EdgeInsets.fromLTRB(11, 8, 11, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  prop.subtitle,
                  style: const TextStyle(
                    fontSize: 10.6,
                    color: Colors.white70,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 7),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _pill(
                      'Gelir: +${MoneyFormatter.formatTl(prop.weeklyIncome)}/hf',
                      const Color(0xFF4ADE80),
                    ),
                    _pill(
                      'Bakım: -${MoneyFormatter.formatTl(prop.weeklyUpkeep)}/hf',
                      const Color(0xFFFF6B6B),
                    ),
                    _pill(
                      'Ağ: +%${(prop.networkGain * 100).round()}',
                      const Color(0xFF38BDF8),
                    ),
                    _pill(
                      'Radar: ${prop.radarImpact >= 0 ? "+" : ""}%${(prop.radarImpact * 100).round()}',
                      prop.radarImpact >= 0
                          ? const Color(0xFFFF8A8A)
                          : const Color(0xFF2DD4BF),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                if (!prop.isOwned)
                  SizedBox(
                    height: 36,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isRegionLocked
                            ? const Color(0xFF232A38)
                            : const Color(0xFFD4AF37),
                        foregroundColor:
                            isRegionLocked ? Colors.white38 : Colors.black,
                        disabledBackgroundColor: const Color(0xFF232A38),
                        disabledForegroundColor: Colors.white38,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      onPressed: isRegionLocked || prop.isOwned
                          ? null
                          : () => _handleBuy(prop),
                      icon: Icon(
                        isRegionLocked
                            ? Icons.lock_rounded
                            : Icons.domain_add_rounded,
                        size: 15,
                      ),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          isRegionLocked
                              ? 'Bölge Kilitli'
                              : 'Satın Al • ${MoneyFormatter.formatTl(prop.price)}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 35,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: prop.canUpgrade
                                  ? const Color(0xFF38BDF8)
                                  : const Color(0xFF1F2736),
                              foregroundColor: prop.canUpgrade
                                  ? Colors.black
                                  : Colors.white54,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: prop.canUpgrade
                                ? () => _handleUpgrade(prop)
                                : null,
                            icon: Icon(
                              prop.canUpgrade
                                  ? Icons.upgrade_rounded
                                  : Icons.verified_rounded,
                              size: 14,
                            ),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                prop.canUpgrade
                                    ? 'Sv.${prop.level + 1} • ${MoneyFormatter.formatTl(upgradeCost)}'
                                    : 'MAKS SV.',
                                style: const TextStyle(
                                  fontSize: 10.4,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 7),
                      SizedBox(
                        height: 35,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: prop.isSilent
                                ? const Color(0xFF38BDF8)
                                : Colors.white70,
                            side: BorderSide(
                              color: prop.isSilent
                                  ? const Color(0xFF38BDF8)
                                  : const Color(0xFF333D52),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 9),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () => _handleToggleSilent(prop),
                          icon: Icon(
                            prop.isSilent
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                            size: 13.5,
                          ),
                          label: Text(
                            prop.isSilent ? 'Aktif Et' : 'Paravan',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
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
          fontSize: 9.0,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}
