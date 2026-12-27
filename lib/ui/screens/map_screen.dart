import 'package:material_ui/material_ui.dart';
import '../../core/utils/money_formatter.dart';
import '../../data/models/region_model.dart';
import '../../models/municipality_model.dart';
import '../../models/rival_move_model.dart';
import '../../services/economy_cycle_service.dart';
import '../../services/localization_service.dart';
import '../../services/synergy_service.dart';
import '../../widgets/floating_feedback_overlay.dart';
import '../../widgets/map_economy_sidebar.dart';
import '../../widgets/news_ticker.dart';
import '../../widgets/region_properties_sheet.dart';

class MapScreen extends StatefulWidget {
  final List<RegionModel> regions;
  final int week;
  final double radar;
  final double inflation;
  final double currentNetwork;
  final double upgradeCostMultiplier;
  final bool counterOpReady;
  final int truceWeeksRemaining;
  final RivalMoveModel? latestRivalMove;
  final EconomicCycleInfo? economicCycle;
  final String? latestTabloidHeadline;
  final double weeklyGrossIncome;
  final double weeklyExpense;
  final bool isAuctionOpen;
  final void Function(RegionModel region, PropertyModel property) onBuyProperty;
  final void Function(RegionModel region, PropertyModel property)
      onUpgradeProperty;
  final void Function(RegionModel region, PropertyModel property)
      onTogglePropertySilent;
  final VoidCallback? onOpenRivalOps;
  final VoidCallback? onOpenAuction;
  final VoidCallback? onOpenPolitics;
  final VoidCallback? onOpenTenders;
  final VoidCallback? onOpenSabotage;
  final VoidCallback? onOpenAdvisors;
  final VoidCallback? onOpenEconomyCharts;
  final VoidCallback? onOpenCyprus;
  final int cyprusOwnedCount;

  const MapScreen({
    super.key,
    required this.regions,
    required this.week,
    required this.radar,
    required this.inflation,
    required this.currentNetwork,
    this.upgradeCostMultiplier = 1.0,
    this.counterOpReady = true,
    this.truceWeeksRemaining = 0,
    this.latestRivalMove,
    this.economicCycle,
    this.latestTabloidHeadline,
    this.weeklyGrossIncome = 0.0,
    this.weeklyExpense = 0.0,
    this.isAuctionOpen = false,
    required this.onBuyProperty,
    required this.onUpgradeProperty,
    required this.onTogglePropertySilent,
    this.onOpenRivalOps,
    this.onOpenAuction,
    this.onOpenPolitics,
    this.onOpenTenders,
    this.onOpenSabotage,
    this.onOpenAdvisors,
    this.onOpenEconomyCharts,
    this.onOpenCyprus,
    this.cyprusOwnedCount = 0,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  final SynergyService _synergyService = const SynergyService();
  int _selectedRegionIndex = 0;
  bool _isCyprusSelected = false;

  ({String path, String label}) _insetMapForSelection(RegionModel region) {
    if (_isCyprusSelected) {
      return (path: 'assets/images/inset_lefkosa.jpg', label: 'LEFKOŞA');
    }
    switch (region.id) {
      case 'marmara':
        return (path: 'assets/images/istanbul_map.png', label: 'İSTANBUL');
      case 'ege':
        return (path: 'assets/images/inset_izmir.jpg', label: 'İZMİR');
      case 'ic_anadolu':
        return (path: 'assets/images/inset_ankara.jpg', label: 'ANKARA');
      case 'akdeniz':
        return (path: 'assets/images/inset_antalya.jpg', label: 'ANTALYA');
      case 'karadeniz':
        return (path: 'assets/images/inset_trabzon.jpg', label: 'TRABZON');
      case 'guneydogu':
        return (path: 'assets/images/inset_gaziantep.jpg', label: 'GAZİANTEP');
      case 'dogu_anadolu':
        return (path: 'assets/images/inset_erzurum.jpg', label: 'ERZURUM');
      default:
        return (path: 'assets/images/istanbul_map.png', label: 'İSTANBUL');
    }
  }

  /// Sıralı bölge kilit kontrolü (Marmara açık; sonraki bölgeler hem önceki
  /// bölgenin açık olmasını hem de kendi Ağ eşiğini gerektirir).
  bool _isRegionLocked(int index) {
    if (index <= 0) return false;
    for (int i = 1; i <= index && i < widget.regions.length; i++) {
      if (widget.currentNetwork < widget.regions[i].requiredNetwork) {
        return true;
      }
    }
    return false;
  }
  late AnimationController _pulseController;
  late AnimationController _unlockBurstController;
  late AnimationController _propertyFlashController;

  late Set<String> _unlockedRegionIds;
  final Set<String> _flashingRegionIds = {};
  late Map<String, int> _trackedPropertyLevels;
  String? _highlightedPropertyId;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _unlockBurstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _flashingRegionIds.clear());
        }
      });

    _propertyFlashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _highlightedPropertyId = null);
        }
      });

    _unlockedRegionIds = widget.regions
        .where((r) => widget.currentNetwork >= r.requiredNetwork)
        .map((r) => r.id)
        .toSet();

    _trackedPropertyLevels = {
      for (final r in widget.regions)
        for (final p in r.properties) p.id: p.isOwned ? p.level : 0,
    };
  }

  @override
  void didUpdateWidget(covariant MapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Yeni kilidi açılan bölgeleri tespit et ve parlama/ölçek animasyonu başlat
    final newlyUnlocked = <RegionModel>[];
    for (final region in widget.regions) {
      final isNowUnlocked = widget.currentNetwork >= region.requiredNetwork;
      if (isNowUnlocked && !_unlockedRegionIds.contains(region.id)) {
        _unlockedRegionIds.add(region.id);
        newlyUnlocked.add(region);
      } else if (!isNowUnlocked) {
        _unlockedRegionIds.remove(region.id);
      }
    }

    if (newlyUnlocked.isNotEmpty) {
      _flashingRegionIds
        ..clear()
        ..addAll(newlyUnlocked.map((r) => r.id));
      _unlockBurstController.forward(from: 0.0);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        for (final region in newlyUnlocked) {
          FloatingFeedbackOverlay.show(
            context,
            text: 'BÖLGE AÇILDI: ${region.name.toUpperCase()}!',
            color: const Color(0xFF4ADE80),
            icon: Icons.lock_open_rounded,
          );
        }
      });
    }

    // Yeni satın alınan veya seviyesi yükseltilen mülkü tespit et
    String? upgradedPropId;
    for (final region in widget.regions) {
      for (final prop in region.properties) {
        final currentLvl = prop.isOwned ? prop.level : 0;
        final prevLvl = _trackedPropertyLevels[prop.id] ?? 0;
        if (currentLvl > prevLvl) {
          upgradedPropId = prop.id;
        }
        _trackedPropertyLevels[prop.id] = currentLvl;
      }
    }

    if (upgradedPropId != null) {
      _highlightedPropertyId = upgradedPropId;
      _propertyFlashController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _unlockBurstController.dispose();
    _propertyFlashController.dispose();
    super.dispose();
  }

  /// 0 -> 1 -> 0 biçiminde yumuşak parlama/ölçek eğrisi üretir.
  double _burstIntensity(double t) {
    if (t <= 0.0 || t >= 1.0) return 0.0;
    if (t < 0.3) return Curves.easeOut.transform(t / 0.3);
    return 1.0 - Curves.easeInOut.transform((t - 0.3) / 0.7);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.regions.isEmpty) {
      return const Center(
        child: Text('Bölge verisi bulunamadı.', style: TextStyle(color: Colors.white54)),
      );
    }

    final safeIndex = _selectedRegionIndex.clamp(0, widget.regions.length - 1);
    final selectedRegion = widget.regions[safeIndex];
    final isLocked = widget.currentNetwork < selectedRegion.requiredNetwork;
    final ownedPropertiesCount = widget.regions
        .expand((r) => r.properties)
        .where((p) => p.isOwned)
        .length;
    final conqueredRegionsCount =
        widget.regions.where((r) => r.isConquered).length;

    return Material(
      color: Colors.transparent,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWideDesktop = constraints.maxWidth >= 780;
          final desktopMapHeight =
              (constraints.maxHeight * 0.30).clamp(136.0, 178.0);
          final useScrollFallback = constraints.maxHeight < 460;
          final activeSynergy =
              _synergyService.activeSynergyForRegion(selectedRegion);

          Widget buildDesktopPropertyArea() {
            final sidebarWidth =
                constraints.maxWidth >= 1120 ? 278.0 : 252.0;
            final gridWidth =
                (constraints.maxWidth - sidebarWidth - 12).clamp(320.0, 2000.0);
            final crossAxisCount = gridWidth >= 680 ? 3 : 2;

            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      mainAxisExtent: 254,
                    ),
                    itemCount: selectedRegion.properties.length,
                    itemBuilder: (context, index) {
                      final prop = selectedRegion.properties[index];
                      return _buildVisualPropertyCard(
                        selectedRegion,
                        prop,
                        isLocked,
                        fillGridCell: true,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: sidebarWidth,
                  child: MapEconomySidebar(
                    selectedRegion: selectedRegion,
                    isRegionLocked: isLocked,
                    activeSynergy: activeSynergy,
                    weeklyGrossIncome: widget.weeklyGrossIncome,
                    weeklyExpense: widget.weeklyExpense,
                    isAuctionOpen: widget.isAuctionOpen,
                    onOpenAuction: widget.onOpenAuction,
                    onOpenPolitics: widget.onOpenPolitics,
                    onOpenTenders: widget.onOpenTenders,
                    onOpenSabotage: widget.onOpenSabotage,
                    onOpenAdvisors: widget.onOpenAdvisors,
                    onOpenEconomyCharts: widget.onOpenEconomyCharts,
                  ),
                ),
              ],
            );
          }

          final topNewsRow = Row(
            children: [
              Expanded(
                child: NewsTicker(
                  week: widget.week,
                  radar: widget.radar,
                  inflation: widget.inflation,
                  shadowNetwork: widget.currentNetwork,
                  ownedPropertiesCount: ownedPropertiesCount,
                  conqueredRegionsCount: conqueredRegionsCount,
                  latestRivalMove: widget.latestRivalMove,
                  economicCycle: widget.economicCycle,
                  latestTabloidHeadline: widget.latestTabloidHeadline,
                ),
              ),
              if (widget.truceWeeksRemaining > 0) ...[
                const SizedBox(width: 6),
                Container(
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2DD4BF).withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF2DD4BF).withValues(alpha: 0.75),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.handshake_rounded,
                        size: 12,
                        color: Color(0xFF2DD4BF),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.truceWeeksRemaining}${LocalizationService.instance.isEnglish ? "wk" : "hf"}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF2DD4BF),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (widget.onOpenRivalOps != null) ...[
                const SizedBox(width: 6),
                SizedBox(
                  height: 28,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: widget.counterOpReady
                          ? const Color(0xFFE9D5FF)
                          : Colors.white54,
                      backgroundColor: const Color(0xFFC084FC).withValues(
                        alpha: widget.counterOpReady ? 0.18 : 0.06,
                      ),
                      side: BorderSide(
                        color: const Color(0xFFC084FC).withValues(
                          alpha: widget.counterOpReady ? 0.8 : 0.35,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: widget.onOpenRivalOps,
                    icon: const Icon(Icons.visibility_rounded, size: 12),
                    label: Text(
                      widget.counterOpReady
                          ? LocalizationService.instance.t('map_counter_op')
                          : 'Op ✓',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );

          // MOBİL DÜZEN: Geniş & ferah harita + altta kompakt bölge özeti ve
          // Mülkler / Belediye Modal Bottom Sheet butonları.
          if (!isWideDesktop) {
            final mobileContent = Column(
              mainAxisSize:
                  useScrollFallback ? MainAxisSize.min : MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                topNewsRow,
                const SizedBox(height: 8),
                if (useScrollFallback)
                  SizedBox(
                    height: 220,
                    child: _buildInteractiveTurkeyMap(
                      safeIndex,
                      selectedRegion,
                      height: 220,
                      openSheetOnRetap: true,
                    ),
                  )
                else
                  Expanded(
                    child: _buildInteractiveTurkeyMap(
                      safeIndex,
                      selectedRegion,
                      height: null,
                      openSheetOnRetap: true,
                    ),
                  ),
                const SizedBox(height: 8),
                _buildMobileRegionActionCard(selectedRegion, isLocked),
                const SizedBox(height: 2),
              ],
            );

            if (useScrollFallback) {
              return SingleChildScrollView(child: mobileContent);
            }
            return mobileContent;
          }

          // MASAÜSTÜ / GENİŞ EKRAN DÜZENİ: Harita + Bölge Başlığı + Mülk Izgarası & Yan Panel
          final propertySection = buildDesktopPropertyArea();
          final desktopContent = Column(
            mainAxisSize:
                useScrollFallback ? MainAxisSize.min : MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              topNewsRow,
              const SizedBox(height: 6),
              _buildInteractiveTurkeyMap(
                safeIndex,
                selectedRegion,
                height: desktopMapHeight,
              ),
              const SizedBox(height: 7),
              _buildSelectedRegionHeader(selectedRegion, isLocked),
              const SizedBox(height: 6),
              if (useScrollFallback)
                SizedBox(
                  height: 310,
                  child: propertySection,
                )
              else
                Expanded(child: propertySection),
              const SizedBox(height: 2),
            ],
          );

          if (useScrollFallback) {
            return SingleChildScrollView(child: desktopContent);
          }
          return desktopContent;
        },
      ),
    );
  }

  /// Mobil görünümde haritanın altında yer alan ferah, kompakt bölge kartı.
  /// Mülkler ve Belediye detaylarını aşağıdan açılan Modal Bottom Sheet ile sunar.
  Widget _buildMobileRegionActionCard(RegionModel region, bool isLocked) {
    if (_isCyprusSelected && widget.onOpenCyprus != null) {
      return _buildCyprusActionCard();
    }
    final loc = LocalizationService.instance;
    final pct = (region.controlProgress * 100).round();
    final ownedCount = region.properties.where((p) => p.isOwned).length;
    final totalCount = region.properties.length;
    final relColor = MunicipalityHelper.statusColor(region.municipalityRelation);
    final activeSynergy = _synergyService.activeSynergyForRegion(region);

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF141820),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: region.isConquered
              ? const Color(0xFF4ADE80).withValues(alpha: 0.6)
              : (isLocked
                  ? const Color(0xFF283042)
                  : const Color(0xFFD4AF37).withValues(alpha: 0.55)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      region.stageLabel,
                      style: TextStyle(
                        fontSize: 8.8,
                        letterSpacing: 1.0,
                        fontWeight: FontWeight.bold,
                        color:
                            isLocked ? Colors.white38 : const Color(0xFFD4AF37),
                      ),
                    ),
                    Text(
                      region.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (region.isConquered)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4ADE80),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    loc.t('map_under_control'),
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                    ),
                  ),
                )
              else if (isLocked)
                Text(
                  loc.tf('map_net_required', {
                    'pct': '${(region.requiredNetwork * 100).round()}',
                  }),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE74C3C),
                  ),
                )
              else
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.65),
                    ),
                  ),
                  child: Text(
                    loc.tf('map_control_pct', {'pct': '$pct'}),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFD4AF37),
                    ),
                  ),
                ),
            ],
          ),
          if (activeSynergy != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  size: 12,
                  color: Color(0xFFD4AF37),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    loc.tf('map_synergy_banner', {
                      'title': activeSynergy.synergy.title,
                      'pct': '${activeSynergy.synergy.bonusPercent}',
                    }),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9.8,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF3E5AB),
                    ),
                  ),
                ),
              ],
            ),
          ] else if (isLocked) ...[
            const SizedBox(height: 4),
            Text(
              '${region.name} operasyonları için Gölge Ağı %${(region.requiredNetwork * 100).round()} seviyesine ulaşmalı.',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 9.5, color: Colors.white54),
            ),
          ] else ...[
            const SizedBox(height: 4),
            Text(
              loc.t('map_pin_tap_hint'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 9.5, color: Colors.white54),
            ),
          ],
          const SizedBox(height: 9),
          if (isLocked)
            SizedBox(
              height: 38,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF232A38),
                  foregroundColor: Colors.white38,
                  disabledBackgroundColor: const Color(0xFF232A38),
                  disabledForegroundColor: Colors.white38,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: null,
                icon: const Icon(Icons.lock_rounded, size: 16),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    loc.tf('map_net_required', {
                      'pct': '${(region.requiredNetwork * 100).round()}',
                    }),
                    style: const TextStyle(
                      fontSize: 12,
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
                  flex: 6,
                  child: SizedBox(
                    height: 38,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD4AF37),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () =>
                          _openRegionPropertiesSheet(region, isLocked),
                      icon: const Icon(Icons.storefront_rounded, size: 16),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          loc.tf('map_btn_properties', {
                            'owned': '$ownedCount',
                            'total': '$totalCount',
                          }),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 5,
                  child: SizedBox(
                    height: 38,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: relColor,
                        backgroundColor: relColor.withValues(alpha: 0.12),
                        side: BorderSide(
                          color: relColor.withValues(alpha: 0.65),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () =>
                          _openRegionMunicipalitySheet(region, isLocked),
                      icon: const Icon(Icons.location_city_rounded, size: 15),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          loc.tf('map_btn_municipality', {
                            'pct': '${region.municipalityPercent}',
                          }),
                          style: const TextStyle(
                            fontSize: 11.2,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  /// Seçili bölgenin mülklerini İl (TabBar) + PageView (sağa-sola kaydırılabilir)
  /// ve İlçe/Hazne başlıklarıyla modüler Modal Bottom Sheet içinde gösterir.
  Future<void> _openRegionPropertiesSheet(
    RegionModel region,
    bool isLocked,
  ) async {
    if (isLocked) return;
    await RegionPropertiesSheet.show(
      context,
      region: region,
      currentNetwork: widget.currentNetwork,
      upgradeCostMultiplier: widget.upgradeCostMultiplier,
      onBuyProperty: widget.onBuyProperty,
      onUpgradeProperty: widget.onUpgradeProperty,
      onTogglePropertySilent: widget.onTogglePropertySilent,
    );
  }

  /// Seçili bölgenin Belediye, İmar & Denetim Kalkanı ve Sinerji özetini
  /// Modal Bottom Sheet içinde gösterir.
  Future<void> _openRegionMunicipalitySheet(
    RegionModel region,
    bool isLocked,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF10141D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: Color(0xFF2DD4BF), width: 1.1),
      ),
      builder: (sheetCtx) {
        final loc = LocalizationService.instance;
        final rel = region.municipalityRelation;
        final relPct = region.municipalityPercent;
        final relColor = MunicipalityHelper.statusColor(rel);
        final relLabel = MunicipalityHelper.statusLabel(rel);
        final has50 = MunicipalityHelper.hasZoningAdvantage(rel);
        final has75 = MunicipalityHelper.hasAuditShield(rel);
        final activeSynergy = _synergyService.activeSynergyForRegion(region);

        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Icon(
                      Icons.location_city_rounded,
                      size: 20,
                      color: relColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        loc.tf('map_sheet_municipality_title', {
                          'region': region.name,
                        }),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetCtx).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white60,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF151A25),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: relColor.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            loc.tf('map_muni_relation', {'pct': '$relPct'}),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: relColor,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: relColor.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              relLabel,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                color: relColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: rel.clamp(0.0, 1.0),
                          minHeight: 7,
                          backgroundColor: const Color(0xFF0C1018),
                          valueColor: AlwaysStoppedAnimation<Color>(relColor),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _sheetPerkRow(
                        active: has50,
                        text: loc.t('map_muni_perk_50'),
                      ),
                      const SizedBox(height: 5),
                      _sheetPerkRow(
                        active: has75,
                        text: loc.t('map_muni_perk_75'),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        loc.t('map_muni_how_to'),
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: Colors.white60,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                if (activeSynergy != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFFD4AF37).withValues(alpha: 0.6),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          size: 16,
                          color: Color(0xFFD4AF37),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            loc.tf('map_synergy_banner', {
                              'title': activeSynergy.synergy.title,
                              'pct': '${activeSynergy.synergy.bonusPercent}',
                            }),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFF3E5AB),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (widget.onOpenPolitics != null)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF38BDF8),
                          side: const BorderSide(color: Color(0xFF38BDF8)),
                        ),
                        onPressed: () {
                          Navigator.of(sheetCtx).pop();
                          widget.onOpenPolitics!();
                        },
                        icon: const Icon(Icons.account_balance_rounded, size: 15),
                        label: Text(loc.t('phone_app_politics')),
                      ),
                    if (widget.onOpenTenders != null)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF4ADE80),
                          side: const BorderSide(color: Color(0xFF4ADE80)),
                        ),
                        onPressed: () {
                          Navigator.of(sheetCtx).pop();
                          widget.onOpenTenders!();
                        },
                        icon: const Icon(
                          Icons.domain_verification_rounded,
                          size: 15,
                        ),
                        label: Text(loc.t('phone_app_tenders')),
                      ),
                    if (widget.onOpenEconomyCharts != null)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFD4AF37),
                          side: const BorderSide(color: Color(0xFFD4AF37)),
                        ),
                        onPressed: () {
                          Navigator.of(sheetCtx).pop();
                          widget.onOpenEconomyCharts!();
                        },
                        icon: const Icon(Icons.analytics_rounded, size: 15),
                        label: Text(loc.t('phone_app_analysis')),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sheetPerkRow({required bool active, required String text}) {
    return Row(
      children: [
        Icon(
          active ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          size: 14,
          color: active ? const Color(0xFF4ADE80) : Colors.white38,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 10.8,
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
              color: active ? Colors.white : Colors.white54,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInteractiveTurkeyMap(
    int selectedIndex,
    RegionModel selectedRegion, {
    double? height = 175,
    bool openSheetOnRetap = false,
  }) {
    final isMarmara = selectedRegion.id == 'marmara';

    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2B3242)),
        color: const Color(0xFF0A0D14),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                // Ana Türkiye Haritası Görseli
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/turkey_map.jpeg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Center(
                      child: Text(
                        'turkey_map.jpg yüklenemedi',
                        style: TextStyle(color: Colors.white38, fontSize: 11),
                      ),
                    ),
                  ),
                ),
                // Hafif karartma katmanı (pinlerin net okunması için)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A0D14).withValues(alpha: 0.35),
                    ),
                  ),
                ),
                // Sol üstte seçili bölgeye göre dinamik detay haritası (8 bölge + AnimatedSwitcher)
                Builder(
                  builder: (_) {
                    final inset = _insetMapForSelection(selectedRegion);
                    final isHighlighted = isMarmara || _isCyprusSelected || selectedIndex >= 0;
                    return Positioned(
                      left: 10,
                      top: 10,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: isHighlighted ? 110 : 88,
                        height: isHighlighted ? 68 : 54,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFFD4AF37).withValues(
                              alpha: isHighlighted ? 0.9 : 0.45,
                            ),
                            width: 1.5,
                          ),
                          boxShadow: const [
                            BoxShadow(color: Colors.black54, blurRadius: 8),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6.5),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 260),
                            switchInCurve: Curves.easeOut,
                            switchOutCurve: Curves.easeIn,
                            child: Stack(
                              key: ValueKey<String>(inset.path),
                              fit: StackFit.expand,
                              children: [
                                Image.asset(
                                  inset.path,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      const ColoredBox(color: Color(0xFF141820)),
                                ),
                                Positioned(
                                  left: 4,
                                  top: 3,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.72),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                    child: Text(
                                      inset.label,
                                      style: const TextStyle(
                                        fontSize: 7.5,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFFD4AF37),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                // 7 Bölge Tıklanabilir Pinler
                ...List.generate(widget.regions.length, (i) {
                  final region = widget.regions[i];
                  final isSelected = i == selectedIndex;
                  final locked = _isRegionLocked(i);
                  final pct = (region.controlProgress * 100).round();
                  final isCompactMap = constraints.maxWidth < 370;
                  final pinName = _pinLabelForRegion(
                    region,
                    isCompactMap: isCompactMap,
                  );
                  final estimatedPinWidth = pinName.length >= 9 ? 104.0 : 88.0;

                  final left = (constraints.maxWidth * region.mapX) -
                      (estimatedPinWidth * 0.48);
                  final top = (constraints.maxHeight * region.mapY) - 16;

                  Color pinColor = const Color(0xFFD4AF37);
                  if (locked) {
                    pinColor = Colors.white54;
                  } else if (region.isConquered) {
                    pinColor = const Color(0xFF4ADE80);
                  }

                  final isFlashingUnlock = _flashingRegionIds.contains(region.id);

                  return Positioned(
                    left: left.clamp(
                      6.0,
                      (constraints.maxWidth - estimatedPinWidth)
                          .clamp(6.0, constraints.maxWidth),
                    ),
                    top: top.clamp(10.0, constraints.maxHeight - 32),
                    child: GestureDetector(
                      onTap: () {
                        if (openSheetOnRetap && isSelected && !_isCyprusSelected) {
                          if (!locked) {
                            _openRegionPropertiesSheet(region, locked);
                          }
                        } else {
                          setState(() {
                            _isCyprusSelected = false;
                            _selectedRegionIndex = i;
                          });
                        }
                      },
                      child: AnimatedBuilder(
                        animation: Listenable.merge([
                          _pulseController,
                          _unlockBurstController,
                        ]),
                        builder: (context, _) {
                          final unlockBurst = isFlashingUnlock
                              ? _burstIntensity(_unlockBurstController.value)
                              : 0.0;
                          final scale = (isSelected
                                  ? 1.0 + (_pulseController.value * 0.06)
                                  : 1.0) +
                              (unlockBurst * 0.24);
                          final effectivePinColor = unlockBurst > 0.05
                              ? Color.lerp(
                                    pinColor,
                                    const Color(0xFF4ADE80),
                                    unlockBurst,
                                  ) ??
                                  pinColor
                              : pinColor;

                          return Transform.scale(
                            scale: scale,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                              decoration: BoxDecoration(
                                color: unlockBurst > 0.05
                                    ? const Color(0xFF4ADE80)
                                        .withValues(alpha: 0.38 * unlockBurst + 0.15)
                                    : (isSelected
                                        ? effectivePinColor.withValues(alpha: 0.28)
                                        : const Color(0xFF0A0D14).withValues(alpha: 0.88)),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: (isSelected || unlockBurst > 0.05)
                                      ? effectivePinColor
                                      : effectivePinColor.withValues(alpha: 0.55),
                                  width: (isSelected || unlockBurst > 0.05) ? 2.0 : 1.0,
                                ),
                                boxShadow: unlockBurst > 0.05
                                    ? [
                                        BoxShadow(
                                          color: const Color(0xFF4ADE80)
                                              .withValues(alpha: 0.85 * unlockBurst),
                                          blurRadius: 20 * unlockBurst,
                                          spreadRadius: 2.5 * unlockBurst,
                                        ),
                                      ]
                                    : (isSelected
                                        ? [
                                            BoxShadow(
                                              color: effectivePinColor.withValues(alpha: 0.45),
                                              blurRadius: 10,
                                            ),
                                          ]
                                        : null),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    locked
                                        ? Icons.lock_outline
                                        : (region.isConquered
                                            ? Icons.verified
                                            : (unlockBurst > 0.05
                                                ? Icons.lock_open_rounded
                                                : Icons.radio_button_checked)),
                                    size: 11,
                                    color: effectivePinColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    locked ? pinName : '$pinName %$pct',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: (isSelected || unlockBurst > 0.05)
                                          ? Colors.white
                                          : Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                }),
                // Kıbrıs Genişletme Paketi Tıklanabilir Pin/Rozet (Diğer 7 bölgeyle aynı kilit/format)
                if (widget.onOpenCyprus != null)
                  Builder(
                    builder: (_) {
                      final cyprusLocked = widget.currentNetwork < 0.70;
                      final cyprusPct =
                          ((widget.cyprusOwnedCount / 8.0) * 100).round();
                      final isCyprusConquered = widget.cyprusOwnedCount >= 8;
                      final pinAccent = cyprusLocked
                          ? Colors.white54
                          : (isCyprusConquered
                              ? const Color(0xFF4ADE80)
                              : const Color(0xFFD4AF37));
                      return Positioned(
                        left: (constraints.maxWidth * 0.44 - 44).clamp(
                          6.0,
                          (constraints.maxWidth - 96)
                              .clamp(6.0, constraints.maxWidth),
                        ),
                        top: (constraints.maxHeight * 0.88 - 14).clamp(
                          10.0,
                          (constraints.maxHeight - 30)
                              .clamp(10.0, constraints.maxHeight),
                        ),
                        child: GestureDetector(
                          onTap: () {
                            if (_isCyprusSelected) {
                              if (!cyprusLocked) {
                                widget.onOpenCyprus?.call();
                              }
                            } else {
                              setState(() => _isCyprusSelected = true);
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _isCyprusSelected
                                  ? pinAccent.withValues(alpha: 0.28)
                                  : const Color(0xFF141820)
                                      .withValues(alpha: 0.90),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _isCyprusSelected
                                    ? pinAccent
                                    : pinAccent.withValues(alpha: 0.55),
                                width: _isCyprusSelected ? 1.5 : 1.0,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black54,
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  cyprusLocked
                                      ? Icons.lock_rounded
                                      : Icons.location_on_rounded,
                                  size: 11,
                                  color: pinAccent,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  cyprusLocked
                                      ? 'Kıbrıs'
                                      : 'Kıbrıs %$cyprusPct',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: _isCyprusSelected
                                        ? Colors.white
                                        : Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCyprusActionCard() {
    final cyprusLocked = widget.currentNetwork < 0.70;
    final cyprusPct = ((widget.cyprusOwnedCount / 8.0) * 100).round();
    final isConquered = widget.cyprusOwnedCount >= 8;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF141820),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: isConquered
              ? const Color(0xFF4ADE80).withValues(alpha: 0.6)
              : (cyprusLocked
                  ? const Color(0xFF283042)
                  : const Color(0xFFD4AF37).withValues(alpha: 0.55)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '8. BÖLGE • KIBRIS',
                      style: TextStyle(
                        fontSize: 8.8,
                        letterSpacing: 1.0,
                        fontWeight: FontWeight.bold,
                        color: cyprusLocked
                            ? Colors.white38
                            : const Color(0xFFD4AF37),
                      ),
                    ),
                    const Text(
                      'Kıbrıs',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              if (cyprusLocked)
                const Text(
                  'AĞ %70 GEREKLİ',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE74C3C),
                  ),
                )
              else
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.65),
                    ),
                  ),
                  child: Text(
                    'KONTROL: %$cyprusPct',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFD4AF37),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            cyprusLocked
                ? 'Kıbrıs operasyonları için Gölge Ağı %70 seviyesine ulaşmalı.'
                : 'Girne, Lefkoşa, Gazimağusa ve İskele tesislerini yönet.',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 9.5, color: Colors.white54),
          ),
          const SizedBox(height: 9),
          SizedBox(
            height: 38,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: cyprusLocked
                    ? const Color(0xFF232A38)
                    : const Color(0xFFD4AF37),
                foregroundColor: cyprusLocked ? Colors.white38 : Colors.black,
                disabledBackgroundColor: const Color(0xFF232A38),
                disabledForegroundColor: Colors.white38,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: cyprusLocked ? null : widget.onOpenCyprus,
              icon: Icon(
                cyprusLocked
                    ? Icons.lock_rounded
                    : Icons.storefront_rounded,
                size: 16,
              ),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  cyprusLocked
                      ? 'AĞ %70 GEREKLİ'
                      : 'Mülkler (${widget.cyprusOwnedCount}/8)',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedRegionHeader(RegionModel region, bool isLocked) {
    if (_isCyprusSelected && widget.onOpenCyprus != null) {
      return _buildCyprusActionCard();
    }
    final loc = LocalizationService.instance;
    final pct = (region.controlProgress * 100).round();
    final isFlashingUnlock = _flashingRegionIds.contains(region.id);
    final activeSynergy = _synergyService.activeSynergyForRegion(region);

    return AnimatedBuilder(
      animation: _unlockBurstController,
      builder: (context, child) {
        final burst = isFlashingUnlock
            ? _burstIntensity(_unlockBurstController.value)
            : 0.0;
        return Transform.scale(
          scale: 1.0 + (burst * 0.025),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF141820),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: burst > 0.05
                    ? const Color(0xFF4ADE80)
                    : (activeSynergy != null
                        ? const Color(0xFFD4AF37).withValues(alpha: 0.8)
                        : (region.isConquered
                            ? const Color(0xFF4ADE80).withValues(alpha: 0.5)
                            : (isLocked
                                ? const Color(0xFF262C3A)
                                : const Color(0xFFD4AF37)
                                    .withValues(alpha: 0.5)))),
                width: burst > 0.05 ? 1.8 : 1.0,
              ),
              boxShadow: burst > 0.05
                  ? [
                      BoxShadow(
                        color: const Color(0xFF4ADE80)
                            .withValues(alpha: 0.55 * burst),
                        blurRadius: 16 * burst,
                        spreadRadius: 1.0 * burst,
                      ),
                    ]
                  : (activeSynergy != null
                      ? [
                          BoxShadow(
                            color: const Color(0xFFD4AF37)
                                .withValues(alpha: 0.16),
                            blurRadius: 10,
                          ),
                        ]
                      : null),
            ),
            child: child,
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      region.stageLabel,
                      style: TextStyle(
                        fontSize: 9,
                        letterSpacing: 1.0,
                        fontWeight: FontWeight.bold,
                        color:
                            isLocked ? Colors.white38 : const Color(0xFFD4AF37),
                      ),
                    ),
                    Text(
                      region.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (region.isConquered)
                Chip(
                  label: Text(
                    loc.t('map_under_control'),
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  backgroundColor: const Color(0xFF4ADE80),
                  visualDensity: VisualDensity.compact,
                )
              else if (isLocked)
                Text(
                  loc.tf('map_net_required', {
                    'pct': '${(region.requiredNetwork * 100).round()}',
                  }),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE74C3C),
                  ),
                )
              else
                Text(
                  loc.tf('map_control_pct', {'pct': '$pct'}),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD4AF37),
                  ),
                ),
            ],
          ),
          if (activeSynergy != null) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFD4AF37).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.65),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    size: 13,
                    color: Color(0xFFD4AF37),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      loc.tf('map_synergy_banner', {
                        'title': activeSynergy.synergy.title,
                        'pct': '${activeSynergy.synergy.bonusPercent}',
                      }),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF3E5AB),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          // Belediye & Yerel Yönetim İlişkisi (%0 - %100)
          const SizedBox(height: 6),
          Builder(
            builder: (_) {
              final rel = region.municipalityRelation;
              final relPct = region.municipalityPercent;
              final relColor = MunicipalityHelper.statusColor(rel);
              final relLabel = MunicipalityHelper.statusLabel(rel);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.location_city_rounded,
                        size: 12,
                        color: relColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        loc.tf('map_muni_relation', {'pct': '$relPct'}),
                        style: TextStyle(
                          fontSize: 9.6,
                          fontWeight: FontWeight.w800,
                          color: relColor,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: relColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: relColor.withValues(alpha: 0.55),
                            width: 0.7,
                          ),
                        ),
                        child: Text(
                          relLabel,
                          style: TextStyle(
                            fontSize: 8.2,
                            fontWeight: FontWeight.w900,
                            color: relColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: rel.clamp(0.0, 1.0),
                      minHeight: 4,
                      backgroundColor: const Color(0xFF0C1018),
                      valueColor: AlwaysStoppedAnimation<Color>(relColor),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  String _pinLabelForRegion(
    RegionModel region, {
    required bool isCompactMap,
  }) {
    if (region.id == 'ic_anadolu') {
      return isCompactMap ? 'İç An.' : 'İç Anadolu';
    }
    return region.name.split(' ').first;
  }

  Widget _buildVisualPropertyCard(
    RegionModel region,
    PropertyModel prop,
    bool isLocked, {
    bool fillGridCell = false,
    double cardWidth = 248,
    VoidCallback? onAfterAction,
  }) {
    final loc = LocalizationService.instance;
    final weeklyIncome = prop.weeklyIncome;
    final weeklyNet = prop.isSilent
        ? -prop.weeklyUpkeep
        : (weeklyIncome - prop.weeklyUpkeep);
    final efficiencyRatio = isLocked
        ? 0.0
        : (prop.isOwned
            ? (prop.isSilent
                ? 0.0
                : (PropertyModel.incomeMultiplierForLevel(prop.level) /
                        PropertyModel.incomeMultiplierForLevel(
                          PropertyModel.maxLevel,
                        ))
                    .clamp(0.0, 1.0))
            : 0.42);
    final accent = _accentForIcon(prop.iconKey);
    final isSilentMode = prop.isOwned && prop.isSilent;
    final silentBorderColor = const Color(0xFF64748B);
    final levelBadgeColor = prop.level >= 3
        ? const Color(0xFF4ADE80)
        : (prop.level == 2
            ? const Color(0xFF38BDF8)
            : const Color(0xFFD4AF37));
    final isHighlighted = _highlightedPropertyId == prop.id;

    return AnimatedBuilder(
      animation: _propertyFlashController,
      builder: (context, child) {
        final glow = isHighlighted
            ? _burstIntensity(_propertyFlashController.value)
            : 0.0;
        return Transform.scale(
          scale: 1.0 + (glow * 0.04),
          child: Container(
            width: fillGridCell ? null : cardWidth,
            margin: fillGridCell
                ? EdgeInsets.zero
                : const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: isSilentMode
                  ? const Color(0xFF131822)
                  : const Color(0xFF161B25),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: glow > 0.05
                    ? levelBadgeColor
                    : (isSilentMode
                        ? silentBorderColor
                        : (prop.isOwned
                            ? levelBadgeColor.withValues(alpha: 0.75)
                            : (isLocked
                                ? const Color(0xFF232937)
                                : accent.withValues(alpha: 0.45)))),
                width: glow > 0.05 ? 2.0 : (isSilentMode ? 1.4 : 1.0),
              ),
              boxShadow: glow > 0.05
                  ? [
                      BoxShadow(
                        color: levelBadgeColor.withValues(alpha: 0.65 * glow),
                        blurRadius: 20 * glow,
                        spreadRadius: 1.5 * glow,
                      ),
                    ]
                  : null,
            ),
            child: child,
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Üst Gerçek Görsel Alanı
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (prop.imagePath.isNotEmpty)
                    Image.asset(
                      prop.imagePath,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _buildFallbackArtwork(prop, accent, isLocked),
                    )
                  else
                    _buildFallbackArtwork(prop, accent, isLocked),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            isSilentMode
                                ? const Color(0xFF0F172A).withValues(alpha: 0.45)
                                : Colors.transparent,
                            const Color(0xFF10141D)
                                .withValues(alpha: isSilentMode ? 0.88 : 0.8),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (prop.isOwned)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: AnimatedBuilder(
                        animation: _propertyFlashController,
                        builder: (context, badgeChild) {
                          final glow = isHighlighted
                              ? _burstIntensity(_propertyFlashController.value)
                              : 0.0;
                          return Transform.scale(
                            scale: 1.0 + (glow * 0.22),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.82),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: levelBadgeColor,
                                  width: glow > 0.05 ? 1.8 : 1.2,
                                ),
                                boxShadow: glow > 0.05
                                    ? [
                                        BoxShadow(
                                          color: levelBadgeColor
                                              .withValues(alpha: 0.8 * glow),
                                          blurRadius: 12 * glow,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: badgeChild,
                            ),
                          );
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              prop.isMaxLevel
                                  ? Icons.workspace_premium
                                  : Icons.trending_up_rounded,
                              size: 11,
                              color: levelBadgeColor,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              loc.tf('map_prop_lv_badge', {
                                'lv': '${prop.level}',
                              }),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: levelBadgeColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (prop.isOwned)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: isSilentMode
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F172A)
                                    .withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFF7DD3FC),
                                  width: 1.1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.visibility_off_rounded,
                                    size: 10,
                                    color: Color(0xFF7DD3FC),
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    loc.t('map_prop_front_badge'),
                                    style: const TextStyle(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF7DD3FC),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Chip(
                              label: Text(
                                loc.t('map_prop_owned_badge'),
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              backgroundColor: const Color(0xFF4ADE80),
                              visualDensity: VisualDensity.compact,
                            ),
                    ),
                ],
              ),
            ),
          ),
          // Alt bilgi ve satın alma / yükseltme / paravan alanı
          Padding(
            padding: const EdgeInsets.fromLTRB(9, 6, 9, 7),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prop.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: isLocked
                        ? Colors.white38
                        : (isSilentMode ? Colors.white70 : Colors.white),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  prop.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.8,
                    color: isLocked ? Colors.white24 : Colors.white60,
                  ),
                ),
                const SizedBox(height: 4),
                // Verimlilik / Ciro Çubuğu & Haftalık Net Özeti
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        isSilentMode
                            ? loc.t('map_prop_efficiency_front')
                            : loc.tf('map_prop_efficiency', {
                                'pct': '${(efficiencyRatio * 100).round()}',
                              }),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 8.8,
                          fontWeight: FontWeight.w700,
                          color: isLocked
                              ? Colors.white24
                              : (isSilentMode
                                  ? const Color(0xFF7DD3FC)
                                  : Colors.white60),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        isSilentMode
                            ? loc.t('map_prop_radar_drop')
                            : loc.tf('map_prop_net_line', {
                                'amount':
                                    '${weeklyNet >= 0 ? '+' : ''}${MoneyFormatter.format(weeklyNet)}',
                              }),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 9.0,
                          fontWeight: FontWeight.w800,
                          color: isLocked
                              ? Colors.white24
                              : (isSilentMode
                                  ? const Color(0xFF7DD3FC)
                                  : (weeklyNet >= 0
                                      ? const Color(0xFF4ADE80)
                                      : const Color(0xFFFF6B6B))),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: efficiencyRatio,
                    minHeight: 4,
                    backgroundColor: const Color(0xFF0E131D),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isSilentMode
                          ? const Color(0xFF64748B)
                          : (prop.isOwned ? levelBadgeColor : accent),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        isSilentMode
                            ? loc.t('map_prop_rev_zero')
                            : loc.tf('map_prop_rev_line', {
                                'amount': MoneyFormatter.format(weeklyIncome),
                              }),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.4,
                          fontWeight: FontWeight.w600,
                          color: isLocked
                              ? Colors.white24
                              : (isSilentMode
                                  ? Colors.white54
                                  : const Color(0xFF4ADE80)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        isSilentMode
                            ? loc.tf('map_prop_upkeep_line', {
                                'amount': MoneyFormatter.format(prop.weeklyUpkeep),
                              })
                            : (prop.canUpgrade
                                ? loc.tf('map_prop_lv_net_gain', {
                                    'lv': '${prop.level + 1}',
                                    'pct':
                                        '${(prop.upgradeNetworkGain * 100).round()}',
                                  })
                                : loc.tf('map_prop_net_gain', {
                                    'pct':
                                        '${(prop.totalNetworkContribution * 100).round()}',
                                  })),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.4,
                          color: isLocked
                              ? Colors.white24
                              : (isSilentMode
                                  ? const Color(0xFF94A3B8)
                                  : const Color(0xFFD4AF37)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                SizedBox(
                  width: double.infinity,
                  height: 30,
                  child: _buildPropertyActionButton(
                    region: region,
                    prop: prop,
                    isLocked: isLocked,
                    onAfterAction: onAfterAction,
                  ),
                ),
                if (prop.isOwned) ...[
                  const SizedBox(height: 4),
                  SizedBox(
                    width: double.infinity,
                    height: 25,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isSilentMode
                            ? const Color(0xFF4ADE80)
                            : const Color(0xFF94A3B8),
                        side: BorderSide(
                          color: isSilentMode
                              ? const Color(0xFF4ADE80).withValues(alpha: 0.65)
                              : const Color(0xFF475569),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 0,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      onPressed: () {
                        widget.onTogglePropertySilent(region, prop);
                        onAfterAction?.call();
                      },
                      icon: Icon(
                        isSilentMode
                            ? Icons.play_arrow_rounded
                            : Icons.visibility_off_outlined,
                        size: 12,
                      ),
                      label: Text(
                        isSilentMode
                            ? loc.t('map_prop_activate')
                            : loc.t('map_prop_silence'),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyActionButton({
    required RegionModel region,
    required PropertyModel prop,
    required bool isLocked,
    VoidCallback? onAfterAction,
  }) {
    final loc = LocalizationService.instance;
    if (prop.isOwned && prop.canUpgrade) {
      final effectiveCost = prop.upgradeCost * widget.upgradeCostMultiplier;
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1E3A5F),
          foregroundColor: const Color(0xFF38BDF8),
          side: const BorderSide(color: Color(0xFF38BDF8), width: 1.0),
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: () {
          widget.onUpgradeProperty(region, prop);
          onAfterAction?.call();
        },
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            loc.tf('map_prop_upgrade_btn', {
              'lv': '${prop.level + 1}',
              'cost': MoneyFormatter.format(effectiveCost),
            }),
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    if (prop.isOwned && prop.isMaxLevel) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1E3A2F),
          foregroundColor: const Color(0xFF4ADE80),
          disabledBackgroundColor: const Color(0xFF1E3A2F),
          disabledForegroundColor: const Color(0xFF4ADE80),
          padding: const EdgeInsets.symmetric(vertical: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: null,
        child: Text(
          loc.t('map_prop_max_lv'),
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
        ),
      );
    }

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: isLocked ? Colors.grey.shade800 : const Color(0xFFD4AF37),
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      onPressed: isLocked
          ? null
          : () {
              widget.onBuyProperty(region, prop);
              onAfterAction?.call();
            },
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          isLocked ? loc.t('sidebar_locked') : MoneyFormatter.format(prop.price),
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildFallbackArtwork(PropertyModel prop, Color accent, bool isLocked) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            isLocked ? const Color(0xFF1A1D24) : accent.withValues(alpha: 0.25),
            const Color(0xFF121620),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          _iconForKey(prop.iconKey),
          size: 42,
          color: isLocked ? Colors.white24 : accent.withValues(alpha: 0.9),
        ),
      ),
    );
  }

  IconData _iconForKey(String key) {
    switch (key) {
      case 'bakery':
        return Icons.bakery_dining_outlined;
      case 'car':
        return Icons.directions_car_filled_outlined;
      case 'warehouse':
        return Icons.warehouse_outlined;
      case 'tv':
        return Icons.live_tv_outlined;
      case 'hotel':
        return Icons.hotel_outlined;
      case 'factory':
        return Icons.factory_outlined;
      case 'logistics':
        return Icons.local_shipping_outlined;
      case 'port':
        return Icons.directions_boat_filled_outlined;
      case 'agriculture':
        return Icons.agriculture_outlined;
      case 'power':
        return Icons.bolt_outlined;
      case 'ship':
        return Icons.sailing_outlined;
      case 'trade':
        return Icons.swap_horiz_outlined;
      case 'export':
        return Icons.inventory_2_outlined;
      case 'holding':
        return Icons.apartment_outlined;
      case 'bank':
        return Icons.account_balance_outlined;
      default:
        return Icons.business_outlined;
    }
  }

  Color _accentForIcon(String key) {
    switch (key) {
      case 'bakery':
        return const Color(0xFFF39C12);
      case 'car':
        return const Color(0xFFE74C3C);
      case 'port':
      case 'ship':
        return const Color(0xFF3498DB);
      case 'power':
        return const Color(0xFFF1C40F);
      case 'factory':
      case 'logistics':
        return const Color(0xFF9B59B6);
      case 'bank':
      case 'holding':
        return const Color(0xFFD4AF37);
      default:
        return const Color(0xFF4ADE80);
    }
  }
}