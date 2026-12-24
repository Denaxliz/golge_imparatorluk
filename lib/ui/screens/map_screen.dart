import 'package:material_ui/material_ui.dart';
import '../../core/utils/money_formatter.dart';
import '../../data/models/region_model.dart';
import '../../models/rival_move_model.dart';
import '../../services/economy_cycle_service.dart';
import '../../services/synergy_service.dart';
import '../../widgets/floating_feedback_overlay.dart';
import '../../widgets/map_economy_sidebar.dart';
import '../../widgets/news_ticker.dart';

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
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  final SynergyService _synergyService = const SynergyService();
  int _selectedRegionIndex = 0;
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
          final mapHeight = (constraints.maxHeight * (isWideDesktop ? 0.30 : 0.32))
              .clamp(136.0, 178.0);
          final useScrollFallback = constraints.maxHeight < 500;
          final activeSynergy =
              _synergyService.activeSynergyForRegion(selectedRegion);

          Widget buildPropertyArea() {
            if (!isWideDesktop) {
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: selectedRegion.properties.length,
                itemBuilder: (context, index) {
                  final prop = selectedRegion.properties[index];
                  return _buildVisualPropertyCard(
                    selectedRegion,
                    prop,
                    isLocked,
                  );
                },
              );
            }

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

          final propertySection = buildPropertyArea();

          final content = Column(
            mainAxisSize:
                useScrollFallback ? MainAxisSize.min : MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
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
                      height: 30,
                      padding: const EdgeInsets.symmetric(horizontal: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2DD4BF).withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color:
                              const Color(0xFF2DD4BF).withValues(alpha: 0.75),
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
                            '${widget.truceWeeksRemaining}hf',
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
                      height: 30,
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
                          widget.counterOpReady ? 'Karşı Op' : 'Op ✓',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              _buildInteractiveTurkeyMap(
                safeIndex,
                selectedRegion,
                height: mapHeight,
              ),
              const SizedBox(height: 7),
              _buildSelectedRegionHeader(selectedRegion, isLocked),
              const SizedBox(height: 6),
              if (useScrollFallback)
                SizedBox(
                  height: isWideDesktop ? 310 : 244,
                  child: propertySection,
                )
              else
                Expanded(child: propertySection),
              const SizedBox(height: 2),
            ],
          );

          if (useScrollFallback) {
            return SingleChildScrollView(child: content);
          }
          return content;
        },
      ),
    );
  }

  Widget _buildInteractiveTurkeyMap(
    int selectedIndex,
    RegionModel selectedRegion, {
    double height = 175,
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
                // Sol üstte İstanbul küçük önizleme penceresi (Marmara seçiliyken belirgin)
                Positioned(
                  left: 10,
                  top: 10,
                  child: Container(
                    width: isMarmara ? 110 : 88,
                    height: isMarmara ? 68 : 54,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFFD4AF37).withValues(alpha: isMarmara ? 0.9 : 0.45),
                        width: 1.5,
                      ),
                      boxShadow: const [
                        BoxShadow(color: Colors.black54, blurRadius: 8),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6.5),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            'assets/images/istanbul_map.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFF141820)),
                          ),
                          Positioned(
                            left: 4,
                            top: 3,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: const Text(
                                'İSTANBUL',
                                style: TextStyle(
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
                // 7 Bölge Tıklanabilir Pinler
                ...List.generate(widget.regions.length, (i) {
                  final region = widget.regions[i];
                  final isSelected = i == selectedIndex;
                  final locked = widget.currentNetwork < region.requiredNetwork;
                  final pct = (region.controlProgress * 100).round();

                  final left = (constraints.maxWidth * region.mapX) - 48;
                  final top = (constraints.maxHeight * region.mapY) - 18;

                  Color pinColor = const Color(0xFFD4AF37);
                  if (locked) {
                    pinColor = Colors.white54;
                  } else if (region.isConquered) {
                    pinColor = const Color(0xFF4ADE80);
                  }

                  final isFlashingUnlock = _flashingRegionIds.contains(region.id);

                  return Positioned(
                    left: left.clamp(6.0, constraints.maxWidth - 104),
                    top: top.clamp(12.0, constraints.maxHeight - 34),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedRegionIndex = i),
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
                                    locked
                                        ? region.name.split(' ').first
                                        : '${region.name.split(' ').first} %$pct',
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
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSelectedRegionHeader(RegionModel region, bool isLocked) {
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
                const Chip(
                  label: Text(
                    'KONTROL ALTINDA',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  backgroundColor: Color(0xFF4ADE80),
                  visualDensity: VisualDensity.compact,
                )
              else if (isLocked)
                Text(
                  'AĞ %${(region.requiredNetwork * 100).round()} GEREKLİ',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE74C3C),
                  ),
                )
              else
                Text(
                  'KONTROL: %$pct',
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
                      'SİNERJİ: ${activeSynergy.synergy.title} (+%${activeSynergy.synergy.bonusPercent} Gelir)',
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
        ],
      ),
    );
  }

  Widget _buildVisualPropertyCard(
    RegionModel region,
    PropertyModel prop,
    bool isLocked, {
    bool fillGridCell = false,
  }) {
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
            width: fillGridCell ? null : 234,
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
                              'Sv.${prop.level}',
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
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.visibility_off_rounded,
                                    size: 10,
                                    color: Color(0xFF7DD3FC),
                                  ),
                                  SizedBox(width: 3),
                                  Text(
                                    'PARAVAN / SESSİZ',
                                    style: TextStyle(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF7DD3FC),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : const Chip(
                              label: Text(
                                'SENİN',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              backgroundColor: Color(0xFF4ADE80),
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
                            ? 'Verimlilik %0 (Paravan)'
                            : 'Verimlilik %${(efficiencyRatio * 100).round()}',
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
                            ? 'Radar -%3/hf'
                            : 'Net ${weeklyNet >= 0 ? '+' : ''}${MoneyFormatter.format(weeklyNet)}/hf',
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
                            ? 'Ciro: 0 TL'
                            : 'Ciro +${MoneyFormatter.format(weeklyIncome)}/hf',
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
                            ? 'Bakım -${MoneyFormatter.format(prop.weeklyUpkeep)}'
                            : (prop.canUpgrade
                                ? 'Sv.${prop.level + 1}: Ağ +${(prop.upgradeNetworkGain * 100).round()}%'
                                : 'Ağ +${(prop.totalNetworkContribution * 100).round()}%'),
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
                      onPressed: () =>
                          widget.onTogglePropertySilent(region, prop),
                      icon: Icon(
                        isSilentMode
                            ? Icons.play_arrow_rounded
                            : Icons.visibility_off_outlined,
                        size: 12,
                      ),
                      label: Text(
                        isSilentMode ? 'Aktif Et' : 'Sessize Al',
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
  }) {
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
        onPressed: () => widget.onUpgradeProperty(region, prop),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'Yükselt Sv.${prop.level + 1} • ${MoneyFormatter.format(effectiveCost)}',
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
        child: const Text(
          'MAKSİMUM (Sv.3)',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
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
      onPressed: isLocked ? null : () => widget.onBuyProperty(region, prop),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          isLocked ? 'KİLİTLİ' : MoneyFormatter.format(prop.price),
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